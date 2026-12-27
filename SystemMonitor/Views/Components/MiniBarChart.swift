//
//  MiniBarChart.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

// Blockit orange color
private let blockitOrangeColor = Color(red: 1.0, green: 0.42, blue: 0.21)

struct CoreBarView: View {
    let coreUsages: [CoreUsage]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(tr("Core CPU"))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            GeometryReader { geometry in
                let columns = min(coreUsages.count, 8)
                let rows = Int(ceil(Double(coreUsages.count) / Double(columns)))
                let itemWidth = max(0, (geometry.size.width - CGFloat(columns - 1) * 6) / CGFloat(columns))
                let itemHeight = max(0, (geometry.size.height - CGFloat(rows - 1) * 6) / CGFloat(rows))

                VStack(spacing: 6) {
                    ForEach(0..<rows, id: \.self) { row in
                        HStack(spacing: 6) {
                            ForEach(0..<columns, id: \.self) { col in
                                let index = row * columns + col
                                if index < coreUsages.count {
                                    CoreBarItem(
                                        coreUsage: coreUsages[index],
                                        width: itemWidth,
                                        height: itemHeight
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct CoreBarItem: View {
    let coreUsage: CoreUsage
    let width: CGFloat
    let height: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    @State private var animatedUsage: Double = 0

    private var barHeight: CGFloat {
        max(0, height - 14)
    }

    // Blockit style - color based on usage
    private func barColor(for usage: Double) -> Color {
        if usage > 80 {
            return Color(red: 0.97, green: 0.27, blue: 0.27)  // Red for high
        } else if usage > 50 {
            return blockitOrangeColor  // Orange for medium
        }
        return Color(red: 0.29, green: 0.87, blue: 0.5)  // Green for low
    }

    var body: some View {
        let isDark = colorScheme == .dark

        VStack(spacing: 2) {
            ZStack(alignment: .bottom) {
                // Blockit style - gray background
                RoundedRectangle(cornerRadius: 4)
                    .fill(isDark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.15))
                    .frame(width: width, height: barHeight)

                // Blockit style - solid color bar
                RoundedRectangle(cornerRadius: 4)
                    .fill(barColor(for: animatedUsage))
                    .frame(width: width, height: barHeight * (animatedUsage / 100))
            }

            Text("\(coreUsage.id)")
                .font(.geist(8, weight: .medium))
                .foregroundColor(.secondary.opacity(0.7))
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animatedUsage = coreUsage.usage
            }
        }
        .onChange(of: coreUsage.usage) { newValue in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                animatedUsage = newValue
            }
        }
    }
}
