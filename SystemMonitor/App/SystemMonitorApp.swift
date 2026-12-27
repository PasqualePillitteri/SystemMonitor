//
//  SystemMonitorApp.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

@main
struct SystemMonitorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
