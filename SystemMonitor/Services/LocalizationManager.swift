//
//  LocalizationManager.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SwiftUI

// MARK: - Supported Languages

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case italian = "it"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case portuguese = "pt"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .italian: return "Italiano"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .portuguese: return "Português"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇬🇧"
        case .italian: return "🇮🇹"
        case .spanish: return "🇪🇸"
        case .french: return "🇫🇷"
        case .german: return "🇩🇪"
        case .portuguese: return "🇵🇹"
        }
    }
}

// MARK: - Localization Manager

class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "appLanguage")
        }
    }

    private init() {
        // Check if user has saved a language preference
        if let savedLanguage = UserDefaults.standard.string(forKey: "appLanguage"),
           let language = AppLanguage(rawValue: savedLanguage) {
            self.currentLanguage = language
        } else {
            // Detect system language
            self.currentLanguage = LocalizationManager.detectSystemLanguage()
        }
    }

    /// Detects the system language and returns a supported AppLanguage
    /// Falls back to English if system language is not supported
    static func detectSystemLanguage() -> AppLanguage {
        // Get the preferred language from system
        guard let preferredLanguage = Locale.preferredLanguages.first else {
            return .english
        }

        // Extract language code (e.g., "en" from "en-US")
        let languageCode = String(preferredLanguage.prefix(2)).lowercased()

        // Check if we support this language
        if let language = AppLanguage(rawValue: languageCode) {
            return language
        }

        // Fallback to English
        return .english
    }

    /// Get localized string for current language
    func string(_ key: L10nKey) -> String {
        return key.localized(for: currentLanguage)
    }

    /// Reset to system language
    func resetToSystemLanguage() {
        currentLanguage = LocalizationManager.detectSystemLanguage()
    }
}

// MARK: - Localization Keys

enum L10nKey {
    // MARK: - Navigation/Tabs
    case overview
    case cpu
    case memory
    case storage
    case battery
    case network
    case bluetooth
    case systemInfo
    case processes
    case temperature

    // MARK: - General UI
    case systemMonitor
    case live
    case preferences
    case close

    // MARK: - Status
    case highLoad
    case moderate
    case optimal
    case updatedEvery(String)
    case customSoftware

    // MARK: - Overview
    case free
    case freeSpace
    case charging
    case notConnected
    case noDevice
    case devicesConnected(Int)
    case systemIdle
    case silent

    // MARK: - CPU View
    case cpuUsage
    case cores(Int)
    case user
    case system
    case idle
    case activityHistory

    // MARK: - Memory View
    case memoryTitle
    case used
    case cached
    case memoryPressure
    case freeRAM
    case freeing
    case freedMB(Int)
    case cacheOptimized
    case operationCancelled
    case errorMessage(String)
    case freeInactiveCache

    // MARK: - Battery View
    case acPower
    case noBatteryMessage
    case batteryTitle
    case powerSource
    case timeToCharge
    case timeRemaining
    case status
    case details
    case chargeLevel
    case batteryHealth
    case cycles
    case health
    case capacity

    // MARK: - Network View
    case networkSpeed
    case download
    case upload
    case connectionDetails
    case type
    case interface
    case localIP
    case networkName
    case connected
    case disconnected

    // MARK: - Bluetooth View
    case active
    case disabled
    case noDevices
    case bluetoothDisabled
    case noBluetoothDevices
    case enableBluetooth
    case connectedDevices
    case deviceConnected

    // MARK: - Storage View
    case available
    case diskUsage
    case total
    case usedSpace
    case freeSpaceLabel
    case state

    // MARK: - System Info View
    case processor
    case model
    case totalCores
    case activeCores
    case systemTitle
    case userLabel
    case uptime
    case totalRAM

    // MARK: - Process View
    case activeProcesses
    case processCount(Int)
    case name
    case loading
    case noProcesses
    case forceQuitConfirm
    case forceQuit
    case forceQuitMessage(String)
    case selectMode
    case exitSelectMode
    case closeSelected
    case selectedCount(Int)
    case forceQuitMultipleConfirm
    case forceQuitMultipleMessage(Int)
    case selectAll

    // MARK: - Temperature View
    case fan
    case highSpeed
    case moderateSpeed
    case silentSpeed
    case high
    case normal
    case sensorsDisclaimer

    // MARK: - Preferences
    case appearance
    case theme
    case lightTheme
    case darkTheme
    case autoTheme
    case reducedAnimations
    case disableMotion
    case general
    case launchAtLogin
    case launchAtLoginDesc
    case showInDock
    case showInDockDesc
    case compactMode
    case compactModeDesc
    case refresh
    case refreshInterval
    case fasterMoreCPU
    case notifications
    case enableNotifications
    case alertsThreshold
    case cpuThreshold
    case ramThreshold
    case tempThreshold
    case setToZeroDisable
    case temperatureUnit
    case measurementUnit
    case resetPreferences
    case resetPreferencesDesc
    case cancel
    case reset
    case resetConfirmTitle
    case resetConfirmMessage
    case support
    case supportDev
    case supportMessage
    case buyCoffee
    case language
    case languageDesc

    // MARK: - Storage Categories
    case apps
    case documents
    case photos
    case movies
    case music
    case other

    // MARK: - Bluetooth Device Types
    case headphones
    case keyboard
    case mouse
    case trackpad
    case gamepad
    case phone
    case watch
    case speaker
    case unknownDevice

    // MARK: - Power Sources
    case batteryPower
    case acPowerSource
    case upsPower

    // MARK: - Storage Health
    case excellent
    case good
    case warning
    case critical

    // MARK: - Power Settings
    case powerSettingsTitle
    case dimDisplayOnBattery
    case dimDisplayOnBatteryDesc
    case preventSleepOnAC
    case preventSleepOnACDesc
    case diskSleepTitle
    case diskSleepDesc
    case diskSleepNever
    case diskSleepWhenPossible
    case wakeNetworkTitle
    case wakeNetworkDesc
    case wakeNetworkNever
    case wakeNetworkOnlyAC
    case wakeNetworkAlways
    case optimizeVideoStreaming
    case optimizeVideoStreamingDesc
    case openSystemPreferences

    func localized(for language: AppLanguage) -> String {
        switch language {
        case .english: return localizedEN
        case .italian: return localizedIT
        case .spanish: return localizedES
        case .french: return localizedFR
        case .german: return localizedDE
        case .portuguese: return localizedPT
        }
    }
}

// MARK: - View Extension for Localization

extension View {
    func localized(_ key: L10nKey) -> String {
        LocalizationManager.shared.string(key)
    }
}

// MARK: - String Extension

extension String {
    static func localized(_ key: L10nKey) -> String {
        LocalizationManager.shared.string(key)
    }
}
