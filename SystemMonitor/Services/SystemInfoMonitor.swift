//
//  SystemInfoMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SystemConfiguration

class SystemInfoMonitor {

    /// Tempo dall'avvio, standby compreso (ProcessInfo.systemUptime lo esclude)
    static var uptime: TimeInterval {
        TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000
    }

    func getSystemInfo() -> SystemInfoData {
        let model = getMacModel()
        let processorInfo = getProcessorInfo()
        let isAppleSilicon = checkIsAppleSilicon(processorInfo)

        return SystemInfoData(
            macModel: model,
            macModelName: getModelName(for: model),
            computerName: getComputerName(),
            osVersion: getOSVersion(),
            hostName: getHostName(),
            userName: NSFullUserName(),
            uptime: Self.uptime,
            processorInfo: processorInfo,
            cpuCores: ProcessInfo.processInfo.processorCount,
            activeCores: ProcessInfo.processInfo.activeProcessorCount,
            hasFans: hasFans(model: model),
            isAppleSilicon: isAppleSilicon
        )
    }

    /// Ottiene il nome del computer impostato dall'utente (Preferenze di Sistema > Condivisione)
    private func getComputerName() -> String {
        if let name = SCDynamicStoreCopyComputerName(nil, nil) as String? {
            return name
        }
        // Fallback: prova Host.current()
        return Host.current().localizedName ?? "Mac"
    }

    // ProcessInfo.hostName può bloccarsi per secondi sulla risoluzione DNS
    private func getHostName() -> String {
        var name = [CChar](repeating: 0, count: Int(MAXHOSTNAMELEN) + 1)
        guard gethostname(&name, name.count - 1) == 0 else { return "Mac" }
        return String(cString: name)
    }

    private func getMacModel() -> String {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        var model = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.model", &model, &size, nil, 0)
        return String(cString: model)
    }

    private func getOSVersion() -> String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }

    private func getProcessorInfo() -> String {
        var size = 0
        sysctlbyname("machdep.cpu.brand_string", nil, &size, nil, 0)
        var brand = [CChar](repeating: 0, count: size)
        sysctlbyname("machdep.cpu.brand_string", &brand, &size, nil, 0)
        return String(cString: brand)
            .replacingOccurrences(of: "(R)", with: "")
            .replacingOccurrences(of: "(TM)", with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    private func checkIsAppleSilicon(_ processorInfo: String) -> Bool {
        return processorInfo.contains("Apple")
    }

    /// Mappa l'identificatore hardware al nome commerciale del Mac
    private func getModelName(for identifier: String) -> String {
        let modelMap: [String: String] = [
            // MacBook Air - Apple Silicon
            "Mac16,12": "MacBook Air (13\", M4, 2025)",
            "Mac16,13": "MacBook Air (15\", M4, 2025)",
            "Mac15,12": "MacBook Air (13\", M3, 2024)",
            "Mac15,13": "MacBook Air (15\", M3, 2024)",
            "Mac14,15": "MacBook Air (15\", M2, 2023)",
            "Mac14,2": "MacBook Air (M2, 2022)",
            "MacBookAir10,1": "MacBook Air (M1, 2020)",

            // MacBook Pro - Apple Silicon
            "Mac16,1": "MacBook Pro (14\", M4, 2024)",
            "Mac16,6": "MacBook Pro (14\", M4 Max, 2024)",
            "Mac16,7": "MacBook Pro (16\", M4 Pro, 2024)",
            "Mac16,8": "MacBook Pro (14\", M4 Pro, 2024)",
            "Mac16,5": "MacBook Pro (16\", M4 Max, 2024)",
            "Mac15,3": "MacBook Pro (14\", M3, 2023)",
            "Mac15,6": "MacBook Pro (14\", M3 Pro, 2023)",
            "Mac15,8": "MacBook Pro (14\", M3 Max, 2023)",
            "Mac15,7": "MacBook Pro (16\", M3 Pro, 2023)",
            "Mac15,9": "MacBook Pro (16\", M3 Max, 2023)",
            "Mac15,10": "MacBook Pro (14\", M3 Max, 2023)",
            "Mac15,11": "MacBook Pro (16\", M3 Max, 2023)",
            "Mac14,5": "MacBook Pro (14\", M2 Max, 2023)",
            "Mac14,6": "MacBook Pro (16\", M2 Max, 2023)",
            "Mac14,9": "MacBook Pro (14\", M2 Pro, 2023)",
            "Mac14,10": "MacBook Pro (16\", M2 Pro, 2023)",
            "Mac14,7": "MacBook Pro (13\", M2, 2022)",
            "MacBookPro18,3": "MacBook Pro (14\", M1 Pro, 2021)",
            "MacBookPro18,4": "MacBook Pro (14\", M1 Max, 2021)",
            "MacBookPro18,1": "MacBook Pro (16\", M1 Pro, 2021)",
            "MacBookPro18,2": "MacBook Pro (16\", M1 Max, 2021)",
            "MacBookPro17,1": "MacBook Pro (13\", M1, 2020)",

            // Mac mini - Apple Silicon
            "Mac16,10": "Mac mini (M4, 2024)",
            "Mac16,11": "Mac mini (M4 Pro, 2024)",
            "Mac14,3": "Mac mini (M2, 2023)",
            "Mac14,12": "Mac mini (M2 Pro, 2023)",
            "Macmini9,1": "Mac mini (M1, 2020)",

            // Mac Studio
            "Mac16,9": "Mac Studio (M4 Max, 2025)",
            "Mac15,14": "Mac Studio (M3 Ultra, 2025)",
            "Mac14,13": "Mac Studio (M2 Max, 2023)",
            "Mac14,14": "Mac Studio (M2 Ultra, 2023)",
            "Mac13,1": "Mac Studio (M1 Max, 2022)",
            "Mac13,2": "Mac Studio (M1 Ultra, 2022)",

            // Mac Pro
            "Mac14,8": "Mac Pro (M2 Ultra, 2023)",

            // iMac - Apple Silicon
            "Mac16,2": "iMac (24\", M4, 2024)",
            "Mac16,3": "iMac (24\", M4, 2024)",
            "Mac15,4": "iMac (24\", M3, 2023)",
            "Mac15,5": "iMac (24\", M3, 2023)",
            "iMac21,1": "iMac (24\", M1, 2021)",
            "iMac21,2": "iMac (24\", M1, 2021)"
        ]

        if let name = modelMap[identifier] {
            return name
        }

        // Prova a costruire un nome generico dall'identificatore
        if identifier.hasPrefix("MacBookAir") {
            return "MacBook Air"
        } else if identifier.hasPrefix("MacBookPro") {
            return "MacBook Pro"
        } else if identifier.hasPrefix("Macmini") || identifier.hasPrefix("Mac") && identifier.contains("mini") {
            return "Mac mini"
        } else if identifier.hasPrefix("iMac") {
            return "iMac"
        } else if identifier.hasPrefix("MacPro") {
            return "Mac Pro"
        }

        return "Mac"
    }

    /// Determina se il Mac ha ventole
    private func hasFans(model: String) -> Bool {
        // I MacBook Air con Apple Silicon non hanno ventole
        let fanlessModels = [
            "MacBookAir10,1",  // MacBook Air M1
            "Mac14,2",         // MacBook Air M2
            "Mac14,15",        // MacBook Air 15" M2
            "Mac15,12",        // MacBook Air 13" M3
            "Mac15,13",        // MacBook Air 15" M3
            "Mac16,12",        // MacBook Air 13" M4
            "Mac16,13"         // MacBook Air 15" M4
        ]

        return !fanlessModels.contains(model)
    }
}
