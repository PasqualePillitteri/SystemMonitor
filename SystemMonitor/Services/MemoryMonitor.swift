//
//  MemoryMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import Foundation
import Darwin

class MemoryMonitor {

    func getCurrentUsage() -> MemoryUsage {
        let totalMemory = getTotalMemory()
        let vmStats = getVMStatistics()

        let pageSize = UInt64(vm_kernel_page_size)

        let activeMemory = UInt64(vmStats.active_count) * pageSize
        let inactiveMemory = UInt64(vmStats.inactive_count) * pageSize
        let wiredMemory = UInt64(vmStats.wire_count) * pageSize
        let compressedMemory = UInt64(vmStats.compressor_page_count) * pageSize
        let freeMemory = UInt64(vmStats.free_count) * pageSize
        let cachedMemory = UInt64(vmStats.purgeable_count) * pageSize + UInt64(vmStats.external_page_count) * pageSize

        // Used memory = total - free - inactive - cached (available for use)
        let usedMemory = activeMemory + wiredMemory + compressedMemory

        return MemoryUsage(
            totalMemory: totalMemory,
            usedMemory: usedMemory,
            freeMemory: freeMemory + inactiveMemory,
            activeMemory: activeMemory,
            inactiveMemory: inactiveMemory,
            wiredMemory: wiredMemory,
            compressedMemory: compressedMemory,
            cachedMemory: cachedMemory
        )
    }

    var freeMegabytes: Int {
        Int(UInt64(getVMStatistics().free_count) * UInt64(vm_kernel_page_size) / 1_048_576)
    }

    private func getTotalMemory() -> UInt64 {
        var size = MemoryLayout<UInt64>.size
        var totalMemory: UInt64 = 0
        sysctlbyname("hw.memsize", &totalMemory, &size, nil, 0)
        return totalMemory
    }

    private func getVMStatistics() -> vm_statistics64 {
        var vmStats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)

        let result = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(machHostPort, HOST_VM_INFO64, $0, &count)
            }
        }

        if result != KERN_SUCCESS {
            return vm_statistics64()
        }

        return vmStats
    }
}
