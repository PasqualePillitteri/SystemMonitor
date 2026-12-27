//
//  StatsCardView.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

// Method colors
private let methodOrange = Color(hex: "0099e5")

struct MemoryBreakdownCard: View {
    let breakdown: [MemoryBreakdown]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr("Dettaglio memoria"))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)

            ForEach(breakdown) { item in
                HStack(spacing: 10) {
                    Circle()
                        .fill(AppGradients.gradientForCoreColor(item.color))
                        .frame(width: 8, height: 8)
                        .shadow(color: Color(hex: item.color.colors.first!).opacity(0.5), radius: 4, x: 0, y: 0)

                    Text(localizedName(item.name))
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(.primary.opacity(0.8))

                    Spacer()

                    Text(item.formattedValue)
                        .font(.geist(11, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(String(format: "%.1f%%", item.percentage))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
        .padding(14)
        .glassBackground(cornerRadius: 12)
    }

    private func localizedName(_ name: String) -> String {
        switch name {
        case "App Memory": return tr("Memoria app")
        case "Wired Memory": return tr("Memoria vincolata")
        case "Compressed": return tr("Compressa")
        case "Cached": return LocalizationManager.shared.string(.cached)
        default: return name
        }
    }
}

struct MiniHistoryChart: View {
    let data: [Double]
    var height: CGFloat = 40
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let stepX = data.count > 1 ? width / CGFloat(data.count - 1) : width
            let isDark = colorScheme == .dark

            ZStack {
                // Blockit style - Minimal line chart with thin gray stroke
                Path { path in
                    guard !data.isEmpty else { return }

                    for (index, value) in data.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = height - (height * (value / 100))
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(
                    isDark ? Color.gray.opacity(0.5) : Color.gray.opacity(0.4),
                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
                )

                // Orange indicator dot at current value
                if let lastValue = data.last {
                    let lastX = CGFloat(data.count - 1) * stepX
                    let lastY = height - (height * (lastValue / 100))

                    Circle()
                        .fill(methodOrange)
                        .frame(width: 6, height: 6)
                        .position(x: lastX, y: lastY)
                        .shadow(color: methodOrange.opacity(0.5), radius: 3, x: 0, y: 0)
                }
            }
        }
        .frame(height: height)
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        MiniHistoryChart(data: [20, 35, 45, 30, 55, 70, 60, 45, 50])
            .padding()
    }
}
