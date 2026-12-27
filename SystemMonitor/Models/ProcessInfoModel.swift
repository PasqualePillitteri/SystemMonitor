//
//  ProcessInfoModel.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation

struct ProcessInfoModel: Identifiable {
    let id = UUID()
    let pid: Int
    let name: String
    let cpuUsage: Double
    let memoryUsage: Double
    let user: String

    static var zero: ProcessInfoModel {
        ProcessInfoModel(
            pid: 0,
            name: "",
            cpuUsage: 0,
            memoryUsage: 0,
            user: ""
        )
    }
}
