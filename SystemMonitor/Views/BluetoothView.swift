//
//  BluetoothView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct BluetoothView: View {
    @ObservedObject var statsService: SystemStatsService
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            BluetoothHeaderView(
                isEnabled: statsService.isBluetoothEnabled,
                deviceCount: statsService.bluetoothDevices.count,
                isDark: isDark
            )

            // Lista dispositivi
            if statsService.bluetoothDevices.isEmpty {
                NoDevicesView(isBluetoothEnabled: statsService.isBluetoothEnabled, isDark: isDark)
            } else {
                DevicesListView(devices: statsService.bluetoothDevices, isDark: isDark)
            }
        }
    }
}

struct BluetoothHeaderView: View {
    let isEnabled: Bool
    let deviceCount: Int
    let isDark: Bool

    private let methodBlue = Color(hex: "0099e5")

    var body: some View {
        HStack(spacing: 14) {
            // Icona flat
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 52, height: 52)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(isEnabled ? methodBlue : (isDark ? Color(hex: "6a6a6a") : Color(hex: "9a9a9a")))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(LocalizationManager.shared.string(.bluetooth))
                    .font(.geist(15, weight: .bold))
                    .foregroundColor(.primary)

                HStack(spacing: 6) {
                    Circle()
                        .fill(isEnabled ? Color.methodGray : Color(hex: "0099e5"))
                        .frame(width: 6, height: 6)

                    Text(isEnabled ? LocalizationManager.shared.string(.active) : LocalizationManager.shared.string(.disabled))
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(isEnabled ? Color.methodGray : Color(hex: "0099e5"))
                }

                if isEnabled && deviceCount > 0 {
                    Text(LocalizationManager.shared.string(.devicesConnected(deviceCount)))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }

            Spacer()
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

struct NoDevicesView: View {
    let isBluetoothEnabled: Bool
    let isDark: Bool

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: isBluetoothEnabled ? "dot.radiowaves.left.and.right" : "antenna.radiowaves.left.and.right.slash")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isDark ? Color(hex: "6a6a6a") : Color(hex: "9a9a9a"))
            }

            VStack(spacing: 4) {
                Text(isBluetoothEnabled ? LocalizationManager.shared.string(.noDevices) : LocalizationManager.shared.string(.bluetoothDisabled))
                    .font(.geist(12, weight: .semibold))
                    .foregroundColor(.secondary)

                Text(isBluetoothEnabled
                    ? LocalizationManager.shared.string(.noBluetoothDevices)
                    : LocalizationManager.shared.string(.enableBluetooth))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .glassBackground(cornerRadius: 12)
    }
}

struct DevicesListView: View {
    let devices: [BluetoothDevice]
    let isDark: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.string(.connectedDevices))
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.secondary.opacity(0.85))

            VStack(spacing: 6) {
                ForEach(devices) { device in
                    DeviceRowView(device: device, isDark: isDark)
                }
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

struct DeviceRowView: View {
    let device: BluetoothDevice
    let isDark: Bool

    var body: some View {
        HStack(spacing: 10) {
            // Icona dispositivo flat
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 36, height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: device.deviceType.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "0099e5"))
            }

            // Info dispositivo
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .font(.geist(11, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(tr(device.deviceType.rawValue))
                        .font(.geist(9, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))

                    if device.isConnected {
                        Circle()
                            .fill(Color.methodGray)
                            .frame(width: 4, height: 4)

                        Text(LocalizationManager.shared.string(.deviceConnected))
                            .font(.geist(9, weight: .medium))
                            .foregroundColor(Color.methodGray)
                    }
                }
            }

            Spacer()

            // Batteria (se disponibile)
            if let batteryLevel = device.batteryLevel {
                HStack(spacing: 4) {
                    Image(systemName: device.batteryIcon)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(batteryLevelColor(batteryLevel))

                    Text("\(batteryLevel)%")
                        .font(.geist(10, weight: .semibold))
                        .foregroundColor(batteryLevelColor(batteryLevel))
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                        )
                )
            }
        }
        .padding(8)
        .background(isDark ? Color.white.opacity(0.02) : Color.black.opacity(0.02))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func batteryLevelColor(_ level: Int) -> Color {
        level < 50 ? Color(hex: "0099e5") : .methodGray
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        BluetoothView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 380)
}
