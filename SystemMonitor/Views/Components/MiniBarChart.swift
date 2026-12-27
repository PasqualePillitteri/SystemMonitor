//
//  MiniBarChart.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

struct CoreBarView: View {
    let coreUsages: [CoreUsage]

    private var columns: Int { coreUsages.count <= 12 ? max(1, coreUsages.count) : 12 }
    private var rows: Int { Int(ceil(Double(coreUsages.count) / Double(columns))) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(tr("Core CPU"))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            GeometryReader { geometry in
                let itemWidth = max(0, (geometry.size.width - CGFloat(columns - 1) * 6) / CGFloat(columns))
                let itemHeight = max(0, (geometry.size.height - CGFloat(rows - 1) * 6) / CGFloat(rows))

                VStack(alignment: .leading, spacing: 6) {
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
            .frame(height: CGFloat(rows) * 66 - 6)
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

    private func barColor(for usage: Double) -> Color {
        AlertLevel(usage, warning: 50, critical: 80).color ?? Color(hex: "0099e5")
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
                .font(.geist(9, weight: .medium))
                .foregroundColor(.secondary)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animatedUsage = coreUsage.usage
            }
        }
        .onChange(of: coreUsage.usage.rounded()) { newValue in
            withAnimation(.easeOut(duration: 0.25)) {
                animatedUsage = newValue
            }
        }
    }
}
