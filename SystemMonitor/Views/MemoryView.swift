//
//  MemoryView.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

struct MemoryView: View {
    @ObservedObject var statsService: SystemStatsService
    @State private var isCleaningMemory = false
    @State private var cleanResult: String?
    @State private var showResult = false

    // Method colors
    private let methodOrange = Color(hex: "0099e5")
    private let methodGray = Color.methodGray
    private let memoryCleaner = MemoryCleaner()

    var body: some View {
        VStack(spacing: 16) {
            // Header with circular progress
            HStack(spacing: 24) {
                CircularProgressView(
                    progress: statsService.memoryUsage.usedPercentage,
                    title: LocalizationManager.shared.string(.memoryTitle),
                    subtitle: statsService.memoryUsage.totalFormatted,
                    size: 120,
                    lineWidth: 10
                )

                VStack(alignment: .leading, spacing: 10) {
                    MemoryStatRow(
                        label: LocalizationManager.shared.string(.used),
                        value: statsService.memoryUsage.usedFormatted,
                        color: methodOrange
                    )

                    MemoryStatRow(
                        label: LocalizationManager.shared.string(.freeSpaceLabel),
                        value: statsService.memoryUsage.freeFormatted,
                        color: methodGray
                    )

                    MemoryStatRow(
                        label: LocalizationManager.shared.string(.cached),
                        value: statsService.memoryUsage.cachedFormatted,
                        color: Color(hex: "6b7280")
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 4)

            // History chart
            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizationManager.shared.string(.memoryPressure))
                    .font(.geist(11, weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.85))

                MiniHistoryChart(
                    data: statsService.memoryHistory,
                    height: 50
                )
            }
            .padding(12)
            .glassBackground(cornerRadius: 12)

            // Memory breakdown
            MemoryBreakdownCard(breakdown: statsService.memoryBreakdown)

            // Pulsante Libera RAM
            CleanMemoryCard(
                isCleaningMemory: $isCleaningMemory,
                cleanResult: $cleanResult,
                showResult: $showResult,
                memoryCleaner: memoryCleaner
            )
        }
    }
}

struct CleanMemoryCard: View {
    @Binding var isCleaningMemory: Bool
    @Binding var cleanResult: String?
    @Binding var showResult: Bool
    let memoryCleaner: MemoryCleaner

    var body: some View {
        VStack(spacing: 12) {
            Button(action: cleanMemory) {
                HStack(spacing: 10) {
                    if isCleaningMemory {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 14, weight: .semibold))
                    }

                    Text(isCleaningMemory ? LocalizationManager.shared.string(.freeing) : LocalizationManager.shared.string(.freeRAM))
                        .font(.geist(13, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: isCleaningMemory ?
                            [Color(hex: "3a3a3a"), Color(hex: "2a2a2a")] :
                            [Color(hex: "0099e5"), Color(hex: "0099e5")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: Color(hex: "0099e5").opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .disabled(isCleaningMemory)

            // Risultato
            if showResult, let result = cleanResult {
                HStack(spacing: 6) {
                    Image(systemName: result.contains("MB") ? "checkmark.circle.fill" : "info.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(result.contains("MB") ? Color.methodGray : Color(hex: "0099e5"))

                    Text(result)
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .transition(.opacity.combined(with: .scale))
            }

            Text(LocalizationManager.shared.string(.freeInactiveCache))
                .font(.geist(10, weight: .medium))
                .foregroundColor(.secondary.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(14)
        .glassBackground(cornerRadius: 12)
    }

    private func cleanMemory() {
        isCleaningMemory = true
        showResult = false

        memoryCleaner.cleanMemory { result in
            isCleaningMemory = false

            switch result {
            case .success(let freedMB):
                if freedMB > 0 {
                    cleanResult = LocalizationManager.shared.string(.freedMB(freedMB))
                } else {
                    cleanResult = LocalizationManager.shared.string(.cacheOptimized)
                }
            case .cancelled:
                cleanResult = LocalizationManager.shared.string(.operationCancelled)
            case .failed(let error):
                cleanResult = LocalizationManager.shared.string(.errorMessage(error))
            }

            withAnimation(.spring(response: 0.3)) {
                showResult = true
            }

            // Nascondi il risultato dopo 3 secondi
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    showResult = false
                }
            }
        }
    }
}

struct MemoryStatRow: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
                .shadow(color: color.opacity(0.5), radius: 3, x: 0, y: 0)

            Text(label)
                .font(.geist(11, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 50, alignment: .leading)

            Spacer()

            Text(value)
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.primary)
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        MemoryView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 350)
}
