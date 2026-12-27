//
//  ProcessView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

struct ProcessView: View {
    let statsService: SystemStatsService
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var processes: [ProcessItem] = []
    @State private var sortBy: ProcessSortOption = .cpu
    @State private var isLoading = true
    @State private var isSelectionMode = false
    @State private var selectedPIDs: Set<Int> = []
    @State private var showMultipleQuitConfirm = false
    @State private var pendingQuit: ProcessItem?

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header con conteggio
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                            .frame(width: 26, height: 26)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(isDark ? Color(hex: "3a3a3a") : Color(hex: "e0e0e0"), lineWidth: 1)
                            )

                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color(hex: "0099e5"))
                    }

                    Text(LocalizationManager.shared.string(.activeProcesses))
                        .font(.geist(12, weight: .semibold))
                        .foregroundColor(.primary)
                }

                Spacer()

                // Bottone Chiudi Selezionate (visibile solo se ci sono selezioni)
                if isSelectionMode && !selectedPIDs.isEmpty {
                    Button(action: {
                        showMultipleQuitConfirm = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 10))
                            Text(LocalizationManager.shared.string(.closeSelected))
                                .font(.geist(9, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(hex: "e53935"))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }

                // Contatore selezione o conteggio app
                if isSelectionMode && !selectedPIDs.isEmpty {
                    Text(LocalizationManager.shared.string(.selectedCount(selectedPIDs.count)))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(Color(hex: "0099e5"))
                } else {
                    Text(LocalizationManager.shared.string(.processCount(processes.count)))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))
                }

                // Bottone Seleziona Tutte (visibile solo in modalità selezione)
                if isSelectionMode {
                    Button(action: {
                        selectAllExceptFinder()
                    }) {
                        Text(LocalizationManager.shared.string(.selectAll))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(Color(hex: "0099e5"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(hex: "0099e5").opacity(isDark ? 0.15 : 0.1))
                            )
                    }
                    .buttonStyle(.plain)
                }

                // Toggle Seleziona/Fine
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isSelectionMode.toggle()
                        if !isSelectionMode {
                            selectedPIDs.removeAll()
                        }
                    }
                }) {
                    Text(isSelectionMode
                        ? LocalizationManager.shared.string(.exitSelectMode)
                        : LocalizationManager.shared.string(.selectMode))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isSelectionMode ? Color(hex: "0099e5") : .secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(isSelectionMode
                                    ? Color(hex: "0099e5").opacity(isDark ? 0.2 : 0.15)
                                    : (isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05)))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(isSelectionMode ? Color(hex: "0099e5").opacity(0.5) : Color.clear, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }

            // Sort options - Tab style
            HStack(spacing: 6) {
                ForEach(ProcessSortOption.allCases, id: \.self) { option in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            sortBy = option
                            sortProcesses()
                        }
                    }) {
                        Text(option.localizedName)
                            .font(.geist(10, weight: sortBy == option ? .semibold : .medium))
                            .foregroundColor(sortBy == option
                                ? (isDark ? .white : Color(hex: "111111"))
                                : .secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(sortBy == option
                                        ? Color(hex: "0099e5").opacity(isDark ? 0.3 : 0.2)
                                        : (isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05)))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(sortBy == option
                                        ? Color(hex: "0099e5").opacity(0.5)
                                        : Color.clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
            }

            // Lista processi
            if isLoading && processes.isEmpty {
                VStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text(LocalizationManager.shared.string(.loading))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
            } else if processes.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 24))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text(LocalizationManager.shared.string(.noProcesses))
                        .font(.geist(11, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                VStack(spacing: 8) {
                    // Header colonne
                    HStack(spacing: 8) {
                        Text(LocalizationManager.shared.string(.name))
                            .font(.geist(9, weight: .semibold))
                            .foregroundColor(.secondary.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 36)

                        Text("CPU")
                            .font(.geist(9, weight: .semibold))
                            .foregroundColor(.secondary.opacity(0.6))
                            .frame(width: 40, alignment: .trailing)

                        Text("RAM")
                            .font(.geist(9, weight: .semibold))
                            .foregroundColor(.secondary.opacity(0.6))
                            .frame(width: 40, alignment: .trailing)

                        Spacer()
                            .frame(width: 22)
                    }
                    .padding(.horizontal, 8)

                    // Lista app
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 6) {
                            ForEach(processes) { process in
                                ProcessRowView(
                                    process: process,
                                    isDark: isDark,
                                    isSelectionMode: isSelectionMode,
                                    isSelected: selectedPIDs.contains(process.pid),
                                    onForceQuit: {
                                        pendingQuit = process
                                    },
                                    onToggleSelection: {
                                        if selectedPIDs.contains(process.pid) {
                                            selectedPIDs.remove(process.pid)
                                        } else {
                                            selectedPIDs.insert(process.pid)
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
                .frame(maxHeight: 320)
            }
        }
        .padding(12)
        .glassBackground(cornerRadius: 12)
        .task {
            // Un Timer creato nel body verrebbe azzerato a ogni ridisegno
            while !Task.isCancelled {
                if statsService.isActive { loadProcesses() }
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
        // Sta sul contenitore: la riga può sparire o spostarsi durante l'aggiornamento
        .alert(LocalizationManager.shared.string(.forceQuitConfirm), isPresented: Binding(
            get: { pendingQuit != nil },
            set: { if !$0 { pendingQuit = nil } }
        ), presenting: pendingQuit) { process in
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
            Button(LocalizationManager.shared.string(.forceQuit), role: .destructive) {
                forceQuit([process])
            }
        } message: { process in
            Text(LocalizationManager.shared.string(.forceQuitMessage(process.name)))
        }
        .alert(LocalizationManager.shared.string(.forceQuitMultipleConfirm), isPresented: $showMultipleQuitConfirm) {
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
            Button(LocalizationManager.shared.string(.forceQuit), role: .destructive) {
                forceQuit(processes.filter { selectedPIDs.contains($0.pid) })
                selectedPIDs.removeAll()
                isSelectionMode = false
            }
        } message: {
            Text(LocalizationManager.shared.string(.forceQuitMultipleMessage(selectedPIDs.count)))
        }
    }

    private func loadProcesses() {
        DispatchQueue.global(qos: .userInitiated).async {
            let newProcesses = getTopProcesses()
            DispatchQueue.main.async {
                self.processes = newProcesses
                self.sortProcesses()
                self.selectedPIDs.formIntersection(newProcesses.map(\.pid))
                self.isLoading = false
            }
        }
    }

    private func sortProcesses() {
        switch sortBy {
        case .cpu:
            processes.sort { $0.cpuUsage > $1.cpuUsage }
        case .memory:
            processes.sort { $0.memoryUsage > $1.memoryUsage }
        case .name:
            processes.sort { $0.name.lowercased() < $1.name.lowercased() }
        }
    }

    private func getTopProcesses() -> [ProcessItem] {
        // Ottieni tutti i dati CPU/RAM in una sola chiamata
        let allStats = getAllProcessStats()

        // Ottieni le app in esecuzione dal workspace
        let runningApps = NSWorkspace.shared.runningApplications

        // Filtra solo le app regolari (non di sistema)
        let userApps = runningApps.filter { app in
            app.activationPolicy == .regular &&
            app.processIdentifier > 0 &&
            app != NSRunningApplication.current &&
            app.localizedName != nil &&
            !app.localizedName!.isEmpty
        }

        // Crea gli item con i dati
        var items: [ProcessItem] = []

        for app in userApps {
            let pid = Int(app.processIdentifier)
            let name = app.localizedName ?? "Unknown"
            let icon = app.icon

            // Ottieni CPU e memoria dai dati pre-caricati
            let stats = allStats[pid] ?? (0.0, 0.0)

            items.append(ProcessItem(
                app: app,
                name: name,
                cpuUsage: stats.0,
                memoryUsage: stats.1,
                icon: icon,
                bundleIdentifier: app.bundleIdentifier
            ))
        }

        return items
    }

    private func getAllProcessStats() -> [Int: (Double, Double)] {
        var result: [Int: (Double, Double)] = [:]

        let task = Process()
        let pipe = Pipe()

        task.executableURL = URL(fileURLWithPath: "/bin/ps")
        // Usa formato esplicito per evitare problemi di locale
        task.arguments = ["-axo", "pid=,pcpu=,pmem="]
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice

        do {
            try task.run()

            // IMPORTANTE: leggere i dati PRIMA di waitUntilExit per evitare deadlock
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            task.waitUntilExit()

            guard let output = String(data: data, encoding: .utf8) else { return result }

            let lines = output.components(separatedBy: "\n")

            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard !trimmed.isEmpty else { continue }

                let components = trimmed.split(separator: " ", omittingEmptySubsequences: true)
                guard components.count >= 3 else { continue }

                if let pid = Int(components[0]) {
                    // Gestisce sia punto che virgola come separatore decimale
                    let cpuStr = String(components[1]).replacingOccurrences(of: ",", with: ".")
                    let memStr = String(components[2]).replacingOccurrences(of: ",", with: ".")
                    let cpu = Double(cpuStr) ?? 0
                    let mem = Double(memStr) ?? 0
                    result[pid] = (cpu, mem)
                }
            }
        } catch {
            print("Errore ps: \(error)")
        }

        return result
    }

    private func selectAllExceptFinder() {
        // Seleziona tutti i processi tranne Finder
        let pidsToSelect = processes
            .filter { $0.bundleIdentifier != "com.apple.finder" }
            .map { $0.pid }

        withAnimation(.easeInOut(duration: 0.2)) {
            selectedPIDs = Set(pidsToSelect)
        }
    }

    // NSRunningApplication e non il PID: un PID può essere stato riassegnato a un altro processo
    private func forceQuit(_ items: [ProcessItem]) {
        items.forEach { $0.app.forceTerminate() }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.loadProcesses()
        }
    }
}

struct ProcessItem: Identifiable {
    let app: NSRunningApplication
    let name: String
    let cpuUsage: Double
    let memoryUsage: Double
    var icon: NSImage?
    var bundleIdentifier: String?

    var pid: Int { Int(app.processIdentifier) }
    var id: Int { pid }
}

enum ProcessSortOption: String, CaseIterable {
    case cpu
    case memory
    case name

    var localizedName: String {
        switch self {
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .name: return LocalizationManager.shared.string(.name)
        }
    }
}

struct ProcessRowView: View {
    let process: ProcessItem
    let isDark: Bool
    let isSelectionMode: Bool
    let isSelected: Bool
    let onForceQuit: () -> Void
    let onToggleSelection: () -> Void
    @State private var isHovered = false

    // Colore uniforme: azzurro se utilizzo > 5%, grigio altrimenti
    private let accentColor = Color(hex: "0099e5")

    private var normalColor: Color {
        isDark ? Color(hex: "E4E4E4").opacity(0.7) : Color(hex: "6b7280")
    }

    var body: some View {
        HStack(spacing: 8) {
            // Checkbox selezione (visibile solo in modalità selezione)
            if isSelectionMode {
                Button(action: onToggleSelection) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 16))
                        .foregroundColor(isSelected ? Color(hex: "0099e5") : .secondary.opacity(0.5))
                }
                .buttonStyle(.plain)
            }

            // Icona app
            if let icon = process.icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        .frame(width: 24, height: 24)

                    Image(systemName: "app.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }

            // Nome app
            Text(process.name)
                .font(.geist(10, weight: .medium))
                .foregroundColor(.primary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            // CPU - azzurro se > 5%, grigio altrimenti
            Text(String(format: "%.1f%%", process.cpuUsage))
                .font(.geist(9, weight: .semibold))
                .foregroundColor(process.cpuUsage > 5 ? accentColor : normalColor)
                .frame(width: 40, alignment: .trailing)

            // RAM - azzurro se > 5%, grigio altrimenti
            Text(String(format: "%.1f%%", process.memoryUsage))
                .font(.geist(9, weight: .semibold))
                .foregroundColor(process.memoryUsage > 5 ? accentColor : normalColor)
                .frame(width: 40, alignment: .trailing)

            // Pulsante chiusura forzata (nascosto in modalità selezione)
            if !isSelectionMode {
                Button(action: onForceQuit) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(isHovered ? Color(hex: "0099e5") : .secondary.opacity(0.4))
                }
                .buttonStyle(.plain)
                .opacity(isHovered ? 1 : 0.5)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isSelected
                    ? Color(hex: "0099e5").opacity(isDark ? 0.15 : 0.1)
                    : (isHovered
                        ? (isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                        : (isDark ? Color.white.opacity(0.03) : Color.black.opacity(0.03))))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(isSelected ? Color(hex: "0099e5").opacity(0.4) : Color.clear, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if isSelectionMode {
                onToggleSelection()
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        ProcessView(statsService: SystemStatsService())
            .padding()
    }
    .frame(width: 400)
}
