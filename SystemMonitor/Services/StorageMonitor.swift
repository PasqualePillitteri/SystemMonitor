//
//  StorageMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

class StorageMonitor {

    /// Capacità del volume, senza categorie
    func getVolumeInfo() -> StorageInfo? {
        let usersURL = FileManager.default.homeDirectoryForCurrentUser.deletingLastPathComponent()

        guard let values = try? usersURL.resourceValues(forKeys: [
            .volumeNameKey,
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey
        ]) else { return nil }

        let total = UInt64(max(0, values.volumeTotalCapacity ?? 0))
        // "Important usage" conta anche lo spazio liberabile, ma su alcuni volumi vale 0
        let important = UInt64(max(0, values.volumeAvailableCapacityForImportantUsage ?? 0))
        let available = important > 0 ? important : UInt64(max(0, values.volumeAvailableCapacity ?? 0))

        return StorageInfo(
            volumeName: values.volumeName ?? "Macintosh HD",
            totalSpace: total,
            availableSpace: available,
            usedSpace: total > available ? total - available : 0,
            categories: []
        )
    }

    /// Scansione ricorsiva delle cartelle per categoria: operazione lenta
    func measureFolders() -> [StorageCategoryType: UInt64] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return [
            // Dentro i pacchetti utente (es. libreria Foto) non si entra: chiederebbe altri permessi
            .documents: directorySize(home + "/Documents", includePackages: false),
            .images: directorySize(home + "/Pictures", includePackages: false),
            .movies: directorySize(home + "/Movies", includePackages: false),
            .audio: directorySize(home + "/Music", includePackages: false),
            // Le app sono pacchetti: senza entrarci risulterebbero vuote
            .applications: directorySize("/Applications", includePackages: true)
        ]
    }

    static func categories(from sizes: [StorageCategoryType: UInt64], usedSpace: UInt64) -> [StorageCategory] {
        guard !sizes.isEmpty else { return [] }

        var all = sizes
        let accounted = sizes.values.reduce(0, +)
        all[.other] = usedSpace > accounted ? usedSpace - accounted : 0

        return all
            .filter { $0.value > 0 }
            .map { StorageCategory(name: $0.key.rawValue, size: $0.value, icon: $0.key.icon, color: $0.key.color) }
            .sorted { $0.size > $1.size }
    }

    // fts è molto più rapido dell'enumeratore di FileManager su alberi così grandi
    private func directorySize(_ path: String, includePackages: Bool) -> UInt64 {
        guard let root = strdup(path) else { return 0 }
        defer { free(root) }

        var paths: [UnsafeMutablePointer<CChar>?] = [root, nil]
        guard let stream = fts_open(&paths, FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV, nil) else { return 0 }
        defer { fts_close(stream) }

        var total: UInt64 = 0
        while let entry = fts_read(stream) {
            let info = Int32(entry.pointee.fts_info)
            guard info == FTS_D || info == FTS_F, let stat = entry.pointee.fts_statp else { continue }

            if info == FTS_F {
                total += UInt64(max(0, stat.pointee.st_blocks)) * 512
            } else if entry.pointee.fts_level > 0, shouldSkip(entry, flags: stat.pointee.st_flags, includePackages: includePackages) {
                fts_set(stream, entry, FTS_SKIP)
            }
        }
        return total
    }

    private func shouldSkip(_ directory: UnsafeMutablePointer<FTSENT>, flags: UInt32, includePackages: Bool) -> Bool {
        // Cartelle iCloud non scaricate: leggerle ne avvierebbe il download
        if flags & UInt32(SF_DATALESS) != 0 { return true }
        if includePackages { return false }

        let path = String(cString: directory.pointee.fts_path)
        let name = (path as NSString).lastPathComponent
        if name.hasPrefix(".") { return true }
        guard name.contains(".") else { return false }

        return autoreleasepool {
            (try? URL(fileURLWithPath: path).resourceValues(forKeys: [.isPackageKey]).isPackage) == true
        }
    }
}
