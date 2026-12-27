//
//  BluetoothDevice.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

struct BluetoothDevice: Identifiable {
    let id: String                    // Indirizzo MAC o UUID
    let name: String                  // Nome dispositivo
    let deviceType: BluetoothDeviceType
    var isConnected: Bool
    var batteryLevel: Int?            // Livello batteria (0-100, nil se non disponibile)
    var signalStrength: Int?          // RSSI

    var batteryFormatted: String {
        guard let level = batteryLevel else { return "N/D" }
        return "\(level)%"
    }

    var batteryColor: CoreGradientColors {
        guard let level = batteryLevel else { return .gray }
        switch level {
        case 0..<20: return .orange   // Low - accent
        case 20..<50: return .orange  // Medium - accent
        default: return .gray         // Good - neutral
        }
    }

    var batteryIcon: String {
        guard let level = batteryLevel else { return "battery.0" }
        switch level {
        case 0..<10: return "battery.0"
        case 10..<25: return "battery.25"
        case 25..<50: return "battery.50"
        case 50..<75: return "battery.75"
        default: return "battery.100"
        }
    }
}

enum BluetoothDeviceType: String, CaseIterable {
    case headphones = "Cuffie"
    case earbuds = "Auricolari"
    case speaker = "Altoparlante"
    case keyboard = "Tastiera"
    case mouse = "Mouse"
    case trackpad = "Trackpad"
    case gameController = "Controller"
    case phone = "Telefono"
    case tablet = "Tablet"
    case watch = "Orologio"
    case computer = "Computer"
    case other = "Altro"

    var icon: String {
        switch self {
        case .headphones: return "headphones"
        case .earbuds: return "airpodspro"
        case .speaker: return "hifispeaker.fill"
        case .keyboard: return "keyboard.fill"
        case .mouse: return "magicmouse.fill"
        case .trackpad: return "rectangle.and.hand.point.up.left.fill"
        case .gameController: return "gamecontroller.fill"
        case .phone: return "iphone"
        case .tablet: return "ipad"
        case .watch: return "applewatch"
        case .computer: return "laptopcomputer"
        case .other: return "wave.3.right.circle.fill"
        }
    }

    // Method style - All gray
    var gradient: [Color] {
        return [Color(hex: "3a3a3a"), Color(hex: "2a2a2a")]
    }

    // Determina il tipo basandosi sul nome del dispositivo
    static func fromDeviceName(_ name: String) -> BluetoothDeviceType {
        let lowercaseName = name.lowercased()

        if lowercaseName.contains("airpods") {
            return lowercaseName.contains("max") ? .headphones : .earbuds
        }
        if lowercaseName.contains("headphone") || lowercaseName.contains("cuffi") || lowercaseName.contains("beats") {
            return .headphones
        }
        if lowercaseName.contains("earbud") || lowercaseName.contains("auricol") {
            return .earbuds
        }
        if lowercaseName.contains("speaker") || lowercaseName.contains("altoparlante") || lowercaseName.contains("homepod") || lowercaseName.contains("jbl") || lowercaseName.contains("bose") {
            return .speaker
        }
        if lowercaseName.contains("keyboard") || lowercaseName.contains("tastiera") || lowercaseName.contains("magic keyboard") {
            return .keyboard
        }
        if lowercaseName.contains("mouse") || lowercaseName.contains("magic mouse") {
            return .mouse
        }
        if lowercaseName.contains("trackpad") {
            return .trackpad
        }
        if lowercaseName.contains("controller") || lowercaseName.contains("dualshock") || lowercaseName.contains("xbox") || lowercaseName.contains("joy-con") {
            return .gameController
        }
        if lowercaseName.contains("iphone") || lowercaseName.contains("phone") || lowercaseName.contains("telefono") {
            return .phone
        }
        if lowercaseName.contains("ipad") || lowercaseName.contains("tablet") {
            return .tablet
        }
        if lowercaseName.contains("watch") || lowercaseName.contains("orologio") {
            return .watch
        }
        if lowercaseName.contains("mac") || lowercaseName.contains("macbook") || lowercaseName.contains("imac") {
            return .computer
        }

        return .other
    }
}
