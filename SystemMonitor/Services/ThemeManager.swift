//
//  ThemeManager.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

// MARK: - App Theme Enum

enum AppTheme: String, CaseIterable, Identifiable {
    case system = "Auto"
    case light = "Chiaro"
    case dark = "Scuro"

    var id: String { rawValue }

    var localizedName: String {
        switch self {
        case .system: return LocalizationManager.shared.string(.autoTheme)
        case .light: return LocalizationManager.shared.string(.lightTheme)
        case .dark: return LocalizationManager.shared.string(.darkTheme)
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Theme Manager

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "appTheme")
            applyAppearance()
        }
    }

    @Published var reduceAnimations: Bool {
        didSet {
            UserDefaults.standard.set(reduceAnimations, forKey: "reduceAnimations")
        }
    }

    private init() {
        let savedTheme = UserDefaults.standard.string(forKey: "appTheme") ?? AppTheme.system.rawValue
        self.currentTheme = AppTheme(rawValue: savedTheme) ?? .system
        self.reduceAnimations = UserDefaults.standard.bool(forKey: "reduceAnimations")
        applyAppearance()
    }

    // MARK: - Color Scheme Resolution

    func resolvedColorScheme(for systemScheme: ColorScheme) -> ColorScheme {
        switch currentTheme {
        case .system:
            return systemScheme
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }

    /// preferredColorScheme(nil) non sempre ripristina il tema di sistema: serve anche l'appearance dell'app
    private func applyAppearance() {
        let name: NSAppearance.Name?
        switch currentTheme {
        case .system: name = nil
        case .light: name = .aqua
        case .dark: name = .darkAqua
        }
        NSApplication.shared.appearance = name.flatMap(NSAppearance.init(named:))
    }
}
