//
//  BatteryMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import IOKit.ps
import AppKit

class BatteryMonitor {

    private var systemHealth: Int?
    private var systemHealthDate = Date.distantPast

    func getCurrentBatteryInfo() -> BatteryInfo {
        // Ottieni le info sulle fonti di alimentazione
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              !sources.isEmpty else {
            // Nessuna batteria trovata (probabilmente un Mac desktop)
            return .unavailable
        }

        // Con un UPS collegato la batteria interna può non essere la prima
        let descriptions = sources.compactMap {
            IOPSGetPowerSourceDescription(snapshot, $0)?.takeUnretainedValue() as? [String: Any]
        }
        guard let description = descriptions.first(where: { $0[kIOPSTypeKey] as? String == kIOPSInternalBatteryType })
                ?? descriptions.first else {
            return .unavailable
        }

        let current = description[kIOPSCurrentCapacityKey] as? Int ?? 0
        let maximum = description[kIOPSMaxCapacityKey] as? Int ?? 100
        let isCharging = description[kIOPSIsChargingKey] as? Bool ?? false
        let isPluggedIn = description[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue

        let minutes = description[isCharging ? kIOPSTimeToFullChargeKey : kIOPSTimeToEmptyKey] as? Int ?? 0
        let details = readBatteryDetails()

        return BatteryInfo(
            percentage: maximum > 0 ? min(100, current * 100 / maximum) : 0,
            isCharging: isCharging,
            isPluggedIn: isPluggedIn,
            timeRemaining: minutes > 0 ? minutes : nil,
            cycleCount: details.cycleCount,
            health: readSystemHealth() ?? calculateBatteryHealth(maxCapacity: details.maxCapacity, designCapacity: details.designCapacity),
            temperature: Self.batteryTemperature(),
            maxCapacity: details.maxCapacity,
            designCapacity: details.designCapacity,
            powerSource: isPluggedIn ? .ac : .battery
        )
    }

    /// Stessa percentuale di Impostazioni di Sistema; cambia di rado, si rilegge ogni ora
    private func readSystemHealth() -> Int? {
        guard Date().timeIntervalSince(systemHealthDate) > 3600 else { return systemHealth }
        systemHealthDate = Date()
        systemHealth = CommandRunner.output(of: "/usr/sbin/system_profiler", ["SPPowerDataType"])?
            .components(separatedBy: "\n")
            .first { $0.contains("Maximum Capacity:") }
            .flatMap { Int($0.filter(\.isNumber)) }
        return systemHealth
    }

    private func calculateBatteryHealth(maxCapacity: Int?, designCapacity: Int?) -> Int? {
        guard let max = maxCapacity, let design = designCapacity, design > 0 else {
            return nil
        }
        return min(100, Int((Double(max) / Double(design) * 100).rounded()))
    }

    private func readBatteryDetails() -> (cycleCount: Int?, maxCapacity: Int?, designCapacity: Int?) {
        Self.withSmartBattery { battery in
            func value(_ key: String) -> Int? { Self.integer(key, of: battery) }
            // Su Apple Silicon MaxCapacity è una percentuale, non mAh
            let maxCapacity = value("NominalChargeCapacity") ?? value("AppleRawMaxCapacity")
                ?? value("MaxCapacity").flatMap { $0 > 100 ? $0 : nil }
            return (value("CycleCount"), maxCapacity, value("DesignCapacity"))
        } ?? (nil, nil, nil)
    }

    /// Temperatura in °C; il registro la espone in decimi di Kelvin
    static func batteryTemperature() -> Double? {
        guard let raw = withSmartBattery({ integer("Temperature", of: $0) }) ?? nil else { return nil }
        let celsius = Double(raw) / 10 - 273.15
        return celsius > 0 && celsius < 100 ? celsius : nil
    }

    private static func withSmartBattery<T>(_ body: (io_service_t) -> T) -> T? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != IO_OBJECT_NULL else { return nil }
        defer { IOObjectRelease(service) }
        return body(service)
    }

    private static func integer(_ key: String, of service: io_service_t) -> Int? {
        IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int
    }

    // MARK: - Power Settings

    /// Legge le impostazioni di risparmio energetico da pmset, distinte tra batteria e alimentatore
    func getCurrentPowerSettings() -> PowerSettings {
        guard let output = CommandRunner.output(of: "/usr/bin/pmset", ["-g", "custom"]) else {
            return .defaultSettings
        }
        return parsePmsetOutput(output)
    }

    private func parsePmsetOutput(_ output: String) -> PowerSettings {
        var battery: [String: Int] = [:]
        var ac: [String: Int] = [:]
        var isBatterySection = false

        for line in output.components(separatedBy: "\n") {
            if line.hasPrefix("Battery Power") {
                isBatterySection = true
            } else if line.hasPrefix("AC Power") {
                isBatterySection = false
            } else {
                let fields = line.split(separator: " ")
                guard fields.count >= 2, let value = Int(fields[1]) else { continue }
                if isBatterySection {
                    battery[String(fields[0])] = value
                } else {
                    ac[String(fields[0])] = value
                }
            }
        }

        var settings = PowerSettings.defaultSettings
        // "lessbright" è l'oscuramento dello schermo a batteria
        if let dim = battery["lessbright"] ?? battery["lowpowermode"] {
            settings.lowPowerMode = dim != 0
        }
        if let sleep = ac["sleep"] {
            settings.preventSleepOnAC = sleep == 0
        }
        if let diskSleep = ac["disksleep"] ?? battery["disksleep"] {
            settings.diskSleepMode = diskSleep == 0 ? .never : .whenPossible
        }
        if let wake = ac["womp"] {
            settings.wakeForNetworkAccess = wake == 0 ? .never : (battery["womp"] ?? 0) != 0 ? .always : .onlyOnAC
        }
        return settings
    }

    /// Apre le Preferenze di Sistema nella sezione Batteria
    func openSystemPreferencesBattery() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.battery") {
            NSWorkspace.shared.open(url)
        }
    }
}
