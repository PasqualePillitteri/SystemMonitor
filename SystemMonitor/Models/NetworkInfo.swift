//
//  NetworkInfo.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

struct NetworkInfo {
    var isConnected: Bool
    var networkName: String?         // SSID della rete Wi-Fi
    var interfaceName: String        // Nome interfaccia (es. "en0")
    var localIPAddress: String?      // Indirizzo IP locale
    var uploadSpeed: Double          // Bytes per secondo
    var downloadSpeed: Double        // Bytes per secondo
    var signalStrength: Int?         // Potenza segnale (0-100 o RSSI)
    var networkType: NetworkType

    var uploadSpeedFormatted: String {
        formatSpeed(uploadSpeed)
    }

    var downloadSpeedFormatted: String {
        formatSpeed(downloadSpeed)
    }

    private func formatSpeed(_ bytesPerSecond: Double) -> String {
        if bytesPerSecond < 1024 {
            return String(format: "%.0f B/s", bytesPerSecond)
        } else if bytesPerSecond < 1024 * 1024 {
            return String(format: "%.1f KB/s", bytesPerSecond / 1024)
        } else {
            return String(format: "%.2f MB/s", bytesPerSecond / (1024 * 1024))
        }
    }

    var signalStrengthFormatted: String {
        guard let strength = signalStrength else { return "N/D" }
        if strength > 0 {
            // Percentuale
            return "\(strength)%"
        } else {
            // RSSI (negativo)
            return "\(strength) dBm"
        }
    }

    var signalBars: Int {
        guard let strength = signalStrength else { return 0 }
        // Se è RSSI (negativo), converti in barre
        if strength < 0 {
            // RSSI tipico: -30 (ottimo) a -90 (pessimo)
            if strength >= -50 { return 4 }
            else if strength >= -60 { return 3 }
            else if strength >= -70 { return 2 }
            else if strength >= -80 { return 1 }
            else { return 0 }
        } else {
            // Percentuale
            if strength >= 75 { return 4 }
            else if strength >= 50 { return 3 }
            else if strength >= 25 { return 2 }
            else if strength > 0 { return 1 }
            else { return 0 }
        }
    }

    var statusColor: Color {
        if !isConnected {
            return Color(hex: "0099e5")
        }
        let bars = signalBars
        switch bars {
        case 4: return Color(hex: "E4E4E4")
        case 3: return Color(hex: "E4E4E4")
        case 2: return Color(hex: "0099e5")
        case 1: return Color(hex: "0099e5")
        default: return Color(hex: "0099e5")
        }
    }

    static var disconnected: NetworkInfo {
        NetworkInfo(
            isConnected: false,
            networkName: nil,
            interfaceName: "en0",
            localIPAddress: nil,
            uploadSpeed: 0,
            downloadSpeed: 0,
            signalStrength: nil,
            networkType: .none
        )
    }

    static var zero: NetworkInfo {
        NetworkInfo(
            isConnected: false,
            networkName: nil,
            interfaceName: "en0",
            localIPAddress: nil,
            uploadSpeed: 0,
            downloadSpeed: 0,
            signalStrength: nil,
            networkType: .wifi
        )
    }
}

enum NetworkType: String {
    case wifi = "Wi-Fi"
    case ethernet = "Ethernet"
    case cellular = "Cellulare"
    case none = "Disconnesso"

    var icon: String {
        switch self {
        case .wifi: return "wifi"
        case .ethernet: return "cable.connector"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .none: return "wifi.slash"
        }
    }

    var gradient: [Color] {
        switch self {
        case .wifi: return [Color(hex: "E4E4E4"), Color(hex: "3a3a3a")]
        case .ethernet: return [Color(hex: "3a3a3a"), Color(hex: "E4E4E4")]
        case .cellular: return [Color(hex: "0099e5"), Color(hex: "0099e5")]
        case .none: return [Color(hex: "636363"), Color(hex: "a2a2a2")]
        }
    }
}

// Contatori cumulativi (a 32 bit) di un'interfaccia
struct NetworkStats {
    var interfaceName: String
    var bytesReceived: UInt32
    var bytesSent: UInt32
    var timestamp: Date
}
