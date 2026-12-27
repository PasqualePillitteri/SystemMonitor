//
//  ProcessControl.swift
//  SystemMonitor
//

import Foundation

enum ProcessControl {
    static func info(of pid: Int32) -> proc_bsdinfo? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.stride)
        return proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size ? info : nil
    }

    static func startTime(_ info: proc_bsdinfo) -> TimeInterval {
        TimeInterval(info.pbi_start_tvsec) + TimeInterval(info.pbi_start_tvusec) / 1_000_000
    }

    static func executablePath(of pid: Int32) -> String {
        var buffer = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))
        return proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 ? String(cString: buffer) : ""
    }

    static func isRunning(pid: Int32, start: TimeInterval) -> Bool {
        guard let info = info(of: pid), info.pbi_status != UInt32(SZOMB) else { return false }
        return abs(startTime(info) - start) < 0.001
    }

    /// Il PID può essere stato riassegnato: si invia il segnale solo se l'ora di avvio coincide
    @discardableResult
    static func terminate(pid: Int32, start: TimeInterval, force: Bool) -> Bool {
        guard pid > 1, isRunning(pid: pid, start: start) else { return false }
        return kill(pid, force ? SIGKILL : SIGTERM) == 0
    }
}
