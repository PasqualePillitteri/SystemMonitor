//
//  TemperatureView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//  Updated on 2026-01-21 - Usa valori reali dal TemperatureMonitor
//

import SwiftUI

struct TemperatureView: View {
    @ObservedObject var statsService: SystemStatsService

    var body: some View {
        VStack(spacing: 16) {
            // CPU Temperature
            TemperatureCard(
                title: "CPU",
                icon: "cpu",
                temperature: statsService.temperatureInfo.cpuTemperature,
                gradientColors: [Color(hex: "6b7280"), Color(hex: "3a3a3a")],
                isEstimated: statsService.temperatureInfo.isEstimated
            )

            // GPU Temperature
            TemperatureCard(
                title: "GPU",
                icon: "display",
                temperature: statsService.temperatureInfo.gpuTemperature,
                gradientColors: [Color(hex: "0099e5"), Color(hex: "0099e5")],
                isEstimated: statsService.temperatureInfo.isEstimated
            )

            // Fan Speed - solo se il Mac ha ventole
            if statsService.temperatureInfo.hasFans {
                FanSpeedCard(fanSpeed: statsService.temperatureInfo.fanSpeed)
            }

            // Info disclaimer
            HStack {
                Image(systemName: "info.circle")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary.opacity(0.6))

                Text(LocalizationManager.shared.string(.sensorsDisclaimer))
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.6))
            }
        }
    }
}

struct TemperatureCard: View {
    let title: String
    let icon: String
    let temperature: Double
    let gradientColors: [Color]
    let isEstimated: Bool

    private var formatted: String {
        PreferencesManager.shared.formatTemperature(temperature)
    }

    var tempColor: Color {
        temperature > 60 ? Color(hex: "0099e5") : .methodGray
    }

    var tempStatus: String {
        if temperature > 80 {
            return LocalizationManager.shared.string(.high)
        } else if temperature > 60 {
            return LocalizationManager.shared.string(.moderate)
        } else {
            return LocalizationManager.shared.string(.normal)
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.geist(13, weight: .semibold))
                    .foregroundColor(.primary)

                HStack(spacing: 4) {
                    Circle()
                        .fill(tempColor)
                        .frame(width: 6, height: 6)

                    Text(tempStatus)
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(tempColor)
                }
            }

            Spacer()

            // Temperature value
            VStack(alignment: .trailing, spacing: 2) {
                Text((isEstimated ? "~" : "") + formatted)
                    .font(.geist(28, weight: .bold))
                    .foregroundColor(tempColor)

                if isEstimated {
                    Text(tr("Stima"))
                        .font(.geist(9, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }
        }
        .padding(14)
        .glassBackground(cornerRadius: 14)
    }
}

struct FanSpeedCard: View {
    let fanSpeed: Int
    @State private var isPopoverShown = true
    @ObservedObject private var themeManager = ThemeManager.shared

    var fanStatus: String {
        if fanSpeed > 4000 {
            return LocalizationManager.shared.string(.highSpeed)
        } else if fanSpeed > 2500 {
            return LocalizationManager.shared.string(.moderateSpeed)
        } else {
            return LocalizationManager.shared.string(.silentSpeed)
        }
    }

    var fanColor: Color {
        fanSpeed > 2500 ? Color(hex: "0099e5") : .methodGray
    }

    var body: some View {
        HStack(spacing: 16) {
            // Animated fan icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "E4E4E4"), Color(hex: "3a3a3a")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)

                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: isPaused)) { context in
                    Image(systemName: "fan.fill")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.white)
                        .rotationEffect(angle(at: context.date))
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizationManager.shared.string(.fan))
                    .font(.geist(13, weight: .semibold))
                    .foregroundColor(.primary)

                HStack(spacing: 4) {
                    Circle()
                        .fill(fanColor)
                        .frame(width: 6, height: 6)

                    Text(fanStatus)
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(fanColor)
                }
            }

            Spacer()

            // RPM value
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(fanSpeed)")
                    .font(.geist(24, weight: .bold))
                    .foregroundColor(.primary)

                Text("RPM")
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.7))
            }
        }
        .padding(14)
        .glassBackground(cornerRadius: 14)
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.willShowNotification)) { _ in
            isPopoverShown = true
        }
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.didCloseNotification)) { _ in
            isPopoverShown = false
        }
    }

    private var isPaused: Bool {
        !isPopoverShown || fanSpeed == 0 || themeManager.reduceAnimations
    }

    private func angle(at date: Date) -> Angle {
        guard !isPaused else { return .zero }
        let period = max(0.5, 2.0 - Double(fanSpeed) / 6000.0 * 1.5)
        let phase = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period)
        return .degrees(phase / period * 360)
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        TemperatureView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 400)
}
