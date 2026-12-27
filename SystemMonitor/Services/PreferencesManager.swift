//
//  PreferencesManager.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI
import ServiceManagement
import UserNotifications

/// Manager per le preferenze dell'applicazione
/// Usa UserDefaults per la persistenza
class PreferencesManager: ObservableObject {

    static let shared = PreferencesManager()

    // MARK: - Keys
    private enum Keys {
        static let refreshInterval = "refreshInterval"
        static let launchAtLogin = "launchAtLogin"
        static let showInDock = "showInDock"
        static let temperatureUnit = "temperatureUnit"
        static let cpuAlertThreshold = "cpuAlertThreshold"
        static let ramAlertThreshold = "ramAlertThreshold"
        static let tempAlertThreshold = "tempAlertThreshold"
        static let enableNotifications = "enableNotifications"
        static let compactMode = "compactMode"
        static let menuBarContent = "menuBarContent"
        /// Fino alla 1.4: solo CPU e RAM, sì o no
        static let showPercentInMenuBar = "showPercentInMenuBar"
        static let customAITools = "customAITools"
        static let notifyAISessions = "notifyAISessions"
        static let notifyDisk = "notifyDisk"
        static let notifyBattery = "notifyBattery"
        static let checksForUpdates = "checksForUpdates"
    }

    // MARK: - Published Properties

    /// Intervallo di aggiornamento in secondi (0.5 - 5.0)
    @Published var refreshInterval: Double {
        didSet {
            UserDefaults.standard.set(refreshInterval, forKey: Keys.refreshInterval)
        }
    }

    /// Avvia l'app al login
    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: Keys.launchAtLogin)
            updateLaunchAtLogin()
        }
    }

    /// Mostra icona nel Dock (oltre alla menu bar)
    @Published var showInDock: Bool {
        didSet {
            UserDefaults.standard.set(showInDock, forKey: Keys.showInDock)
            updateDockVisibility()
        }
    }

    /// Unità di temperatura: "celsius" o "fahrenheit"
    @Published var temperatureUnit: TemperatureUnit {
        didSet {
            UserDefaults.standard.set(temperatureUnit.rawValue, forKey: Keys.temperatureUnit)
        }
    }

    /// Soglia alert CPU (0 = disabilitato)
    @Published var cpuAlertThreshold: Double {
        didSet {
            UserDefaults.standard.set(cpuAlertThreshold, forKey: Keys.cpuAlertThreshold)
        }
    }

    /// Soglia alert RAM (0 = disabilitato)
    @Published var ramAlertThreshold: Double {
        didSet {
            UserDefaults.standard.set(ramAlertThreshold, forKey: Keys.ramAlertThreshold)
        }
    }

    /// Soglia alert Temperatura (0 = disabilitato)
    @Published var tempAlertThreshold: Double {
        didSet {
            UserDefaults.standard.set(tempAlertThreshold, forKey: Keys.tempAlertThreshold)
        }
    }

    /// Abilita notifiche
    @Published var enableNotifications: Bool {
        didSet {
            UserDefaults.standard.set(enableNotifications, forKey: Keys.enableNotifications)
            requestNotificationPermissionIfNeeded()
        }
    }

    /// Modalità compatta (finestra più piccola)
    @Published var compactMode: Bool {
        didSet {
            UserDefaults.standard.set(compactMode, forKey: Keys.compactMode)
        }
    }

    /// Cosa mostrare accanto all'icona nella barra dei menu
    @Published var menuBarContent: MenuBarContent {
        didSet {
            UserDefaults.standard.set(menuBarContent.rawValue, forKey: Keys.menuBarContent)
        }
    }

    /// Avvisa quando il disco è quasi pieno (richiede le notifiche attive)
    @Published var notifyDisk: Bool {
        didSet {
            UserDefaults.standard.set(notifyDisk, forKey: Keys.notifyDisk)
        }
    }

    /// Avvisa quando la batteria è scarica (richiede le notifiche attive)
    @Published var notifyBattery: Bool {
        didSet {
            UserDefaults.standard.set(notifyBattery, forKey: Keys.notifyBattery)
        }
    }

    /// Avvisa quando una sessione AI smette di lavorare (richiede le notifiche attive)
    @Published var notifyAISessions: Bool {
        didSet {
            UserDefaults.standard.set(notifyAISessions, forKey: Keys.notifyAISessions)
        }
    }

    /// Cerca una nuova versione su GitHub una volta al giorno
    @Published var checksForUpdates: Bool {
        didSet {
            UserDefaults.standard.set(checksForUpdates, forKey: Keys.checksForUpdates)
        }
    }

    /// Strumenti AI aggiunti dall'utente, salvati come comando → nome
    @Published var customAITools: [AITool] {
        didSet {
            UserDefaults.standard.set(customAITools.map { [$0.command, $0.name] }, forKey: Keys.customAITools)
        }
    }

    private var activationObserver: Any?

    // MARK: - Init

    private init() {
        // Carica valori salvati
        let savedRefresh = UserDefaults.standard.double(forKey: Keys.refreshInterval)
        let savedLaunch = SMAppService.mainApp.status == .enabled
        let savedDock = UserDefaults.standard.bool(forKey: Keys.showInDock)
        let savedTempUnit = UserDefaults.standard.string(forKey: Keys.temperatureUnit) ?? "celsius"
        let savedCpuAlert = UserDefaults.standard.double(forKey: Keys.cpuAlertThreshold)
        let savedRamAlert = UserDefaults.standard.double(forKey: Keys.ramAlertThreshold)
        let savedTempAlert = UserDefaults.standard.double(forKey: Keys.tempAlertThreshold)
        let savedNotifications = UserDefaults.standard.bool(forKey: Keys.enableNotifications)
        let savedCompact = UserDefaults.standard.bool(forKey: Keys.compactMode)

        // Assegna valori con defaults
        self.refreshInterval = savedRefresh > 0 ? savedRefresh : 1.5
        self.launchAtLogin = savedLaunch
        self.showInDock = savedDock
        self.temperatureUnit = TemperatureUnit(rawValue: savedTempUnit) ?? .celsius
        self.cpuAlertThreshold = savedCpuAlert
        self.ramAlertThreshold = savedRamAlert
        self.tempAlertThreshold = savedTempAlert
        self.enableNotifications = savedNotifications
        self.compactMode = savedCompact
        self.menuBarContent = UserDefaults.standard.string(forKey: Keys.menuBarContent).flatMap(MenuBarContent.init)
            ?? (UserDefaults.standard.bool(forKey: Keys.showPercentInMenuBar) ? .cpuAndMemory : .iconOnly)

        self.notifyDisk = UserDefaults.standard.object(forKey: Keys.notifyDisk) as? Bool ?? true
        self.notifyBattery = UserDefaults.standard.object(forKey: Keys.notifyBattery) as? Bool ?? true

        self.notifyAISessions = UserDefaults.standard.object(forKey: Keys.notifyAISessions) as? Bool ?? true

        self.checksForUpdates = UserDefaults.standard.object(forKey: Keys.checksForUpdates) as? Bool ?? true

        let savedTools = UserDefaults.standard.array(forKey: Keys.customAITools) as? [[String]] ?? []
        self.customAITools = savedTools.compactMap { $0.count == 2 ? AITool.custom(name: $0[1], command: $0[0]) : nil }

        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.syncLaunchAtLogin() }
    }

    // MARK: - Methods

    /// Fino alla 1.0 il bundle ID era com.systemmonitor.app
    static func migrateLegacyDefaults() {
        let defaults = UserDefaults.standard
        let migratedKey = "migratedLegacyDefaults"
        guard !defaults.bool(forKey: migratedKey) else { return }
        for (key, value) in defaults.persistentDomain(forName: "com.systemmonitor.app") ?? [:]
        where defaults.object(forKey: key) == nil {
            defaults.set(value, forKey: key)
        }
        defaults.set(true, forKey: migratedKey)
    }

    func requestNotificationPermissionIfNeeded() {
        guard enableNotifications else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// Resetta tutte le preferenze ai valori di default
    func resetToDefaults() {
        refreshInterval = 1.5
        launchAtLogin = false
        showInDock = false
        temperatureUnit = .celsius
        cpuAlertThreshold = 0
        ramAlertThreshold = 0
        tempAlertThreshold = 0
        enableNotifications = false
        compactMode = false
        menuBarContent = .iconOnly
        customAITools = []
        notifyAISessions = true
        notifyDisk = true
        notifyBattery = true
        checksForUpdates = true
    }

    private func updateLaunchAtLogin() {
        let service = SMAppService.mainApp
        guard launchAtLogin != (service.status == .enabled) else { return }

        do {
            if launchAtLogin {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            print("Errore impostazione launch at login: \(error)")
        }

        if launchAtLogin, service.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
        // Rinviato: dentro didSet l'interruttore non si aggiornerebbe
        DispatchQueue.main.async { self.syncLaunchAtLogin() }
    }

    /// Riporta l'interruttore allo stato reale, modificabile anche da Impostazioni di Sistema
    private func syncLaunchAtLogin() {
        let isEnabled = SMAppService.mainApp.status == .enabled
        if launchAtLogin != isEnabled {
            launchAtLogin = isEnabled
        }
    }

    private func updateDockVisibility() {
        if showInDock {
            NSApp.setActivationPolicy(.regular)
        } else {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    /// Converte temperatura in base all'unità selezionata
    func formatTemperature(_ celsius: Double) -> String {
        switch temperatureUnit {
        case .celsius:
            return String(format: "%.0f°C", celsius)
        case .fahrenheit:
            let fahrenheit = celsius * 9/5 + 32
            return String(format: "%.0f°F", fahrenheit)
        }
    }
}

// MARK: - Temperature Unit

enum TemperatureUnit: String, CaseIterable {
    case celsius = "celsius"
    case fahrenheit = "fahrenheit"

    var displayName: String {
        switch self {
        case .celsius: return "Celsius (°C)"
        case .fahrenheit: return "Fahrenheit (°F)"
        }
    }

    var symbol: String {
        switch self {
        case .celsius: return "°C"
        case .fahrenheit: return "°F"
        }
    }
}

// MARK: - Menu Bar Content

enum MenuBarContent: String, CaseIterable {
    case iconOnly, cpuAndMemory, cpu, memory, network, temperature

    var displayName: String {
        switch self {
        case .iconOnly: return tr("Solo icona")
        case .cpuAndMemory: return tr("CPU e RAM")
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .network: return tr("Velocità di rete")
        case .temperature: return tr("Temperatura CPU")
        }
    }

    func text(cpu: Double, memory: Double, network: NetworkInfo, temperature: TemperatureInfo) -> String? {
        switch self {
        case .iconOnly: return nil
        case .cpuAndMemory: return String(format: "%.0f%%  %.0f%%", cpu, memory)
        case .cpu: return String(format: "%.0f%%", cpu)
        case .memory: return String(format: "%.0f%%", memory)
        case .network: return "↓\(Self.speed(network.downloadSpeed)) ↑\(Self.speed(network.uploadSpeed))"
        case .temperature: return temperature.cpuTempFormatted
        }
    }

    /// Sempre quattro caratteri, così le icone vicine non si spostano a ogni lettura
    private static func speed(_ bytesPerSecond: Double) -> String {
        let kilobytes = bytesPerSecond / 1024
        let megabytes = kilobytes / 1024
        let text: String
        if kilobytes < 999.5 {
            text = String(format: "%.0fK", kilobytes)
        } else if megabytes < 9.95 {
            text = String(format: "%.1fM", megabytes)
        } else {
            text = String(format: "%.0fM", megabytes)
        }
        return String(repeating: "\u{2007}", count: max(0, 4 - text.count)) + text
    }
}

// MARK: - Threshold Alerts

/// Invia una notifica quando un valore supera la soglia, una sola volta finché non rientra
final class AlertMonitor {
    static let diskThreshold = 90.0
    /// Riferita a `BatteryInfo.depletion`: 80 corrisponde al 20% di carica
    static let batteryThreshold = 80.0

    private var active: Set<String> = []
    private let send: (_ id: String, _ body: String) -> Void

    init(send: @escaping (_ id: String, _ body: String) -> Void = { Notifier.send(id: $0, title: "System Monitor", body: $1) }) {
        self.send = send
    }

    func check(id: String, label: String, value: Double, threshold: Double, text: String) {
        let preferences = PreferencesManager.shared
        guard preferences.enableNotifications, threshold > 0 else {
            active.remove(id)
            return
        }

        if value >= threshold {
            guard active.insert(id).inserted else { return }
            send(id, "\(label): \(text)")
        } else if value < threshold - 5 {
            // Margine per evitare notifiche a raffica attorno alla soglia
            active.remove(id)
        }
    }
}

enum Notifier {
    static let appPathKey = "appPath"

    static func send(id: String, title: String, body: String, appPath: String? = nil) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        if let appPath { content.userInfo = [appPathKey: appPath] }
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: nil))
    }

    static func sessionFinished(_ session: AISession) {
        var appPath: String?
        if case .app(let path) = session.origin { appPath = path }
        send(id: "ai-\(session.id)", title: "\(session.tool.name) • \(session.projectName)",
             body: tr("Sembra aver finito: aspetta te."), appPath: appPath)
    }
}
