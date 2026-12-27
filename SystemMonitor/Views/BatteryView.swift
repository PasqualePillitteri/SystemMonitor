//
//  BatteryView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct BatteryView: View {
    @ObservedObject var statsService: SystemStatsService
    @State private var powerSettings: PowerSettings = .defaultSettings
    private let batteryMonitor = BatteryMonitor()

    var body: some View {
        VStack(spacing: 16) {
            if statsService.batteryInfo.percentage < 0 {
                // Nessuna batteria (Mac desktop)
                NoBatteryView()
            } else {
                // Header con circular progress
                BatteryHeaderView(batteryInfo: statsService.batteryInfo)

                // Dettagli batteria
                BatteryDetailsCard(batteryInfo: statsService.batteryInfo)

                // Info aggiuntive
                BatteryHealthCard(batteryInfo: statsService.batteryInfo)

                // Opzioni risparmio energetico
                BatteryPowerSettingsCard(powerSettings: powerSettings, batteryMonitor: batteryMonitor)
            }
        }
        .onAppear(perform: loadPowerSettings)
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.willShowNotification)) { _ in
            loadPowerSettings()
        }
    }

    // pmset blocca finché non termina: fuori dal main thread
    private func loadPowerSettings() {
        let monitor = batteryMonitor
        DispatchQueue.global(qos: .userInitiated).async {
            let settings = monitor.getCurrentPowerSettings()
            DispatchQueue.main.async { powerSettings = settings }
        }
    }
}

struct NoBatteryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "powerplug.fill")
                .font(.system(size: 48))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.methodGray, Color(hex: "3a3a3a")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text(LocalizationManager.shared.string(.acPower))
                .font(.geist(18, weight: .bold))
                .foregroundColor(.primary)

            Text(LocalizationManager.shared.string(.noBatteryMessage))
                .font(.geist(12, weight: .medium))
                .foregroundColor(.secondary.opacity(0.85))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}

struct BatteryHeaderView: View {
    let batteryInfo: BatteryInfo

    var body: some View {
        HStack(spacing: 24) {
            // Circular progress per la batteria
            CircularProgressView(
                progress: Double(batteryInfo.percentage),
                title: LocalizationManager.shared.string(.batteryTitle),
                subtitle: batteryInfo.statusText,
                size: 120,
                lineWidth: 10
            )

            VStack(alignment: .leading, spacing: 12) {
                // Stato alimentazione
                BatteryStatusRow(
                    icon: batteryInfo.powerSource.icon,
                    label: LocalizationManager.shared.string(.powerSource),
                    value: tr(batteryInfo.powerSource.rawValue),
                    color: batteryInfo.isPluggedIn ? Color.methodGray : Color(hex: "6b7280")
                )

                // Tempo rimanente
                BatteryStatusRow(
                    icon: "clock.fill",
                    label: batteryInfo.isCharging ? LocalizationManager.shared.string(.timeToCharge) : LocalizationManager.shared.string(.timeRemaining),
                    value: batteryInfo.timeRemainingFormatted,
                    color: Color(hex: "0099e5")
                )

                // Stato
                BatteryStatusRow(
                    icon: batteryInfo.statusIcon,
                    label: LocalizationManager.shared.string(.status),
                    value: batteryInfo.statusText,
                    color: batteryInfo.isCharging ? Color.methodGray : Color(hex: "6b7280")
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 4)
    }
}

struct BatteryStatusRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 14)

            Text(label)
                .font(.geist(10, weight: .medium))
                .foregroundColor(.secondary.opacity(0.85))

            Spacer()

            Text(value)
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.primary)
        }
    }
}

struct BatteryDetailsCard: View {
    let batteryInfo: BatteryInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.string(.details))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            // Barra di carica visiva
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(LocalizationManager.shared.string(.chargeLevel))
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.85))

                    Spacer()

                    Text("\(batteryInfo.percentage)%")
                        .font(.geist(11, weight: .bold))
                        .foregroundColor(.primary)
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.primary.opacity(0.1))
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: AppGradients.colorsForUsage(100 - Double(max(0, batteryInfo.percentage))),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(0, geometry.size.width * (CGFloat(max(0, batteryInfo.percentage)) / 100)), height: 8)
                            .shadow(color: AppGradients.colorsForUsage(100 - Double(max(0, batteryInfo.percentage))).first!.opacity(0.5), radius: 4, x: 0, y: 0)
                    }
                }
                .frame(height: 8)
            }

            if batteryInfo.isCharging {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Color.methodGray)

                    Text(LocalizationManager.shared.string(.charging))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(Color.methodGray)
                }
            }
        }
        .padding(14)
        .glassBackground(cornerRadius: 12)
    }
}

struct BatteryHealthCard: View {
    let batteryInfo: BatteryInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.string(.batteryHealth))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                // Cicli di carica
                BatteryInfoCell(
                    icon: "arrow.triangle.2.circlepath",
                    label: LocalizationManager.shared.string(.cycles),
                    value: batteryInfo.cycleCount.map { "\($0)" } ?? tr("N/D"),
                    color: Color(hex: "6b7280")
                )

                // Salute
                BatteryInfoCell(
                    icon: "heart.fill",
                    label: LocalizationManager.shared.string(.health),
                    value: batteryInfo.health.map { "\($0)%" } ?? tr("N/D"),
                    color: healthColor
                )

                // Temperatura
                if let temp = batteryInfo.temperature {
                    BatteryInfoCell(
                        icon: "thermometer.medium",
                        label: LocalizationManager.shared.string(.temperature),
                        value: PreferencesManager.shared.formatTemperature(temp),
                        color: temperatureColor(temp)
                    )
                }

                // Capacita
                if let maxCap = batteryInfo.maxCapacity {
                    BatteryInfoCell(
                        icon: "battery.100",
                        label: LocalizationManager.shared.string(.capacity),
                        value: "\(maxCap) mAh",
                        color: Color.methodGray
                    )
                }
            }
        }
        .padding(14)
        .glassBackground(cornerRadius: 12)
    }

    private var healthColor: Color {
        guard let health = batteryInfo.health else { return Color(hex: "6b7280") }
        return health >= 80 ? .methodGray : Color(hex: "0099e5")
    }

    private func temperatureColor(_ temp: Double) -> Color {
        temp < 35 ? .methodGray : Color(hex: "0099e5")
    }
}

struct BatteryInfoCell: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.2))
                    .frame(width: 32, height: 32)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.7))

                Text(value)
                    .font(.geist(12, weight: .bold))
                    .foregroundColor(.primary)
            }

            Spacer()
        }
    }
}

// MARK: - Power Settings Card

struct BatteryPowerSettingsCard: View {
    let powerSettings: PowerSettings
    let batteryMonitor: BatteryMonitor

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.string(.powerSettingsTitle))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            VStack(spacing: 10) {
                // 1. Oscura schermo a batteria
                PowerSettingToggleRow(
                    icon: "sun.max.fill",
                    title: LocalizationManager.shared.string(.dimDisplayOnBattery),
                    subtitle: LocalizationManager.shared.string(.dimDisplayOnBatteryDesc),
                    isOn: powerSettings.lowPowerMode,
                    color: Color(hex: "f59e0b")
                )

                Divider().opacity(0.3)

                // 2. Impedisci standby con alimentatore
                PowerSettingToggleRow(
                    icon: "moon.zzz.fill",
                    title: LocalizationManager.shared.string(.preventSleepOnAC),
                    subtitle: LocalizationManager.shared.string(.preventSleepOnACDesc),
                    isOn: powerSettings.preventSleepOnAC,
                    color: Color(hex: "8b5cf6")
                )

                Divider().opacity(0.3)

                // 3. Standby dischi rigidi
                PowerSettingValueRow(
                    icon: "internaldrive.fill",
                    title: LocalizationManager.shared.string(.diskSleepTitle),
                    subtitle: LocalizationManager.shared.string(.diskSleepDesc),
                    value: LocalizationManager.shared.string(powerSettings.diskSleepMode.displayKey),
                    color: Color(hex: "6b7280")
                )

                Divider().opacity(0.3)

                // 4. Attiva per accesso alla rete
                PowerSettingValueRow(
                    icon: "wifi",
                    title: LocalizationManager.shared.string(.wakeNetworkTitle),
                    subtitle: LocalizationManager.shared.string(.wakeNetworkDesc),
                    value: LocalizationManager.shared.string(powerSettings.wakeForNetworkAccess.displayKey),
                    color: Color(hex: "0099e5")
                )

                Divider().opacity(0.3)

                // 5. Streaming video: pmset non lo espone, quindi si apre Impostazioni
                Button(action: { batteryMonitor.openSystemPreferencesBattery() }) {
                    PowerSettingRow(
                        icon: "play.rectangle.fill",
                        title: LocalizationManager.shared.string(.optimizeVideoStreaming),
                        subtitle: LocalizationManager.shared.string(.optimizeVideoStreamingDesc),
                        color: .methodGray
                    ) {
                        Image(systemName: "arrow.up.forward.square")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // Pulsante per aprire Preferenze di Sistema
            Button(action: {
                batteryMonitor.openSystemPreferencesBattery()
            }) {
                HStack {
                    Image(systemName: "gear")
                        .font(.system(size: 12, weight: .medium))
                    Text(LocalizationManager.shared.string(.openSystemPreferences))
                        .font(.geist(11, weight: .medium))
                }
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color.primary.opacity(0.05))
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(14)
        .glassBackground(cornerRadius: 12)
    }
}

struct PowerSettingRow<Accessory: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    @ViewBuilder let accessory: () -> Accessory

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.geist(11, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(subtitle)
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.7))
                    .lineLimit(2)
            }

            Spacer()

            accessory()
        }
    }
}

// Sola lettura: le modifiche si fanno da Impostazioni di Sistema
struct PowerSettingToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let isOn: Bool
    let color: Color

    var body: some View {
        PowerSettingRow(icon: icon, title: title, subtitle: subtitle, color: color) {
            Toggle("", isOn: .constant(isOn))
                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "34d399")))
                .labelsHidden()
                .scaleEffect(0.8)
                .disabled(true)
        }
    }
}

struct PowerSettingValueRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let value: String
    let color: Color

    var body: some View {
        PowerSettingRow(icon: icon, title: title, subtitle: subtitle, color: color) {
            Text(value)
                .font(.geist(10, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.primary.opacity(0.05))
                .cornerRadius(6)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        BatteryView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 350)
}
