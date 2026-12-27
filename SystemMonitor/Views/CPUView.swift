//
//  CPUView.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

struct CPUView: View {
    @ObservedObject var statsService: SystemStatsService

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color.methodGray

    var body: some View {
        VStack(spacing: 16) {
            // Header with circular progress
            HStack(spacing: 24) {
                CircularProgressView(
                    progress: statsService.cpuUsage.totalUsage,
                    title: LocalizationManager.shared.string(.cpuUsage),
                    subtitle: LocalizationManager.shared.string(.cores(statsService.cpuUsage.coreUsages.count)),
                    size: 120,
                    lineWidth: 10
                )

                VStack(alignment: .leading, spacing: 10) {
                    UsageRowItem(
                        label: LocalizationManager.shared.string(.user),
                        value: statsService.cpuUsage.userUsage,
                        color: methodOrange
                    )

                    UsageRowItem(
                        label: LocalizationManager.shared.string(.system),
                        value: statsService.cpuUsage.systemUsage,
                        color: methodGray
                    )

                    UsageRowItem(
                        label: LocalizationManager.shared.string(.idle),
                        value: statsService.cpuUsage.idleUsage,
                        color: Color(hex: "6b7280")
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 4)

            // History chart
            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizationManager.shared.string(.activityHistory))
                    .font(.geist(11, weight: .semibold))
                    .foregroundColor(.secondary)

                MiniHistoryChart(
                    data: statsService.cpuHistory,
                    height: 50
                )
            }
            .padding(12)
            .glassBackground(cornerRadius: 12)

            // Core usage bars
            if !statsService.cpuUsage.coreUsages.isEmpty {
                CoreBarView(coreUsages: statsService.cpuUsage.coreUsages)
                    .padding(12)
                    .glassBackground(cornerRadius: 12)
            }

            TopProcessesCard(metric: .cpu, statsService: statsService)
        }
    }
}

struct UsageRowItem: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)

            Text(label)
                .font(.geist(11, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 50, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primary.opacity(0.1))
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: geometry.size.width * min(value / 100, 1), height: 4)
                        .shadow(color: color.opacity(0.5), radius: 2, x: 0, y: 0)
                }
            }
            .frame(height: 4)

            Text(String(format: "%.1f%%", value))
                .font(.geist(10, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        CPUView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 350)
}
