//
//  TopProcessMonitor.swift
//  SystemMonitor
//

import AppKit

struct TopProcess: Identifiable {
    let id: String
    let name: String
    /// Presente se la riga somma tutti i processi di un'app
    let app: NSRunningApplication?
    let pid: Int32
    let start: TimeInterval
    let cpu: Double
    let memory: UInt64
    let canClose: Bool

    var isRunning: Bool {
        app.map { !$0.isTerminated } ?? ProcessControl.isRunning(pid: pid, start: start)
    }

    func close(force: Bool) {
        if let app {
            _ = force ? app.forceTerminate() : app.terminate()
        } else {
            ProcessControl.terminate(pid: pid, start: start, force: force)
        }
    }
}

/// Non è thread-safe: va usato da una sola coda
final class TopProcessMonitor {
    struct Entry: Equatable {
        let pid: Int32
        let user: uid_t
        let seconds: Double
        let memory: UInt64
        let command: String
    }

    private var previous: [Int32: Entry] = [:]
    private var previousDate: TimeInterval = 0

    func getProcesses(apps: [NSRunningApplication]) -> [TopProcess] {
        // Senza una lettura recente non c'è nulla da confrontare
        if ProcessInfo.processInfo.systemUptime - previousDate > 15 {
            remember(readEntries())
            Thread.sleep(forTimeInterval: 1)
        }

        let entries = readEntries()
        let elapsed = max(0.1, ProcessInfo.processInfo.systemUptime - previousDate)

        var appsByPath: [String: NSRunningApplication] = [:]
        for app in apps where app.processIdentifier > 0 {
            guard let path = AISessionOrigin.appPath(in: ProcessControl.executablePath(of: app.processIdentifier)) else { continue }
            // Gli helper hanno lo stesso percorso: conta l'app visibile
            if appsByPath[path] == nil || app.activationPolicy == .regular { appsByPath[path] = app }
        }

        var groups: [String: [TopProcess]] = [:]
        for entry in entries {
            let isOwn = entry.user == getuid()
            let info = isOwn ? ProcessControl.info(of: entry.pid) : nil
            let start = info.map(ProcessControl.startTime) ?? 0
            let fullPath = isOwn ? ProcessControl.executablePath(of: entry.pid) : ""
            let path = fullPath.isEmpty ? entry.command : fullPath

            var cpu = 0.0
            if let before = previous[entry.pid], before.command == entry.command, entry.seconds > before.seconds {
                cpu = (entry.seconds - before.seconds) / elapsed * 100
            }

            let appPath = AISessionOrigin.appPath(in: path)
            let app = appPath.flatMap { appsByPath[$0] }
            let id = app != nil ? appPath! : "\(entry.pid)-\(start)"
            groups[id, default: []].append(TopProcess(
                id: id, name: app?.localizedName ?? Self.displayName(entry.command),
                app: app, pid: entry.pid, start: start, cpu: cpu,
                memory: (isOwn ? footprint(of: entry.pid) : nil) ?? entry.memory,
                canClose: app.map(Self.canClose) ?? (info != nil && Self.canClose(path: path, pid: entry.pid))
            ))
        }
        remember(entries)

        return groups.values.map { members in
            let first = members[0]
            return TopProcess(
                id: first.id, name: first.name, app: first.app, pid: first.pid, start: first.start,
                cpu: members.reduce(0) { $0 + $1.cpu }, memory: members.reduce(0) { $0 + $1.memory },
                canClose: first.canClose
            )
        }
    }

    private func remember(_ entries: [Entry]) {
        previous = Dictionary(entries.map { ($0.pid, $0) }, uniquingKeysWith: { first, _ in first })
        previousDate = ProcessInfo.processInfo.systemUptime
    }

    // MARK: - Cosa si può chiudere

    private static func canClose(_ app: NSRunningApplication) -> Bool {
        guard app != .current, app.bundleIdentifier != "com.apple.finder" else { return false }
        // Le app Apple stanno in /System ma si chiudono come le altre
        if app.activationPolicy == .regular { return true }
        return canClose(path: ProcessControl.executablePath(of: app.processIdentifier), pid: app.processIdentifier)
    }

    static func canClose(path: String, pid: Int32) -> Bool {
        guard pid > 1, pid != getpid(), path.hasPrefix("/") else { return false }
        return !["/System/", "/usr/libexec/", "/usr/sbin/", "/sbin/", "/Library/Apple/"].contains(where: path.hasPrefix)
    }

    // MARK: - Lettura

    /// ps vede anche i processi di root, che libproc non descrive
    private func readEntries() -> [Entry] {
        guard let output = CommandRunner.output(of: "/bin/ps", ["-axo", "pid=,uid=,time=,rss=,comm="]) else { return [] }
        return output.split(separator: "\n").compactMap { Self.parse(String($0)) }
    }

    static func parse(_ line: String) -> Entry? {
        let fields = line.split(separator: " ", maxSplits: 4, omittingEmptySubsequences: true)
        guard fields.count == 5, let pid = Int32(fields[0]), let user = uid_t(fields[1]),
              let seconds = seconds(from: String(fields[2])), let kilobytes = UInt64(fields[3]) else { return nil }
        let command = fields[4].trimmingCharacters(in: .whitespaces)
        // ps stesso comparirebbe tra i processi
        guard command != "/bin/ps" else { return nil }
        return Entry(pid: pid, user: user, seconds: seconds, memory: kilobytes * 1024, command: command)
    }

    /// Da "[[giorni-]ore:]minuti:secondi"; il separatore decimale dipende dalla lingua
    static func seconds(from time: String) -> Double? {
        let parts = time.replacingOccurrences(of: ",", with: ".").split(separator: "-")
        guard let clock = parts.last, let days = parts.count > 1 ? Double(parts[0]) : 0 else { return nil }
        var total = 0.0
        for part in clock.split(separator: ":") {
            guard let value = Double(part) else { return nil }
            total = total * 60 + value
        }
        return days * 86400 + total
    }

    private static func displayName(_ command: String) -> String {
        let name = (command as NSString).lastPathComponent
        // Le shell di login iniziano con un trattino
        for prefix in ["-", "com.apple."] where name.hasPrefix(prefix) { return String(name.dropFirst(prefix.count)) }
        return name
    }

    /// Lo stesso valore mostrato da Monitoraggio Attività
    private func footprint(of pid: Int32) -> UInt64? {
        var info = rusage_info_v2()
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V2, $0) }
        }
        return status == 0 ? info.ri_phys_footprint : nil
    }
}
