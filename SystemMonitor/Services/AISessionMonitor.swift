//
//  AISessionMonitor.swift
//  SystemMonitor
//

import Foundation

enum AITool: String, CaseIterable {
    case claude, codex, gemini, agy, grok, opencode, aider, cursor, copilot, qwen, amp, crush

    var displayName: String {
        switch self {
        case .claude: return "Claude Code"
        case .codex: return "Codex"
        case .gemini: return "Gemini"
        case .agy: return "Antigravity"
        case .grok: return "Grok"
        case .opencode: return "OpenCode"
        case .aider: return "Aider"
        case .cursor: return "Cursor"
        case .copilot: return "Copilot"
        case .qwen: return "Qwen"
        case .amp: return "Amp"
        case .crush: return "Crush"
        }
    }

    private var executable: String { self == .cursor ? "cursor-agent" : rawValue }

    private var package: String? {
        switch self {
        case .claude: return "/@anthropic-ai/claude-code/"
        case .codex: return "/@openai/codex/"
        case .gemini: return "/@google/gemini-cli/"
        case .opencode: return "/opencode-ai/"
        case .copilot: return "/@github/copilot/"
        case .qwen: return "/@qwen-code/"
        case .amp: return "/@sourcegraph/amp/"
        default: return nil
        }
    }

    // Server e servizi: usano lo stesso eseguibile ma non sono sessioni
    private static let serviceCommands: Set<String> = ["mcp", "mcp-server", "app-server", "daemon", "serve", "server"]
    private static let interpreters = ["node", "bun", "deno", "python", "Python"]

    /// Riconosce lo strumento dalla riga di comando; il confronto distingue le maiuscole, così "Claude" (app desktop) resta fuori
    static func detect(arguments: [String]) -> AITool? {
        guard let first = arguments.first else { return nil }
        var command = first
        var rest = arguments.dropFirst()

        if interpreters.contains(where: { name(of: first).hasPrefix($0) }) {
            guard let script = rest.firstIndex(where: { !$0.hasPrefix("-") }) else { return nil }
            command = rest[script]
            rest = rest[(script + 1)...]
        }

        let commandName = name(of: command)
        guard let tool = allCases.first(where: { tool in
            commandName == tool.executable || tool.package.map(command.contains) == true
        }) else { return nil }

        if let subcommand = rest.first, serviceCommands.contains(subcommand) { return nil }
        return tool
    }

    private static func name(of path: String) -> String {
        let name = (path as NSString).lastPathComponent
        let ext = (name as NSString).pathExtension
        return ["js", "mjs", "cjs", "py"].contains(ext) ? (name as NSString).deletingPathExtension : name
    }
}

struct AISession: Identifiable {
    let id: String
    let tool: AITool
    let pid: Int32
    let directory: String?
    let startDate: Date
    let inTerminal: Bool
    let memory: UInt64
    /// nil finché non ci sono due letture ravvicinate
    let cpu: Double?
    let isWorking: Bool?

    var projectName: String {
        guard let directory, directory != "/" else { return "—" }
        return directory == NSHomeDirectory() ? "~" : (directory as NSString).lastPathComponent
    }

    var durationFormatted: String {
        let minutes = max(0, Int(Date().timeIntervalSince(startDate))) / 60
        if minutes >= 1440 { return "\(minutes / 1440)\(tr("g")) \(minutes % 1440 / 60)h" }
        return minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
    }
}

/// Non è thread-safe: va usato da una sola coda
final class AISessionMonitor {

    private struct ProcessEntry {
        let pid: Int32
        let parent: Int32
        let start: TimeInterval
        let hasTerminal: Bool
        var key: String { "\(pid)-\(start)" }
    }

    // Misurato: ferma fino all'1%, al lavoro di solito oltre il 2,5%
    private static let workingThreshold = 2.0
    private static let workingHold: TimeInterval = 10

    private var toolCache: [String: AITool?] = [:]
    private var previousTicks: [String: UInt64] = [:]
    private var previousDate: TimeInterval = 0
    private var lastBusy: [String: TimeInterval] = [:]

    private let nanosecondsPerTick: Double = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return info.denom > 0 ? Double(info.numer) / Double(info.denom) : 1
    }()

    func getSessions() -> [AISession] {
        let processes = listProcesses()
        let byPid = Dictionary(processes.map { ($0.pid, $0) }, uniquingKeysWith: { first, _ in first })
        let children = Dictionary(grouping: processes, by: \.parent)
        let tools = classify(processes)

        let now = ProcessInfo.processInfo.systemUptime
        let elapsed = now - previousDate
        // Dopo una pausa la media non direbbe nulla sullo stato attuale
        let canCompare = elapsed > 0.5 && elapsed < 15

        var ticks: [String: UInt64] = [:]
        var sessions: [AISession] = []

        for process in processes {
            guard let tool = tools[process.pid], !hasAncestor(of: tool, process, byPid, tools) else { continue }

            var memory: UInt64 = 0
            var busyTicks: UInt64 = 0
            for member in family(of: process, children) {
                guard let usage = usage(of: member.pid) else { continue }
                memory += usage.memory
                ticks[member.key] = usage.ticks
                if let before = previousTicks[member.key], usage.ticks > before { busyTicks += usage.ticks - before }
            }

            let cpu = canCompare && previousTicks[process.key] != nil
                ? Double(busyTicks) * nanosecondsPerTick / 1_000_000_000 / elapsed * 100 : nil
            if let cpu, cpu >= Self.workingThreshold { lastBusy[process.key] = now }

            sessions.append(AISession(
                id: process.key, tool: tool, pid: process.pid,
                directory: currentDirectory(of: process.pid),
                startDate: Date(timeIntervalSince1970: process.start),
                inTerminal: process.hasTerminal, memory: memory, cpu: cpu,
                isWorking: cpu.map { _ in now - (lastBusy[process.key] ?? -.infinity) < Self.workingHold }
            ))
        }

        previousTicks = ticks
        previousDate = now
        let alive = Set(sessions.map(\.id))
        lastBusy = lastBusy.filter { alive.contains($0.key) }

        // Ordine stabile: per stato le righe salterebbero di continuo
        let order = Dictionary(uniqueKeysWithValues: AITool.allCases.enumerated().map { ($1, $0) })
        return sessions.sorted { (order[$0.tool]!, $1.startDate) < (order[$1.tool]!, $0.startDate) }
    }

    // MARK: - Albero dei processi

    private func classify(_ processes: [ProcessEntry]) -> [Int32: AITool] {
        let now = Date().timeIntervalSince1970
        var cache: [String: AITool?] = [:]
        var result: [Int32: AITool] = [:]
        for process in processes {
            let tool: AITool?
            if let cached = toolCache[process.key] {
                tool = cached
            } else {
                tool = AITool.detect(arguments: arguments(of: process.pid))
            }
            // Un processo appena nato può ancora cambiare comando con exec
            if now - process.start > 5 { cache[process.key] = .some(tool) }
            if let tool { result[process.pid] = tool }
        }
        toolCache = cache
        return result
    }

    private func hasAncestor(of tool: AITool, _ process: ProcessEntry,
                             _ byPid: [Int32: ProcessEntry], _ tools: [Int32: AITool]) -> Bool {
        var parent = process.parent
        for _ in 0..<32 {
            guard parent > 1, let entry = byPid[parent] else { return false }
            if tools[parent] == tool { return true }
            parent = entry.parent
        }
        return false
    }

    private func family(of root: ProcessEntry, _ children: [Int32: [ProcessEntry]]) -> [ProcessEntry] {
        var seen: Set<Int32> = [root.pid]
        var result = [root]
        var index = 0
        while index < result.count {
            for child in children[result[index].pid] ?? [] where seen.insert(child.pid).inserted { result.append(child) }
            index += 1
        }
        return result
    }

    // MARK: - libproc e sysctl

    private func listProcesses() -> [ProcessEntry] {
        let capacity = Int(proc_listallpids(nil, 0)) + 64
        var pids = [Int32](repeating: 0, count: capacity)
        let count = Int(proc_listallpids(&pids, Int32(capacity * MemoryLayout<Int32>.stride)))
        let user = getuid()

        return pids.prefix(max(0, count)).compactMap { pid in
            var info = proc_bsdinfo()
            let size = Int32(MemoryLayout<proc_bsdinfo>.stride)
            guard pid > 0, proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size, info.pbi_uid == user else { return nil }
            return ProcessEntry(
                pid: pid, parent: Int32(bitPattern: info.pbi_ppid),
                start: TimeInterval(info.pbi_start_tvsec) + TimeInterval(info.pbi_start_tvusec) / 1_000_000,
                hasTerminal: info.e_tdev != UInt32.max
            )
        }
    }

    private func usage(of pid: Int32) -> (ticks: UInt64, memory: UInt64)? {
        var info = proc_taskinfo()
        let size = Int32(MemoryLayout<proc_taskinfo>.stride)
        guard proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &info, size) == size else { return nil }
        return (info.pti_total_user + info.pti_total_system, info.pti_resident_size)
    }

    private func currentDirectory(of pid: Int32) -> String? {
        var info = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.stride)
        guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &info, size) == size else { return nil }
        let path = withUnsafeBytes(of: &info.pvi_cdir.vip_path) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        return path.isEmpty ? nil : path
    }

    /// KERN_PROCARGS2: argc, percorso dell'eseguibile, zeri di riempimento, argomenti
    private func arguments(of pid: Int32) -> [String] {
        var mib: [Int32] = [CTL_KERN, KERN_PROCARGS2, pid]
        var size = 0
        guard sysctl(&mib, 3, nil, &size, nil, 0) == 0, size > 4 else { return [] }
        var buffer = [UInt8](repeating: 0, count: size)
        guard sysctl(&mib, 3, &buffer, &size, nil, 0) == 0, size > 4 else { return [] }

        let count = Int(buffer.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) })
        var index = 4
        while index < size, buffer[index] != 0 { index += 1 }
        while index < size, buffer[index] == 0 { index += 1 }

        // I primi bastano a riconoscere lo strumento
        var result: [String] = []
        while index < size, result.count < min(count, 8) {
            let end = buffer[index..<size].firstIndex(of: 0) ?? size
            result.append(String(decoding: buffer[index..<end], as: UTF8.self))
            index = end + 1
        }
        return result
    }
}
