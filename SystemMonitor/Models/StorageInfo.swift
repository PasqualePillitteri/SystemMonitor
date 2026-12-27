//
//  StorageInfo.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

struct StorageInfo {
    var volumeName: String           // Nome volume (es. "Macintosh HD")
    var totalSpace: UInt64           // Spazio totale in bytes
    var availableSpace: UInt64       // Spazio disponibile in bytes
    var usedSpace: UInt64            // Spazio usato in bytes
    var categories: [StorageCategory] // Breakdown per categoria

    var usedPercentage: Double {
        guard totalSpace > 0 else { return 0 }
        return Double(usedSpace) / Double(totalSpace) * 100
    }

    var availablePercentage: Double {
        guard totalSpace > 0 else { return 0 }
        return Double(availableSpace) / Double(totalSpace) * 100
    }

    var totalFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(totalSpace), countStyle: .file)
    }

    var availableFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(availableSpace), countStyle: .file)
    }

    var usedFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(usedSpace), countStyle: .file)
    }

    var healthStatus: DiskHealthStatus {
        let availablePercent = availablePercentage
        if availablePercent < 10 {
            return .critical
        } else if availablePercent < 20 {
            return .warning
        } else {
            return .good
        }
    }

    var diskType: String {
        // I Mac moderni usano tutti SSD (APFS)
        "SSD (APFS)"
    }

    static var zero: StorageInfo {
        StorageInfo(
            volumeName: "Macintosh HD",
            totalSpace: 0,
            availableSpace: 0,
            usedSpace: 0,
            categories: []
        )
    }
}

struct StorageCategory: Identifiable {
    var id: String { name }
    let name: String
    let size: UInt64
    let icon: String
    let color: Color

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
    }

    func percentage(of total: UInt64) -> Double {
        guard total > 0 else { return 0 }
        return Double(size) / Double(total) * 100
    }
}

enum StorageCategoryType: String, CaseIterable {
    case documents = "Documenti"
    case applications = "Applicazioni"
    case images = "Immagini"
    case movies = "Filmati"
    case audio = "Audio"
    case other = "Altro"

    var icon: String {
        switch self {
        case .documents: return "doc.fill"
        case .applications: return "app.fill"
        case .images: return "photo.fill"
        case .movies: return "film.fill"
        case .audio: return "music.note"
        case .other: return "folder.fill"
        }
    }

    var color: Color {
        switch self {
        case .documents: return Color(hex: "E4E4E4")
        case .applications: return Color(hex: "0099e5")
        case .images: return Color(hex: "F2C94C")
        case .movies: return Color(hex: "E4E4E4")
        case .audio: return Color(hex: "0099e5")
        case .other: return Color(hex: "a8a8a8")
        }
    }

    var searchPaths: [String] {
        switch self {
        case .documents: return ["Documents"]
        case .applications: return ["Applications", "/Applications"]
        case .images: return ["Pictures"]
        case .movies: return ["Movies"]
        case .audio: return ["Music"]
        case .other: return []
        }
    }
}

enum DiskHealthStatus {
    case good
    case warning
    case critical

    var text: String {
        switch self {
        case .good: return "Buono"
        case .warning: return "Attenzione"
        case .critical: return "Critico"
        }
    }

    var icon: String {
        switch self {
        case .good: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .good: return Color(hex: "E4E4E4")
        case .warning: return Color(hex: "0099e5")
        case .critical: return Color(hex: "0099e5")
        }
    }
}
