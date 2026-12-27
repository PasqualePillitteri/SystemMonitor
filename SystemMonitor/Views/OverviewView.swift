//
//  OverviewView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct OverviewView: View {
    @ObservedObject var statsService: SystemStatsService
    @Binding var selectedTab: MonitorTab
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var updateChecker = UpdateChecker.shared
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    private var runningAppsCount: Int {
        NSWorkspace.shared.runningApplications.filter { app in
            app.activationPolicy == .regular &&
            app.localizedName != nil &&
            !app.localizedName!.isEmpty
        }.count
    }

    var body: some View {
        VStack(spacing: 10) {
            if let release = updateChecker.available {
                UpdateBanner(release: release) { updateChecker.skip(release) }
            }

            // MARK: - Mac Info Header
            MacInfoHeader(
                systemInfo: statsService.systemInfo,
                totalRAM: statsService.memoryUsage.totalFormatted,
                totalDisk: statsService.storageInfo.totalFormatted,
                isDark: isDark
            ) {
                selectedTab = .systemInfo
            }

            QuickActionsBar(actions: [.settings, .darkMode, .sleep, .preventSleep], isDark: isDark)

            // MARK: - App Attive e App Recenti (affiancate)
            HStack(spacing: 10) {
                ActivityMiniCard(
                    title: LocalizationManager.shared.string(.activeProcesses),
                    count: runningAppsCount,
                    icon: "square.stack.3d.up.fill",
                    isDark: isDark
                ) {
                    selectedTab = .processes
                }

                ActivityMiniCard(
                    title: tr("Recenti"),
                    count: nil,
                    icon: "clock.arrow.circlepath",
                    isDark: isDark
                ) {
                    selectedTab = .recentItems
                }
            }

            if !statsService.aiSessions.isEmpty {
                ActivityMiniCard(
                    title: tr("Sessioni AI"),
                    count: statsService.aiSessions.count,
                    icon: "terminal",
                    isDark: isDark
                ) {
                    selectedTab = .aiSessions
                }
            }

            // MARK: - Main Grid (4 card: CPU, RAM, Disco, Batteria)
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ], spacing: 10) {
                // CPU: percentuale + temperatura e core
                CompactMetricCard(
                    icon: "cpu",
                    title: "CPU",
                    value: String(format: "%.0f%%", statsService.cpuUsage.totalUsage),
                    subtitle: "\(statsService.temperatureInfo.cpuTempFormatted) • \(LocalizationManager.shared.string(.cores(statsService.systemInfo.cpuCores)))",
                    progress: statsService.cpuUsage.totalUsage,
                    color: cpuColor,
                    isDark: isDark
                ) { selectedTab = .cpu }

                // RAM: percentuale + liberi sotto
                CompactMetricCard(
                    icon: "memorychip",
                    title: LocalizationManager.shared.string(.memory),
                    value: String(format: "%.0f%%", statsService.memoryUsage.usedPercentage),
                    subtitle: "\(statsService.memoryUsage.usedFormatted) / \(statsService.memoryUsage.totalFormatted)",
                    valueSubtitle: "\(statsService.memoryUsage.freeFormatted) \(LocalizationManager.shared.string(.free))",
                    progress: statsService.memoryUsage.usedPercentage,
                    color: memoryStatusColor,
                    isDark: isDark
                ) { selectedTab = .memory }

                // Disco: percentuale + liberi sotto
                CompactMetricCard(
                    icon: "internaldrive.fill",
                    title: LocalizationManager.shared.string(.storage),
                    value: String(format: "%.0f%%", 100 - statsService.storageInfo.availablePercentage),
                    subtitle: "\(statsService.storageInfo.usedFormatted) / \(statsService.storageInfo.totalFormatted)",
                    valueSubtitle: "\(statsService.storageInfo.availableFormatted) \(LocalizationManager.shared.string(.free))",
                    progress: statsService.storageInfo.usedPercentage,
                    color: storageColor,
                    isDark: isDark
                ) { selectedTab = .storage }

                // Batteria: percentuale + tempo e cicli
                CompactMetricCard(
                    icon: hasBattery ? statsService.batteryInfo.statusIcon : "powerplug.fill",
                    title: LocalizationManager.shared.string(.battery),
                    value: hasBattery ? "\(statsService.batteryInfo.percentage)%" : "AC",
                    subtitle: batterySubtitle,
                    progress: hasBattery ? Double(statsService.batteryInfo.percentage) : nil,
                    color: batteryColor,
                    isDark: isDark
                ) { selectedTab = .battery }
            }

            // MARK: - Network & Bluetooth Row
            HStack(spacing: 10) {
                NetworkMiniCard(networkInfo: statsService.networkInfo, isDark: isDark) {
                    selectedTab = .network
                }

                DevicesMiniCard(
                    devices: statsService.bluetoothDevices,
                    isEnabled: statsService.isBluetoothEnabled,
                    isDark: isDark
                ) {
                    selectedTab = .bluetooth
                }
            }

            QuickActionsBar(actions: [.restart, .shutdown, .logout], isDark: isDark)
        }
    }

    // MARK: - Computed Colors
    private var normalColor: Color {
        isDark ? Color(hex: "E4E4E4") : Color(hex: "4a4a4a")
    }

    private func color(_ level: AlertLevel) -> Color {
        level.color ?? normalColor
    }

    private var cpuColor: Color {
        color(AlertLevel(statsService.cpuUsage.totalUsage, warning: 60, critical: 85))
    }

    private var memoryStatusColor: Color {
        color(AlertLevel(statsService.memoryUsage.usedPercentage, warning: 70, critical: 90))
    }

    // I Mac desktop riportano percentuale -1
    private var hasBattery: Bool {
        statsService.batteryInfo.percentage >= 0
    }

    private var batteryColor: Color {
        if !hasBattery || statsService.batteryInfo.isPluggedIn { return normalColor }
        return color(AlertLevel(100 - Double(statsService.batteryInfo.percentage), warning: 70, critical: 90))
    }

    private var storageColor: Color {
        color(AlertLevel(100 - statsService.storageInfo.availablePercentage, warning: 85, critical: 95))
    }

    // Subtitle batteria con gestione optional cycleCount
    private var batterySubtitle: String {
        if !hasBattery {
            return LocalizationManager.shared.string(.acPower)
        }
        if statsService.batteryInfo.isCharging {
            return LocalizationManager.shared.string(.charging)
        }
        let time = statsService.batteryInfo.timeRemainingFormatted
        if let cycles = statsService.batteryInfo.cycleCount {
            return "\(time) • \(cycles) \(tr("cicli"))"
        }
        return time
    }
}

// MARK: - Update Banner

struct UpdateBanner: View {
    let release: AppRelease
    let onSkip: () -> Void
    private let accent = Color(hex: "0099e5")

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.down.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(accent)
            Text(tr("Nuova versione disponibile") + ": \(release.version)")
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 8)
            Button(tr("Scarica")) { NSWorkspace.shared.open(release.page) }
                .font(.geist(11, weight: .bold))
                .foregroundColor(accent)
            Button(action: onSkip) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                    .padding(4)
                    .contentShape(Rectangle())
            }
            .help(tr("Ignora questa versione"))
            .accessibilityLabel(tr("Ignora questa versione"))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.12)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(accent.opacity(0.35), lineWidth: 1))
    }
}

// MARK: - Mac Info Header

struct MacInfoHeader: View {
    let systemInfo: SystemInfoData
    let totalRAM: String
    let totalDisk: String
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    // Method colors
    private let accentBlue = Color(hex: "0099e5")
    private let textPrimary = Color(hex: "E4E4E4")

    private var userName: String {
        NSFullUserName()
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // MARK: Header principale
                HStack(spacing: 14) {
                    // Mac Icon - Design moderno
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: isDark
                                        ? [Color(hex: "2a2a2a"), Color(hex: "1f1f1f")]
                                        : [Color(hex: "f8f8f8"), Color(hex: "eeeeee")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 48, height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                            )

                        Image(systemName: macIcon)
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(isDark ? Color(hex: "b0b0b0") : Color(hex: "5a5a5a"))
                    }
                    .scaleEffect(isHovered ? 1.02 : 1.0)
                    .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.3, dampingFraction: 0.7), value: isHovered)

                    // Info principale
                    VStack(alignment: .leading, spacing: 6) {
                        // Prima riga: Nome computer + Chevron
                        HStack {
                            Text(systemInfo.computerName)
                                .font(.geist(15, weight: .bold))
                                .foregroundColor(isDark ? textPrimary : Color(hex: "111111"))
                                .lineLimit(1)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(isDark ? textPrimary.opacity(0.3) : Color(hex: "6b7280"))
                                .offset(x: isHovered ? 3 : 0)
                                .animation(themeManager.reduceAnimations ? nil : .easeOut(duration: 0.2), value: isHovered)
                        }

                        // Seconda riga: Modello + Chip badge
                        HStack(spacing: 8) {
                            Text(macModelShort)
                                .font(.geist(12, weight: .semibold))
                                .foregroundColor(isDark ? textPrimary.opacity(0.7) : Color(hex: "4a4a4a"))

                            if systemInfo.isAppleSilicon {
                                HStack(spacing: 3) {
                                    Image(systemName: "apple.logo")
                                        .font(.system(size: 8, weight: .bold))
                                    Text(chipShortName)
                                        .font(.geist(10, weight: .bold))
                                }
                                .foregroundColor(accentBlue)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule()
                                        .fill(accentBlue.opacity(0.15))
                                )
                            }
                        }

                        // Terza riga: OS + Uptime + User (con icone)
                        HStack(spacing: 12) {
                            // OS Version
                            Text(systemInfo.osVersion)
                                .font(.geist(10, weight: .medium))
                                .foregroundColor(isDark ? textPrimary.opacity(0.65) : Color(hex: "4b5563"))

                            // Uptime
                            HStack(spacing: 3) {
                                Image(systemName: "clock")
                                    .font(.system(size: 8, weight: .medium))
                                Text(systemInfo.uptimeFormatted)
                                    .font(.geist(10, weight: .medium))
                            }
                            .foregroundColor(isDark ? textPrimary.opacity(0.65) : Color(hex: "4b5563"))

                            // Username
                            HStack(spacing: 3) {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 8, weight: .medium))
                                Text(userName)
                                    .font(.geist(10, weight: .medium))
                                    .lineLimit(1)
                            }
                            .foregroundColor(isDark ? textPrimary.opacity(0.65) : Color(hex: "4b5563"))
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
                .padding(.bottom, 12)

                // MARK: Divider sottile
                Rectangle()
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "e5e5e5"))
                    .frame(height: 1)
                    .padding(.horizontal, 14)

                // MARK: Quick Stats Bar - Design pulito
                HStack(spacing: 0) {
                    // Processore con nome chip
                    quickStatItem(
                        icon: "cpu",
                        label: chipShortName,
                        value: LocalizationManager.shared.string(.cores(systemInfo.cpuCores)),
                        showDivider: true
                    )

                    // RAM
                    quickStatItem(
                        icon: "memorychip",
                        label: "RAM",
                        value: totalRAM,
                        showDivider: true
                    )

                    // Disco
                    quickStatItem(
                        icon: "internaldrive.fill",
                        label: "SSD",
                        value: totalDisk,
                        showDivider: false
                    )
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isDark
                        ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.85)
                        : Color.white.opacity(isHovered ? 0.98 : 0.9)
                    )
                    .shadow(color: isDark ? .clear : .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isDark
                                    ? Color(hex: "2a2a2a")
                                    : Color(hex: "d0d0d0"),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    @ViewBuilder
    private func quickStatItem(icon: String, label: String, value: String, showDivider: Bool) -> some View {
        HStack(spacing: 0) {
            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: icon)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(isDark ? textPrimary.opacity(0.6) : Color(hex: "6b7280"))

                    Text(label)
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isDark ? textPrimary.opacity(0.6) : Color(hex: "6b7280"))
                }

                Text(value)
                    .font(.geist(11, weight: .bold))
                    .foregroundColor(isDark ? textPrimary.opacity(0.8) : Color(hex: "3a3a3a"))
            }
            .frame(maxWidth: .infinity)

            if showDivider {
                Rectangle()
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "e0e0e0"))
                    .frame(width: 1, height: 28)
            }
        }
    }

    /// Icona appropriata per il tipo di Mac
    private var macIcon: String {
        let model = systemInfo.macModelName.lowercased()
        if model.contains("macbook") {
            return "laptopcomputer"
        } else if model.contains("imac") {
            return "desktopcomputer"
        } else if model.contains("mac mini") {
            return "macmini"
        } else if model.contains("mac studio") {
            return "macstudio"
        } else if model.contains("mac pro") {
            return "macpro.gen3"
        }
        return "desktopcomputer"
    }

    /// Nome breve del chip - estrae il nome dal processorInfo
    private var chipShortName: String {
        let proc = systemInfo.processorInfo

        // Apple Silicon - cerca pattern "Apple M*"
        if proc.contains("Apple") {
            guard let range = proc.range(of: #"M\d+( (Pro|Max|Ultra))?"#, options: .regularExpression) else {
                return "Apple Silicon"
            }
            return String(proc[range])
        }

        // Intel
        if proc.contains("i9") { return "Intel i9" }
        if proc.contains("i7") { return "Intel i7" }
        if proc.contains("i5") { return "Intel i5" }
        if proc.contains("i3") { return "Intel i3" }

        return "CPU"
    }

    /// Nome breve del modello Mac
    private var macModelShort: String {
        let model = systemInfo.macModelName
        // Rimuove l'anno e il chip dal nome per renderlo più compatto
        // Es: "MacBook Pro (14-inch, 2023)" -> "MacBook Pro 14""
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
}

// MARK: - Compact Metric Card

struct CompactMetricCard: View {
    let icon: String
    let title: String
    let value: String
    var subtitle: String? = nil
    var valueSubtitle: String? = nil  // Sotto il valore grande
    var progress: Double? = nil
    let color: Color
    let isDark: Bool
    let action: () -> Void

    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    // Method colors
    private let methodGray = Color(hex: "E4E4E4")

    /// Blu finché tutto è normale, poi il colore dell'avviso
    private var barColor: Color {
        color == .alertWarning || color == .alertCritical ? color : Color(hex: "0099e5")
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .top) {
                    // Flat icon style
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                            .frame(width: 32, height: 32)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                            )

                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                    }

                    Spacer()

                    // Valore + subtitle sotto
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(value)
                            .font(.geist(22, weight: .bold))
                            .foregroundColor(color)

                        if let valSub = valueSubtitle {
                            Text(valSub)
                                .font(.geist(10, weight: .medium))
                                .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
                        }
                    }
                }
                // Altezza fissa: le card senza seconda riga restano allineate alle altre
                .frame(height: 38, alignment: .top)

                GeometryReader { geometry in
                    if let progress {
                        Capsule().fill(Color.primary.opacity(0.1))
                        Capsule().fill(barColor)
                            .frame(width: geometry.size.width * min(max(progress / 100, 0), 1))
                    }
                }
                .frame(height: 3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.geist(13, weight: .semibold))
                        .foregroundColor(isDark ? methodGray : Color(hex: "111111"))

                    if let sub = subtitle {
                        Text(sub)
                            .font(.geist(10, weight: .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
                    }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 104)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isDark
                        ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.8)
                        : Color.white.opacity(isHovered ? 0.95 : 0.8)
                    )
                    .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 8, x: 0, y: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isDark
                                    ? Color(hex: "2a2a2a")
                                    : Color(hex: "d0d0d0"),
                                lineWidth: 1
                            )
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Network Mini Card

struct NetworkMiniCard: View {
    let networkInfo: NetworkInfo
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                // Flat icon style
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .frame(width: 32, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                        )

                    Image(systemName: networkInfo.isConnected ? "wifi" : "wifi.slash")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                }

                VStack(alignment: .leading, spacing: 3) {
                    if networkInfo.isConnected {
                        HStack(spacing: 6) {
                            Text(networkInfo.networkName ?? LocalizationManager.shared.string(.network))
                                .font(.geist(12, weight: .semibold))
                                .foregroundColor(isDark ? methodGray : Color(hex: "111111"))
                                .lineLimit(1)

                            // IP locale badge
                            if let ip = networkInfo.localIPAddress {
                                Text(ip)
                                    .font(.geist(9, weight: .medium))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "6b7280"))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(
                                        Capsule()
                                            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                                    )
                            }
                        }

                        HStack(spacing: 6) {
                            HStack(spacing: 3) {
                                Image(systemName: "arrow.up")
                                    .font(.system(size: 9, weight: .bold))
                                Text(networkInfo.uploadSpeedFormatted)
                                    .font(.geist(10, weight: .semibold))
                            }
                            .foregroundColor(methodOrange)

                            HStack(spacing: 3) {
                                Image(systemName: "arrow.down")
                                    .font(.system(size: 9, weight: .bold))
                                Text(networkInfo.downloadSpeedFormatted)
                                    .font(.geist(10, weight: .semibold))
                            }
                            .foregroundColor(isDark ? methodGray : Color(hex: "4a4a4a"))
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    } else {
                        Text(LocalizationManager.shared.string(.network))
                            .font(.geist(12, weight: .semibold))
                            .foregroundColor(isDark ? methodGray : Color(hex: "111111"))
                        Text(LocalizationManager.shared.string(.notConnected))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isDark
                        ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.8)
                        : Color.white.opacity(isHovered ? 0.95 : 0.8)
                    )
                    .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 6, x: 0, y: 3)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0"), lineWidth: 1)
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Devices Mini Card

struct DevicesMiniCard: View {
    let devices: [BluetoothDevice]
    let isEnabled: Bool
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    private var titleColor: Color {
        isDark ? methodGray : Color(hex: "111111")
    }

    private var subtitleColor: Color {
        isDark ? methodGray.opacity(0.65) : Color(hex: "6b7280")
    }

    private var deviceIconColor: Color {
        isDark ? methodGray.opacity(0.7) : Color(hex: "4a4a4a")
    }

    private var deviceIconBackground: Color {
        isDark ? Color(hex: "2a2a2a") : Color(hex: "e5e5e5")
    }

    private var cardBackground: Color {
        isDark
            ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.8)
            : Color.white.opacity(isHovered ? 0.95 : 0.8)
    }

    private var cardBorder: Color {
        isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                // Flat icon style
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .frame(width: 32, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                        )

                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(LocalizationManager.shared.string(.bluetooth))
                        .font(.geist(12, weight: .semibold))
                        .foregroundColor(titleColor)
                        .lineLimit(1)

                    if devices.isEmpty {
                        Text(LocalizationManager.shared.string(.noDevice))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(subtitleColor)
                    } else {
                        Text(LocalizationManager.shared.string(.devicesConnected(devices.count)))
                            .font(.geist(10, weight: .semibold))
                            .foregroundColor(methodOrange)
                    }
                }

                Spacer()

                if !devices.isEmpty {
                    deviceIconsStack
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(cardBackgroundView)
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    @ViewBuilder
    private var deviceIconsStack: some View {
        HStack(spacing: -6) {
            ForEach(devices.prefix(3)) { device in
                Image(systemName: device.deviceType.icon)
                    .font(.system(size: 10))
                    .foregroundColor(deviceIconColor)
                    .padding(5)
                    .background(
                        Circle()
                            .fill(deviceIconBackground)
                            .overlay(Circle().stroke(cardBorder, lineWidth: 1))
                    )
            }
        }
    }

    @ViewBuilder
    private var cardBackgroundView: some View {
        let shadowColor: Color = isDark ? .clear : .black.opacity(0.06)
        RoundedRectangle(cornerRadius: 14)
            .fill(cardBackground)
            .shadow(color: shadowColor, radius: 6, x: 0, y: 3)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(cardBorder, lineWidth: 1))
    }
}

// MARK: - Activity Mini Card (Compact version for side-by-side layout)

struct ActivityMiniCard: View {
    let title: String
    let count: Int?
    let icon: String
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .frame(width: 18, height: 18)
                        .overlay(
                            Circle()
                                .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                        )

                    Image(systemName: icon)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                }

                // Title
                Text(title)
                    .font(.geist(10, weight: .semibold))
                    .foregroundColor(isDark ? methodGray : Color(hex: "111111"))
                    .lineLimit(1)

                Spacer()

                // Count badge (opzionale)
                if let count = count {
                    Text("\(count)")
                        .font(.geist(10, weight: .bold))
                        .foregroundColor(methodOrange)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(isDark ? methodGray.opacity(0.3) : Color(hex: "6b7280"))
                    .offset(x: isHovered ? 2 : 0)
                    .animation(themeManager.reduceAnimations ? nil : .easeOut(duration: 0.15), value: isHovered)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isDark
                        ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.85)
                        : Color.white.opacity(isHovered ? 0.98 : 0.9)
                    )
                    .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 6, x: 0, y: 3)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0"), lineWidth: 1)
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Quick Actions Bar

struct QuickActionsBar: View {
    let actions: [QuickAction]
    let isDark: Bool
    @State private var hoveredAction: QuickAction?
    @State private var isChoosingDuration = false
    @ObservedObject private var noSleep = NoSleepController.shared
    @ObservedObject private var themeManager = ThemeManager.shared

    private let accentBlue = Color(hex: "0099e5")
    private let textPrimary = Color(hex: "E4E4E4")

    enum QuickAction: String, CaseIterable {
        case settings = "Impostazioni"
        case darkMode = "Tema"
        case sleep = "Standby Ora"
        case preventSleep = "No Standby"
        case restart = "Riavvia"
        case shutdown = "Spegni"
        case logout = "Logout"

        var icon: String {
            switch self {
            case .settings: return "gearshape.fill"
            case .darkMode: return "circle.lefthalf.filled.inverse"
            case .sleep: return "moon.zzz.fill"
            case .preventSleep: return "cup.and.saucer.fill"
            case .restart: return "arrow.clockwise"
            case .shutdown: return "power"
            case .logout: return "rectangle.portrait.and.arrow.right"
            }
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(actions, id: \.self) { quickActionButton($0) }
        }
        .onAppear(perform: noSleep.refresh)
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.willShowNotification)) { _ in
            noSleep.refresh()
        }
        .confirmationDialog("No Standby", isPresented: $isChoosingDuration) {
            Button(tr("1 ora")) { noSleep.activate(for: 3600) }
            Button(tr("2 ore")) { noSleep.activate(for: 7200) }
            Button(tr("Senza limite")) { noSleep.activate(for: nil) }
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
        } message: {
            Text(tr("Il Mac resta attivo anche a coperchio chiuso. A batteria lo standby torna da solo quando la carica scende al 15%."))
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isDark
                    ? Color(hex: "1a1a1a").opacity(0.85)
                    : Color.white.opacity(0.9)
                )
                .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 8, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0"), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func quickActionButton(_ action: QuickAction) -> some View {
        let isHovered = hoveredAction == action
        let isDanger = action == .shutdown || action == .restart || action == .logout
        let isActive = action == .preventSleep && noSleep.isActive
        let highlight = isHovered || isActive

        Button(action: { performAction(action) }) {
            VStack(spacing: 4) {
                Image(systemName: action.icon)
                    .font(.system(size: 14, weight: .medium))
                    .frame(height: 18)
                    .foregroundColor(
                        highlight
                            ? (isDanger ? Color.red : accentBlue)
                            : (isDark ? textPrimary.opacity(0.6) : Color(hex: "4b5563"))
                    )

                Text(title(of: action))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(
                        highlight
                            ? (isDanger ? Color.red : accentBlue)
                            : (isDark ? textPrimary.opacity(0.65) : Color(hex: "4b5563"))
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(highlight
                        ? (isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        : Color.clear
                    )
            )
            .scaleEffect(isHovered ? 1.05 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.2, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            hoveredAction = hovering ? action : nil
        }
    }

    private func title(of action: QuickAction) -> String {
        guard action == .preventSleep, noSleep.isActive, let end = noSleep.endDate else { return tr(action.rawValue) }
        return tr("Fino alle") + " " + end.formatted(date: .omitted, time: .shortened)
    }

    private func performAction(_ action: QuickAction) {
        switch action {
        case .settings:
            // Apri Impostazioni di Sistema
            if let url = URL(string: "x-apple.systempreferences:") {
                NSWorkspace.shared.open(url)
            }

        case .sleep:
            // Standby usando pmset
            run("/usr/bin/pmset", ["sleepnow"])

        case .preventSleep:
            if noSleep.isActive {
                noSleep.deactivate()
            } else {
                isChoosingDuration = true
            }

        case .darkMode:
            // Si parte dal tema visibile, così il primo clic ha sempre effetto
            themeManager.currentTheme = isDark ? .light : .dark

        // loginwindow mostra la propria finestra di conferma
        case .restart:
            run("/usr/bin/osascript", ["-e", "tell application \"loginwindow\" to «event aevtrrst»"])

        case .shutdown:
            run("/usr/bin/osascript", ["-e", "tell application \"loginwindow\" to «event aevtrsdn»"])

        case .logout:
            run("/usr/bin/osascript", ["-e", "tell application \"loginwindow\" to «event aevtlogo»"])
        }
    }

    private func run(_ path: String, _ arguments: [String]) {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice

        do {
            try task.run()
        } catch {
            print("Errore esecuzione \(path): \(error)")
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "1a1a2e").ignoresSafeArea()
        OverviewView(statsService: SystemStatsService(), selectedTab: .constant(.cpu))
            .padding()
    }
    .frame(width: 420, height: 580)
}
