//
//  AppDelegate.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI
import Combine
import CoreText
import UserNotifications

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSPopoverDelegate, UNUserNotificationCenterDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var systemStatsService: SystemStatsService!
    private var cancellables = Set<AnyCancellable>()
    private var eventMonitor: Any?
    private var statusBarMenu: NSMenu!
    private var preferencesWindow: NSWindow?

    // Prima che i manager leggano UserDefaults
    func applicationWillFinishLaunching(_ notification: Notification) {
        PreferencesManager.migrateLegacyDefaults()
        UNUserNotificationCenter.current().delegate = self
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Register Geist fonts
        registerFonts()

        PreferencesManager.shared.requestNotificationPermissionIfNeeded()

        if PreferencesManager.shared.showInDock {
            NSApp.setActivationPolicy(.regular)
        }

        // Initialize the system stats service
        systemStatsService = SystemStatsService()

        // Create the status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        // Create right-click menu
        setupMenu()

        if let button = statusItem.button {
            updateStatusBarIcon(cpuUsage: 0, memoryUsage: 0)
            button.action = #selector(handleClick)
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Create and configure the popover
        popover = NSPopover()
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self
        popover.contentViewController = NSHostingController(
            rootView: MainView(statsService: systemStatsService)
        )

        PreferencesManager.shared.$compactMode
            .sink { [weak self] compact in
                self?.popover.contentSize = MainView.size(compact: compact)
            }
            .store(in: &cancellables)

        // Rete e temperatura hanno letture proprie, più lente o più rapide di quelle di CPU e RAM
        Publishers.Merge3(PreferencesManager.shared.$menuBarContent.map { _ in },
                          systemStatsService.$networkInfo.map { _ in },
                          systemStatsService.$temperatureInfo.map { _ in })
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                guard let self else { return }
                self.updateStatusBarText(cpuUsage: self.systemStatsService.cpuUsage.totalUsage,
                                         memoryUsage: self.systemStatsService.memoryUsage.usedPercentage)
            }
            .store(in: &cancellables)

        // Il menu va ricostruito quando cambia lingua
        LocalizationManager.shared.$currentLanguage
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.setupMenu() }
            .store(in: &cancellables)

        // Subscribe to stats updates for the menu bar icon
        // La memoria è pubblicata subito dopo la CPU: un solo aggiornamento per campione
        systemStatsService.$memoryUsage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] memory in
                guard let self else { return }
                self.updateStatusBarIcon(cpuUsage: self.systemStatsService.cpuUsage.totalUsage,
                                         memoryUsage: memory.usedPercentage)
            }
            .store(in: &cancellables)

        // Start monitoring
        systemStatsService.startMonitoring()

        UpdateChecker.shared.checkIfNeeded()
    }

    func applicationWillTerminate(_ notification: Notification) {
        systemStatsService.stopMonitoring()
        removeEventMonitor()
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    /// Il clic porta all'app in cui gira la sessione
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if let path = response.notification.request.content.userInfo[Notifier.appPathKey] as? String {
            NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: path), configuration: .init())
        }
        completionHandler()
    }

    // MARK: - NSPopoverDelegate

    func popoverWillShow(_ notification: Notification) {
        systemStatsService.setActive(true)
        UpdateChecker.shared.checkIfNeeded()

        // Chiude il popover al clic fuori dall'app
        removeEventMonitor()
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.popover.performClose(nil)
        }
    }

    func popoverDidClose(_ notification: Notification) {
        systemStatsService.setActive(false)
        removeEventMonitor()
    }

    private func removeEventMonitor() {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
        eventMonitor = nil
    }

    private func setupMenu() {
        statusBarMenu = NSMenu()

        // Preferenze
        let preferencesItem = NSMenuItem(
            title: tr("Preferenze..."),
            action: #selector(openPreferences),
            keyEquivalent: ","
        )
        preferencesItem.target = self
        statusBarMenu.addItem(preferencesItem)

        statusBarMenu.addItem(NSMenuItem.separator())

        // Info app
        let aboutItem = NSMenuItem(
            title: tr("Informazioni su System Monitor"),
            action: #selector(showAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        statusBarMenu.addItem(aboutItem)

        let updatesItem = NSMenuItem(
            title: tr("Controlla aggiornamenti..."),
            action: #selector(checkForUpdates),
            keyEquivalent: ""
        )
        updatesItem.target = self
        statusBarMenu.addItem(updatesItem)

        // Sito web
        let websiteItem = NSMenuItem(
            title: tr("Visita pasqualepillitteri.it"),
            action: #selector(openWebsite),
            keyEquivalent: ""
        )
        websiteItem.target = self
        statusBarMenu.addItem(websiteItem)

        statusBarMenu.addItem(NSMenuItem.separator())

        // Esci
        let quitItem = NSMenuItem(
            title: tr("Esci"),
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        statusBarMenu.addItem(quitItem)
    }

    @objc func handleClick() {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp {
            // Right click - show menu
            statusItem.menu = statusBarMenu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else {
            // Left click - toggle popover
            togglePopover()
        }
    }

    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }

    @objc func openPreferences() {
        // Se la finestra esiste già, portala in primo piano
        if let window = preferencesWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        // Crea la finestra delle preferenze
        let preferencesView = PreferencesView()
        let hostingController = NSHostingController(rootView: preferencesView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 520),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        window.contentViewController = hostingController
        window.title = tr("Preferenze")
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.backgroundColor = .clear
        window.center()

        // Gestisci la chiusura della finestra
        window.isReleasedWhenClosed = false
        window.delegate = self

        preferencesWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func showAbout() {
        let alert = NSAlert()
        alert.messageText = "System Monitor"
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        alert.informativeText = "\(tr("Versione")) \(version)\n\n\(tr("Monitoraggio in tempo reale delle risorse di sistema."))\n\n\(tr("Sviluppato da")) Pasquale Pillitteri\npasqualepillitteri.it"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc func checkForUpdates() {
        UpdateChecker.shared.check { outcome in
            let alert = NSAlert()
            var page: URL?
            switch outcome {
            case .available(let release):
                page = release.page
                alert.messageText = tr("Nuova versione disponibile") + ": \(release.version)"
                alert.addButton(withTitle: tr("Scarica"))
                alert.addButton(withTitle: LocalizationManager.shared.string(.cancel))
            case .upToDate:
                alert.messageText = tr("System Monitor è aggiornato")
            case .failed:
                alert.messageText = tr("Impossibile controllare gli aggiornamenti")
                alert.informativeText = tr("Controlla la connessione e riprova.")
            }
            NSApp.activate(ignoringOtherApps: true)
            if alert.runModal() == .alertFirstButtonReturn, let page {
                NSWorkspace.shared.open(page)
            }
        }
    }

    @objc func openWebsite() {
        if let url = URL(string: "https://pasqualepillitteri.it") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    // MARK: - NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        if let window = notification.object as? NSWindow, window == preferencesWindow {
            preferencesWindow = nil
        }
    }

    private func registerFonts() {
        let fontNames = ["Geist-Regular", "Geist-Medium", "Geist-SemiBold", "Geist-Bold"]
        for fontName in fontNames {
            if let fontURL = Bundle.main.url(forResource: fontName, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
            }
        }
    }

    private var lastIconColor: NSColor??

    private func updateStatusBarIcon(cpuUsage: Double, memoryUsage: Double) {
        guard let button = statusItem.button else { return }

        let avgUsage = (cpuUsage + memoryUsage) / 2
        let color: NSColor?

        if avgUsage > 80 {
            color = NSColor.systemRed
        } else if avgUsage > 50 {
            color = NSColor.systemOrange
        } else {
            color = nil
        }

        // Solo aggiorna l'icona se il colore è cambiato
        if lastIconColor != color {
            lastIconColor = color

            var config = NSImage.SymbolConfiguration(pointSize: 16, weight: .medium)
            if let color {
                config = config.applying(NSImage.SymbolConfiguration(paletteColors: [color]))
            }

            if let image = NSImage(systemSymbolName: "cpu", accessibilityDescription: "System Monitor")?.withSymbolConfiguration(config) {
                // Template quando il carico è normale: segue la barra chiara o scura
                image.isTemplate = color == nil
                button.image = image
            }
        }

        updateStatusBarText(cpuUsage: cpuUsage, memoryUsage: memoryUsage)

        // Tooltip with current stats
        button.toolTip = String(format: "CPU: %.1f%% | RAM: %.1f%%", cpuUsage, memoryUsage)
    }

    private func updateStatusBarText(cpuUsage: Double, memoryUsage: Double) {
        guard let button = statusItem.button else { return }

        let text = PreferencesManager.shared.menuBarContent.text(
            cpu: cpuUsage, memory: memoryUsage,
            network: systemStatsService.networkInfo, temperature: systemStatsService.temperatureInfo
        ).map { " " + $0 } ?? ""
        guard button.title != text || text.isEmpty else { return }

        button.imagePosition = text.isEmpty ? .imageOnly : .imageLeading
        button.attributedTitle = NSAttributedString(
            string: text,
            attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)]
        )
    }
}
