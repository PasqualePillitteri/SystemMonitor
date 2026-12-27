//
//  TemperatureMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//  Updated on 2026-01-21 - Supporto Apple Silicon M4
//

import Foundation
import IOKit

// MARK: - SMC Structures

private let KERNEL_INDEX_SMC: UInt32 = 2

private struct SMCKeyData_vers_t {
    var major: UInt8 = 0
    var minor: UInt8 = 0
    var build: UInt8 = 0
    var reserved: UInt8 = 0
    var release: UInt16 = 0
}

private struct SMCKeyData_pLimitData_t {
    var version: UInt16 = 0
    var length: UInt16 = 0
    var cpuPLimit: UInt32 = 0
    var gpuPLimit: UInt32 = 0
    var memPLimit: UInt32 = 0
}

private struct SMCKeyData_keyInfo_t {
    var dataSize: UInt32 = 0
    var dataType: UInt32 = 0
    var dataAttributes: UInt8 = 0
}

private struct SMCKeyData_t {
    var key: UInt32 = 0
    var vers: SMCKeyData_vers_t = SMCKeyData_vers_t()
    var pLimitData: SMCKeyData_pLimitData_t = SMCKeyData_pLimitData_t()
    var keyInfo: SMCKeyData_keyInfo_t = SMCKeyData_keyInfo_t()
    // Swift non replica il padding finale della struct C: senza, la chiamata al driver viene rifiutata
    var padding: UInt16 = 0
    var result: UInt8 = 0
    var status: UInt8 = 0
    var data8: UInt8 = 0
    var data32: UInt32 = 0
    var bytes: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0)
}

private enum SMCCommand {
    static let readKey: UInt8 = 5
    static let getKeyInfo: UInt8 = 9
}

// MARK: - Temperature Monitor

class TemperatureMonitor {

    private var smcConnection: io_connect_t = 0
    private var isSmcConnected = false
    private var lastCpuUsage: Double = 0
    private let isAppleSilicon: Bool

    // Chiavi SMC per temperature (Intel)
    private let intelCPUKeys = ["TC0P", "TC0C", "TCXC", "TC0D", "TC0E", "TC0F"]
    private let intelGPUKeys = ["TG0P", "TG0D", "TCGC", "TG0T"]

    /// false quando la temperatura CPU è solo stimata (Apple Silicon)
    let hasDirectSensors: Bool

    init() {
        // A differenza di uname, risponde correttamente anche sotto Rosetta
        var arm64: Int32 = 0
        var size = MemoryLayout<Int32>.size
        isAppleSilicon = sysctlbyname("hw.optional.arm64", &arm64, &size, nil, 0) == 0 && arm64 == 1

        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        if service != IO_OBJECT_NULL {
            isSmcConnected = IOServiceOpen(service, mach_task_self_, 0, &smcConnection) == kIOReturnSuccess
            IOObjectRelease(service)
        }
        hasDirectSensors = isSmcConnected && !isAppleSilicon
    }

    deinit {
        if isSmcConnected {
            IOServiceClose(smcConnection)
        }
    }

    func updateCpuUsage(_ usage: Double) {
        lastCpuUsage = usage
    }

    func getTemperatureInfo() -> TemperatureInfo {
        let measuredCPU = hasDirectSensors ? readTemperature(intelCPUKeys) : nil
        let measuredGPU = hasDirectSensors ? readTemperature(intelGPUKeys) : nil
        let estimated = estimateTemperature()
        let fans = readFans()

        return TemperatureInfo(
            cpuTemperature: measuredCPU ?? estimated.cpu,
            gpuTemperature: measuredGPU ?? estimated.gpu,
            fanSpeed: fans.averageSpeed,
            fanCount: fans.count,
            hasFans: fans.count > 0,
            isEstimated: measuredCPU == nil || measuredGPU == nil
        )
    }

    // MARK: - Stima

    private func estimateTemperature() -> (cpu: Double, gpu: Double) {
        // Su Apple Silicon la batteria fa da base: il chip sta 10-35 °C sopra, secondo il carico
        if isAppleSilicon, let battery = BatteryMonitor.batteryTemperature() {
            return (battery + 10 + lastCpuUsage * 0.25, battery + 8 + lastCpuUsage * 0.20)
        }
        let cpu = 38.0 + lastCpuUsage * 0.35
        return (min(95, max(30, cpu)), min(90, max(25, cpu - 4)))
    }

    // MARK: - SMC

    private func readTemperature(_ keys: [String]) -> Double? {
        for key in keys {
            if let value = readSMCKey(key), value > 0, value < 150 { return value }
        }
        return nil
    }

    private func readFans() -> (averageSpeed: Int, count: Int) {
        guard let count = readSMCKey("FNum"), count > 0 else { return (0, 0) }
        let speeds = (0..<min(Int(count), 10)).compactMap { readSMCKey("F\($0)Ac") }
        guard !speeds.isEmpty else { return (0, 0) }
        return (Int(speeds.reduce(0, +) / Double(speeds.count)), speeds.count)
    }

    private func readSMCKey(_ key: String) -> Double? {
        var request = SMCKeyData_t()
        request.key = fourCharCode(key)
        request.data8 = SMCCommand.getKeyInfo
        guard let info = callSMC(&request) else { return nil }

        request.keyInfo.dataSize = info.keyInfo.dataSize
        request.data8 = SMCCommand.readKey
        guard let response = callSMC(&request) else { return nil }

        let bytes = response.bytes
        let word = UInt16(bytes.0) << 8 | UInt16(bytes.1)

        switch info.keyInfo.dataType {
        case fourCharCode("sp78"):
            return Double(Int16(bitPattern: word)) / 256
        case fourCharCode("fpe2"):
            return Double(word) / 4
        case fourCharCode("flt "):
            let bits = UInt32(bytes.0) | UInt32(bytes.1) << 8 | UInt32(bytes.2) << 16 | UInt32(bytes.3) << 24
            let value = Float(bitPattern: bits)
            return value.isFinite ? Double(value) : nil
        case fourCharCode("ui8 "):
            return Double(bytes.0)
        case fourCharCode("ui16"):
            return Double(word)
        default:
            return nil
        }
    }

    private func callSMC(_ request: inout SMCKeyData_t) -> SMCKeyData_t? {
        guard isSmcConnected else { return nil }
        var response = SMCKeyData_t()
        var responseSize = MemoryLayout<SMCKeyData_t>.stride
        let status = IOConnectCallStructMethod(smcConnection, KERNEL_INDEX_SMC,
                                               &request, MemoryLayout<SMCKeyData_t>.stride,
                                               &response, &responseSize)
        // Con chiave inesistente la chiamata riesce ma result è diverso da zero
        return status == kIOReturnSuccess && response.result == 0 ? response : nil
    }

    private func fourCharCode(_ string: String) -> UInt32 {
        string.utf8.reduce(0) { $0 << 8 | UInt32($1) }
    }
}
