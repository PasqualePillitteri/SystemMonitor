//
//  CPUMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import Foundation
import Darwin

/// mach_host_self() aggiunge un riferimento alla porta a ogni chiamata: basta prenderla una volta
let machHostPort = mach_host_self()

class CPUMonitor {
    private typealias Ticks = (user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)

    private var previousTicks: [Ticks] = []
    private var lastUsage: CPUUsage = .zero
    private var lastRead: TimeInterval = 0

    func getCurrentUsage() -> CPUUsage {
        // Due letture troppo vicine danno pochi tick e percentuali senza senso
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastRead >= 0.2, let ticks = readTicks() else { return lastUsage }
        lastRead = now
        defer { previousTicks = ticks }
        guard previousTicks.count == ticks.count else { return lastUsage }

        var user = 0.0, system = 0.0, idle = 0.0, nice = 0.0
        var cores: [CoreUsage] = []

        for (index, (now, before)) in zip(ticks, previousTicks).enumerated() {
            // Contatori a 32 bit: la sottrazione deve tollerare l'overflow
            let coreUser = Double(now.user &- before.user)
            let coreSystem = Double(now.system &- before.system)
            let coreIdle = Double(now.idle &- before.idle)
            let coreNice = Double(now.nice &- before.nice)
            let busy = coreUser + coreSystem + coreNice
            let total = busy + coreIdle

            cores.append(CoreUsage(id: index, usage: total > 0 ? busy / total * 100 : 0))
            user += coreUser
            system += coreSystem
            idle += coreIdle
            nice += coreNice
        }

        let total = user + system + idle + nice
        guard total > 0 else { return lastUsage }

        lastUsage = CPUUsage(
            totalUsage: (user + system + nice) / total * 100,
            userUsage: (user + nice) / total * 100,
            systemUsage: system / total * 100,
            idleUsage: idle / total * 100,
            coreUsages: cores
        )
        return lastUsage
    }

    private func readTicks() -> [Ticks]? {
        var cpuCount: natural_t = 0
        var info: processor_info_array_t?
        var infoCount: mach_msg_type_number_t = 0

        guard host_processor_info(machHostPort, PROCESSOR_CPU_LOAD_INFO, &cpuCount, &info, &infoCount) == KERN_SUCCESS,
              let info else { return nil }
        defer {
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info),
                          vm_size_t(infoCount) * vm_size_t(MemoryLayout<integer_t>.stride))
        }

        return (0..<Int(cpuCount)).map { cpu in
            let base = Int(CPU_STATE_MAX) * cpu
            func value(_ state: Int32) -> UInt32 { UInt32(bitPattern: info[base + Int(state)]) }
            return (value(CPU_STATE_USER), value(CPU_STATE_SYSTEM), value(CPU_STATE_IDLE), value(CPU_STATE_NICE))
        }
    }
}
