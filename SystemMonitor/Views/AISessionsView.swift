//
//  AISessionsView.swift
//  SystemMonitor
//

import SwiftUI

struct AISessionsView: View {
    @ObservedObject var statsService: SystemStatsService
    @State private var sessionToClose: AISession?

    private var counts: [(tool: AITool, count: Int)] {
        grouped(by: \.tool).map { ($0.key, $0.sessions.count) }
    }

    /// Mantiene l'ordine delle sessioni
    private func grouped<Key: Hashable>(by key: (AISession) -> Key) -> [(key: Key, sessions: [AISession])] {
        let groups = Dictionary(grouping: statsService.aiSessions, by: key)
        var seen: Set<Key> = []
        return statsService.aiSessions.map(key).filter { seen.insert($0).inserted }.map { ($0, groups[$0] ?? []) }
    }

    private func needsForce(_ session: AISession?) -> Bool {
        session.map { statsService.unresponsiveSessions.contains($0.id) } ?? false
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
                            Text(item.tool.name)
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

                ForEach(grouped(by: \.origin), id: \.key) { group in
                    VStack(spacing: 0) {
                        AISessionOriginHeader(origin: group.key, count: group.sessions.count)
                        ForEach(group.sessions) { session in
                            Divider().opacity(0.5)
                            AISessionRow(session: session, needsForce: needsForce(session)) {
                                sessionToClose = session
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .glassBackground(cornerRadius: 14)
                }

                Text(tr("Stato stimato dall'uso di CPU. Le conversazioni non vengono lette."))
                    .font(.geist(9, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
        // Sta sul contenitore: la riga può sparire durante l'aggiornamento
        .alert(tr(needsForce(sessionToClose) ? "Forza chiusura" : "Chiudi sessione"), isPresented: Binding(
            get: { sessionToClose != nil },
            set: { if !$0 { sessionToClose = nil } }
        ), presenting: sessionToClose) { session in
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
            Button(tr(needsForce(session) ? "Forza chiusura" : "Chiudi sessione"), role: .destructive) {
                statsService.closeSession(session)
            }
        } message: { session in
            Text("\(session.tool.name) • \(session.projectName) • \(session.origin.name)\n\n"
                 + tr("Il lavoro in corso viene interrotto."))
        }
    }
}

private struct AISessionOriginHeader: View {
    let origin: AISessionOrigin
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            if case .app(let path) = origin {
                Image(nsImage: NSWorkspace.shared.icon(forFile: path))
                    .resizable()
                    .frame(width: 20, height: 20)
            } else {
                Image(systemName: origin == .ssh ? "network" : "terminal")
                    .font(.system(size: 12, weight: .medium))
                    .frame(width: 20, height: 20)
            }
            Text(origin.name)
                .font(.geist(12, weight: .bold))
            Spacer()
            Text("\(count)")
                .font(.geist(12, weight: .bold))
                .foregroundColor(.secondary)
        }
        .foregroundColor(.primary)
        .padding(.vertical, 8)
    }
}

private struct AISessionRow: View {
    let session: AISession
    let needsForce: Bool
    let onClose: () -> Void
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
                Text("\(session.tool.name) • \(session.durationFormatted)")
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

            Button(action: onClose) {
                Image(systemName: needsForce ? "exclamationmark.octagon.fill" : "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(needsForce ? .orange : .secondary.opacity(0.7))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(tr(needsForce ? "Forza chiusura" : "Chiudi sessione"))
            .accessibilityLabel(tr(needsForce ? "Forza chiusura" : "Chiudi sessione") + " " + session.projectName)
        }
        .padding(.vertical, 9)
        .help(session.directory.map { ($0 as NSString).abbreviatingWithTildeInPath } ?? "")
    }
}
