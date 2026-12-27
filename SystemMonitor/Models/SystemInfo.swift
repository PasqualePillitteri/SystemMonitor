//
//  SystemInfo.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation

struct SystemInfoData {
    let macModel: String           // Identificatore hardware (es. MacBookAir10,1)
    let macModelName: String       // Nome commerciale (es. MacBook Air (M1, 2020))
    let computerName: String       // Nome personalizzato del Mac
    let osVersion: String
    let hostName: String
    let userName: String
    let uptime: TimeInterval
    let processorInfo: String
    let cpuCores: Int
    let activeCores: Int
    let hasFans: Bool              // Se il Mac ha ventole
    let isAppleSilicon: Bool       // Se è un Mac con chip Apple

    init(
        macModel: String = "Unknown",
        macModelName: String = "Mac",
        computerName: String = "Il mio Mac",
        osVersion: String = "macOS",
        hostName: String = "Mac",
        userName: String = "",
        uptime: TimeInterval = 0,
        processorInfo: String = "Unknown",
        cpuCores: Int = 0,
        activeCores: Int = 0,
        hasFans: Bool = true,
        isAppleSilicon: Bool = false
    ) {
        self.macModel = macModel
        self.macModelName = macModelName
        self.computerName = computerName
        self.osVersion = osVersion
        self.hostName = hostName
        self.userName = userName
        self.uptime = uptime
        self.processorInfo = processorInfo
        self.cpuCores = cpuCores
        self.activeCores = activeCores
        self.hasFans = hasFans
        self.isAppleSilicon = isAppleSilicon
    }

    static var zero: SystemInfoData {
        SystemInfoData()
    }

    var uptimeFormatted: String {
        let days = Int(uptime) / 86400
        let hours = (Int(uptime) % 86400) / 3600
        let minutes = (Int(uptime) % 3600) / 60

        if days > 0 {
            return "\(days)\(tr("g")) \(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    /// Chip del Mac in formato breve
    var chipName: String {
        if isAppleSilicon {
            // "Apple M4 Pro" -> "Apple M4"
            return processorInfo.split(separator: " ").prefix(2).joined(separator: " ")
        }
        return processorInfo
    }
}

// Alias per compatibilità
typealias SystemInfo = SystemInfoData
