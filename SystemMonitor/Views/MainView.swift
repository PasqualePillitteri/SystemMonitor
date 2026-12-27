//
//  MainView.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

struct MainView: View {
    @ObservedObject var statsService: SystemStatsService
    @ObservedObject private var themeManager = ThemeManager.shared
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: MonitorTab = .overview
    @State private var showPreferences = false

    @ObservedObject private var preferences = PreferencesManager.shared
    @ObservedObject private var localization = LocalizationManager.shared

    static func size(compact: Bool) -> NSSize {
        NSSize(width: 440, height: compact ? 440 : 560)
    }

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header con navigazione
            if selectedTab == .overview {
                HeaderView(onSettings: { showPreferences = true }, isDark: isDark)
            } else {
                DetailHeaderView(selectedTab: selectedTab, isDark: isDark) {
                    withAnimation(themeManager.reduceAnimations ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedTab = .overview
                    }
                }
            }

            // Content
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    switch selectedTab {
                    case .overview:
                        OverviewView(statsService: statsService, selectedTab: $selectedTab)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.95).combined(with: .opacity),
                                removal: .scale(scale: 1.05).combined(with: .opacity)
                            ))
                    case .cpu:
                        CPUView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .memory:
                        MemoryView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .storage:
                        StorageView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .battery:
                        BatteryView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .network:
                        NetworkView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .bluetooth:
                        BluetoothView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .systemInfo:
                        SystemInfoView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .processes:
                        ProcessView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .temperature:
                        TemperatureView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .aiSessions:
                        AISessionsView(statsService: statsService)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    case .recentItems:
                        RecentItemsView()
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    }
                }
                .padding(16)
            }

            // Footer
            FooterView(cpuUsage: statsService.cpuUsage.totalUsage, memoryUsage: statsService.memoryUsage.usedPercentage, isDark: isDark)
        }
        // Le sottoviste con input invariati non si ridisegnano al cambio lingua
        .id(localization.currentLanguage)
        .transaction { transaction in
            if themeManager.reduceAnimations {
                transaction.animation = nil
                transaction.disablesAnimations = true
            }
        }
        .frame(width: 440, height: Self.size(compact: preferences.compactMode).height)
        .background(ThemedMainBackground(isDark: isDark))
        .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.4, dampingFraction: 0.8), value: selectedTab)
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .sheet(isPresented: $showPreferences) {
            PreferencesView()
        }
    }
}

// MARK: - Themed Main Background (Blockit Style)

struct ThemedMainBackground: View {
    let isDark: Bool

    // Method colors
    private let darkBg = Color(hex: "111111")   // Pure dark
    private let lightBg = Color(hex: "E4E4E4")  // Light gray

    var body: some View {
        // Method style - Pure solid background
        (isDark ? darkBg : lightBg)
    }
}

enum MonitorTab: String, CaseIterable {
    case overview
    case cpu
    case memory
    case storage
    case battery
    case network
    case bluetooth
    case systemInfo
    case processes
    case temperature
    case recentItems
    case aiSessions

    var localizedName: String {
        let l10n = LocalizationManager.shared
        switch self {
        case .overview: return l10n.string(.overview)
        case .cpu: return l10n.string(.cpu)
        case .memory: return l10n.string(.memory)
        case .storage: return l10n.string(.storage)
        case .battery: return l10n.string(.battery)
        case .network: return l10n.string(.network)
        case .bluetooth: return l10n.string(.bluetooth)
        case .systemInfo: return l10n.string(.systemInfo)
        case .processes: return l10n.string(.processes)
        case .temperature: return l10n.string(.temperature)
        case .recentItems: return tr("Recenti")
        case .aiSessions: return tr("Sessioni AI")
        }
    }

    var icon: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .cpu: return "cpu"
        case .memory: return "memorychip"
        case .storage: return "internaldrive.fill"
        case .battery: return "battery.75"
        case .network: return "wifi"
        case .bluetooth: return "dot.radiowaves.left.and.right"
        case .systemInfo: return "desktopcomputer"
        case .processes: return "list.bullet.rectangle"
        case .temperature: return "thermometer.medium"
        case .recentItems: return "clock.arrow.circlepath"
        case .aiSessions: return "terminal"
        }
    }
}

struct HeaderView: View {
    let onSettings: () -> Void
    let isDark: Bool

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    var body: some View {
        HStack {
            // App title - Geist 18pt bold
            Text(LocalizationManager.shared.string(.systemMonitor))
                .font(.geist(18, weight: .bold))
                .foregroundColor(isDark ? methodGray : Color(hex: "111111"))

            Spacer()

            // Gray settings button
            Button(action: onSettings) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "4b5563"))
                    .padding(6)
                    .background(Color(hex: "3a3a3a").opacity(isDark ? 0.8 : 0.2))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            // Status indicator - orange dot
            HStack(spacing: 4) {
                Circle()
                    .fill(methodOrange)
                    .frame(width: 6, height: 6)

                Text(LocalizationManager.shared.string(.live))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "4b5563"))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(hex: "3a3a3a").opacity(isDark ? 0.8 : 0.2))
            .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

struct DetailHeaderView: View {
    let selectedTab: MonitorTab
    let isDark: Bool
    let onBack: () -> Void

    private var l10nLive: String { LocalizationManager.shared.string(.live) }

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    var body: some View {
        HStack {
            // Gray back button
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))

                    Text(LocalizationManager.shared.string(.overview))
                        .font(.geist(12, weight: .medium))
                }
                .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "4b5563"))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(hex: "3a3a3a").opacity(isDark ? 0.8 : 0.2))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            // Section title with gray icon
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: "3a3a3a"))
                        .frame(width: 28, height: 28)

                    Image(systemName: selectedTab.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(methodGray)
                }

                Text(selectedTab.localizedName)
                    .font(.geist(16, weight: .bold))
                    .foregroundColor(isDark ? methodGray : Color(hex: "111111"))
            }

            Spacer()

            // Status indicator - orange
            HStack(spacing: 4) {
                Circle()
                    .fill(methodOrange)
                    .frame(width: 6, height: 6)

                Text(l10nLive)
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.6) : Color(hex: "4b5563"))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(hex: "3a3a3a").opacity(isDark ? 0.8 : 0.2))
            .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

struct FooterView: View {
    let cpuUsage: Double
    let memoryUsage: Double
    let isDark: Bool

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color(hex: "E4E4E4")

    var systemStatus: (text: String, color: Color) {
        let avgUsage = (cpuUsage + memoryUsage) / 2
        let l10n = LocalizationManager.shared
        guard let color = AlertLevel(avgUsage, warning: 50, critical: 80).color else {
            return (l10n.string(.optimal), .methodGray)
        }
        return (l10n.string(.highLoad), color)
    }

    var body: some View {
        VStack(spacing: 0) {
            if !PreferencesManager.shared.compactMode {
            // Status row
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(systemStatus.color)
                        .frame(width: 8, height: 8)

                    Text(systemStatus.text)
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(systemStatus.color)
                }

                Spacer()

                Text(LocalizationManager.shared.string(.updatedEvery(String(format: "%.1fs", PreferencesManager.shared.refreshInterval))))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            // Divider
            Rectangle()
                .fill(Color(hex: "3a3a3a").opacity(isDark ? 0.8 : 0.3))
                .frame(height: 1)
            }

            // Signature row with orange accent
            HStack(spacing: 0) {
                // Website link
                Button(action: {
                    if let url = URL(string: "https://pasqualepillitteri.it") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10))
                            .foregroundColor(methodOrange)

                        Text(LocalizationManager.shared.string(.customSoftware))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))

                        Text("•")
                            .font(.geist(9))
                            .foregroundColor(isDark ? methodGray.opacity(0.3) : Color(hex: "6b7280"))

                        Text("pasqualepillitteri.it")
                            .font(.geist(10, weight: .semibold))
                            .foregroundColor(methodOrange)
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                // Buy me a coffee link
                Button(action: {
                    if let url = URL(string: "https://paypal.me/pasqualepillitteri") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 10))
                            .foregroundColor(methodOrange)

                        Text(LocalizationManager.shared.string(.buyCoffee))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(isDark ? methodGray.opacity(0.65) : Color(hex: "4b5563"))
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(isDark ? Color(hex: "0a0a0a") : Color.white.opacity(0.8))
    }
}

#Preview {
    MainView(statsService: SystemStatsService())
}
