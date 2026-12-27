//
//  RecentItemsView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

// MARK: - Category Enum

enum RecentCategory: String, CaseIterable {
    case all = "Tutti"
    case apps = "App"
    case documents = "Documenti"
    case images = "Immagini"
    case videos = "Video"
    case audio = "Audio"
    case folders = "Cartelle"
    case servers = "Server"

    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .apps: return "app.fill"
        case .documents: return "doc.fill"
        case .images: return "photo.fill"
        case .videos: return "film.fill"
        case .audio: return "music.note"
        case .folders: return "folder.fill"
        case .servers: return "server.rack"
        }
    }

    var emptyMessage: String {
        switch self {
        case .all: return "Nessun elemento recente"
        case .apps: return "Nessuna app recente"
        case .documents: return "Nessun documento recente"
        case .images: return "Nessuna immagine recente"
        case .videos: return "Nessun video recente"
        case .audio: return "Nessun audio recente"
        case .folders: return "Nessuna cartella recente"
        case .servers: return "Nessun server connesso"
        }
    }
}

// MARK: - Main View

struct RecentItemsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var selectedCategory: RecentCategory = .all
    @State private var allItems: [RecentItem] = []
    @State private var isLoading = true

    private var isDark: Bool {
        themeManager.resolvedColorScheme(for: colorScheme) == .dark
    }

    private var filteredItems: [RecentItem] {
        selectedCategory == .all ? allItems : allItems.filter { $0.category == selectedCategory }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Category Tabs
            CategoryTabsView(selectedCategory: $selectedCategory, isDark: isDark)

            // Content
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(0.8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredItems.isEmpty {
                EmptyStateView(category: selectedCategory, isDark: isDark)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        ForEach(filteredItems) { item in
                            RecentItemRow(item: item, isDark: isDark)
                        }
                    }
                }
            }
        }
        .onAppear {
            loadAllItems()
        }
    }

    private func loadAllItems() {
        isLoading = true

        DispatchQueue.global(qos: .userInitiated).async {
            var items: [RecentItem] = []

            // Load files
            items.append(contentsOf: loadRecentFiles())

            // Load apps
            items.append(contentsOf: loadRecentApps())

            // Load folders
            items.append(contentsOf: loadRecentFolders())

            // Load servers
            items.append(contentsOf: loadMountedServers())

            // Sort by date
            items.sort { $0.modificationDate > $1.modificationDate }

            DispatchQueue.main.async {
                self.allItems = items
                self.isLoading = false
            }
        }
    }

    private func loadRecentFiles() -> [RecentItem] {
        var items: [RecentItem] = []
        let fileManager = FileManager.default
        let homeURL = fileManager.homeDirectoryForCurrentUser

        let folders = [
            homeURL.appendingPathComponent("Desktop"),
            homeURL.appendingPathComponent("Documents"),
            homeURL.appendingPathComponent("Downloads"),
            homeURL.appendingPathComponent("Pictures"),
            homeURL.appendingPathComponent("Movies"),
            homeURL.appendingPathComponent("Music")
        ]

        for folderURL in folders {
            if let enumerator = fileManager.enumerator(
                at: folderURL,
                includingPropertiesForKeys: [.contentModificationDateKey, .isRegularFileKey],
                options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
            ) {
                for case let fileURL as URL in enumerator {
                    do {
                        let resourceValues = try fileURL.resourceValues(forKeys: [.contentModificationDateKey, .isRegularFileKey])

                        guard resourceValues.isRegularFile == true,
                              let modDate = resourceValues.contentModificationDate else { continue }

                        let daysAgo = Calendar.current.dateComponents([.day], from: modDate, to: Date()).day ?? 0
                        if daysAgo <= 14 {
                            let category = categorizeFile(url: fileURL)
                            items.append(RecentItem(
                                url: fileURL,
                                name: fileURL.lastPathComponent,
                                modificationDate: modDate,
                                source: folderURL.lastPathComponent,
                                category: category,
                                itemType: .file
                            ))
                        }
                    } catch {}
                }
            }
        }

        return Array(items.sorted { $0.modificationDate > $1.modificationDate }.prefix(100))
    }

    private func loadRecentApps() -> [RecentItem] {
        var items: [RecentItem] = []
        let fileManager = FileManager.default

        // Get running apps
        let runningApps = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0.bundleURL != nil }

        for app in runningApps.prefix(15) {
            if let bundleURL = app.bundleURL,
               let name = app.localizedName {
                items.append(RecentItem(
                    url: bundleURL,
                    name: name,
                    modificationDate: Date(),
                    source: "In esecuzione",
                    category: .apps,
                    itemType: .app
                ))
            }
        }

        // Get recently used apps from /Applications
        let appsURL = URL(fileURLWithPath: "/Applications")
        if let enumerator = fileManager.enumerator(
            at: appsURL,
            includingPropertiesForKeys: [.contentAccessDateKey],
            options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
        ) {
            var appFiles: [(URL, Date)] = []
            for case let fileURL as URL in enumerator {
                if fileURL.pathExtension == "app" {
                    do {
                        let resourceValues = try fileURL.resourceValues(forKeys: [.contentAccessDateKey])
                        if let accessDate = resourceValues.contentAccessDate {
                            let daysAgo = Calendar.current.dateComponents([.day], from: accessDate, to: Date()).day ?? 0
                            if daysAgo <= 7 {
                                // Check if not already in running apps
                                let alreadyAdded = items.contains { $0.url.standardizedFileURL.path == fileURL.standardizedFileURL.path }
                                if !alreadyAdded {
                                    appFiles.append((fileURL, accessDate))
                                }
                            }
                        }
                    } catch {}
                }
            }

            // Sort by access date and take top 10
            appFiles.sort { $0.1 > $1.1 }
            for (url, date) in appFiles.prefix(10) {
                items.append(RecentItem(
                    url: url,
                    name: url.deletingPathExtension().lastPathComponent,
                    modificationDate: date,
                    source: "Applicazioni",
                    category: .apps,
                    itemType: .app
                ))
            }
        }

        return items
    }

    private func loadRecentFolders() -> [RecentItem] {
        var items: [RecentItem] = []
        let fileManager = FileManager.default
        let homeURL = fileManager.homeDirectoryForCurrentUser

        let searchFolders = [
            homeURL.appendingPathComponent("Desktop"),
            homeURL.appendingPathComponent("Documents"),
            homeURL.appendingPathComponent("Downloads")
        ]

        for folderURL in searchFolders {
            if let enumerator = fileManager.enumerator(
                at: folderURL,
                includingPropertiesForKeys: [.contentModificationDateKey, .isDirectoryKey],
                options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
            ) {
                for case let fileURL as URL in enumerator {
                    do {
                        let resourceValues = try fileURL.resourceValues(forKeys: [.contentModificationDateKey, .isDirectoryKey])

                        guard resourceValues.isDirectory == true,
                              let modDate = resourceValues.contentModificationDate else { continue }

                        let daysAgo = Calendar.current.dateComponents([.day], from: modDate, to: Date()).day ?? 0
                        if daysAgo <= 7 {
                            items.append(RecentItem(
                                url: fileURL,
                                name: fileURL.lastPathComponent,
                                modificationDate: modDate,
                                source: folderURL.lastPathComponent,
                                category: .folders,
                                itemType: .folder
                            ))
                        }
                    } catch {}
                }
            }
        }

        return Array(items.sorted { $0.modificationDate > $1.modificationDate }.prefix(20))
    }

    private func loadMountedServers() -> [RecentItem] {
        var items: [RecentItem] = []
        let fileManager = FileManager.default
        let volumesURL = URL(fileURLWithPath: "/Volumes")

        do {
            let volumes = try fileManager.contentsOfDirectory(at: volumesURL, includingPropertiesForKeys: [.volumeIsRemovableKey, .volumeIsInternalKey, .volumeIsLocalKey, .volumeNameKey])

            for volumeURL in volumes {
                do {
                    let resourceValues = try volumeURL.resourceValues(forKeys: [.volumeIsLocalKey, .volumeNameKey, .volumeIsRemovableKey, .volumeIsInternalKey])

                    // Skip local volumes (the main disk)
                    let isLocal = resourceValues.volumeIsLocal ?? true
                    let isRemovable = resourceValues.volumeIsRemovable ?? false
                    // Molti SSD esterni non risultano "removibili"
                    let isExternal = resourceValues.volumeIsInternal == false
                    let volumeName = resourceValues.volumeName ?? volumeURL.lastPathComponent

                    // Include network volumes and removable drives
                    if !isLocal || isRemovable || isExternal {
                        items.append(RecentItem(
                            url: volumeURL,
                            name: volumeName,
                            modificationDate: Date(),
                            source: isLocal ? "Disco esterno" : "Server di rete",
                            category: .servers,
                            itemType: .server
                        ))
                    }
                } catch {}
            }
        } catch {}

        return items
    }

    private func categorizeFile(url: URL) -> RecentCategory {
        let ext = url.pathExtension.lowercased()

        // Documents
        let documentExtensions = ["pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt", "rtf", "pages", "numbers", "key", "odt", "ods", "odp", "csv", "md"]
        if documentExtensions.contains(ext) {
            return .documents
        }

        // Images
        let imageExtensions = ["jpg", "jpeg", "png", "gif", "heic", "heif", "webp", "tiff", "tif", "bmp", "raw", "cr2", "nef", "svg", "ico", "psd", "ai"]
        if imageExtensions.contains(ext) {
            return .images
        }

        // Videos
        let videoExtensions = ["mp4", "mov", "avi", "mkv", "wmv", "flv", "webm", "m4v", "mpeg", "mpg", "3gp"]
        if videoExtensions.contains(ext) {
            return .videos
        }

        // Audio
        let audioExtensions = ["mp3", "wav", "m4a", "aac", "flac", "ogg", "wma", "aiff", "alac"]
        if audioExtensions.contains(ext) {
            return .audio
        }

        return .documents
    }
}

// MARK: - Category Tabs

struct CategoryTabsView: View {
    @Binding var selectedCategory: RecentCategory
    let isDark: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(RecentCategory.allCases, id: \.self) { category in
                    CategoryTab(
                        category: category,
                        isSelected: selectedCategory == category,
                        isDark: isDark
                    ) {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

struct CategoryTab: View {
    let category: RecentCategory
    let isSelected: Bool
    let isDark: Bool
    let action: () -> Void

    @State private var isHovered = false
    @ObservedObject private var themeManager = ThemeManager.shared

    private let accentBlue = Color(hex: "0099e5")
    private let textPrimary = Color(hex: "E4E4E4")

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: category.icon)
                    .font(.system(size: 10, weight: .medium))

                Text(tr(category.rawValue))
                    .font(.geist(10, weight: .medium))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected
                        ? accentBlue
                        : (isDark ? Color(hex: "2a2a2a") : Color(hex: "e8e8e8"))
                    )
            )
            .foregroundColor(isSelected
                ? .white
                : (isDark ? textPrimary.opacity(0.7) : Color(hex: "5a5a5a"))
            )
            .scaleEffect(isHovered && !isSelected ? 1.03 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.2, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    let category: RecentCategory
    let isDark: Bool

    private let textPrimary = Color(hex: "E4E4E4")

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 40, weight: .light))
                .foregroundColor(isDark ? textPrimary.opacity(0.3) : Color(hex: "6b7280"))

            Text(tr(category.emptyMessage))
                .font(.geist(14, weight: .medium))
                .foregroundColor(isDark ? textPrimary.opacity(0.65) : Color(hex: "4b5563"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Recent Item Model

enum RecentItemType {
    case file
    case app
    case folder
    case server
}

struct RecentItem: Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let modificationDate: Date
    let source: String
    let category: RecentCategory
    let itemType: RecentItemType

    var icon: String {
        switch itemType {
        case .app:
            return "app.fill"
        case .folder:
            return "folder.fill"
        case .server:
            return "server.rack"
        case .file:
            let ext = url.pathExtension.lowercased()
            switch ext {
            case "pdf": return "doc.fill"
            case "doc", "docx": return "doc.text.fill"
            case "xls", "xlsx": return "tablecells.fill"
            case "ppt", "pptx": return "slider.horizontal.below.rectangle"
            case "txt", "rtf", "md": return "doc.plaintext.fill"
            case "jpg", "jpeg", "png", "gif", "heic", "webp", "tiff", "bmp", "raw", "psd": return "photo.fill"
            case "mp4", "mov", "avi", "mkv", "webm": return "film.fill"
            case "mp3", "wav", "m4a", "aac", "flac": return "music.note"
            case "zip", "rar", "7z", "tar", "gz": return "archivebox.fill"
            case "dmg": return "externaldrive.fill"
            case "swift", "js", "ts", "py", "java", "c", "cpp", "h", "css", "html": return "chevron.left.forwardslash.chevron.right"
            case "json", "xml": return "curlybraces"
            default: return "doc.fill"
            }
        }
    }

    var iconColor: Color {
        switch category {
        case .apps: return Color(hex: "0099e5")
        case .documents: return Color(hex: "f59e0b")
        case .images: return Color(hex: "10b981")
        case .videos: return Color(hex: "ef4444")
        case .audio: return Color(hex: "8b5cf6")
        case .folders: return Color(hex: "6366f1")
        case .servers: return Color(hex: "06b6d4")
        case .all: return Color(hex: "6b7280")
        }
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: LocalizationManager.shared.currentLanguage.rawValue)
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: modificationDate, relativeTo: Date())
    }

    var sourceIcon: String {
        switch source {
        case "Desktop": return "menubar.dock.rectangle"
        case "Documents": return "folder.fill"
        case "Downloads": return "arrow.down.circle.fill"
        case "Pictures": return "photo.on.rectangle"
        case "Movies": return "film"
        case "Music": return "music.note.house"
        case "Applicazioni": return "square.grid.2x2"
        case "In esecuzione": return "play.circle.fill"
        case "Server di rete": return "network"
        case "Disco esterno": return "externaldrive.fill"
        default: return "folder.fill"
        }
    }
}

// MARK: - Recent Item Row

struct RecentItemRow: View {
    let item: RecentItem
    let isDark: Bool
    @State private var isHovered = false
    @State private var appIcon: NSImage? = nil
    @ObservedObject private var themeManager = ThemeManager.shared

    private let textPrimary = Color(hex: "E4E4E4")

    var body: some View {
        Button(action: {
            NSWorkspace.shared.open(item.url)
        }) {
            HStack(spacing: 12) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(item.iconColor.opacity(isDark ? 0.2 : 0.15))
                        .frame(width: 36, height: 36)

                    if item.itemType == .app, let appIcon = appIcon {
                        Image(nsImage: appIcon)
                            .resizable()
                            .frame(width: 24, height: 24)
                    } else {
                        Image(systemName: item.icon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(item.iconColor)
                    }
                }

                // Info
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.geist(12, weight: .semibold))
                        .foregroundColor(isDark ? textPrimary : Color(hex: "111111"))
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        // Source
                        HStack(spacing: 3) {
                            Image(systemName: item.sourceIcon)
                                .font(.system(size: 9))
                            Text(tr(item.source))
                                .font(.geist(10, weight: .medium))
                        }
                        .foregroundColor(isDark ? textPrimary.opacity(0.6) : Color(hex: "6b7280"))

                        Text("•")
                            .font(.geist(9))
                            .foregroundColor(isDark ? textPrimary.opacity(0.3) : Color(hex: "d0d0d0"))

                        // Time ago
                        Text(item.timeAgo)
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(item.iconColor.opacity(0.9))
                    }
                }

                Spacer()

                // Action button
                Button(action: {
                    if item.itemType == .folder || item.itemType == .server {
                        NSWorkspace.shared.open(item.url)
                    } else {
                        NSWorkspace.shared.selectFile(item.url.path, inFileViewerRootedAtPath: item.url.deletingLastPathComponent().path)
                    }
                }) {
                    Image(systemName: item.itemType == .folder || item.itemType == .server ? "arrow.right.circle" : "folder")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isDark ? textPrimary.opacity(0.6) : Color(hex: "6b7280"))
                        .padding(6)
                        .background(
                            Circle()
                                .fill(isDark ? Color(hex: "2a2a2a") : Color(hex: "f0f0f0"))
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isDark
                        ? Color(hex: "1a1a1a").opacity(isHovered ? 1 : 0.85)
                        : Color.white.opacity(isHovered ? 0.98 : 0.9)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isDark ? Color(hex: "2a2a2a") : Color(hex: "d0d0d0"), lineWidth: 1)
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(themeManager.reduceAnimations ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
        .onAppear {
            if item.itemType == .app {
                loadAppIcon()
            }
        }
    }

    private func loadAppIcon() {
        DispatchQueue.global(qos: .userInitiated).async {
            let icon = NSWorkspace.shared.icon(forFile: item.url.path)
            icon.size = NSSize(width: 24, height: 24)
            DispatchQueue.main.async {
                self.appIcon = icon
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        RecentItemsView()
            .padding()
    }
    .frame(width: 420, height: 500)
}
