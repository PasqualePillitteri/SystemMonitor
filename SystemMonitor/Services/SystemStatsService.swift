//
//  SystemStatsService.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import Foundation
import Combine

class SystemStatsService: ObservableObject {
    @Published var cpuUsage: CPUUsage = .zero
    @Published var memoryUsage: MemoryUsage = .zero
    @Published var cpuHistory: [Double] = []
    @Published var memoryHistory: [Double] = []
    @Published var batteryInfo: BatteryInfo = .zero
    @Published var bluetoothDevices: [BluetoothDevice] = []
    @Published var isBluetoothEnabled: Bool = false
    @Published var storageInfo: StorageInfo = .zero
    @Published var networkInfo: NetworkInfo = .zero
    @Published var systemInfo: SystemInfoData = .zero
    @Published var temperatureInfo = TemperatureInfo(hasFans: false, isEstimated: true)

    @Published var aiSessions: [AISession] = []
    /// Sessioni che non si sono chiuse da sole dopo la richiesta
    @Published private(set) var unresponsiveSessions: Set<String> = []

    /// true mentre il popover è visibile
    @Published private(set) var isActive = false
    @Published private(set) var isMeasuringFolders = false

    private enum Source: CaseIterable {
        case stats, temperature, network, bluetooth, battery, storage, folders, systemInfo, aiSessions
    }

    private let cpuMonitor = CPUMonitor()
    private let memoryMonitor = MemoryMonitor()
    private let batteryMonitor = BatteryMonitor()
    private let bluetoothMonitor = BluetoothMonitor()
    private let storageMonitor = StorageMonitor()
    private let networkMonitor = NetworkMonitor()
    private let systemInfoMonitor = SystemInfoMonitor()
    private let temperatureMonitor = TemperatureMonitor()
    private let aiSessionMonitor = AISessionMonitor()
    private let aiSessionWatcher = AISessionWatcher()
    private let alertMonitor = AlertMonitor()

    // I monitor con stato vengono toccati solo dalla propria coda seriale
    private let sensorQueue = DispatchQueue(label: "SystemMonitor.sensors", qos: .userInitiated)
    private let networkQueue = DispatchQueue(label: "SystemMonitor.network", qos: .userInitiated)
    private let bluetoothQueue = DispatchQueue(label: "SystemMonitor.bluetooth", qos: .utility)
    private let infoQueue = DispatchQueue(label: "SystemMonitor.info", qos: .utility)
    private let folderQueue = DispatchQueue(label: "SystemMonitor.folders", qos: .utility)

    private let sessionQueue = DispatchQueue(label: "SystemMonitor.aiSessions", qos: .utility)

    private let historyMaxCount = 60
    private let folderScanMaxAge: TimeInterval = 1800

    // Stato usato solo dal main thread
    private var timers: [Source: Timer] = [:]
    private var inFlight: Set<Source> = []
    private var statsInterval: TimeInterval = 1.5
    private var folderSizes: [StorageCategoryType: UInt64] = [:]
    private var lastFolderScan: Date?
    private var subscriptions = Set<AnyCancellable>()
    private var watchesAISessions = false
    private var backgroundActivity: NSObjectProtocol?

    deinit {
        timers.values.forEach { $0.invalidate() }
    }

    // MARK: - Ciclo di vita

    func startMonitoring() {
        // Bluetooth e cartelle utente aspettano la prima apertura: possono far comparire richieste di permesso
        [Source.stats, .temperature, .battery, .storage, .network, .systemInfo].forEach(refresh)

        Source.allCases.forEach(schedule)

        let preferences = PreferencesManager.shared
        preferences.$enableNotifications.combineLatest(preferences.$notifyAISessions)
            .map { $0 && $1 }
            .removeDuplicates()
            .sink { [weak self] in self?.watchAISessions($0) }
            .store(in: &subscriptions)

        // Decidono quali letture servono a pannello chiuso. Rinviato: @Published avvisa prima di cambiare valore
        Publishers.CombineLatest4(preferences.$enableNotifications, preferences.$notifyDisk,
                                  preferences.$notifyBattery, preferences.$menuBarContent)
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                [Source.battery, .storage, .network, .temperature].forEach {
                    self?.schedule($0)
                    self?.refresh($0)
                }
            }
            .store(in: &subscriptions)

        preferences.$refreshInterval
            .removeDuplicates()
            .sink { [weak self] interval in
                self?.statsInterval = interval
                self?.schedule(.stats)
            }
            .store(in: &subscriptions)
    }

    func stopMonitoring() {
        subscriptions.removeAll()
        watchAISessions(false)
        timers.values.forEach { $0.invalidate() }
        timers.removeAll()
    }

    /// Da chiamare sul main thread quando il popover si apre o si chiude
    func setActive(_ active: Bool) {
        guard active != isActive else { return }
        isActive = active
        Source.allCases.forEach(schedule)
        if active {
            // Le cartelle si misurano solo aprendo la scheda Disco
            Source.allCases.filter { $0 != .folders }.forEach(refresh)
        }
    }

    // MARK: - Pianificazione

    private func interval(for source: Source) -> TimeInterval? {
        guard isActive else {
            let preferences = PreferencesManager.shared
            switch source {
            case .stats: return max(statsInterval, 5)
            case .network: return preferences.menuBarContent == .network ? 3 : nil
            case .temperature:
                if preferences.menuBarContent == .temperature { return 5 }
                // Gli avvisi ignorano i valori stimati
                return temperatureMonitor.hasDirectSensors ? 10 : nil
            case .battery: return preferences.enableNotifications && preferences.notifyBattery ? 60 : nil
            case .storage: return preferences.enableNotifications && preferences.notifyDisk ? 300 : nil
            case .aiSessions: return watchesAISessions ? 5 : nil
            default: return nil
            }
        }

        switch source {
        case .stats: return statsInterval
        case .network: return 1
        case .aiSessions: return 3
        case .temperature, .bluetooth: return 5
        case .battery: return 30
        case .storage, .systemInfo: return 60
        case .folders: return nil
        }
    }

    private func schedule(_ source: Source) {
        timers.removeValue(forKey: source)?.invalidate()
        guard let interval = interval(for: source) else { return }

        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            self?.refresh(source)
        }
        timer.tolerance = interval * (isActive ? 0.1 : 0.3)
        RunLoop.main.add(timer, forMode: .common)
        timers[source] = timer
    }

    private func refresh(_ source: Source) {
        switch source {
        case .stats: updateStats()
        case .temperature: updateTemperature()
        case .network: updateNetwork()
        case .bluetooth: updateBluetooth()
        case .battery: updateBattery()
        case .storage: updateStorage()
        case .folders: updateFolders()
        case .systemInfo: updateSystemInfo()
        case .aiSessions: updateAISessions()
        }
    }

    /// Esegue `work` sulla coda e `apply` sul main; se la lettura precedente è ancora in corso salta il giro
    private func sample<T>(_ source: Source, on queue: DispatchQueue,
                           _ work: @escaping () -> T, apply: @escaping (T) -> Void) {
        guard inFlight.insert(source).inserted else { return }
        queue.async { [weak self] in
            let result = work()
            DispatchQueue.main.async {
                self?.inFlight.remove(source)
                apply(result)
            }
        }
    }

    // MARK: - Letture

    private func updateStats() {
        sample(.stats, on: sensorQueue) { [cpuMonitor, memoryMonitor, temperatureMonitor] in
            let cpu = cpuMonitor.getCurrentUsage()
            temperatureMonitor.updateCpuUsage(cpu.totalUsage)
            return (cpu, memoryMonitor.getCurrentUsage())
        } apply: { [weak self] (cpu: CPUUsage, memory: MemoryUsage) in
            guard let self else { return }
            self.cpuUsage = cpu
            self.memoryUsage = memory

            let preferences = PreferencesManager.shared
            self.alertMonitor.check(id: "cpu", label: "CPU", value: cpu.totalUsage,
                                    threshold: preferences.cpuAlertThreshold,
                                    text: String(format: "%.0f%%", cpu.totalUsage))
            self.alertMonitor.check(id: "ram", label: "RAM", value: memory.usedPercentage,
                                    threshold: preferences.ramAlertThreshold,
                                    text: String(format: "%.0f%%", memory.usedPercentage))

            self.cpuHistory = (self.cpuHistory + [cpu.totalUsage]).suffix(self.historyMaxCount)
            self.memoryHistory = (self.memoryHistory + [memory.usedPercentage]).suffix(self.historyMaxCount)
        }
    }

    private func updateTemperature() {
        let preferences = PreferencesManager.shared
        // Al primo giro il popover è chiuso ma il valore iniziale va letto comunque
        if !isActive, timers[.temperature] != nil, preferences.menuBarContent != .temperature,
           !preferences.enableNotifications || preferences.tempAlertThreshold <= 0 { return }

        sample(.temperature, on: sensorQueue) { [temperatureMonitor] in
            temperatureMonitor.getTemperatureInfo()
        } apply: { [weak self] temp in
            guard let self else { return }
            self.temperatureInfo = temp

            // Niente avvisi su valori stimati
            if !temp.isEstimated {
                self.alertMonitor.check(id: "temp", label: "CPU", value: temp.cpuTemperature,
                                        threshold: preferences.tempAlertThreshold,
                                        text: temp.cpuTempFormatted)
            }
        }
    }

    private func updateNetwork() {
        sample(.network, on: networkQueue) { [networkMonitor] in
            networkMonitor.getNetworkInfo()
        } apply: { [weak self] in self?.networkInfo = $0 }
    }

    private func updateAISessions() {
        let customTools = PreferencesManager.shared.customAITools
        sample(.aiSessions, on: sessionQueue) { [aiSessionMonitor] in
            aiSessionMonitor.getSessions(customTools: customTools)
        } apply: { [weak self] sessions in
            guard let self else { return }
            self.aiSessions = sessions
            guard self.watchesAISessions else { return }
            self.aiSessionWatcher.finished(in: sessions).forEach(Notifier.sessionFinished)
        }
    }

    private func watchAISessions(_ enabled: Bool) {
        watchesAISessions = enabled
        aiSessionWatcher.reset()
        // Con App Nap le letture sarebbero troppo distanti per capire se una sessione lavora
        if enabled, backgroundActivity == nil {
            backgroundActivity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "AI session alerts")
        } else if !enabled, let activity = backgroundActivity {
            ProcessInfo.processInfo.endActivity(activity)
            backgroundActivity = nil
        }
        schedule(.aiSessions)
    }

    func closeSession(_ session: AISession) {
        AISessionMonitor.terminate(session, force: unresponsiveSessions.contains(session.id))

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.updateAISessions() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            if AISessionMonitor.isRunning(session) {
                self?.unresponsiveSessions.insert(session.id)
            } else {
                self?.unresponsiveSessions.remove(session.id)
            }
        }
    }

    private func updateBluetooth() {
        sample(.bluetooth, on: bluetoothQueue) { [bluetoothMonitor] in
            (bluetoothMonitor.getConnectedDevices(), bluetoothMonitor.isBluetoothEnabled())
        } apply: { [weak self] (devices: [BluetoothDevice], isEnabled: Bool) in
            self?.bluetoothDevices = devices
            self?.isBluetoothEnabled = isEnabled
        }
    }

    private func updateBattery() {
        sample(.battery, on: infoQueue) { [batteryMonitor] in
            batteryMonitor.getCurrentBatteryInfo()
        } apply: { [weak self] battery in
            guard let self else { return }
            self.batteryInfo = battery
            self.alertMonitor.check(id: "battery", label: tr("Batteria scarica"), value: battery.depletion,
                                    threshold: PreferencesManager.shared.notifyBattery ? AlertMonitor.batteryThreshold : 0,
                                    text: "\(battery.percentage)%")
        }
    }

    private func updateSystemInfo() {
        sample(.systemInfo, on: infoQueue) { [systemInfoMonitor] in
            systemInfoMonitor.getSystemInfo()
        } apply: { [weak self] in self?.systemInfo = $0 }
    }

    private func updateStorage() {
        sample(.storage, on: infoQueue) { [storageMonitor] in
            storageMonitor.getVolumeInfo()
        } apply: { [weak self] volume in
            guard let self, var volume else { return }
            volume.categories = StorageMonitor.categories(from: self.folderSizes, usedSpace: volume.usedSpace)
            self.storageInfo = volume
            self.alertMonitor.check(id: "disk", label: tr("Disco quasi pieno"), value: volume.usedPercentage,
                                    threshold: PreferencesManager.shared.notifyDisk ? AlertMonitor.diskThreshold : 0,
                                    text: "\(volume.availableFormatted) \(tr("liberi"))")
        }
    }

    // La scansione delle cartelle è pesante (centinaia di migliaia di file): il risultato resta valido a lungo
    func updateFolders() {
        if let lastFolderScan, Date().timeIntervalSince(lastFolderScan) < folderScanMaxAge { return }

        isMeasuringFolders = true
        sample(.folders, on: folderQueue) { [storageMonitor] in
            storageMonitor.measureFolders()
        } apply: { [weak self] sizes in
            guard let self else { return }
            self.isMeasuringFolders = false
            self.folderSizes = sizes
            self.lastFolderScan = Date()
            self.updateStorage()
        }
    }

    var memoryBreakdown: [MemoryBreakdown] {
        let total = memoryUsage.totalMemory
        guard total > 0 else { return [] }

        return [
            MemoryBreakdown(
                name: "App Memory",
                value: memoryUsage.activeMemory,
                percentage: Double(memoryUsage.activeMemory) / Double(total) * 100,
                color: .orange
            ),
            MemoryBreakdown(
                name: "Wired Memory",
                value: memoryUsage.wiredMemory,
                percentage: Double(memoryUsage.wiredMemory) / Double(total) * 100,
                color: .gray
            ),
            MemoryBreakdown(
                name: "Compressed",
                value: memoryUsage.compressedMemory,
                percentage: Double(memoryUsage.compressedMemory) / Double(total) * 100,
                color: .orange
            ),
            MemoryBreakdown(
                name: "Cached",
                value: memoryUsage.cachedMemory,
                percentage: Double(memoryUsage.cachedMemory) / Double(total) * 100,
                color: .gray
            )
        ]
    }
}

// MARK: - Command Runner

enum CommandRunner {
    /// La pipe va svuotata prima di waitUntilExit, altrimenti con molto output il processo si blocca
    static func run(_ path: String, _ arguments: [String], includeErrors: Bool = false) -> (output: String, status: Int32)? {
        let task = Process()
        let pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        task.standardOutput = pipe
        task.standardError = includeErrors ? pipe : FileHandle.nullDevice

        do {
            try task.run()
        } catch {
            return nil
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        return (String(decoding: data, as: UTF8.self), task.terminationStatus)
    }

    static func output(of path: String, _ arguments: [String]) -> String? {
        run(path, arguments)?.output
    }
}
