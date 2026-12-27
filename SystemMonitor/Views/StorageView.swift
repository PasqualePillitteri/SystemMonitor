//
//  StorageView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct StorageView: View {
    @ObservedObject var statsService: SystemStatsService
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    // Method colors
    private let methodBlue = Color(hex: "0099e5")
    private let methodGray = Color.methodGray

    var body: some View {
        VStack(spacing: 16) {
            // Header con circular progress
            HStack(spacing: 24) {
                CircularProgressView(
                    progress: statsService.storageInfo.availablePercentage,
                    title: LocalizationManager.shared.string(.freeSpace),
                    subtitle: statsService.storageInfo.volumeName,
                    size: 120,
                    lineWidth: 10
                )

                VStack(alignment: .leading, spacing: 10) {
                    StorageRowItem(
                        label: LocalizationManager.shared.string(.total),
                        value: statsService.storageInfo.totalFormatted,
                        color: isDark ? Color(hex: "6b7280") : Color(hex: "9ca3af")
                    )

                    StorageRowItem(
                        label: LocalizationManager.shared.string(.usedSpace),
                        value: statsService.storageInfo.usedFormatted,
                        percentage: statsService.storageInfo.usedPercentage,
                        color: methodBlue
                    )

                    StorageRowItem(
                        label: LocalizationManager.shared.string(.freeSpaceLabel),
                        value: statsService.storageInfo.availableFormatted,
                        percentage: statsService.storageInfo.availablePercentage,
                        color: methodGray
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 4)

            // Breakdown categorie
            VStack(alignment: .leading, spacing: 10) {
                Text(LocalizationManager.shared.string(.diskUsage))
                    .font(.geist(11, weight: .semibold))
                    .foregroundColor(.secondary)

                // Barra segmentata
                GeometryReader { geometry in
                    HStack(spacing: 2) {
                        ForEach(statsService.storageInfo.categories) { category in
                            let percentage = category.percentage(of: statsService.storageInfo.usedSpace)
                            let width = max(0, geometry.size.width * (percentage / 100))
                            if width > 2 {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(category.color.readable)
                                    .frame(width: max(4, width))
                            }
                        }
                    }
                }
                .frame(height: 6)
                .background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 3))

                if statsService.isMeasuringFolders && statsService.storageInfo.categories.isEmpty {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text(tr("Calcolo in corso..."))
                            .font(.geist(11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }

                // Lista categorie compatta
                VStack(spacing: 6) {
                    ForEach(statsService.storageInfo.categories) { category in
                        StorageCategoryRowCompact(
                            category: category,
                            totalSpace: statsService.storageInfo.usedSpace,
                            isDark: isDark
                        )
                    }
                }
            }
            .padding(12)
            .glassBackground(cornerRadius: 12)

            // Status disco
            HStack(spacing: 16) {
                // Stato
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                            .frame(width: 28, height: 28)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                            )

                        Image(systemName: statsService.storageInfo.healthStatus.icon)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(statsService.storageInfo.healthStatus.color.readable)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizationManager.shared.string(.state))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(.secondary)

                        Text(tr(statsService.storageInfo.healthStatus.text))
                            .font(.geist(12, weight: .semibold))
                            .foregroundColor(statsService.storageInfo.healthStatus.color.readable)
                    }
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .background(isDark ? Color.white.opacity(0.2) : Color.black.opacity(0.1))
                    .frame(height: 28)

                // Spazio libero percentuale
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                            .frame(width: 28, height: 28)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                            )

                        Image(systemName: "chart.pie.fill")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(isDark ? Color(hex: "9a9a9a") : Color(hex: "6a6a6a"))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizationManager.shared.string(.freeSpaceLabel))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(.secondary)

                        Text(String(format: "%.1f%%", statsService.storageInfo.availablePercentage))
                            .font(.geist(12, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(12)
            .glassBackground(cornerRadius: 12)
        }
        .onAppear { if statsService.isActive { statsService.updateFolders() } }
        .onChange(of: statsService.isActive) { if $0 { statsService.updateFolders() } }
    }
}

struct StorageRowItem: View {
    let label: String
    let value: String
    var percentage: Double? = nil
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)

            Text(label)
                .font(.geist(11, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 55, alignment: .leading)

            Spacer()

            Text(value)
                .font(.geist(11, weight: .semibold))
                .foregroundColor(.primary)

            if let pct = percentage {
                Text(String(format: "%.0f%%", pct))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(width: 32, alignment: .trailing)
            }
        }
    }
}

struct StorageCategoryRowCompact: View {
    let category: StorageCategory
    let totalSpace: UInt64
    let isDark: Bool

    var body: some View {
        HStack(spacing: 8) {
            // Icona flat
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                    .frame(width: 24, height: 24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                    )

                Image(systemName: category.icon)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(category.color.readable)
            }

            // Nome
            Text(tr(category.name))
                .font(.geist(10, weight: .medium))
                .foregroundColor(.primary.opacity(0.8))

            Spacer()

            // Dimensione
            Text(category.sizeFormatted)
                .font(.geist(10, weight: .semibold))
                .foregroundColor(.primary)

            // Percentuale
            Text(String(format: "%.1f%%", category.percentage(of: totalSpace)))
                .font(.geist(10, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 38, alignment: .trailing)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        StorageView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 380)
}
