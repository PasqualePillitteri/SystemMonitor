//
//  NoSleepController.swift
//  SystemMonitor
//

import Foundation

/// Impedisce lo standby anche a coperchio chiuso; la disattivazione automatica gira fuori dall'app
final class NoSleepController: ObservableObject {
    static let shared = NoSleepController()
    static let batteryLimit = 15

    @Published private(set) var isActive = false
    /// nil senza limite di tempo
    @Published private(set) var endDate: Date?
    @Published private(set) var isChanging = false

    private static let stateFile = "/var/run/systemmonitor-nosleep"

    func refresh() {
        DispatchQueue.global(qos: .userInitiated).async {
            // La riga "SleepDisabled" compare solo dopo il primo utilizzo
            let line = CommandRunner.output(of: "/usr/bin/pmset", ["-g"])?
                .split(separator: "\n").first { $0.contains("SleepDisabled") }
            let active = line?.split(whereSeparator: \.isWhitespace).last == "1"
            let end = (try? String(contentsOfFile: Self.stateFile, encoding: .utf8)).flatMap(Self.endDate)
            DispatchQueue.main.async {
                self.isActive = active
                self.endDate = active ? end : nil
            }
        }
    }

    /// Senza durata resta attivo finché non lo si disattiva o la batteria è scarica
    func activate(for duration: TimeInterval?) {
        let end = duration.map { Int(Date().addingTimeInterval($0).timeIntervalSince1970) } ?? 0
        runAsAdministrator(Self.activationScript(end: end, token: UUID().uuidString))
    }

    func deactivate() {
        runAsAdministrator("rm -f \(Self.stateFile); /usr/bin/pmset -a disablesleep 0")
    }

    static func endDate(fromState state: String) -> Date? {
        guard let end = state.split(separator: " ").first.flatMap({ TimeInterval($0) }), end > 0 else { return nil }
        return Date(timeIntervalSince1970: end)
    }

    /// Una sola password: il controllo in background nasce già con i permessi per riattivare lo standby.
    /// Il token ferma i controlli delle attivazioni precedenti
    static func activationScript(end: Int, token: String, pmset: String = "/usr/bin/pmset",
                                 file: String = stateFile, interval: Int = 30) -> String {
        """
        umask 022
        echo '\(end) \(token)' > '\(file)'
        '\(pmset)' -a disablesleep 1 || { rm -f '\(file)'; exit 1; }
        (
        while sleep \(interval); do
          [ "$(cat '\(file)' 2>/dev/null)" = '\(end) \(token)' ] || exit 0
          [ \(end) -gt 0 ] && [ "$(date +%s)" -ge \(end) ] && break
          power=$('\(pmset)' -g batt)
          case "$power" in *"'Battery Power'"*)
            level=$(echo "$power" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')
            [ "${level:-100}" -le \(batteryLimit) ] && break ;;
          esac
        done
        rm -f '\(file)'
        '\(pmset)' -a disablesleep 0
        ) </dev/null >/dev/null 2>&1 &
        """
    }

    static func appleScriptLiteral(_ text: String) -> String {
        "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }

    private func runAsAdministrator(_ script: String) {
        guard !isChanging else { return }
        isChanging = true
        // La richiesta di password può restare aperta a lungo
        DispatchQueue.global(qos: .userInitiated).async {
            _ = CommandRunner.run("/usr/bin/osascript", [
                "-e", "do shell script \(Self.appleScriptLiteral(script)) with administrator privileges"
            ])
            DispatchQueue.main.async {
                self.isChanging = false
                self.refresh()
            }
        }
    }
}
