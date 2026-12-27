//
//  MemoryUsage.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import Foundation

struct MemoryUsage {
    var totalMemory: UInt64      // Total physical memory in bytes
    var usedMemory: UInt64       // Used memory in bytes
    var freeMemory: UInt64       // Free memory in bytes
    var activeMemory: UInt64     // Active memory in bytes
    var inactiveMemory: UInt64   // Inactive memory in bytes
    var wiredMemory: UInt64      // Wired memory in bytes
    var compressedMemory: UInt64 // Compressed memory in bytes
    var cachedMemory: UInt64     // Cached/purgeable memory in bytes

    var usedPercentage: Double {
        guard totalMemory > 0 else { return 0 }
        return Double(usedMemory) / Double(totalMemory) * 100
    }

    var freePercentage: Double {
        guard totalMemory > 0 else { return 0 }
        return Double(freeMemory) / Double(totalMemory) * 100
    }

    // Formatted strings for display
    var totalFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(totalMemory), countStyle: .memory)
    }

    var usedFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(usedMemory), countStyle: .memory)
    }

    var freeFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(freeMemory), countStyle: .memory)
    }

    var activeFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(activeMemory), countStyle: .memory)
    }

    var inactiveFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(inactiveMemory), countStyle: .memory)
    }

    var wiredFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(wiredMemory), countStyle: .memory)
    }

    var compressedFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(compressedMemory), countStyle: .memory)
    }

    var cachedFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(cachedMemory), countStyle: .memory)
    }

    static var zero: MemoryUsage {
        MemoryUsage(
            totalMemory: 0,
            usedMemory: 0,
            freeMemory: 0,
            activeMemory: 0,
            inactiveMemory: 0,
            wiredMemory: 0,
            compressedMemory: 0,
            cachedMemory: 0
        )
    }
}

struct MemoryBreakdown: Identifiable {
    var id: String { name }
    let name: String
    let value: UInt64
    let percentage: Double
    let color: CoreGradientColors

    var formattedValue: String {
        ByteCountFormatter.string(fromByteCount: Int64(value), countStyle: .memory)
    }
}
