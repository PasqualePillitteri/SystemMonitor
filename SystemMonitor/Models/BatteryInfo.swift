//
//  BatteryInfo.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

struct BatteryInfo {
    var percentage: Int              // Percentuale carica (0-100)
    var isCharging: Bool             // Sta caricando
    var isPluggedIn: Bool            // Collegato all'alimentazione
    var timeRemaining: Int?          // Minuti rimanenti (nil se non disponibile)
    var cycleCount: Int?             // Cicli di carica
    var health: Int?                 // Salute batteria in percentuale
    var temperature: Double?         // Temperatura in Celsius
    var maxCapacity: Int?            // Capacita massima attuale (mAh)
    var designCapacity: Int?         // Capacita di design originale (mAh)
    var powerSource: PowerSourceType // Tipo di alimentazione

    var timeRemainingFormatted: String {
        guard let minutes = timeRemaining, minutes > 0 else {
            if isCharging {
                return tr("Calcolo in corso...")
            }
            return isPluggedIn ? tr("Collegato") : "N/D"
        }

        let hours = minutes / 60
        let mins = minutes % 60

        if hours > 0 {
            return "\(hours)h \(mins)m"
        } else {
            return "\(mins) min"
        }
    }

    /// Quanto manca alla carica completa, 0 se collegata o senza batteria: serve all'avviso di batteria scarica
    var depletion: Double {
        isPluggedIn || percentage <= 0 ? 0 : Double(100 - percentage)
    }

    var statusText: String {
        if isCharging {
            return tr("In carica")
        } else if isPluggedIn {
            return tr(percentage >= 100 ? "Carica completa" : "Collegato")
        } else {
            return tr("In uso")
        }
    }

    var statusIcon: String {
        if isCharging {
            return "battery.100.bolt"
        } else if isPluggedIn {
            return "powerplug.fill"
        } else {
            switch percentage {
            case 0..<10: return "battery.0"
            case 10..<25: return "battery.25"
            case 25..<50: return "battery.50"
            case 50..<75: return "battery.75"
            default: return "battery.100"
            }
        }
    }

    var batteryColor: CoreGradientColors {
        if isCharging || isPluggedIn {
            return .gray  // Charging - neutral
        }
        switch percentage {
        case 0..<20: return .orange   // Low - accent
        case 20..<50: return .orange  // Medium - accent
        default: return .gray         // Good - neutral
        }
    }

    var healthStatus: String {
        guard let health = health else { return "N/D" }
        switch health {
        case 80...100: return tr("Normale")
        case 60..<80: return tr("Usata")
        case 0..<60: return tr("Da sostituire")
        default: return "N/D"
        }
    }

    static var zero: BatteryInfo {
        BatteryInfo(
            percentage: 0,
            isCharging: false,
            isPluggedIn: false,
            timeRemaining: nil,
            cycleCount: nil,
            health: nil,
            temperature: nil,
            maxCapacity: nil,
            designCapacity: nil,
            powerSource: .battery
        )
    }

    static var unavailable: BatteryInfo {
        BatteryInfo(
            percentage: -1,
            isCharging: false,
            isPluggedIn: true,
            timeRemaining: nil,
            cycleCount: nil,
            health: nil,
            temperature: nil,
            maxCapacity: nil,
            designCapacity: nil,
            powerSource: .ac
        )
    }
}

enum PowerSourceType: String {
    case battery = "Batteria"
    case ac = "Alimentazione AC"
    case ups = "UPS"
    case unknown = "Sconosciuto"

    var icon: String {
        switch self {
        case .battery: return "battery.100"
        case .ac: return "powerplug.fill"
        case .ups: return "bolt.shield.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

// MARK: - Power Settings

struct PowerSettings {
    var lowPowerMode: Bool                    // Oscura schermo a batteria (pmset lessbright)
    var preventSleepOnAC: Bool                // Impedisci standby con alimentatore
    var diskSleepMode: DiskSleepMode          // Standby dischi rigidi
    var wakeForNetworkAccess: WakeForNetwork  // Attiva per accesso alla rete

    static var defaultSettings: PowerSettings {
        PowerSettings(
            lowPowerMode: true,
            preventSleepOnAC: false,
            diskSleepMode: .whenPossible,
            wakeForNetworkAccess: .onlyOnAC
        )
    }
}

enum DiskSleepMode: String, CaseIterable {
    case never = "never"
    case whenPossible = "whenPossible"

    var displayKey: L10nKey {
        switch self {
        case .never: return .diskSleepNever
        case .whenPossible: return .diskSleepWhenPossible
        }
    }
}

enum WakeForNetwork: String, CaseIterable {
    case never = "never"
    case onlyOnAC = "onlyOnAC"
    case always = "always"

    var displayKey: L10nKey {
        switch self {
        case .never: return .wakeNetworkNever
        case .onlyOnAC: return .wakeNetworkOnlyAC
        case .always: return .wakeNetworkAlways
        }
    }
}
