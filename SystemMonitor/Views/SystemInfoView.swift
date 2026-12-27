//
//  SystemInfoView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI
import Metal
import IOKit
import SystemConfiguration

struct SystemInfoView: View {
    @ObservedObject var statsService: SystemStatsService
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared

    @State private var details = SystemInfoView.cachedDetails ?? SystemDetails()
    @State private var didCopy = false

    // Letta e scritta solo sul main thread
    private static var cachedDetails: SystemDetails?

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    // Method colors
    private let methodBlue = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    private static func sysctlString(_ name: String) -> String {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        guard size > 0 else { return "N/D" }
        var buffer = [CChar](repeating: 0, count: size)
        sysctlbyname(name, &buffer, &size, nil, 0)
        return String(cString: buffer)
    }

    private static func sysctlInt(_ name: String) -> Int {
        var value: Int32 = 0
        var size = MemoryLayout<Int32>.size
        sysctlbyname(name, &value, &size, nil, 0)
        return Int(value)
    }

    private static let modelIdentifier = sysctlString("hw.model")
    private static let osBuildNumber = sysctlString("kern.osversion")
    private static let kernelVersion = "Darwin \(sysctlString("kern.osrelease"))"
    private static let performanceCores = sysctlInt("hw.perflevel0.physicalcpu")
    private static let efficiencyCores = sysctlInt("hw.perflevel1.physicalcpu")

    private static let processorInfo = sysctlString("machdep.cpu.brand_string")
        .replacingOccurrences(of: "(R)", with: "")
        .replacingOccurrences(of: "(TM)", with: "")
        .trimmingCharacters(in: .whitespaces)

    private static let cpuArchitecture: String = {
        let arch = sysctlString("hw.machine")
        if arch.contains("arm64") { return "Apple Silicon (arm64)" }
        if arch.contains("x86_64") { return "Intel (x86_64)" }
        return arch
    }()

    private static let bootTime: String = {
        var boottime = timeval()
        var size = MemoryLayout<timeval>.size
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
        guard sysctl(&mib, 2, &boottime, &size, nil, 0) != -1 else { return "N/D" }

        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: Date(timeIntervalSince1970: Double(boottime.tv_sec)))
    }()

    private static let metalDevice = MTLCreateSystemDefaultDevice()

    private var osVersion: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }

    private var userName: String {
        NSFullUserName()
    }

    private var uptime: String {
        let time = SystemInfoMonitor.uptime
        let days = Int(time) / 86400
        let hours = (Int(time) % 86400) / 3600
        let minutes = (Int(time) % 3600) / 60

        if days > 0 {
            return "\(days)\(tr("g")) \(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    private var cpuCores: Int {
        ProcessInfo.processInfo.processorCount
    }

    // Core dettagliati (performance + efficiency)
    private var coreDetails: String {
        let perfCores = Self.performanceCores
        let effCores = Self.efficiencyCores
        if perfCores > 0 && effCores > 0 {
            return "\(cpuCores) (\(tr("prestazioni")) \(perfCores), \(tr("efficienza")) \(effCores))"
        }
        return "\(cpuCores)"
    }

    private func loadDetails() {
        let cached = Self.cachedDetails

        DispatchQueue.global(qos: .userInitiated).async {
            var loaded = cached ?? SystemDetails()

            // Prima i dati veloci, poi le chiamate lente a system_profiler
            loaded.readSecurity()
            loaded.readNetwork()
            loaded.readPlatformIdentifiers()
            let partial = loaded
            DispatchQueue.main.async { self.details = partial }

            // L'hardware non cambia: si legge una sola volta per sessione
            if cached == nil {
                loaded.readHardwareProfile()
                loaded.readMemory()
                loaded.readBluetooth()
            }
            loaded.readAudio()
            loaded.readPorts()
            loaded.readPower()
            loaded.isComplete = true

            let complete = loaded
            DispatchQueue.main.async {
                Self.cachedDetails = complete
                self.details = complete
            }
        }
    }

    // MARK: - Sezioni

    private var sections: [InfoSection] {
        var sections = [
            InfoSection(title: LocalizationManager.shared.string(.processor), icon: "cpu", items: [
                (LocalizationManager.shared.string(.model), Self.processorInfo),
                ("Architettura", Self.cpuArchitecture),
                ("Numero totale di Core", coreDetails),
                (LocalizationManager.shared.string(.activeCores), "\(ProcessInfo.processInfo.activeProcessorCount)")
            ]),
            InfoSection(title: "Hardware", icon: "cpu.fill", items: [
                ("Identificatore modello", Self.modelIdentifier),
                ("Numero modello", details.modelNumber),
                ("Numero di serie", details.serialNumber),
                ("Hardware UUID", details.hardwareUUID)
            ]),
            InfoSection(title: "Firmware", icon: "memorychip.fill", items: [
                ("Versione firmware", details.firmwareVersion),
                ("Caricatore OS", details.bootROMVersion),
                ("UDID provisioning", details.provisioningUDID),
                ("Blocco attivazione", details.activationLockStatus)
            ]),
            InfoSection(title: LocalizationManager.shared.string(.systemTitle), icon: "gearshape.fill", items: [
                (LocalizationManager.shared.string(.userLabel), userName),
                ("Host", ProcessInfo.processInfo.hostName),
                ("Avvio", Self.bootTime),
                ("Kernel", Self.kernelVersion)
            ]),
            InfoSection(title: "Display", icon: "display", items: [
                ("Risoluzione", displayResolution),
                ("Scala", displayScale),
                ("Profondità colore", colorDepth),
                ("Display", displayCount)
            ]),
            InfoSection(title: "Grafica", icon: "display", items: [
                ("GPU", gpuInfo),
                ("Metal", metalSupport),
                ("Temperatura", statsService.temperatureInfo.gpuTempFormatted)
            ]),
            InfoSection(title: "Sicurezza", icon: "lock.shield.fill", items: [
                ("FileVault", details.fileVaultStatus),
                ("SIP", details.sipStatus),
                ("Firewall", details.firewallStatus),
                ("Gatekeeper", details.gatekeeperStatus)
            ]),
            InfoSection(title: "Memoria RAM", icon: "memorychip", items: [
                ("Totale", statsService.memoryUsage.totalFormatted),
                ("Configurazione", details.memorySlots),
                ("Tipo", details.memoryType),
                ("Velocità", details.memorySpeed)
            ]),
            InfoSection(title: "Rete", icon: "network", items: [
                ("Interfaccia", details.networkInterface),
                ("IP Locale", details.localIP),
                ("Indirizzo MAC", details.macAddress),
                ("DNS", details.dnsServers)
            ]),
            InfoSection(title: "Audio", icon: "speaker.wave.3.fill", items: [
                ("Uscita", details.audioOutput),
                ("Ingresso", details.audioInput)
            ]),
            InfoSection(title: "Bluetooth", icon: "antenna.radiowaves.left.and.right", items: [
                ("Versione", details.bluetoothVersion),
                ("Indirizzo", details.bluetoothAddress)
            ]),
            InfoSection(title: "Porte & Connessioni", icon: "cable.connector.horizontal", items: [
                ("Thunderbolt", details.thunderboltPorts),
                ("Dispositivi USB", details.usbDevices)
            ])
        ]

        // Solo se ha batteria (percentage >= 0)
        if statsService.batteryInfo.percentage >= 0 {
            sections.append(InfoSection(title: "Alimentazione", icon: "battery.100.bolt", items: [
                ("Cicli batteria", details.batteryCycles),
                ("Stato batteria", details.batteryHealth),
                ("Capacità", details.batteryCapacity),
                ("Adattatore", details.powerAdapter)
            ]))
        }
        return sections
    }

    // Identificativi univoci del dispositivo, esclusi dalla copia
    private static let privateLabels: Set<String> = [
        "Numero di serie", "Hardware UUID", "UDID provisioning", "Indirizzo MAC", "Indirizzo"
    ]

    private func copyToClipboard() {
        var lines = [
            statsService.systemInfo.computerName,
            "\(macModelShort) - \(chipShortName)",
            "\(osVersion) (\(Self.osBuildNumber))",
            "RAM: \(statsService.memoryUsage.totalFormatted)",
            "SSD: \(statsService.storageInfo.totalFormatted)",
            "Uptime: \(uptime)"
        ]

        for section in sections {
            lines.append("")
            lines.append(tr(section.title))
            for (label, value) in section.items where !Self.privateLabels.contains(label) {
                lines.append("\(tr(label)): \(tr(value))")
            }
        }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(lines.joined(separator: "\n"), forType: .string)

        didCopy = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { didCopy = false }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 12) {
                // MARK: - Header Mac - Design moderno
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        // Icona Mac con gradiente
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    LinearGradient(
                                        colors: isDark
                                            ? [Color(hex: "2a2a2a"), Color(hex: "1f1f1f")]
                                            : [Color(hex: "f8f8f8"), Color(hex: "eeeeee")],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 56, height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                                )

                            Image(systemName: macIcon)
                                .font(.system(size: 26, weight: .medium))
                                .foregroundColor(methodBlue)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            // Nome computer
                            Text(statsService.systemInfo.computerName)
                                .font(.geist(17, weight: .bold))
                                .foregroundColor(isDark ? methodGray : Color(hex: "111111"))

                            // Modello + Chip badge
                            HStack(spacing: 8) {
                                Text(macModelShort)
                                    .font(.geist(12, weight: .semibold))
                                    .foregroundColor(isDark ? methodGray.opacity(0.7) : Color(hex: "4a4a4a"))

                                if statsService.systemInfo.isAppleSilicon {
                                    HStack(spacing: 3) {
                                        Image(systemName: "apple.logo")
                                            .font(.system(size: 8, weight: .bold))
                                        Text(chipShortName)
                                            .font(.geist(10, weight: .bold))
                                    }
                                    .foregroundColor(methodBlue)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(
                                        Capsule()
                                            .fill(methodBlue.opacity(0.15))
                                    )
                                }
                            }

                            // OS + Build + User
                            HStack(spacing: 10) {
                                Text("\(osVersion) (\(Self.osBuildNumber))")
                                    .font(.geist(10, weight: .medium))
                                    .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))

                                HStack(spacing: 3) {
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 8))
                                    Text(userName)
                                        .lineLimit(1)
                                }
                                .font(.geist(10, weight: .medium))
                                .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
                            }
                        }

                        Spacer()

                        Button(action: copyToClipboard) {
                            Image(systemName: didCopy ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(didCopy ? methodBlue : .secondary)
                                .frame(width: 26, height: 26)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!details.isComplete)
                        .help(tr("Copia informazioni di sistema"))
                        .accessibilityLabel(tr("Copia informazioni di sistema"))
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 12)

                    // Divider
                    Rectangle()
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "e5e5e5"))
                        .frame(height: 1)
                        .padding(.horizontal, 14)

                    // Quick Stats Bar
                    HStack(spacing: 0) {
                        quickStatItem(icon: "cpu", label: chipShortName, value: LocalizationManager.shared.string(.cores(cpuCores)))
                        statDivider
                        quickStatItem(icon: "memorychip", label: "RAM", value: statsService.memoryUsage.totalFormatted)
                        statDivider
                        quickStatItem(icon: "internaldrive.fill", label: "SSD", value: statsService.storageInfo.totalFormatted)
                        statDivider
                        quickStatItem(icon: "clock", label: "Uptime", value: uptime)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 10)
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDark
                            ? Color(hex: "1a1a1a").opacity(0.85)
                            : Color.white.opacity(0.9)
                        )
                        .shadow(color: isDark ? .clear : .black.opacity(0.08), radius: 12, x: 0, y: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0"), lineWidth: 1)
                        )
                )

                ForEach(sections) { section in
                    InfoCardFlat(title: section.title, icon: section.icon, isDark: isDark, items: section.items)
                }
            }
        }
        .onAppear {
            loadDetails()
        }
    }

    // MARK: - Display Info

    private var displayResolution: String {
        if let screen = NSScreen.main {
            let size = screen.frame.size
            let scale = screen.backingScaleFactor
            let realWidth = Int(size.width * scale)
            let realHeight = Int(size.height * scale)
            return "\(realWidth) × \(realHeight)"
        }
        return "N/D"
    }

    private var displayScale: String {
        if let screen = NSScreen.main {
            let scale = screen.backingScaleFactor
            return scale > 1 ? "Retina @\(Int(scale))x" : "Standard"
        }
        return "N/D"
    }

    private var colorDepth: String {
        if let screen = NSScreen.main {
            let depth = screen.depth
            // NSWindowDepth rappresenta la profondità colore
            return "\(depth.bitsPerSample * 3) bit"
        }
        return "N/D"
    }

    private var displayCount: String {
        let count = NSScreen.screens.count
        return count == 1 ? "1 display" : "\(count) display"
    }

    // MARK: - GPU Info

    private var gpuInfo: String {
        // Su Apple Silicon, la GPU è integrata nel chip
        if statsService.systemInfo.isAppleSilicon {
            return "\(chipShortName) GPU"
        }
        return Self.metalDevice?.name ?? "Integrated Graphics"
    }

    private var metalSupport: String {
        if let device = Self.metalDevice {
            let family = device.supportsFamily(.apple7) ? "Apple 7+" :
                        device.supportsFamily(.apple6) ? "Apple 6" :
                        device.supportsFamily(.apple5) ? "Apple 5" : "Supportato"
            return family
        }
        return "Non disponibile"
    }

    private var macIcon: String {
        let model = statsService.systemInfo.macModelName.lowercased()
        if model.contains("macbook") { return "laptopcomputer" }
        if model.contains("imac") { return "desktopcomputer" }
        if model.contains("mac mini") { return "macmini" }
        if model.contains("mac studio") { return "macstudio" }
        if model.contains("mac pro") { return "macpro.gen3" }
        return "desktopcomputer"
    }

    private var chipShortName: String {
        let proc = statsService.systemInfo.processorInfo

        // Apple Silicon
        if proc.contains("Apple") {
            if let range = proc.range(of: #"M\d+( (Pro|Max|Ultra))?"#, options: .regularExpression) {
                return String(proc[range])
            }
            return "Apple Silicon"
        }

        // Intel
        if proc.contains("i9") { return "Intel i9" }
        if proc.contains("i7") { return "Intel i7" }
        if proc.contains("i5") { return "Intel i5" }
        if proc.contains("i3") { return "Intel i3" }

        return "CPU"
    }

    private var macModelShort: String {
        let model = statsService.systemInfo.macModelName
        if model.contains("MacBook Air") {
            if model.contains("13") { return "MacBook Air 13\"" }
            if model.contains("15") { return "MacBook Air 15\"" }
            return "MacBook Air"
        }
        if model.contains("MacBook Pro") {
            if model.contains("14") { return "MacBook Pro 14\"" }
            if model.contains("16") { return "MacBook Pro 16\"" }
            if model.contains("13") { return "MacBook Pro 13\"" }
            return "MacBook Pro"
        }
        if model.contains("iMac") {
            if model.contains("24") { return "iMac 24\"" }
            if model.contains("27") { return "iMac 27\"" }
            return "iMac"
        }
        if model.contains("Mac mini") { return "Mac mini" }
        if model.contains("Mac Studio") { return "Mac Studio" }
        if model.contains("Mac Pro") { return "Mac Pro" }
        return "Mac"
    }

    // MARK: - Quick Stat Helpers

    @ViewBuilder
    private func quickStatItem(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "6b7280"))

                Text(label)
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "6b7280"))
            }

            Text(value)
                .font(.geist(11, weight: .bold))
                .foregroundColor(isDark ? methodGray.opacity(0.8) : Color(hex: "3a3a3a"))
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "e0e0e0"))
            .frame(width: 1, height: 28)
    }
}

// MARK: - Dati di sistema

private struct InfoSection: Identifiable {
    let title: String
    let icon: String
    let items: [(String, String)]

    var id: String { title }
}

private struct SystemDetails {
    private static let loading = "Caricamento..."

    var isComplete = false

    var modelNumber = loading
    var firmwareVersion = loading
    var bootROMVersion = loading
    var provisioningUDID = loading
    var activationLockStatus = loading
    var serialNumber = loading
    var hardwareUUID = loading

    var fileVaultStatus = loading
    var sipStatus = loading
    var firewallStatus = loading
    var gatekeeperStatus = loading

    var memorySlots = loading
    var memoryType = loading
    var memorySpeed = loading

    var networkInterface = loading
    var localIP = loading
    var macAddress = loading
    var dnsServers = loading

    var bluetoothVersion = loading
    var bluetoothAddress = loading
    var audioOutput = loading
    var audioInput = loading
    var thunderboltPorts = loading
    var usbDevices = loading

    var batteryCycles = loading
    var batteryHealth = loading
    var batteryCapacity = loading
    var powerAdapter = loading

    private static func run(_ path: String, _ arguments: [String], mergeError: Bool = false) -> String? {
        let task = Process()
        let pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        task.standardOutput = pipe
        task.standardError = mergeError ? pipe : FileHandle.nullDevice

        guard (try? task.run()) != nil else { return nil }
        // Svuotare la pipe prima di waitUntilExit, altrimenti si rischia il deadlock
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        return String(data: data, encoding: .utf8)
    }

    private static func profile(_ dataType: String) -> [String] {
        run("/usr/sbin/system_profiler", [dataType])?.components(separatedBy: "\n") ?? []
    }

    // Tutto ciò che segue il primo ":" (indirizzi MAC e IPv6 ne contengono altri)
    private static func value(of line: String) -> String {
        line.components(separatedBy: ":").dropFirst().joined(separator: ":")
            .trimmingCharacters(in: .whitespaces)
    }

    private static func status(_ path: String, _ arguments: [String], active: String, mergeError: Bool = false) -> String {
        guard let output = run(path, arguments, mergeError: mergeError) else { return "N/D" }
        return output.contains(active) ? "Attivo ✓" : "Disattivato"
    }

    mutating func readSecurity() {
        fileVaultStatus = Self.status("/usr/bin/fdesetup", ["status"], active: "On")
        sipStatus = Self.status("/usr/bin/csrutil", ["status"], active: "enabled")
        firewallStatus = Self.status("/usr/libexec/ApplicationFirewall/socketfilterfw", ["--getglobalstate"], active: "enabled")
        gatekeeperStatus = Self.status("/usr/sbin/spctl", ["--status"], active: "enabled", mergeError: true)
    }

    mutating func readPlatformIdentifiers() {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))
        defer { IOObjectRelease(service) }

        func property(_ key: String) -> String {
            IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? String ?? "N/D"
        }
        serialNumber = property("IOPlatformSerialNumber")
        hardwareUUID = property("IOPlatformUUID")
    }

    mutating func readHardwareProfile() {
        (modelNumber, firmwareVersion, bootROMVersion, provisioningUDID, activationLockStatus) =
            ("N/D", "N/D", "N/D", "N/D", "N/D")

        for line in Self.profile("SPHardwareDataType") {
            if line.contains("Model Number") {
                modelNumber = Self.value(of: line)
            } else if line.contains("System Firmware Version") {
                firmwareVersion = Self.value(of: line)
            } else if line.contains("OS Loader Version") {
                bootROMVersion = Self.value(of: line)
            } else if line.contains("Provisioning UDID") {
                provisioningUDID = Self.value(of: line)
            } else if line.contains("Activation Lock Status") {
                activationLockStatus = Self.value(of: line)
                if activationLockStatus == "Enabled" { activationLockStatus = "Attivo ✓" }
                if activationLockStatus == "Disabled" { activationLockStatus = "Disattivato" }
            }
        }
    }

    mutating func readMemory() {
        (memorySlots, memoryType, memorySpeed) = ("N/D", "N/D", "N/D")
        let lines = Self.profile("SPMemoryDataType")
        guard !lines.isEmpty else { return }

        let banks = lines.filter { $0.contains("BANK") }.count
        if banks > 0 {
            memorySlots = "\(banks) slot"
        } else {
            memorySlots = lines.contains { $0.contains("Slot") } ? "Integrata" : "Integrata (Apple Silicon)"
        }

        for line in lines {
            if line.contains("Type:") && memoryType == "N/D" {
                memoryType = Self.value(of: line)
            } else if line.contains("Speed:") && memorySpeed == "N/D" {
                memorySpeed = Self.value(of: line)
            }
        }
    }

    mutating func readNetwork() {
        (networkInterface, localIP, macAddress, dnsServers) = ("N/D", "N/D", "N/D", "N/D")

        let store = SCDynamicStoreCreate(nil, "SystemMonitor" as CFString, nil, nil)
        func entry(_ key: String) -> [String: Any]? {
            SCDynamicStoreCopyValue(store, key as CFString) as? [String: Any]
        }
        func address(of name: String) -> String? {
            (entry("State:/Network/Interface/\(name)/IPv4")?["Addresses"] as? [String])?.first
        }

        // L'interfaccia primaria può essere una VPN, assente dall'elenco hardware
        let primary = entry("State:/Network/Global/IPv4")?["PrimaryInterface"] as? String
        let hardware = (SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] ?? []).compactMap { interface in
            (SCNetworkInterfaceGetBSDName(interface) as String?).map { (name: $0, interface: interface) }
        }

        if let active = hardware.first(where: { $0.name == primary })
            ?? hardware.first(where: { address(of: $0.name) != nil }) {
            let isWifi = SCNetworkInterfaceGetInterfaceType(active.interface) == kSCNetworkInterfaceTypeIEEE80211
            networkInterface = "\(active.name) (\(isWifi ? "Wi-Fi" : "Ethernet"))"
            localIP = address(of: active.name) ?? "N/D"

            // ifconfig riporta il MAC in uso (anche quello privato del Wi-Fi)
            let lines = Self.run("/sbin/ifconfig", [active.name])?.components(separatedBy: "\n") ?? []
            if let ether = lines.map({ $0.trimmingCharacters(in: .whitespaces) }).first(where: { $0.hasPrefix("ether ") }) {
                macAddress = ether.dropFirst("ether ".count).uppercased()
            }
        }

        var servers: [String] = []
        for line in Self.run("/usr/sbin/scutil", ["--dns"])?.components(separatedBy: "\n") ?? [] where line.contains("nameserver[") {
            let server = Self.value(of: line)
            if !servers.contains(server) && servers.count < 2 {
                servers.append(server)
            }
        }
        if !servers.isEmpty {
            dnsServers = servers.joined(separator: ", ")
        }
    }

    mutating func readBluetooth() {
        (bluetoothVersion, bluetoothAddress) = ("N/D", "N/D")

        for line in Self.profile("SPBluetoothDataType") {
            if line.contains("Bluetooth Low Energy") || line.contains("LMP Version") {
                bluetoothVersion = Self.value(of: line)
            } else if line.contains("Address:") && bluetoothAddress == "N/D" {
                bluetoothAddress = Self.value(of: line)
            }
        }
    }

    mutating func readAudio() {
        (audioOutput, audioInput) = ("N/D", "N/D")

        var device = ""
        for line in Self.profile("SPAudioDataType") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasSuffix(":") {
                device = String(trimmed.dropLast())
            } else if trimmed == "Default Output Device: Yes" {
                audioOutput = device
            } else if trimmed == "Default Input Device: Yes" {
                audioInput = device
            }
        }
    }

    mutating func readPorts() {
        if let output = Self.run("/usr/sbin/system_profiler", ["SPThunderboltDataType"]) {
            let portCount = output.components(separatedBy: "Port").count - 1
            if portCount > 0 {
                thunderboltPorts = "\(portCount) \(tr("porte")) Thunderbolt"
            } else {
                thunderboltPorts = output.contains("Thunderbolt") ? "Disponibile" : "Non disponibile"
            }
        } else {
            thunderboltPorts = "N/D"
        }

        // IOKit invece di system_profiler: da macOS 26 SPUSBDataType non restituisce più nulla
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOUSBHostDevice"), &iterator) == KERN_SUCCESS else {
            usbDevices = "N/D"
            return
        }
        defer { IOObjectRelease(iterator) }

        var count = 0
        while case let device = IOIteratorNext(iterator), device != 0 {
            count += 1
            IOObjectRelease(device)
        }
        usbDevices = count > 0 ? "\(count) \(tr("dispositivi"))" : "Nessun dispositivo"
    }

    mutating func readPower() {
        (batteryCycles, batteryHealth, batteryCapacity, powerAdapter) = ("N/D", "N/D", "N/D", "N/D")

        for line in Self.profile("SPPowerDataType") {
            if line.contains("Cycle Count:") {
                batteryCycles = Self.value(of: line)
            } else if line.contains("Condition:") {
                batteryHealth = Self.value(of: line)
                if batteryHealth == "Normal" { batteryHealth = "Normale" }
                if batteryHealth == "Service Recommended" { batteryHealth = "Assistenza consigliata" }
            } else if line.contains("Full Charge Capacity") || line.contains("Maximum Capacity") {
                batteryCapacity = Self.value(of: line)
            } else if line.contains("Wattage") {
                powerAdapter = Self.value(of: line)
            }
        }
    }
}

// MARK: - Info Card Flat

struct InfoCardFlat: View {
    let title: String
    let icon: String
    let isDark: Bool
    let items: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .frame(width: 26, height: 26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                        )

                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                }

                Text(tr(title))
                    .font(.geist(12, weight: .semibold))
                    .foregroundColor(.primary)
            }

            ForEach(items, id: \.0) { item in
                HStack {
                    Text(tr(item.0))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.secondary)

                    Spacer()

                    Text(tr(item.1))
                        .font(.geist(10, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                }
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        SystemInfoView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 380)
}
