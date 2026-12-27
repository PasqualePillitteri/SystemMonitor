//
//  NetworkView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct NetworkView: View {
    @ObservedObject var statsService: SystemStatsService
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header con info rete
            NetworkHeaderView(networkInfo: statsService.networkInfo, isDark: isDark)

            // Velocità in tempo reale
            NetworkSpeedCard(networkInfo: statsService.networkInfo, isDark: isDark)

            // Dettagli connessione
            NetworkDetailsCard(networkInfo: statsService.networkInfo, isDark: isDark)
        }
    }
}

struct NetworkHeaderView: View {
    let networkInfo: NetworkInfo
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

                Image(systemName: networkInfo.networkType.icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(networkInfo.isConnected ? methodBlue : (isDark ? Color(hex: "6a6a6a") : Color(hex: "9a9a9a")))
            }

            VStack(alignment: .leading, spacing: 3) {
                // Nome rete o stato
                Text(networkInfo.networkName ?? tr(networkInfo.networkType.rawValue))
                    .font(.geist(15, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                // Stato connessione
                HStack(spacing: 6) {
                    Circle()
                        .fill(networkInfo.isConnected ? Color.methodGray : Color(hex: "0099e5"))
                        .frame(width: 6, height: 6)

                    Text(networkInfo.isConnected ? LocalizationManager.shared.string(.connected) : LocalizationManager.shared.string(.disconnected))
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(networkInfo.isConnected ? Color.methodGray : Color(hex: "0099e5"))
                }

                // Segnale
                if networkInfo.isConnected {
                    HStack(spacing: 4) {
                        SignalBarsView(bars: networkInfo.signalBars, color: Color.methodGray)

                        Text(networkInfo.signalStrengthFormatted)
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                }
            }

            Spacer()
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

struct SignalBarsView: View {
    let bars: Int
    let color: Color

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<4) { index in
                RoundedRectangle(cornerRadius: 1)
                    .fill(index < bars ? color : Color.primary.opacity(0.2))
                    .frame(width: 3, height: CGFloat(6 + index * 3))
            }
        }
        .frame(height: 15, alignment: .bottom)
    }
}

struct NetworkSpeedCard: View {
    let networkInfo: NetworkInfo
    let isDark: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.string(.networkSpeed))
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.secondary.opacity(0.85))

            HStack(spacing: 16) {
                // Download
                SpeedGaugeView(
                    icon: "arrow.down",
                    label: LocalizationManager.shared.string(.download),
                    speed: networkInfo.downloadSpeedFormatted,
                    color: Color(hex: "0099e5"),
                    isDark: isDark
                )

                Divider()
                    .background(isDark ? Color.white.opacity(0.2) : Color.black.opacity(0.1))
                    .frame(height: 40)

                // Upload
                SpeedGaugeView(
                    icon: "arrow.up",
                    label: LocalizationManager.shared.string(.upload),
                    speed: networkInfo.uploadSpeedFormatted,
                    color: Color.methodGray,
                    isDark: isDark
                )
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

struct SpeedGaugeView: View {
    let icon: String
    let label: String
    let speed: String
    let color: Color
    let isDark: Bool

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 28, height: 28)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.7))

                Text(speed)
                    .font(.geist(12, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct NetworkDetailsCard: View {
    let networkInfo: NetworkInfo
    let isDark: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizationManager.shared.string(.connectionDetails))
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.secondary.opacity(0.85))

            VStack(spacing: 6) {
                // Tipo di rete
                NetworkDetailRow(
                    icon: networkInfo.networkType.icon,
                    label: LocalizationManager.shared.string(.type),
                    value: tr(networkInfo.networkType.rawValue),
                    color: isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"),
                    isDark: isDark
                )

                // Interfaccia
                NetworkDetailRow(
                    icon: "network",
                    label: LocalizationManager.shared.string(.interface),
                    value: networkInfo.interfaceName,
                    color: Color(hex: "0099e5"),
                    isDark: isDark
                )

                // IP Locale
                if let ip = networkInfo.localIPAddress {
                    NetworkDetailRow(
                        icon: "number",
                        label: LocalizationManager.shared.string(.localIP),
                        value: ip,
                        color: Color(hex: "0099e5"),
                        isDark: isDark
                    )
                }

                // SSID (se disponibile)
                if let ssid = networkInfo.networkName {
                    NetworkDetailRow(
                        icon: "wifi",
                        label: LocalizationManager.shared.string(.networkName),
                        value: ssid,
                        color: Color.methodGray,
                        isDark: isDark
                    )
                }
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
    }
}

struct NetworkDetailRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    let isDark: Bool

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 24, height: 24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: icon)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(color)
            }

            Text(label)
                .font(.geist(10, weight: .medium))
                .foregroundColor(.secondary.opacity(0.85))

            Spacer()

            Text(value)
                .font(.geist(10, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(1)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        NetworkView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 380)
}
