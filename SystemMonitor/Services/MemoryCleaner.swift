//
//  MemoryCleaner.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation

enum CleanResult {
    case success(Int) // MB liberati
    case cancelled
    case failed(String)
}

/// Libera la cache del disco con il comando Apple `purge`, che richiede la password di amministratore
class MemoryCleaner {

    /// `completion` viene chiamata sul main thread
    func cleanMemory(completion: @escaping (CleanResult) -> Void) {
        let prompt = tr("System Monitor vuole liberare la memoria inattiva.")

        DispatchQueue.global(qos: .userInitiated).async {
            let result = Self.purge(prompt: prompt)
            DispatchQueue.main.async { completion(result) }
        }
    }

    // NSAppleScript va usato solo sul main thread, dove bloccherebbe l'app fino alla fine: meglio osascript
    private static func purge(prompt: String) -> CleanResult {
        let memoryMonitor = MemoryMonitor()
        let freeBefore = memoryMonitor.freeMegabytes

        guard let result = CommandRunner.run("/usr/bin/osascript", [
            "-e", "on run argv",
            "-e", "do shell script \"/usr/sbin/purge\" with prompt (item 1 of argv) with administrator privileges",
            "-e", "end run",
            prompt
        ], includeErrors: true) else {
            return .failed(tr("Impossibile eseguire lo script"))
        }

        guard result.status == 0 else {
            // -128 = annullato dall'utente; il testo dell'errore è localizzato
            if result.output.contains("(-128)") { return .cancelled }
            // osascript antepone "riga:colonna: execution error: "
            let message = (result.output.components(separatedBy: "execution error: ").last ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return .failed(message.isEmpty ? tr("Errore sconosciuto") : message)
        }

        // Attendi che il sistema si stabilizzi
        Thread.sleep(forTimeInterval: 0.5)
        return .success(max(0, memoryMonitor.freeMegabytes - freeBefore))
    }
}
