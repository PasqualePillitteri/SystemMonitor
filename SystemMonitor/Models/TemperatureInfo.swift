//
//  TemperatureInfo.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

struct TemperatureInfo {
    let cpuTemperature: Double
    let gpuTemperature: Double
    let fanSpeed: Int
    let fanCount: Int
    let hasFans: Bool  // Se il Mac ha ventole
    let isEstimated: Bool

    init(
        cpuTemperature: Double = 40,
        gpuTemperature: Double = 35,
        fanSpeed: Int = 0,
        fanCount: Int = 0,
        hasFans: Bool = true,
        isEstimated: Bool = false
    ) {
        self.cpuTemperature = cpuTemperature
        self.gpuTemperature = gpuTemperature
        self.fanSpeed = fanSpeed
        self.fanCount = fanCount
        self.hasFans = hasFans
        self.isEstimated = isEstimated
    }

    var cpuTempFormatted: String {
        (isEstimated ? "~" : "") + PreferencesManager.shared.formatTemperature(cpuTemperature)
    }

    var gpuTempFormatted: String {
        (isEstimated ? "~" : "") + PreferencesManager.shared.formatTemperature(gpuTemperature)
    }

    var fanSpeedFormatted: String {
        "\(fanSpeed) RPM"
    }

    var cpuStatus: String {
        if cpuTemperature > 80 {
            return "Alta"
        } else if cpuTemperature > 60 {
            return "Moderata"
        } else {
            return "Normale"
        }
    }

    var cpuTempStatus: String {
        cpuStatus
    }

    var cpuTempColor: Color {
        if cpuTemperature > 80 {
            return Color(hex: "0099e5")
        } else if cpuTemperature > 60 {
            return Color(hex: "0099e5")
        } else {
            return Color(hex: "E4E4E4")
        }
    }

    var gpuTempColor: Color {
        if gpuTemperature > 75 {
            return Color(hex: "0099e5")
        } else if gpuTemperature > 55 {
            return Color(hex: "0099e5")
        } else {
            return Color(hex: "E4E4E4")
        }
    }
}
