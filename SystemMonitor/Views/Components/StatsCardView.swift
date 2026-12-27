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
                        .foregroundColor(.secondary)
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

    var body: some View {
        HStack(spacing: 6) {
            GeometryReader { geometry in
                let points = points(in: geometry.size)

                ZStack {
                    ForEach([0.0, 50, 100], id: \.self) { level in
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: y(level)))
                            path.addLine(to: CGPoint(x: geometry.size.width, y: y(level)))
                        }
                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    }

                    if let first = points.first, let last = points.last {
                        Path { path in
                            path.move(to: CGPoint(x: first.x, y: height))
                            points.forEach { path.addLine(to: $0) }
                            path.addLine(to: CGPoint(x: last.x, y: height))
                        }
                        .fill(methodOrange.opacity(0.15))

                        Path { $0.addLines(points) }
                            .stroke(methodOrange.opacity(0.8),
                                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                        Circle()
                            .fill(methodOrange)
                            .frame(width: 6, height: 6)
                            .position(last)
                    }
                }
            }

            ZStack(alignment: .trailing) {
                ForEach([0.0, 50, 100], id: \.self) { level in
                    Text("\(Int(level))%")
                        .font(.geist(9, weight: .medium))
                        .foregroundColor(.secondary)
                        .fixedSize()
                        .frame(width: 28, alignment: .trailing)
                        .position(x: 14, y: y(level))
                }
            }
            .frame(width: 28)
        }
        .frame(height: height)
        .padding(.vertical, 5)
    }

    private func y(_ value: Double) -> CGFloat {
        height * (1 - min(max(value / 100, 0), 1))
    }

    private func points(in size: CGSize) -> [CGPoint] {
        let step = data.count > 1 ? size.width / CGFloat(data.count - 1) : size.width
        return data.enumerated().map { CGPoint(x: CGFloat($0.offset) * step, y: y($0.element)) }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        MiniHistoryChart(data: [20, 35, 45, 30, 55, 70, 60, 45, 50])
            .padding()
    }
}
