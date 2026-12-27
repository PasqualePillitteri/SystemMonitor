//
//  AISessionsView.swift
//  SystemMonitor
//

import SwiftUI

struct AISessionsView: View {
    @ObservedObject var statsService: SystemStatsService

    private var counts: [(tool: AITool, count: Int)] {
        AITool.allCases.compactMap { tool in
            let count = statsService.aiSessions.filter { $0.tool == tool }.count
            return count > 0 ? (tool, count) : nil
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            if statsService.aiSessions.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "terminal")
                        .font(.system(size: 28))
                    Text(tr("Nessuna sessione AI aperta"))
                        .font(.geist(12, weight: .medium))
                }
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 48)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                    ForEach(counts, id: \.tool) { item in
                        HStack {
                            Text(item.tool.displayName)
                                .font(.geist(11, weight: .medium))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            Text("\(item.count)")
                                .font(.geist(18, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        .padding(12)
                        .glassBackground(cornerRadius: 12)
                    }
                }

                VStack(spacing: 0) {
                    ForEach(statsService.aiSessions) { session in
                        AISessionRow(session: session)
                        if session.id != statsService.aiSessions.last?.id {
                            Divider().opacity(0.5)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 4)
                .glassBackground(cornerRadius: 14)

                Text(tr("Stato stimato dall'uso di CPU. Le conversazioni non vengono lette."))
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
    }
}

private struct AISessionRow: View {
    let session: AISession
    private let accent = Color(hex: "0099e5")

    private var status: String {
        guard let isWorking = session.isWorking else { return "…" }
        return tr(isWorking ? "Al lavoro" : "In attesa")
    }

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(session.isWorking == true ? accent : Color.secondary.opacity(0.4))
                .frame(width: 7, height: 7)

            VStack(alignment: .leading, spacing: 3) {
                Text(session.projectName)
                    .font(.geist(12, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text("\(session.tool.displayName) • \(tr(session.inTerminal ? "Terminale" : "In background")) • \(session.durationFormatted)")
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 3) {
                Text(status)
                    .font(.geist(10, weight: .semibold))
                    .foregroundColor(session.isWorking == true ? accent : .secondary)
                Text("\(session.cpu.map { String(format: "%.0f%%", $0) } ?? "–") • \(ByteCountFormatter.string(fromByteCount: Int64(session.memory), countStyle: .memory))")
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 9)
        .help(session.directory.map { ($0 as NSString).abbreviatingWithTildeInPath } ?? "")
        .accessibilityElement(children: .combine)
    }
}
