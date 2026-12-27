//
//  TopProcessesCard.swift
//  SystemMonitor
//

import SwiftUI

struct TopProcessesCard: View {
    enum Metric { case cpu, memory }

    let metric: Metric
    let statsService: SystemStatsService
    @StateObject private var model = TopProcessesModel()
    @State private var processToClose: TopProcess?

    private var processes: [TopProcess] {
        Array(model.processes.sorted {
            metric == .cpu ? $0.cpu > $1.cpu : $0.memory > $1.memory
        }.prefix(5))
    }

    private func needsForce(_ process: TopProcess?) -> Bool {
        process.map { model.unresponsive.contains($0.id) } ?? false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tr("Processi più pesanti"))
                .font(.geist(12, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.bottom, 6)

            if processes.isEmpty {
                ProgressView()
                    .controlSize(.small)
                    .frame(maxWidth: .infinity, minHeight: 60)
            }

            ForEach(processes) { process in
                Divider().opacity(0.5)
                row(process)
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
        .task {
            while !Task.isCancelled {
                if statsService.isActive { model.refresh() }
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
        // Sta sul contenitore: la riga può sparire durante l'aggiornamento
        .alert(tr(needsForce(processToClose) ? "Forza chiusura" : "Chiudi processo"), isPresented: Binding(
            get: { processToClose != nil },
            set: { if !$0 { processToClose = nil } }
        ), presenting: processToClose) { process in
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
            Button(tr(needsForce(process) ? "Forza chiusura" : "Chiudi processo"), role: .destructive) {
                model.close(process)
            }
        } message: { process in
            Text(process.name + "\n\n" + tr("Il lavoro non salvato può andare perso."))
        }
    }

    private func row(_ process: TopProcess) -> some View {
        HStack(spacing: 8) {
            Group {
                if let icon = process.app?.icon {
                    Image(nsImage: icon).resizable()
                } else {
                    Image(systemName: "gearshape")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 18, height: 18)

            Text(process.name)
                .font(.geist(11, weight: .medium))
                .foregroundColor(.primary)
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer(minLength: 8)

            value(String(format: "%.0f%%", process.cpu), isMain: metric == .cpu)
                .frame(width: 44, alignment: .trailing)
            value(ByteCountFormatter.string(fromByteCount: Int64(process.memory), countStyle: .memory), isMain: metric == .memory)
                .frame(width: 66, alignment: .trailing)

            Button { processToClose = process } label: {
                Image(systemName: needsForce(process) ? "exclamationmark.octagon.fill" : "xmark.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(needsForce(process) ? .orange : .secondary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(tr(needsForce(process) ? "Forza chiusura" : "Chiudi processo"))
            .accessibilityLabel(tr("Chiudi processo") + " " + process.name)
            .opacity(process.canClose ? 1 : 0)
            .disabled(!process.canClose)
            .accessibilityHidden(!process.canClose)
        }
        .padding(.vertical, 7)
    }

    private func value(_ text: String, isMain: Bool) -> some View {
        Text(text)
            .font(.geist(11, weight: isMain ? .bold : .medium))
            .foregroundColor(isMain ? .primary : .secondary)
            .lineLimit(1)
    }
}

final class TopProcessesModel: ObservableObject {
    @Published private(set) var processes: [TopProcess] = []
    @Published private(set) var unresponsive: Set<String> = []

    private let monitor = TopProcessMonitor()
    private let queue = DispatchQueue(label: "SystemMonitor.topProcesses", qos: .utility)
    private var isReading = false

    func refresh() {
        guard !isReading else { return }
        isReading = true
        let apps = NSWorkspace.shared.runningApplications
        queue.async { [weak self, monitor] in
            let processes = monitor.getProcesses(apps: apps)
            DispatchQueue.main.async {
                self?.isReading = false
                self?.processes = processes
            }
        }
    }

    func close(_ process: TopProcess) {
        process.close(force: unresponsive.contains(process.id))
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.refresh() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            if process.isRunning {
                self?.unresponsive.insert(process.id)
            } else {
                self?.unresponsive.remove(process.id)
            }
        }
    }
}
