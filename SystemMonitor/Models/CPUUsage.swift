//
//  CPUUsage.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import Foundation

struct CPUUsage: Identifiable {
    let id = UUID()
    var totalUsage: Double
    var userUsage: Double
    var systemUsage: Double
    var idleUsage: Double
    var coreUsages: [CoreUsage]

    static var zero: CPUUsage {
        CPUUsage(
            totalUsage: 0,
            userUsage: 0,
            systemUsage: 0,
            idleUsage: 100,
            coreUsages: []
        )
    }
}

struct CoreUsage: Identifiable {
    let id: Int
    var usage: Double

    var color: CoreGradientColors {
        if usage > 80 {
            return .orange  // Critical - orange accent
        } else if usage > 50 {
            return .orange  // Warning - orange accent
        } else {
            return .gray    // Normal - gray
        }
    }
}

enum CoreGradientColors {
    case gray
    case orange

    // Method style - Only gray and orange
    var colors: [String] {
        switch self {
        case .gray:
            return ["3a3a3a", "2a2a2a"]
        case .orange:
            return ["0099e5", "0099e5"]
        }
    }
}
