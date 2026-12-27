//
//  Strings.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//  Contains all localized strings for 6 languages
//

import Foundation

// MARK: - English Translations

extension L10nKey {
    var localizedEN: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "Overview"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Storage"
        case .battery: return "Battery"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "Apps"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "Live"
        case .preferences: return "Preferences"
        case .close: return "Close"

        // Status
        case .highLoad: return "High Load"
        case .moderate: return "Moderate"
        case .optimal: return "Optimal"
        case .updatedEvery(let interval): return "Updated every \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "free"
        case .freeSpace: return "free"
        case .charging: return "Charging"
        case .notConnected: return "Not connected"
        case .noDevice: return "No device"
        case .devicesConnected(let count): return "\(count) connected"
        case .systemIdle: return "System idle"
        case .silent: return "Silent"

        // CPU View
        case .cpuUsage: return "CPU Usage"
        case .cores(let count): return "\(count) cores"
        case .user: return "User"
        case .system: return "System"
        case .idle: return "Idle"
        case .activityHistory: return "Activity History"

        // Memory View
        case .memoryTitle: return "Memory"
        case .used: return "Used"
        case .cached: return "Cached"
        case .memoryPressure: return "Memory Pressure"
        case .freeRAM: return "Free RAM"
        case .freeing: return "Freeing..."
        case .freedMB(let mb): return "Freed \(mb) MB"
        case .cacheOptimized: return "Cache already optimized"
        case .operationCancelled: return "Operation cancelled"
        case .errorMessage(let error): return "Error: \(error)"
        case .freeInactiveCache: return "Free inactive system cache"

        // Battery View
        case .acPower: return "AC Power"
        case .noBatteryMessage: return "This Mac doesn't have an internal battery"
        case .batteryTitle: return "Battery"
        case .powerSource: return "Power Source"
        case .timeToCharge: return "Time to charge"
        case .timeRemaining: return "Remaining"
        case .status: return "Status"
        case .details: return "Details"
        case .chargeLevel: return "Charge level"
        case .batteryHealth: return "Battery Health"
        case .cycles: return "Cycles"
        case .health: return "Health"
        case .capacity: return "Capacity"

        // Network View
        case .networkSpeed: return "Network Speed"
        case .download: return "Download"
        case .upload: return "Upload"
        case .connectionDetails: return "Connection Details"
        case .type: return "Type"
        case .interface: return "Interface"
        case .localIP: return "Local IP"
        case .networkName: return "Network"
        case .connected: return "Connected"
        case .disconnected: return "Disconnected"

        // Bluetooth View
        case .active: return "Active"
        case .disabled: return "Disabled"
        case .noDevices: return "No devices"
        case .bluetoothDisabled: return "Bluetooth disabled"
        case .noBluetoothDevices: return "No Bluetooth devices connected"
        case .enableBluetooth: return "Enable Bluetooth to see devices"
        case .connectedDevices: return "Connected Devices"
        case .deviceConnected: return "Connected"

        // Storage View
        case .available: return "available"
        case .diskUsage: return "Disk Usage"
        case .total: return "Total"
        case .usedSpace: return "Used"
        case .freeSpaceLabel: return "Free"
        case .state: return "Status"

        // System Info View
        case .processor: return "Processor"
        case .model: return "Model"
        case .totalCores: return "Total Cores"
        case .activeCores: return "Active Cores"
        case .systemTitle: return "System"
        case .userLabel: return "User"
        case .uptime: return "Uptime"
        case .totalRAM: return "Total RAM"

        // Process View
        case .activeProcesses: return "Running Apps"
        case .processCount(let count): return "\(count) apps"
        case .name: return "Name"
        case .loading: return "Loading..."
        case .noProcesses: return "No apps running"
        case .forceQuitConfirm: return "Force Quit"
        case .forceQuit: return "Force Quit"
        case .forceQuitMessage(let name): return "Are you sure you want to force quit \"\(name)\"? Any unsaved changes will be lost."
        case .selectMode: return "Select"
        case .exitSelectMode: return "Done"
        case .closeSelected: return "Close Selected"
        case .selectedCount(let count): return "\(count) selected"
        case .forceQuitMultipleConfirm: return "Force Quit Apps"
        case .forceQuitMultipleMessage(let count): return "Are you sure you want to force quit \(count) apps? Any unsaved changes will be lost."
        case .selectAll: return "All"

        // Temperature View
        case .fan: return "Fan"
        case .highSpeed: return "High speed"
        case .moderateSpeed: return "Moderate speed"
        case .silentSpeed: return "Silent"
        case .high: return "High"
        case .normal: return "Normal"
        case .sensorsDisclaimer: return "Sensors may not be available on all Macs"

        // Preferences
        case .appearance: return "Appearance"
        case .theme: return "Theme"
        case .lightTheme: return "Light"
        case .darkTheme: return "Dark"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Reduced animations"
        case .disableMotion: return "Disable motion effects"
        case .general: return "General"
        case .launchAtLogin: return "Launch at login"
        case .launchAtLoginDesc: return "Open automatically at Mac startup"
        case .showInDock: return "Show in Dock"
        case .showInDockDesc: return "Also show icon in Dock"
        case .compactMode: return "Compact mode"
        case .compactModeDesc: return "Smaller window with less details"
        case .refresh: return "Refresh"
        case .refreshInterval: return "Refresh interval"
        case .fasterMoreCPU: return "Faster = more CPU"
        case .notifications: return "Notifications"
        case .enableNotifications: return "Enable notifications"
        case .alertsThreshold: return "Alerts when thresholds are exceeded"
        case .cpuThreshold: return "CPU Threshold"
        case .ramThreshold: return "RAM Threshold"
        case .tempThreshold: return "Temp Threshold"
        case .setToZeroDisable: return "Set to 0 to disable individual alerts"
        case .temperatureUnit: return "Temperature"
        case .measurementUnit: return "Measurement unit"
        case .resetPreferences: return "Reset preferences"
        case .resetPreferencesDesc: return "Restore default preferences"
        case .cancel: return "Cancel"
        case .reset: return "Reset"
        case .resetConfirmTitle: return "Reset Preferences"
        case .resetConfirmMessage: return "Do you want to restore all preferences to default values?"
        case .support: return "Support"
        case .supportDev: return "Support development"
        case .supportMessage: return "If you find this app useful, consider buying me a coffee!"
        case .buyCoffee: return "Buy me a coffee"
        case .language: return "Language"
        case .languageDesc: return "App display language"

        // Storage Categories
        case .apps: return "Apps"
        case .documents: return "Documents"
        case .photos: return "Photos"
        case .movies: return "Movies"
        case .music: return "Music"
        case .other: return "Other"

        // Bluetooth Device Types
        case .headphones: return "Headphones"
        case .keyboard: return "Keyboard"
        case .mouse: return "Mouse"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Gamepad"
        case .phone: return "Phone"
        case .watch: return "Watch"
        case .speaker: return "Speaker"
        case .unknownDevice: return "Device"

        // Power Sources
        case .batteryPower: return "Battery"
        case .acPowerSource: return "AC Power"
        case .upsPower: return "UPS"

        // Storage Health
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .warning: return "Warning"
        case .critical: return "Critical"

        // Power Settings
        case .powerSettingsTitle: return "Power Saving Options"
        case .dimDisplayOnBattery: return "Slightly dim the display on battery"
        case .dimDisplayOnBatteryDesc: return "Reduces brightness when not connected to power"
        case .preventSleepOnAC: return "Prevent automatic sleep on power adapter"
        case .preventSleepOnACDesc: return "When connected and display is off"
        case .diskSleepTitle: return "Put hard disks to sleep"
        case .diskSleepDesc: return "When possible"
        case .diskSleepNever: return "Never"
        case .diskSleepWhenPossible: return "When possible"
        case .wakeNetworkTitle: return "Wake for network access"
        case .wakeNetworkDesc: return "Allow network activity during standby"
        case .wakeNetworkNever: return "Never"
        case .wakeNetworkOnlyAC: return "Only on power adapter"
        case .wakeNetworkAlways: return "Always"
        case .optimizeVideoStreaming: return "Optimize video streaming on battery"
        case .optimizeVideoStreamingDesc: return "Use SDR instead of HDR to save power"
        case .openSystemPreferences: return "Open System Settings"
        }
    }
}

// MARK: - Italian Translations

extension L10nKey {
    var localizedIT: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "Panoramica"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Disco"
        case .battery: return "Batteria"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "App"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "Live"
        case .preferences: return "Preferenze"
        case .close: return "Chiudi"

        // Status
        case .highLoad: return "Carico elevato"
        case .moderate: return "Moderato"
        case .optimal: return "Ottimale"
        case .updatedEvery(let interval): return "Aggiornato ogni \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "libera"
        case .freeSpace: return "liberi"
        case .charging: return "In carica"
        case .notConnected: return "Non connesso"
        case .noDevice: return "Nessun dispositivo"
        case .devicesConnected(let count): return "\(count) connessi"
        case .systemIdle: return "Sistema inattivo"
        case .silent: return "Silenzioso"

        // CPU View
        case .cpuUsage: return "Utilizzo CPU"
        case .cores(let count): return "\(count) core"
        case .user: return "Utente"
        case .system: return "Sistema"
        case .idle: return "Inattivo"
        case .activityHistory: return "Cronologia Attività"

        // Memory View
        case .memoryTitle: return "Memoria"
        case .used: return "Usata"
        case .cached: return "Cache"
        case .memoryPressure: return "Pressione Memoria"
        case .freeRAM: return "Libera RAM"
        case .freeing: return "Liberando..."
        case .freedMB(let mb): return "Liberati \(mb) MB"
        case .cacheOptimized: return "Cache già ottimizzata"
        case .operationCancelled: return "Operazione annullata"
        case .errorMessage(let error): return "Errore: \(error)"
        case .freeInactiveCache: return "Libera la memoria cache inattiva del sistema"

        // Battery View
        case .acPower: return "Alimentazione AC"
        case .noBatteryMessage: return "Questo Mac non ha una batteria interna"
        case .batteryTitle: return "Batteria"
        case .powerSource: return "Alimentazione"
        case .timeToCharge: return "Alla carica"
        case .timeRemaining: return "Rimanente"
        case .status: return "Stato"
        case .details: return "Dettagli"
        case .chargeLevel: return "Livello carica"
        case .batteryHealth: return "Salute Batteria"
        case .cycles: return "Cicli"
        case .health: return "Salute"
        case .capacity: return "Capacità"

        // Network View
        case .networkSpeed: return "Velocità Rete"
        case .download: return "Download"
        case .upload: return "Upload"
        case .connectionDetails: return "Dettagli Connessione"
        case .type: return "Tipo"
        case .interface: return "Interfaccia"
        case .localIP: return "IP Locale"
        case .networkName: return "Rete"
        case .connected: return "Connesso"
        case .disconnected: return "Disconnesso"

        // Bluetooth View
        case .active: return "Attivo"
        case .disabled: return "Disattivato"
        case .noDevices: return "Nessun dispositivo"
        case .bluetoothDisabled: return "Bluetooth disattivato"
        case .noBluetoothDevices: return "Non ci sono dispositivi Bluetooth connessi"
        case .enableBluetooth: return "Attiva il Bluetooth per vedere i dispositivi"
        case .connectedDevices: return "Dispositivi Connessi"
        case .deviceConnected: return "Connesso"

        // Storage View
        case .available: return "disponibili"
        case .diskUsage: return "Utilizzo Disco"
        case .total: return "Totale"
        case .usedSpace: return "Usato"
        case .freeSpaceLabel: return "Libero"
        case .state: return "Stato"

        // System Info View
        case .processor: return "Processore"
        case .model: return "Modello"
        case .totalCores: return "Core Totali"
        case .activeCores: return "Core Attivi"
        case .systemTitle: return "Sistema"
        case .userLabel: return "Utente"
        case .uptime: return "Uptime"
        case .totalRAM: return "RAM Totale"

        // Process View
        case .activeProcesses: return "App in Esecuzione"
        case .processCount(let count): return "\(count) app"
        case .name: return "Nome"
        case .loading: return "Caricamento..."
        case .noProcesses: return "Nessuna app in esecuzione"
        case .forceQuitConfirm: return "Chiusura Forzata"
        case .forceQuit: return "Chiudi Forzatamente"
        case .forceQuitMessage(let name): return "Vuoi chiudere forzatamente \"\(name)\"? Le modifiche non salvate andranno perse."
        case .selectMode: return "Seleziona"
        case .exitSelectMode: return "Fine"
        case .closeSelected: return "Chiudi Selezionate"
        case .selectedCount(let count): return "\(count) selezionate"
        case .forceQuitMultipleConfirm: return "Chiudi App"
        case .forceQuitMultipleMessage(let count): return "Vuoi chiudere forzatamente \(count) app? Le modifiche non salvate andranno perse."
        case .selectAll: return "Tutte"

        // Temperature View
        case .fan: return "Ventola"
        case .highSpeed: return "Alta velocità"
        case .moderateSpeed: return "Velocità moderata"
        case .silentSpeed: return "Silenzioso"
        case .high: return "Alta"
        case .normal: return "Normale"
        case .sensorsDisclaimer: return "I sensori potrebbero non essere disponibili su tutti i Mac"

        // Preferences
        case .appearance: return "Aspetto"
        case .theme: return "Tema"
        case .lightTheme: return "Chiaro"
        case .darkTheme: return "Scuro"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Animazioni ridotte"
        case .disableMotion: return "Disabilita effetti di movimento"
        case .general: return "Generale"
        case .launchAtLogin: return "Avvia al login"
        case .launchAtLoginDesc: return "Apri automaticamente all'avvio del Mac"
        case .showInDock: return "Mostra nel Dock"
        case .showInDockDesc: return "Visualizza icona anche nel Dock"
        case .compactMode: return "Modalità compatta"
        case .compactModeDesc: return "Finestra più piccola con meno dettagli"
        case .refresh: return "Aggiornamento"
        case .refreshInterval: return "Intervallo refresh"
        case .fasterMoreCPU: return "Più veloce = più CPU"
        case .notifications: return "Notifiche"
        case .enableNotifications: return "Abilita notifiche"
        case .alertsThreshold: return "Avvisi quando le soglie vengono superate"
        case .cpuThreshold: return "Soglia CPU"
        case .ramThreshold: return "Soglia RAM"
        case .tempThreshold: return "Soglia Temp"
        case .setToZeroDisable: return "Imposta a 0 per disabilitare singoli avvisi"
        case .temperatureUnit: return "Temperatura"
        case .measurementUnit: return "Unità di misura"
        case .resetPreferences: return "Ripristina preferenze"
        case .resetPreferencesDesc: return "Ripristina preferenze di default"
        case .cancel: return "Annulla"
        case .reset: return "Reset"
        case .resetConfirmTitle: return "Reset Preferenze"
        case .resetConfirmMessage: return "Vuoi ripristinare tutte le preferenze ai valori di default?"
        case .support: return "Supporto"
        case .supportDev: return "Supporta lo sviluppo"
        case .supportMessage: return "Se trovi utile questa app, considera di offrirmi un caffè!"
        case .buyCoffee: return "Offrimi un caffè"
        case .language: return "Lingua"
        case .languageDesc: return "Lingua di visualizzazione dell'app"

        // Storage Categories
        case .apps: return "App"
        case .documents: return "Documenti"
        case .photos: return "Foto"
        case .movies: return "Film"
        case .music: return "Musica"
        case .other: return "Altro"

        // Bluetooth Device Types
        case .headphones: return "Cuffie"
        case .keyboard: return "Tastiera"
        case .mouse: return "Mouse"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Gamepad"
        case .phone: return "Telefono"
        case .watch: return "Orologio"
        case .speaker: return "Altoparlante"
        case .unknownDevice: return "Dispositivo"

        // Power Sources
        case .batteryPower: return "Batteria"
        case .acPowerSource: return "Alimentazione AC"
        case .upsPower: return "UPS"

        // Storage Health
        case .excellent: return "Eccellente"
        case .good: return "Buono"
        case .warning: return "Attenzione"
        case .critical: return "Critico"

        // Power Settings
        case .powerSettingsTitle: return "Opzioni Risparmio Energetico"
        case .dimDisplayOnBattery: return "Oscura leggermente lo schermo a batteria"
        case .dimDisplayOnBatteryDesc: return "Riduce la luminosità quando non collegato"
        case .preventSleepOnAC: return "Impedisci standby automatico con alimentatore"
        case .preventSleepOnACDesc: return "Quando collegato e lo schermo è spento"
        case .diskSleepTitle: return "Metti in standby i dischi rigidi"
        case .diskSleepDesc: return "Quando è possibile"
        case .diskSleepNever: return "Mai"
        case .diskSleepWhenPossible: return "Quando possibile"
        case .wakeNetworkTitle: return "Attiva per l'accesso alla rete"
        case .wakeNetworkDesc: return "Consenti attività di rete durante lo standby"
        case .wakeNetworkNever: return "Mai"
        case .wakeNetworkOnlyAC: return "Solo con alimentatore"
        case .wakeNetworkAlways: return "Sempre"
        case .optimizeVideoStreaming: return "Ottimizza streaming video a batteria"
        case .optimizeVideoStreamingDesc: return "Usa SDR invece di HDR per risparmiare energia"
        case .openSystemPreferences: return "Apri Impostazioni di Sistema"
        }
    }
}

// MARK: - Spanish Translations

extension L10nKey {
    var localizedES: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "General"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Disco"
        case .battery: return "Batería"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "Apps"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "En vivo"
        case .preferences: return "Preferencias"
        case .close: return "Cerrar"

        // Status
        case .highLoad: return "Carga alta"
        case .moderate: return "Moderado"
        case .optimal: return "Óptimo"
        case .updatedEvery(let interval): return "Actualizado cada \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "libre"
        case .freeSpace: return "libres"
        case .charging: return "Cargando"
        case .notConnected: return "No conectado"
        case .noDevice: return "Sin dispositivo"
        case .devicesConnected(let count): return "\(count) conectados"
        case .systemIdle: return "Sistema inactivo"
        case .silent: return "Silencioso"

        // CPU View
        case .cpuUsage: return "Uso de CPU"
        case .cores(let count): return "\(count) núcleos"
        case .user: return "Usuario"
        case .system: return "Sistema"
        case .idle: return "Inactivo"
        case .activityHistory: return "Historial de Actividad"

        // Memory View
        case .memoryTitle: return "Memoria"
        case .used: return "Usada"
        case .cached: return "Caché"
        case .memoryPressure: return "Presión de Memoria"
        case .freeRAM: return "Liberar RAM"
        case .freeing: return "Liberando..."
        case .freedMB(let mb): return "Liberados \(mb) MB"
        case .cacheOptimized: return "Caché ya optimizada"
        case .operationCancelled: return "Operación cancelada"
        case .errorMessage(let error): return "Error: \(error)"
        case .freeInactiveCache: return "Libera la caché inactiva del sistema"

        // Battery View
        case .acPower: return "Alimentación AC"
        case .noBatteryMessage: return "Este Mac no tiene batería interna"
        case .batteryTitle: return "Batería"
        case .powerSource: return "Alimentación"
        case .timeToCharge: return "Para cargar"
        case .timeRemaining: return "Restante"
        case .status: return "Estado"
        case .details: return "Detalles"
        case .chargeLevel: return "Nivel de carga"
        case .batteryHealth: return "Salud de Batería"
        case .cycles: return "Ciclos"
        case .health: return "Salud"
        case .capacity: return "Capacidad"

        // Network View
        case .networkSpeed: return "Velocidad de Red"
        case .download: return "Descarga"
        case .upload: return "Subida"
        case .connectionDetails: return "Detalles de Conexión"
        case .type: return "Tipo"
        case .interface: return "Interfaz"
        case .localIP: return "IP Local"
        case .networkName: return "Red"
        case .connected: return "Conectado"
        case .disconnected: return "Desconectado"

        // Bluetooth View
        case .active: return "Activo"
        case .disabled: return "Desactivado"
        case .noDevices: return "Sin dispositivos"
        case .bluetoothDisabled: return "Bluetooth desactivado"
        case .noBluetoothDevices: return "No hay dispositivos Bluetooth conectados"
        case .enableBluetooth: return "Activa Bluetooth para ver dispositivos"
        case .connectedDevices: return "Dispositivos Conectados"
        case .deviceConnected: return "Conectado"

        // Storage View
        case .available: return "disponibles"
        case .diskUsage: return "Uso del Disco"
        case .total: return "Total"
        case .usedSpace: return "Usado"
        case .freeSpaceLabel: return "Libre"
        case .state: return "Estado"

        // System Info View
        case .processor: return "Procesador"
        case .model: return "Modelo"
        case .totalCores: return "Núcleos Totales"
        case .activeCores: return "Núcleos Activos"
        case .systemTitle: return "Sistema"
        case .userLabel: return "Usuario"
        case .uptime: return "Tiempo activo"
        case .totalRAM: return "RAM Total"

        // Process View
        case .activeProcesses: return "Apps en Ejecución"
        case .processCount(let count): return "\(count) apps"
        case .name: return "Nombre"
        case .loading: return "Cargando..."
        case .noProcesses: return "Sin apps en ejecución"
        case .forceQuitConfirm: return "Forzar Cierre"
        case .forceQuit: return "Forzar Cierre"
        case .forceQuitMessage(let name): return "¿Desea forzar el cierre de \"\(name)\"? Se perderán los cambios no guardados."
        case .selectMode: return "Seleccionar"
        case .exitSelectMode: return "Listo"
        case .closeSelected: return "Cerrar Seleccionadas"
        case .selectedCount(let count): return "\(count) seleccionadas"
        case .forceQuitMultipleConfirm: return "Cerrar Apps"
        case .forceQuitMultipleMessage(let count): return "¿Desea forzar el cierre de \(count) apps? Se perderán los cambios no guardados."
        case .selectAll: return "Todas"

        // Temperature View
        case .fan: return "Ventilador"
        case .highSpeed: return "Alta velocidad"
        case .moderateSpeed: return "Velocidad moderada"
        case .silentSpeed: return "Silencioso"
        case .high: return "Alta"
        case .normal: return "Normal"
        case .sensorsDisclaimer: return "Los sensores pueden no estar disponibles en todos los Mac"

        // Preferences
        case .appearance: return "Apariencia"
        case .theme: return "Tema"
        case .lightTheme: return "Claro"
        case .darkTheme: return "Oscuro"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Animaciones reducidas"
        case .disableMotion: return "Desactivar efectos de movimiento"
        case .general: return "General"
        case .launchAtLogin: return "Iniciar al login"
        case .launchAtLoginDesc: return "Abrir automáticamente al iniciar el Mac"
        case .showInDock: return "Mostrar en Dock"
        case .showInDockDesc: return "Mostrar icono también en el Dock"
        case .compactMode: return "Modo compacto"
        case .compactModeDesc: return "Ventana más pequeña con menos detalles"
        case .refresh: return "Actualización"
        case .refreshInterval: return "Intervalo de actualización"
        case .fasterMoreCPU: return "Más rápido = más CPU"
        case .notifications: return "Notificaciones"
        case .enableNotifications: return "Activar notificaciones"
        case .alertsThreshold: return "Alertas cuando se superan los umbrales"
        case .cpuThreshold: return "Umbral CPU"
        case .ramThreshold: return "Umbral RAM"
        case .tempThreshold: return "Umbral Temp"
        case .setToZeroDisable: return "Pon 0 para desactivar alertas individuales"
        case .temperatureUnit: return "Temperatura"
        case .measurementUnit: return "Unidad de medida"
        case .resetPreferences: return "Restablecer preferencias"
        case .resetPreferencesDesc: return "Restaurar preferencias por defecto"
        case .cancel: return "Cancelar"
        case .reset: return "Restablecer"
        case .resetConfirmTitle: return "Restablecer Preferencias"
        case .resetConfirmMessage: return "¿Quieres restaurar todas las preferencias a los valores por defecto?"
        case .support: return "Soporte"
        case .supportDev: return "Apoya el desarrollo"
        case .supportMessage: return "Si encuentras útil esta app, ¡considera invitarme a un café!"
        case .buyCoffee: return "Invítame a un café"
        case .language: return "Idioma"
        case .languageDesc: return "Idioma de la aplicación"

        // Storage Categories
        case .apps: return "Apps"
        case .documents: return "Documentos"
        case .photos: return "Fotos"
        case .movies: return "Películas"
        case .music: return "Música"
        case .other: return "Otro"

        // Bluetooth Device Types
        case .headphones: return "Auriculares"
        case .keyboard: return "Teclado"
        case .mouse: return "Ratón"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Gamepad"
        case .phone: return "Teléfono"
        case .watch: return "Reloj"
        case .speaker: return "Altavoz"
        case .unknownDevice: return "Dispositivo"

        // Power Sources
        case .batteryPower: return "Batería"
        case .acPowerSource: return "Alimentación AC"
        case .upsPower: return "UPS"

        // Storage Health
        case .excellent: return "Excelente"
        case .good: return "Bueno"
        case .warning: return "Advertencia"
        case .critical: return "Crítico"

        // Power Settings
        case .powerSettingsTitle: return "Opciones de Ahorro de Energía"
        case .dimDisplayOnBattery: return "Atenuar pantalla ligeramente con batería"
        case .dimDisplayOnBatteryDesc: return "Reduce el brillo cuando no está conectado"
        case .preventSleepOnAC: return "Evitar suspensión automática con adaptador"
        case .preventSleepOnACDesc: return "Cuando está conectado y la pantalla apagada"
        case .diskSleepTitle: return "Poner discos en reposo"
        case .diskSleepDesc: return "Cuando sea posible"
        case .diskSleepNever: return "Nunca"
        case .diskSleepWhenPossible: return "Cuando sea posible"
        case .wakeNetworkTitle: return "Activar para acceso a red"
        case .wakeNetworkDesc: return "Permitir actividad de red en reposo"
        case .wakeNetworkNever: return "Nunca"
        case .wakeNetworkOnlyAC: return "Solo con adaptador"
        case .wakeNetworkAlways: return "Siempre"
        case .optimizeVideoStreaming: return "Optimizar streaming de video con batería"
        case .optimizeVideoStreamingDesc: return "Usar SDR en lugar de HDR para ahorrar energía"
        case .openSystemPreferences: return "Abrir Ajustes del Sistema"
        }
    }
}

// MARK: - French Translations

extension L10nKey {
    var localizedFR: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "Aperçu"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Disque"
        case .battery: return "Batterie"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "Apps"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "En direct"
        case .preferences: return "Préférences"
        case .close: return "Fermer"

        // Status
        case .highLoad: return "Charge élevée"
        case .moderate: return "Modéré"
        case .optimal: return "Optimal"
        case .updatedEvery(let interval): return "Mise à jour toutes les \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "libre"
        case .freeSpace: return "libres"
        case .charging: return "En charge"
        case .notConnected: return "Non connecté"
        case .noDevice: return "Aucun appareil"
        case .devicesConnected(let count): return "\(count) connectés"
        case .systemIdle: return "Système inactif"
        case .silent: return "Silencieux"

        // CPU View
        case .cpuUsage: return "Utilisation CPU"
        case .cores(let count): return "\(count) cœurs"
        case .user: return "Utilisateur"
        case .system: return "Système"
        case .idle: return "Inactif"
        case .activityHistory: return "Historique d'Activité"

        // Memory View
        case .memoryTitle: return "Mémoire"
        case .used: return "Utilisée"
        case .cached: return "Cache"
        case .memoryPressure: return "Pression Mémoire"
        case .freeRAM: return "Libérer RAM"
        case .freeing: return "Libération..."
        case .freedMB(let mb): return "\(mb) Mo libérés"
        case .cacheOptimized: return "Cache déjà optimisé"
        case .operationCancelled: return "Opération annulée"
        case .errorMessage(let error): return "Erreur: \(error)"
        case .freeInactiveCache: return "Libère le cache système inactif"

        // Battery View
        case .acPower: return "Alimentation AC"
        case .noBatteryMessage: return "Ce Mac n'a pas de batterie interne"
        case .batteryTitle: return "Batterie"
        case .powerSource: return "Alimentation"
        case .timeToCharge: return "Temps de charge"
        case .timeRemaining: return "Restant"
        case .status: return "État"
        case .details: return "Détails"
        case .chargeLevel: return "Niveau de charge"
        case .batteryHealth: return "Santé de la Batterie"
        case .cycles: return "Cycles"
        case .health: return "Santé"
        case .capacity: return "Capacité"

        // Network View
        case .networkSpeed: return "Vitesse Réseau"
        case .download: return "Téléchargement"
        case .upload: return "Envoi"
        case .connectionDetails: return "Détails de Connexion"
        case .type: return "Type"
        case .interface: return "Interface"
        case .localIP: return "IP Locale"
        case .networkName: return "Réseau"
        case .connected: return "Connecté"
        case .disconnected: return "Déconnecté"

        // Bluetooth View
        case .active: return "Actif"
        case .disabled: return "Désactivé"
        case .noDevices: return "Aucun appareil"
        case .bluetoothDisabled: return "Bluetooth désactivé"
        case .noBluetoothDevices: return "Aucun appareil Bluetooth connecté"
        case .enableBluetooth: return "Activez Bluetooth pour voir les appareils"
        case .connectedDevices: return "Appareils Connectés"
        case .deviceConnected: return "Connecté"

        // Storage View
        case .available: return "disponibles"
        case .diskUsage: return "Utilisation Disque"
        case .total: return "Total"
        case .usedSpace: return "Utilisé"
        case .freeSpaceLabel: return "Libre"
        case .state: return "État"

        // System Info View
        case .processor: return "Processeur"
        case .model: return "Modèle"
        case .totalCores: return "Cœurs Totaux"
        case .activeCores: return "Cœurs Actifs"
        case .systemTitle: return "Système"
        case .userLabel: return "Utilisateur"
        case .uptime: return "Temps d'activité"
        case .totalRAM: return "RAM Totale"

        // Process View
        case .activeProcesses: return "Apps en cours"
        case .processCount(let count): return "\(count) apps"
        case .name: return "Nom"
        case .loading: return "Chargement..."
        case .noProcesses: return "Aucune app en cours"
        case .forceQuitConfirm: return "Forcer à quitter"
        case .forceQuit: return "Forcer à quitter"
        case .forceQuitMessage(let name): return "Voulez-vous forcer \"\(name)\" à quitter? Les modifications non enregistrées seront perdues."
        case .selectMode: return "Sélectionner"
        case .exitSelectMode: return "Terminé"
        case .closeSelected: return "Fermer Sélectionnées"
        case .selectedCount(let count): return "\(count) sélectionnées"
        case .forceQuitMultipleConfirm: return "Fermer Apps"
        case .forceQuitMultipleMessage(let count): return "Voulez-vous forcer \(count) apps à quitter? Les modifications non enregistrées seront perdues."
        case .selectAll: return "Toutes"

        // Temperature View
        case .fan: return "Ventilateur"
        case .highSpeed: return "Vitesse élevée"
        case .moderateSpeed: return "Vitesse modérée"
        case .silentSpeed: return "Silencieux"
        case .high: return "Élevée"
        case .normal: return "Normal"
        case .sensorsDisclaimer: return "Les capteurs peuvent ne pas être disponibles sur tous les Mac"

        // Preferences
        case .appearance: return "Apparence"
        case .theme: return "Thème"
        case .lightTheme: return "Clair"
        case .darkTheme: return "Sombre"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Animations réduites"
        case .disableMotion: return "Désactiver les effets de mouvement"
        case .general: return "Général"
        case .launchAtLogin: return "Lancer à l'ouverture"
        case .launchAtLoginDesc: return "Ouvrir automatiquement au démarrage du Mac"
        case .showInDock: return "Afficher dans le Dock"
        case .showInDockDesc: return "Afficher aussi l'icône dans le Dock"
        case .compactMode: return "Mode compact"
        case .compactModeDesc: return "Fenêtre plus petite avec moins de détails"
        case .refresh: return "Actualisation"
        case .refreshInterval: return "Intervalle d'actualisation"
        case .fasterMoreCPU: return "Plus rapide = plus de CPU"
        case .notifications: return "Notifications"
        case .enableNotifications: return "Activer les notifications"
        case .alertsThreshold: return "Alertes quand les seuils sont dépassés"
        case .cpuThreshold: return "Seuil CPU"
        case .ramThreshold: return "Seuil RAM"
        case .tempThreshold: return "Seuil Temp"
        case .setToZeroDisable: return "Mettre à 0 pour désactiver les alertes individuelles"
        case .temperatureUnit: return "Température"
        case .measurementUnit: return "Unité de mesure"
        case .resetPreferences: return "Réinitialiser les préférences"
        case .resetPreferencesDesc: return "Restaurer les préférences par défaut"
        case .cancel: return "Annuler"
        case .reset: return "Réinitialiser"
        case .resetConfirmTitle: return "Réinitialiser Préférences"
        case .resetConfirmMessage: return "Voulez-vous restaurer toutes les préférences aux valeurs par défaut?"
        case .support: return "Support"
        case .supportDev: return "Soutenir le développement"
        case .supportMessage: return "Si vous trouvez cette app utile, pensez à m'offrir un café!"
        case .buyCoffee: return "Offrez-moi un café"
        case .language: return "Langue"
        case .languageDesc: return "Langue d'affichage de l'app"

        // Storage Categories
        case .apps: return "Apps"
        case .documents: return "Documents"
        case .photos: return "Photos"
        case .movies: return "Films"
        case .music: return "Musique"
        case .other: return "Autre"

        // Bluetooth Device Types
        case .headphones: return "Casque"
        case .keyboard: return "Clavier"
        case .mouse: return "Souris"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Manette"
        case .phone: return "Téléphone"
        case .watch: return "Montre"
        case .speaker: return "Enceinte"
        case .unknownDevice: return "Appareil"

        // Power Sources
        case .batteryPower: return "Batterie"
        case .acPowerSource: return "Alimentation AC"
        case .upsPower: return "UPS"

        // Storage Health
        case .excellent: return "Excellent"
        case .good: return "Bon"
        case .warning: return "Attention"
        case .critical: return "Critique"

        // Power Settings
        case .powerSettingsTitle: return "Options d'Économie d'Énergie"
        case .dimDisplayOnBattery: return "Atténuer légèrement l'écran sur batterie"
        case .dimDisplayOnBatteryDesc: return "Réduit la luminosité lorsque non connecté"
        case .preventSleepOnAC: return "Empêcher la veille auto sur secteur"
        case .preventSleepOnACDesc: return "Lorsque connecté et l'écran est éteint"
        case .diskSleepTitle: return "Mettre les disques en veille"
        case .diskSleepDesc: return "Lorsque possible"
        case .diskSleepNever: return "Jamais"
        case .diskSleepWhenPossible: return "Lorsque possible"
        case .wakeNetworkTitle: return "Réveiller pour l'accès réseau"
        case .wakeNetworkDesc: return "Autoriser l'activité réseau en veille"
        case .wakeNetworkNever: return "Jamais"
        case .wakeNetworkOnlyAC: return "Uniquement sur secteur"
        case .wakeNetworkAlways: return "Toujours"
        case .optimizeVideoStreaming: return "Optimiser le streaming vidéo sur batterie"
        case .optimizeVideoStreamingDesc: return "Utiliser SDR au lieu de HDR pour économiser"
        case .openSystemPreferences: return "Ouvrir Réglages Système"
        }
    }
}

// MARK: - German Translations

extension L10nKey {
    var localizedDE: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "Übersicht"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Speicher"
        case .battery: return "Batterie"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "Apps"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "Live"
        case .preferences: return "Einstellungen"
        case .close: return "Schließen"

        // Status
        case .highLoad: return "Hohe Last"
        case .moderate: return "Moderat"
        case .optimal: return "Optimal"
        case .updatedEvery(let interval): return "Aktualisiert alle \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "frei"
        case .freeSpace: return "frei"
        case .charging: return "Wird geladen"
        case .notConnected: return "Nicht verbunden"
        case .noDevice: return "Kein Gerät"
        case .devicesConnected(let count): return "\(count) verbunden"
        case .systemIdle: return "System inaktiv"
        case .silent: return "Leise"

        // CPU View
        case .cpuUsage: return "CPU-Auslastung"
        case .cores(let count): return "\(count) Kerne"
        case .user: return "Benutzer"
        case .system: return "System"
        case .idle: return "Leerlauf"
        case .activityHistory: return "Aktivitätsverlauf"

        // Memory View
        case .memoryTitle: return "Speicher"
        case .used: return "Belegt"
        case .cached: return "Cache"
        case .memoryPressure: return "Speicherdruck"
        case .freeRAM: return "RAM freigeben"
        case .freeing: return "Freigeben..."
        case .freedMB(let mb): return "\(mb) MB freigegeben"
        case .cacheOptimized: return "Cache bereits optimiert"
        case .operationCancelled: return "Vorgang abgebrochen"
        case .errorMessage(let error): return "Fehler: \(error)"
        case .freeInactiveCache: return "Inaktiven System-Cache freigeben"

        // Battery View
        case .acPower: return "Netzteil"
        case .noBatteryMessage: return "Dieser Mac hat keine interne Batterie"
        case .batteryTitle: return "Batterie"
        case .powerSource: return "Stromquelle"
        case .timeToCharge: return "Zeit zum Laden"
        case .timeRemaining: return "Verbleibend"
        case .status: return "Status"
        case .details: return "Details"
        case .chargeLevel: return "Ladestand"
        case .batteryHealth: return "Batteriezustand"
        case .cycles: return "Zyklen"
        case .health: return "Zustand"
        case .capacity: return "Kapazität"

        // Network View
        case .networkSpeed: return "Netzwerkgeschwindigkeit"
        case .download: return "Download"
        case .upload: return "Upload"
        case .connectionDetails: return "Verbindungsdetails"
        case .type: return "Typ"
        case .interface: return "Schnittstelle"
        case .localIP: return "Lokale IP"
        case .networkName: return "Netzwerk"
        case .connected: return "Verbunden"
        case .disconnected: return "Getrennt"

        // Bluetooth View
        case .active: return "Aktiv"
        case .disabled: return "Deaktiviert"
        case .noDevices: return "Keine Geräte"
        case .bluetoothDisabled: return "Bluetooth deaktiviert"
        case .noBluetoothDevices: return "Keine Bluetooth-Geräte verbunden"
        case .enableBluetooth: return "Bluetooth aktivieren, um Geräte zu sehen"
        case .connectedDevices: return "Verbundene Geräte"
        case .deviceConnected: return "Verbunden"

        // Storage View
        case .available: return "verfügbar"
        case .diskUsage: return "Speichernutzung"
        case .total: return "Gesamt"
        case .usedSpace: return "Belegt"
        case .freeSpaceLabel: return "Frei"
        case .state: return "Status"

        // System Info View
        case .processor: return "Prozessor"
        case .model: return "Modell"
        case .totalCores: return "Kerne Gesamt"
        case .activeCores: return "Aktive Kerne"
        case .systemTitle: return "System"
        case .userLabel: return "Benutzer"
        case .uptime: return "Laufzeit"
        case .totalRAM: return "RAM Gesamt"

        // Process View
        case .activeProcesses: return "Laufende Apps"
        case .processCount(let count): return "\(count) Apps"
        case .name: return "Name"
        case .loading: return "Laden..."
        case .noProcesses: return "Keine Apps aktiv"
        case .forceQuitConfirm: return "Sofort beenden"
        case .forceQuit: return "Sofort beenden"
        case .forceQuitMessage(let name): return "Möchten Sie \"\(name)\" sofort beenden? Nicht gespeicherte Änderungen gehen verloren."
        case .selectMode: return "Auswählen"
        case .exitSelectMode: return "Fertig"
        case .closeSelected: return "Ausgewählte schließen"
        case .selectedCount(let count): return "\(count) ausgewählt"
        case .forceQuitMultipleConfirm: return "Apps beenden"
        case .forceQuitMultipleMessage(let count): return "Möchten Sie \(count) Apps sofort beenden? Nicht gespeicherte Änderungen gehen verloren."
        case .selectAll: return "Alle"

        // Temperature View
        case .fan: return "Lüfter"
        case .highSpeed: return "Hohe Geschwindigkeit"
        case .moderateSpeed: return "Moderate Geschwindigkeit"
        case .silentSpeed: return "Leise"
        case .high: return "Hoch"
        case .normal: return "Normal"
        case .sensorsDisclaimer: return "Sensoren sind möglicherweise nicht auf allen Macs verfügbar"

        // Preferences
        case .appearance: return "Erscheinungsbild"
        case .theme: return "Thema"
        case .lightTheme: return "Hell"
        case .darkTheme: return "Dunkel"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Reduzierte Animationen"
        case .disableMotion: return "Bewegungseffekte deaktivieren"
        case .general: return "Allgemein"
        case .launchAtLogin: return "Bei Anmeldung starten"
        case .launchAtLoginDesc: return "Automatisch beim Mac-Start öffnen"
        case .showInDock: return "Im Dock anzeigen"
        case .showInDockDesc: return "Symbol auch im Dock anzeigen"
        case .compactMode: return "Kompaktmodus"
        case .compactModeDesc: return "Kleineres Fenster mit weniger Details"
        case .refresh: return "Aktualisierung"
        case .refreshInterval: return "Aktualisierungsintervall"
        case .fasterMoreCPU: return "Schneller = mehr CPU"
        case .notifications: return "Benachrichtigungen"
        case .enableNotifications: return "Benachrichtigungen aktivieren"
        case .alertsThreshold: return "Warnungen bei Überschreitung der Schwellenwerte"
        case .cpuThreshold: return "CPU-Schwelle"
        case .ramThreshold: return "RAM-Schwelle"
        case .tempThreshold: return "Temp-Schwelle"
        case .setToZeroDisable: return "Auf 0 setzen, um einzelne Warnungen zu deaktivieren"
        case .temperatureUnit: return "Temperatur"
        case .measurementUnit: return "Maßeinheit"
        case .resetPreferences: return "Einstellungen zurücksetzen"
        case .resetPreferencesDesc: return "Standardeinstellungen wiederherstellen"
        case .cancel: return "Abbrechen"
        case .reset: return "Zurücksetzen"
        case .resetConfirmTitle: return "Einstellungen zurücksetzen"
        case .resetConfirmMessage: return "Möchten Sie alle Einstellungen auf die Standardwerte zurücksetzen?"
        case .support: return "Support"
        case .supportDev: return "Entwicklung unterstützen"
        case .supportMessage: return "Wenn Sie diese App nützlich finden, spendieren Sie mir einen Kaffee!"
        case .buyCoffee: return "Spendier mir einen Kaffee"
        case .language: return "Sprache"
        case .languageDesc: return "Anzeigesprache der App"

        // Storage Categories
        case .apps: return "Apps"
        case .documents: return "Dokumente"
        case .photos: return "Fotos"
        case .movies: return "Filme"
        case .music: return "Musik"
        case .other: return "Andere"

        // Bluetooth Device Types
        case .headphones: return "Kopfhörer"
        case .keyboard: return "Tastatur"
        case .mouse: return "Maus"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Gamepad"
        case .phone: return "Telefon"
        case .watch: return "Uhr"
        case .speaker: return "Lautsprecher"
        case .unknownDevice: return "Gerät"

        // Power Sources
        case .batteryPower: return "Batterie"
        case .acPowerSource: return "Netzteil"
        case .upsPower: return "USV"

        // Storage Health
        case .excellent: return "Ausgezeichnet"
        case .good: return "Gut"
        case .warning: return "Warnung"
        case .critical: return "Kritisch"

        // Power Settings
        case .powerSettingsTitle: return "Energiesparoptionen"
        case .dimDisplayOnBattery: return "Display bei Akkubetrieb leicht abdunkeln"
        case .dimDisplayOnBatteryDesc: return "Reduziert die Helligkeit ohne Netzteil"
        case .preventSleepOnAC: return "Automatischen Ruhezustand am Netzteil verhindern"
        case .preventSleepOnACDesc: return "Bei angeschlossenem Netzteil und ausgeschaltetem Display"
        case .diskSleepTitle: return "Festplatten in den Ruhezustand versetzen"
        case .diskSleepDesc: return "Wenn möglich"
        case .diskSleepNever: return "Nie"
        case .diskSleepWhenPossible: return "Wenn möglich"
        case .wakeNetworkTitle: return "Für Netzwerkzugriff aufwecken"
        case .wakeNetworkDesc: return "Netzwerkaktivität im Ruhezustand erlauben"
        case .wakeNetworkNever: return "Nie"
        case .wakeNetworkOnlyAC: return "Nur am Netzteil"
        case .wakeNetworkAlways: return "Immer"
        case .optimizeVideoStreaming: return "Video-Streaming bei Akkubetrieb optimieren"
        case .optimizeVideoStreamingDesc: return "SDR statt HDR verwenden, um Energie zu sparen"
        case .openSystemPreferences: return "Systemeinstellungen öffnen"
        }
    }
}

// MARK: - Portuguese Translations

extension L10nKey {
    var localizedPT: String {
        switch self {
        // Navigation/Tabs
        case .overview: return "Visão Geral"
        case .cpu: return "CPU"
        case .memory: return "RAM"
        case .storage: return "Disco"
        case .battery: return "Bateria"
        case .network: return "Wi-Fi"
        case .bluetooth: return "Bluetooth"
        case .systemInfo: return "Info"
        case .processes: return "Apps"
        case .temperature: return "Temp"

        // General UI
        case .systemMonitor: return "System Monitor"
        case .live: return "Ao vivo"
        case .preferences: return "Preferências"
        case .close: return "Fechar"

        // Status
        case .highLoad: return "Carga alta"
        case .moderate: return "Moderado"
        case .optimal: return "Ótimo"
        case .updatedEvery(let interval): return "Atualizado a cada \(interval)"
        case .customSoftware: return "Software & IT Consulting"

        // Overview
        case .free: return "livre"
        case .freeSpace: return "livres"
        case .charging: return "Carregando"
        case .notConnected: return "Não conectado"
        case .noDevice: return "Nenhum dispositivo"
        case .devicesConnected(let count): return "\(count) conectados"
        case .systemIdle: return "Sistema inativo"
        case .silent: return "Silencioso"

        // CPU View
        case .cpuUsage: return "Uso da CPU"
        case .cores(let count): return "\(count) núcleos"
        case .user: return "Usuário"
        case .system: return "Sistema"
        case .idle: return "Inativo"
        case .activityHistory: return "Histórico de Atividade"

        // Memory View
        case .memoryTitle: return "Memória"
        case .used: return "Usada"
        case .cached: return "Cache"
        case .memoryPressure: return "Pressão da Memória"
        case .freeRAM: return "Liberar RAM"
        case .freeing: return "Liberando..."
        case .freedMB(let mb): return "\(mb) MB liberados"
        case .cacheOptimized: return "Cache já otimizado"
        case .operationCancelled: return "Operação cancelada"
        case .errorMessage(let error): return "Erro: \(error)"
        case .freeInactiveCache: return "Libera o cache inativo do sistema"

        // Battery View
        case .acPower: return "Alimentação AC"
        case .noBatteryMessage: return "Este Mac não tem bateria interna"
        case .batteryTitle: return "Bateria"
        case .powerSource: return "Fonte de Energia"
        case .timeToCharge: return "Tempo para carregar"
        case .timeRemaining: return "Restante"
        case .status: return "Estado"
        case .details: return "Detalhes"
        case .chargeLevel: return "Nível de carga"
        case .batteryHealth: return "Saúde da Bateria"
        case .cycles: return "Ciclos"
        case .health: return "Saúde"
        case .capacity: return "Capacidade"

        // Network View
        case .networkSpeed: return "Velocidade da Rede"
        case .download: return "Download"
        case .upload: return "Upload"
        case .connectionDetails: return "Detalhes da Conexão"
        case .type: return "Tipo"
        case .interface: return "Interface"
        case .localIP: return "IP Local"
        case .networkName: return "Rede"
        case .connected: return "Conectado"
        case .disconnected: return "Desconectado"

        // Bluetooth View
        case .active: return "Ativo"
        case .disabled: return "Desativado"
        case .noDevices: return "Nenhum dispositivo"
        case .bluetoothDisabled: return "Bluetooth desativado"
        case .noBluetoothDevices: return "Nenhum dispositivo Bluetooth conectado"
        case .enableBluetooth: return "Ative o Bluetooth para ver dispositivos"
        case .connectedDevices: return "Dispositivos Conectados"
        case .deviceConnected: return "Conectado"

        // Storage View
        case .available: return "disponíveis"
        case .diskUsage: return "Uso do Disco"
        case .total: return "Total"
        case .usedSpace: return "Usado"
        case .freeSpaceLabel: return "Livre"
        case .state: return "Estado"

        // System Info View
        case .processor: return "Processador"
        case .model: return "Modelo"
        case .totalCores: return "Núcleos Totais"
        case .activeCores: return "Núcleos Ativos"
        case .systemTitle: return "Sistema"
        case .userLabel: return "Usuário"
        case .uptime: return "Tempo ativo"
        case .totalRAM: return "RAM Total"

        // Process View
        case .activeProcesses: return "Apps em Execução"
        case .processCount(let count): return "\(count) apps"
        case .name: return "Nome"
        case .loading: return "Carregando..."
        case .noProcesses: return "Nenhuma app em execução"
        case .forceQuitConfirm: return "Forçar Encerramento"
        case .forceQuit: return "Forçar Encerramento"
        case .forceQuitMessage(let name): return "Deseja forçar o encerramento de \"\(name)\"? As alterações não salvas serão perdidas."
        case .selectMode: return "Selecionar"
        case .exitSelectMode: return "Concluído"
        case .closeSelected: return "Fechar Selecionadas"
        case .selectedCount(let count): return "\(count) selecionadas"
        case .forceQuitMultipleConfirm: return "Fechar Apps"
        case .forceQuitMultipleMessage(let count): return "Deseja forçar o encerramento de \(count) apps? As alterações não salvas serão perdidas."
        case .selectAll: return "Todas"

        // Temperature View
        case .fan: return "Ventoinha"
        case .highSpeed: return "Alta velocidade"
        case .moderateSpeed: return "Velocidade moderada"
        case .silentSpeed: return "Silencioso"
        case .high: return "Alta"
        case .normal: return "Normal"
        case .sensorsDisclaimer: return "Os sensores podem não estar disponíveis em todos os Macs"

        // Preferences
        case .appearance: return "Aparência"
        case .theme: return "Tema"
        case .lightTheme: return "Claro"
        case .darkTheme: return "Escuro"
        case .autoTheme: return "Auto"
        case .reducedAnimations: return "Animações reduzidas"
        case .disableMotion: return "Desativar efeitos de movimento"
        case .general: return "Geral"
        case .launchAtLogin: return "Iniciar no login"
        case .launchAtLoginDesc: return "Abrir automaticamente ao iniciar o Mac"
        case .showInDock: return "Mostrar no Dock"
        case .showInDockDesc: return "Mostrar ícone também no Dock"
        case .compactMode: return "Modo compacto"
        case .compactModeDesc: return "Janela menor com menos detalhes"
        case .refresh: return "Atualização"
        case .refreshInterval: return "Intervalo de atualização"
        case .fasterMoreCPU: return "Mais rápido = mais CPU"
        case .notifications: return "Notificações"
        case .enableNotifications: return "Ativar notificações"
        case .alertsThreshold: return "Alertas quando os limites são excedidos"
        case .cpuThreshold: return "Limite CPU"
        case .ramThreshold: return "Limite RAM"
        case .tempThreshold: return "Limite Temp"
        case .setToZeroDisable: return "Defina como 0 para desativar alertas individuais"
        case .temperatureUnit: return "Temperatura"
        case .measurementUnit: return "Unidade de medida"
        case .resetPreferences: return "Redefinir preferências"
        case .resetPreferencesDesc: return "Restaurar preferências padrão"
        case .cancel: return "Cancelar"
        case .reset: return "Redefinir"
        case .resetConfirmTitle: return "Redefinir Preferências"
        case .resetConfirmMessage: return "Deseja restaurar todas as preferências para os valores padrão?"
        case .support: return "Suporte"
        case .supportDev: return "Apoie o desenvolvimento"
        case .supportMessage: return "Se você acha este app útil, considere me pagar um café!"
        case .buyCoffee: return "Me pague um café"
        case .language: return "Idioma"
        case .languageDesc: return "Idioma de exibição do app"

        // Storage Categories
        case .apps: return "Apps"
        case .documents: return "Documentos"
        case .photos: return "Fotos"
        case .movies: return "Filmes"
        case .music: return "Música"
        case .other: return "Outro"

        // Bluetooth Device Types
        case .headphones: return "Fones"
        case .keyboard: return "Teclado"
        case .mouse: return "Mouse"
        case .trackpad: return "Trackpad"
        case .gamepad: return "Controle"
        case .phone: return "Telefone"
        case .watch: return "Relógio"
        case .speaker: return "Alto-falante"
        case .unknownDevice: return "Dispositivo"

        // Power Sources
        case .batteryPower: return "Bateria"
        case .acPowerSource: return "Alimentação AC"
        case .upsPower: return "UPS"

        // Storage Health
        case .excellent: return "Excelente"
        case .good: return "Bom"
        case .warning: return "Atenção"
        case .critical: return "Crítico"

        // Power Settings
        case .powerSettingsTitle: return "Opções de Economia de Energia"
        case .dimDisplayOnBattery: return "Escurecer levemente a tela na bateria"
        case .dimDisplayOnBatteryDesc: return "Reduz o brilho quando não conectado"
        case .preventSleepOnAC: return "Evitar repouso automático no adaptador"
        case .preventSleepOnACDesc: return "Quando conectado e a tela está desligada"
        case .diskSleepTitle: return "Colocar discos em repouso"
        case .diskSleepDesc: return "Quando possível"
        case .diskSleepNever: return "Nunca"
        case .diskSleepWhenPossible: return "Quando possível"
        case .wakeNetworkTitle: return "Ativar para acesso à rede"
        case .wakeNetworkDesc: return "Permitir atividade de rede em repouso"
        case .wakeNetworkNever: return "Nunca"
        case .wakeNetworkOnlyAC: return "Apenas no adaptador"
        case .wakeNetworkAlways: return "Sempre"
        case .optimizeVideoStreaming: return "Otimizar streaming de vídeo na bateria"
        case .optimizeVideoStreamingDesc: return "Usar SDR em vez de HDR para economizar energia"
        case .openSystemPreferences: return "Abrir Ajustes do Sistema"
        }
    }
}

// MARK: - Testi indicizzati dall'italiano

private let italianKeyed: [String: [AppLanguage: String]] = [
    "Preferenze...": [.english: "Preferences...", .spanish: "Preferencias...", .french: "Préférences...", .german: "Einstellungen...", .portuguese: "Preferências..."],
    "Preferenze": [.english: "Preferences", .spanish: "Preferencias", .french: "Préférences", .german: "Einstellungen", .portuguese: "Preferências"],
    "Informazioni su System Monitor": [.english: "About System Monitor", .spanish: "Acerca de System Monitor", .french: "À propos de System Monitor", .german: "Über System Monitor", .portuguese: "Sobre o System Monitor"],
    "Visita pasqualepillitteri.it": [.english: "Visit pasqualepillitteri.it", .spanish: "Visitar pasqualepillitteri.it", .french: "Visiter pasqualepillitteri.it", .german: "pasqualepillitteri.it besuchen", .portuguese: "Visitar pasqualepillitteri.it"],
    "Esci": [.english: "Quit", .spanish: "Salir", .french: "Quitter", .german: "Beenden", .portuguese: "Sair"],
    "Versione": [.english: "Version", .spanish: "Versión", .french: "Version", .german: "Version", .portuguese: "Versão"],
    "Monitoraggio in tempo reale delle risorse di sistema.": [.english: "Real-time monitoring of system resources.", .spanish: "Monitorización en tiempo real de los recursos del sistema.", .french: "Surveillance en temps réel des ressources système.", .german: "Echtzeitüberwachung der Systemressourcen.", .portuguese: "Monitoramento em tempo real dos recursos do sistema."],
    "Sviluppato da": [.english: "Developed by", .spanish: "Desarrollado por", .french: "Développé par", .german: "Entwickelt von", .portuguese: "Desenvolvido por"],
    "Recenti": [.english: "Recent", .spanish: "Recientes", .french: "Récents", .german: "Zuletzt", .portuguese: "Recentes"],
    "cicli": [.english: "cycles", .spanish: "ciclos", .french: "cycles", .german: "Zyklen", .portuguese: "ciclos"],
    "Processo principale": [.english: "Top Process", .spanish: "Proceso principal", .french: "Processus principal", .german: "Top-Prozess", .portuguese: "Processo principal"],
    "Impostazioni": [.english: "Settings", .spanish: "Ajustes", .french: "Réglages", .german: "Einstellungen", .portuguese: "Ajustes"],
    "Tema": [.english: "Theme", .spanish: "Tema", .french: "Thème", .german: "Design", .portuguese: "Tema"],
    "Standby Ora": [.english: "Sleep Now", .spanish: "Reposo", .french: "Veille", .german: "Ruhezustand", .portuguese: "Repouso"],
    "No Standby": [.english: "Keep Awake", .spanish: "Sin reposo", .french: "Sans veille", .german: "Wach halten", .portuguese: "Sem repouso"],
    "Riavvia": [.english: "Restart", .spanish: "Reiniciar", .french: "Redémarrer", .german: "Neustart", .portuguese: "Reiniciar"],
    "Spegni": [.english: "Shut Down", .spanish: "Apagar", .french: "Éteindre", .german: "Ausschalten", .portuguese: "Desligar"],
    "Logout": [.english: "Log Out", .spanish: "Cerrar sesión", .french: "Déconnexion", .german: "Abmelden", .portuguese: "Encerrar sessão"],
    "Stima": [.english: "Estimate", .spanish: "Estimación", .french: "Estimation", .german: "Schätzung", .portuguese: "Estimativa"],
    "Avviso temperatura non disponibile: su Apple Silicon i valori sono stimati": [.english: "Temperature alert unavailable: values are estimated on Apple Silicon", .spanish: "Aviso de temperatura no disponible: en Apple Silicon los valores son estimados", .french: "Alerte de température indisponible : valeurs estimées sur Apple Silicon", .german: "Temperaturwarnung nicht verfügbar: Werte auf Apple Silicon sind geschätzt", .portuguese: "Alerta de temperatura indisponível: no Apple Silicon os valores são estimados"],
    "Tutti": [.english: "All", .spanish: "Todos", .french: "Tous", .german: "Alle", .portuguese: "Todos"],
    "App": [.english: "Apps", .spanish: "Apps", .french: "Apps", .german: "Apps", .portuguese: "Apps"],
    "Documenti": [.english: "Documents", .spanish: "Documentos", .french: "Documents", .german: "Dokumente", .portuguese: "Documentos"],
    "Immagini": [.english: "Images", .spanish: "Imágenes", .french: "Images", .german: "Bilder", .portuguese: "Imagens"],
    "Video": [.english: "Videos", .spanish: "Vídeos", .french: "Vidéos", .german: "Videos", .portuguese: "Vídeos"],
    "Audio": [.english: "Audio", .spanish: "Audio", .french: "Audio", .german: "Audio", .portuguese: "Áudio"],
    "Cartelle": [.english: "Folders", .spanish: "Carpetas", .french: "Dossiers", .german: "Ordner", .portuguese: "Pastas"],
    "Server": [.english: "Servers", .spanish: "Servidores", .french: "Serveurs", .german: "Server", .portuguese: "Servidores"],
    "Nessun elemento recente": [.english: "No recent items", .spanish: "No hay elementos recientes", .french: "Aucun élément récent", .german: "Keine zuletzt verwendeten Objekte", .portuguese: "Nenhum item recente"],
    "Nessuna app recente": [.english: "No recent apps", .spanish: "No hay apps recientes", .french: "Aucune app récente", .german: "Keine zuletzt verwendeten Apps", .portuguese: "Nenhum app recente"],
    "Nessun documento recente": [.english: "No recent documents", .spanish: "No hay documentos recientes", .french: "Aucun document récent", .german: "Keine zuletzt verwendeten Dokumente", .portuguese: "Nenhum documento recente"],
    "Nessuna immagine recente": [.english: "No recent images", .spanish: "No hay imágenes recientes", .french: "Aucune image récente", .german: "Keine zuletzt verwendeten Bilder", .portuguese: "Nenhuma imagem recente"],
    "Nessun video recente": [.english: "No recent videos", .spanish: "No hay vídeos recientes", .french: "Aucune vidéo récente", .german: "Keine zuletzt verwendeten Videos", .portuguese: "Nenhum vídeo recente"],
    "Nessun audio recente": [.english: "No recent audio", .spanish: "No hay audio reciente", .french: "Aucun audio récent", .german: "Keine zuletzt verwendeten Audiodateien", .portuguese: "Nenhum áudio recente"],
    "Nessuna cartella recente": [.english: "No recent folders", .spanish: "No hay carpetas recientes", .french: "Aucun dossier récent", .german: "Keine zuletzt verwendeten Ordner", .portuguese: "Nenhuma pasta recente"],
    "Nessun server connesso": [.english: "No connected servers", .spanish: "No hay servidores conectados", .french: "Aucun serveur connecté", .german: "Keine Server verbunden", .portuguese: "Nenhum servidor conectado"],
    "In esecuzione": [.english: "Running", .spanish: "En ejecución", .french: "En cours", .german: "Aktiv", .portuguese: "Em execução"],
    "Applicazioni": [.english: "Applications", .spanish: "Aplicaciones", .french: "Applications", .german: "Programme", .portuguese: "Aplicativos"],
    "Disco esterno": [.english: "External disk", .spanish: "Disco externo", .french: "Disque externe", .german: "Externes Laufwerk", .portuguese: "Disco externo"],
    "Server di rete": [.english: "Network server", .spanish: "Servidor de red", .french: "Serveur réseau", .german: "Netzwerkserver", .portuguese: "Servidor de rede"],
    "Calcolo in corso...": [.english: "Calculating...", .spanish: "Calculando...", .french: "Calcul en cours...", .german: "Wird berechnet...", .portuguese: "Calculando..."],
    "Caricamento...": [.english: "Loading...", .spanish: "Cargando...", .french: "Chargement...", .german: "Laden...", .portuguese: "Carregando..."],
    "Collegato": [.english: "Plugged in", .spanish: "Conectado", .french: "Branché", .german: "Angeschlossen", .portuguese: "Conectado"],
    "Carica completa": [.english: "Fully charged", .spanish: "Carga completa", .french: "Charge complète", .german: "Vollständig geladen", .portuguese: "Carga completa"],
    "In carica": [.english: "Charging", .spanish: "Cargando", .french: "En charge", .german: "Wird geladen", .portuguese: "Carregando"],
    "In uso": [.english: "In use", .spanish: "En uso", .french: "En cours d'utilisation", .german: "In Verwendung", .portuguese: "Em uso"],
    "Normale": [.english: "Normal", .spanish: "Normal", .french: "Normal", .german: "Normal", .portuguese: "Normal"],
    "Usata": [.english: "Worn", .spanish: "Desgastada", .french: "Usée", .german: "Abgenutzt", .portuguese: "Desgastada"],
    "Da sostituire": [.english: "Replace", .spanish: "Sustituir", .french: "À remplacer", .german: "Ersetzen", .portuguese: "Substituir"],
    "Batteria": [.english: "Battery", .spanish: "Batería", .french: "Batterie", .german: "Batterie", .portuguese: "Bateria"],
    "Alimentazione AC": [.english: "AC Power", .spanish: "Corriente", .french: "Secteur", .german: "Netzteil", .portuguese: "Energia AC"],
    "Sconosciuto": [.english: "Unknown", .spanish: "Desconocido", .french: "Inconnu", .german: "Unbekannt", .portuguese: "Desconhecido"],
    "Cuffie": [.english: "Headphones", .spanish: "Auriculares", .french: "Casque", .german: "Kopfhörer", .portuguese: "Fones"],
    "Auricolari": [.english: "Earbuds", .spanish: "Auriculares intraurales", .french: "Écouteurs", .german: "Ohrhörer", .portuguese: "Fones intra-auriculares"],
    "Altoparlante": [.english: "Speaker", .spanish: "Altavoz", .french: "Enceinte", .german: "Lautsprecher", .portuguese: "Alto-falante"],
    "Tastiera": [.english: "Keyboard", .spanish: "Teclado", .french: "Clavier", .german: "Tastatur", .portuguese: "Teclado"],
    "Mouse": [.english: "Mouse", .spanish: "Ratón", .french: "Souris", .german: "Maus", .portuguese: "Mouse"],
    "Controller": [.english: "Controller", .spanish: "Mando", .french: "Manette", .german: "Controller", .portuguese: "Controle"],
    "Telefono": [.english: "Phone", .spanish: "Teléfono", .french: "Téléphone", .german: "Telefon", .portuguese: "Telefone"],
    "Orologio": [.english: "Watch", .spanish: "Reloj", .french: "Montre", .german: "Uhr", .portuguese: "Relógio"],
    "Altro": [.english: "Other", .spanish: "Otros", .french: "Autre", .german: "Andere", .portuguese: "Outros"],
    "Cellulare": [.english: "Cellular", .spanish: "Celular", .french: "Cellulaire", .german: "Mobilfunk", .portuguese: "Celular"],
    "Disconnesso": [.english: "Disconnected", .spanish: "Desconectado", .french: "Déconnecté", .german: "Getrennt", .portuguese: "Desconectado"],
    "Filmati": [.english: "Movies", .spanish: "Películas", .french: "Films", .german: "Filme", .portuguese: "Filmes"],
    "Buono": [.english: "Good", .spanish: "Bueno", .french: "Bon", .german: "Gut", .portuguese: "Bom"],
    "Attenzione": [.english: "Warning", .spanish: "Atención", .french: "Attention", .german: "Warnung", .portuguese: "Atenção"],
    "Critico": [.english: "Critical", .spanish: "Crítico", .french: "Critique", .german: "Kritisch", .portuguese: "Crítico"],
    "g": [.english: "d", .spanish: "d", .french: "j", .german: "T", .portuguese: "d"],
    "prestazioni": [.english: "performance", .spanish: "rendimiento", .french: "performance", .german: "Leistung", .portuguese: "desempenho"],
    "efficienza": [.english: "efficiency", .spanish: "eficiencia", .french: "efficacité", .german: "Effizienz", .portuguese: "eficiência"],
    "porte": [.english: "ports", .spanish: "puertos", .french: "ports", .german: "Anschlüsse", .portuguese: "portas"],
    "dispositivi": [.english: "devices", .spanish: "dispositivos", .french: "appareils", .german: "Geräte", .portuguese: "dispositivos"],
    "Nessun dispositivo": [.english: "No devices", .spanish: "Sin dispositivos", .french: "Aucun appareil", .german: "Keine Geräte", .portuguese: "Nenhum dispositivo"],
    "Integrata": [.english: "Built-in", .spanish: "Integrada", .french: "Intégrée", .german: "Integriert", .portuguese: "Integrada"],
    "Integrata (Apple Silicon)": [.english: "Built-in (Apple Silicon)", .spanish: "Integrada (Apple Silicon)", .french: "Intégrée (Apple Silicon)", .german: "Integriert (Apple Silicon)", .portuguese: "Integrada (Apple Silicon)"],
    "Altoparlanti integrati": [.english: "Built-in speakers", .spanish: "Altavoces integrados", .french: "Haut-parleurs intégrés", .german: "Integrierte Lautsprecher", .portuguese: "Alto-falantes integrados"],
    "Microfono integrato": [.english: "Built-in microphone", .spanish: "Micrófono integrado", .french: "Microphone intégré", .german: "Integriertes Mikrofon", .portuguese: "Microfone integrado"],
    "Disponibile": [.english: "Available", .spanish: "Disponible", .french: "Disponible", .german: "Verfügbar", .portuguese: "Disponível"],
    "Non disponibile": [.english: "Not available", .spanish: "No disponible", .french: "Non disponible", .german: "Nicht verfügbar", .portuguese: "Indisponível"],
    "Supportato": [.english: "Supported", .spanish: "Compatible", .french: "Pris en charge", .german: "Unterstützt", .portuguese: "Compatível"],
    "Attivo ✓": [.english: "On ✓", .spanish: "Activado ✓", .french: "Activé ✓", .german: "Aktiv ✓", .portuguese: "Ativo ✓"],
    "Disattivato": [.english: "Off", .spanish: "Desactivado", .french: "Désactivé", .german: "Deaktiviert", .portuguese: "Desativado"],
    "Architettura": [.english: "Architecture", .spanish: "Arquitectura", .french: "Architecture", .german: "Architektur", .portuguese: "Arquitetura"],
    "Numero totale di Core": [.english: "Total cores", .spanish: "Núcleos totales", .french: "Nombre de cœurs", .german: "Kerne gesamt", .portuguese: "Total de núcleos"],
    "Hardware": [.english: "Hardware", .spanish: "Hardware", .french: "Matériel", .german: "Hardware", .portuguese: "Hardware"],
    "Identificatore modello": [.english: "Model identifier", .spanish: "Identificador del modelo", .french: "Identifiant du modèle", .german: "Modellkennung", .portuguese: "Identificador do modelo"],
    "Numero modello": [.english: "Model number", .spanish: "Número de modelo", .french: "Numéro de modèle", .german: "Modellnummer", .portuguese: "Número do modelo"],
    "Numero di serie": [.english: "Serial number", .spanish: "Número de serie", .french: "Numéro de série", .german: "Seriennummer", .portuguese: "Número de série"],
    "Versione firmware": [.english: "Firmware version", .spanish: "Versión de firmware", .french: "Version du firmware", .german: "Firmware-Version", .portuguese: "Versão do firmware"],
    "Caricatore OS": [.english: "OS loader", .spanish: "Cargador del SO", .french: "Chargeur d'OS", .german: "OS-Loader", .portuguese: "Carregador do SO"],
    "UDID provisioning": [.english: "Provisioning UDID", .spanish: "UDID de aprovisionamiento", .french: "UDID de provisionnement", .german: "Provisioning-UDID", .portuguese: "UDID de provisionamento"],
    "Blocco attivazione": [.english: "Activation Lock", .spanish: "Bloqueo de activación", .french: "Verrouillage d'activation", .german: "Aktivierungssperre", .portuguese: "Bloqueio de ativação"],
    "Avvio": [.english: "Boot", .spanish: "Arranque", .french: "Démarrage", .german: "Start", .portuguese: "Inicialização"],
    "Risoluzione": [.english: "Resolution", .spanish: "Resolución", .french: "Résolution", .german: "Auflösung", .portuguese: "Resolução"],
    "Scala": [.english: "Scale", .spanish: "Escala", .french: "Échelle", .german: "Skalierung", .portuguese: "Escala"],
    "Profondità colore": [.english: "Color depth", .spanish: "Profundidad de color", .french: "Profondeur des couleurs", .german: "Farbtiefe", .portuguese: "Profundidade de cor"],
    "Grafica": [.english: "Graphics", .spanish: "Gráficos", .french: "Graphismes", .german: "Grafik", .portuguese: "Gráficos"],
    "Temperatura": [.english: "Temperature", .spanish: "Temperatura", .french: "Température", .german: "Temperatur", .portuguese: "Temperatura"],
    "Sicurezza": [.english: "Security", .spanish: "Seguridad", .french: "Sécurité", .german: "Sicherheit", .portuguese: "Segurança"],
    "Memoria RAM": [.english: "RAM", .spanish: "Memoria RAM", .french: "Mémoire RAM", .german: "Arbeitsspeicher", .portuguese: "Memória RAM"],
    "Totale": [.english: "Total", .spanish: "Total", .french: "Total", .german: "Gesamt", .portuguese: "Total"],
    "Configurazione": [.english: "Configuration", .spanish: "Configuración", .french: "Configuration", .german: "Konfiguration", .portuguese: "Configuração"],
    "Tipo": [.english: "Type", .spanish: "Tipo", .french: "Type", .german: "Typ", .portuguese: "Tipo"],
    "Velocità": [.english: "Speed", .spanish: "Velocidad", .french: "Vitesse", .german: "Geschwindigkeit", .portuguese: "Velocidade"],
    "Rete": [.english: "Network", .spanish: "Red", .french: "Réseau", .german: "Netzwerk", .portuguese: "Rede"],
    "Interfaccia": [.english: "Interface", .spanish: "Interfaz", .french: "Interface", .german: "Schnittstelle", .portuguese: "Interface"],
    "IP Locale": [.english: "Local IP", .spanish: "IP local", .french: "IP locale", .german: "Lokale IP", .portuguese: "IP local"],
    "Indirizzo MAC": [.english: "MAC address", .spanish: "Dirección MAC", .french: "Adresse MAC", .german: "MAC-Adresse", .portuguese: "Endereço MAC"],
    "Uscita": [.english: "Output", .spanish: "Salida", .french: "Sortie", .german: "Ausgabe", .portuguese: "Saída"],
    "Ingresso": [.english: "Input", .spanish: "Entrada", .french: "Entrée", .german: "Eingabe", .portuguese: "Entrada"],
    "Indirizzo": [.english: "Address", .spanish: "Dirección", .french: "Adresse", .german: "Adresse", .portuguese: "Endereço"],
    "Porte & Connessioni": [.english: "Ports & Connections", .spanish: "Puertos y conexiones", .french: "Ports et connexions", .german: "Anschlüsse & Verbindungen", .portuguese: "Portas e conexões"],
    "Dispositivi USB": [.english: "USB devices", .spanish: "Dispositivos USB", .french: "Appareils USB", .german: "USB-Geräte", .portuguese: "Dispositivos USB"],
    "Alimentazione": [.english: "Power", .spanish: "Alimentación", .french: "Alimentation", .german: "Stromversorgung", .portuguese: "Energia"],
    "Cicli batteria": [.english: "Battery cycles", .spanish: "Ciclos de batería", .french: "Cycles de batterie", .german: "Ladezyklen", .portuguese: "Ciclos da bateria"],
    "Stato batteria": [.english: "Battery status", .spanish: "Estado de la batería", .french: "État de la batterie", .german: "Batteriezustand", .portuguese: "Estado da bateria"],
    "Capacità": [.english: "Capacity", .spanish: "Capacidad", .french: "Capacité", .german: "Kapazität", .portuguese: "Capacidade"],
    "Adattatore": [.english: "Adapter", .spanish: "Adaptador", .french: "Adaptateur", .german: "Netzadapter", .portuguese: "Adaptador"],
    "Copia informazioni di sistema": [.english: "Copy system information", .spanish: "Copiar información del sistema", .french: "Copier les informations système", .german: "Systeminformationen kopieren", .portuguese: "Copiar informações do sistema"],
    "N/D": [.english: "N/A", .spanish: "N/D", .french: "N/D", .german: "k. A.", .portuguese: "N/D"],
    "Core CPU": [.english: "CPU Cores", .spanish: "Núcleos de CPU", .french: "Cœurs CPU", .german: "CPU-Kerne", .portuguese: "Núcleos da CPU"],
    "Dettaglio memoria": [.english: "Memory Breakdown", .spanish: "Desglose de memoria", .french: "Répartition de la mémoire", .german: "Speicheraufteilung", .portuguese: "Detalhe da memória"],
    "Memoria app": [.english: "App Memory", .spanish: "Memoria de apps", .french: "Mémoire des apps", .german: "App-Speicher", .portuguese: "Memória de apps"],
    "Memoria vincolata": [.english: "Wired Memory", .spanish: "Memoria residente", .french: "Mémoire câblée", .german: "Reservierter Speicher", .portuguese: "Memória residente"],
    "Compressa": [.english: "Compressed", .spanish: "Comprimida", .french: "Compressée", .german: "Komprimiert", .portuguese: "Comprimida"],
    "Notifiche disattivate: apri Impostazioni di Sistema": [.english: "Notifications are off: open System Settings", .spanish: "Notificaciones desactivadas: abre Ajustes del Sistema", .french: "Notifications désactivées : ouvrez Réglages Système", .german: "Mitteilungen deaktiviert: Systemeinstellungen öffnen", .portuguese: "Notificações desativadas: abra os Ajustes do Sistema"],
    "Errore sconosciuto": [.english: "Unknown error", .spanish: "Error desconocido", .french: "Erreur inconnue", .german: "Unbekannter Fehler", .portuguese: "Erro desconhecido"],
    "Impossibile eseguire lo script": [.english: "Unable to run the script", .spanish: "No se puede ejecutar el script", .french: "Impossible d'exécuter le script", .german: "Skript kann nicht ausgeführt werden", .portuguese: "Não foi possível executar o script"],
    "Dispositivo sconosciuto": [.english: "Unknown device", .spanish: "Dispositivo desconocido", .french: "Appareil inconnu", .german: "Unbekanntes Gerät", .portuguese: "Dispositivo desconhecido"],
    "System Monitor vuole liberare la memoria inattiva.": [.english: "System Monitor wants to free inactive memory.", .spanish: "System Monitor quiere liberar la memoria inactiva.", .french: "System Monitor souhaite libérer la mémoire inactive.", .german: "System Monitor möchte inaktiven Speicher freigeben.", .portuguese: "O System Monitor quer liberar a memória inativa."],
    "Assistenza consigliata": [.english: "Service recommended", .spanish: "Servicio recomendado", .french: "Entretien recommandé", .german: "Wartung empfohlen", .portuguese: "Manutenção recomendada"],
    "Sessioni AI": [.english: "AI Sessions", .spanish: "Sesiones de IA", .french: "Sessions IA", .german: "KI-Sitzungen", .portuguese: "Sessões de IA"],
    "Nessuna sessione AI aperta": [.english: "No open AI sessions", .spanish: "No hay sesiones de IA abiertas", .french: "Aucune session IA ouverte", .german: "Keine offenen KI-Sitzungen", .portuguese: "Nenhuma sessão de IA aberta"],
    "Al lavoro": [.english: "Working", .spanish: "Trabajando", .french: "En activité", .german: "Aktiv", .portuguese: "Trabalhando"],
    "In attesa": [.english: "Idle", .spanish: "En espera", .french: "En attente", .german: "Wartet", .portuguese: "Em espera"],
    "Terminale": [.english: "Terminal", .spanish: "Terminal", .french: "Terminal", .german: "Terminal", .portuguese: "Terminal"],
    "In background": [.english: "Background", .spanish: "En segundo plano", .french: "En arrière-plan", .german: "Im Hintergrund", .portuguese: "Em segundo plano"],
    "Stato stimato dall'uso di CPU. Le conversazioni non vengono lette.": [.english: "Status is estimated from CPU usage. Conversations are never read.", .spanish: "Estado estimado según el uso de CPU. Las conversaciones no se leen.", .french: "État estimé d'après l'utilisation du CPU. Les conversations ne sont pas lues.", .german: "Status anhand der CPU-Auslastung geschätzt. Unterhaltungen werden nicht gelesen.", .portuguese: "Estado estimado pelo uso de CPU. As conversas não são lidas."],
    "Chiudi sessione": [.english: "Close session", .spanish: "Cerrar sesión", .french: "Fermer la session", .german: "Sitzung beenden", .portuguese: "Fechar sessão"],
    "Forza chiusura": [.english: "Force quit", .spanish: "Forzar cierre", .french: "Forcer à quitter", .german: "Sofort beenden", .portuguese: "Forçar encerramento"],
    "Il lavoro in corso viene interrotto.": [.english: "Work in progress will be interrupted.", .spanish: "El trabajo en curso se interrumpirá.", .french: "Le travail en cours sera interrompu.", .german: "Laufende Arbeit wird unterbrochen.", .portuguese: "O trabalho em andamento será interrompido."],
    "Strumenti AI": [.english: "AI Tools", .spanish: "Herramientas de IA", .french: "Outils IA", .german: "KI-Tools", .portuguese: "Ferramentas de IA"],
    "Già riconosciuti:": [.english: "Already recognized:", .spanish: "Ya reconocidas:", .french: "Déjà reconnus :", .german: "Bereits erkannt:", .portuguese: "Já reconhecidas:"],
    "Rimuovi": [.english: "Remove", .spanish: "Eliminar", .french: "Supprimer", .german: "Entfernen", .portuguese: "Remover"],
    "Nome": [.english: "Name", .spanish: "Nombre", .french: "Nom", .german: "Name", .portuguese: "Nome"],
    "Comando, es. goose": [.english: "Command, e.g. goose", .spanish: "Comando, p. ej. goose", .french: "Commande, ex. goose", .german: "Befehl, z. B. goose", .portuguese: "Comando, ex.: goose"],
    "Aggiungi": [.english: "Add", .spanish: "Añadir", .french: "Ajouter", .german: "Hinzufügen", .portuguese: "Adicionar"],
    "Comando già presente o troppo generico": [.english: "Command already listed or too generic", .spanish: "Comando ya presente o demasiado genérico", .french: "Commande déjà présente ou trop générique", .german: "Befehl bereits vorhanden oder zu allgemein", .portuguese: "Comando já existente ou genérico demais"],
    "Processi più pesanti": [.english: "Top processes", .spanish: "Procesos con más consumo", .french: "Processus les plus gourmands", .german: "Größte Verbraucher", .portuguese: "Processos mais pesados"],
    "Chiudi processo": [.english: "Quit process", .spanish: "Cerrar proceso", .french: "Quitter le processus", .german: "Prozess beenden", .portuguese: "Encerrar processo"],
    "Il lavoro non salvato può andare perso.": [.english: "Unsaved work may be lost.", .spanish: "El trabajo no guardado puede perderse.", .french: "Le travail non enregistré peut être perdu.", .german: "Nicht gesicherte Arbeit kann verloren gehen.", .portuguese: "O trabalho não salvo pode ser perdido."],
    "Sessione AI terminata": [.english: "AI session finished", .spanish: "Sesión de IA terminada", .french: "Session IA terminée", .german: "KI-Sitzung fertig", .portuguese: "Sessão de IA concluída"],
    "Avvisa quando smette di lavorare e aspetta te": [.english: "Alerts you when it stops working and waits for you", .spanish: "Avisa cuando deja de trabajar y te espera", .french: "Vous avertit quand elle s'arrête et vous attend", .german: "Meldet, wenn sie fertig ist und auf dich wartet", .portuguese: "Avisa quando para de trabalhar e espera por você"],
    "Sembra aver finito: aspetta te.": [.english: "It seems to be done and is waiting for you.", .spanish: "Parece que ha terminado: te está esperando.", .french: "Elle semble avoir terminé et vous attend.", .german: "Scheint fertig zu sein und wartet auf dich.", .portuguese: "Parece ter terminado: está esperando por você."],
    "1 ora": [.english: "1 hour", .spanish: "1 hora", .french: "1 heure", .german: "1 Stunde", .portuguese: "1 hora"],
    "2 ore": [.english: "2 hours", .spanish: "2 horas", .french: "2 heures", .german: "2 Stunden", .portuguese: "2 horas"],
    "Senza limite": [.english: "No limit", .spanish: "Sin límite", .french: "Sans limite", .german: "Ohne Limit", .portuguese: "Sem limite"],
    "Fino alle": [.english: "Until", .spanish: "Hasta", .french: "Jusqu'à", .german: "Bis", .portuguese: "Até"],
    "Il Mac resta attivo anche a coperchio chiuso. A batteria lo standby torna da solo quando la carica scende al 15%.": [.english: "The Mac stays awake even with the lid closed. On battery, sleep is turned back on when the charge drops to 15%.", .spanish: "El Mac sigue activo incluso con la tapa cerrada. Con batería, el reposo se reactiva cuando la carga baja al 15 %.", .french: "Le Mac reste actif même capot fermé. Sur batterie, la veille est réactivée quand la charge descend à 15 %.", .german: "Der Mac bleibt auch bei geschlossenem Deckel aktiv. Im Akkubetrieb wird der Ruhezustand bei 15 % Ladung wieder aktiviert.", .portuguese: "O Mac continua ativo mesmo com a tampa fechada. Na bateria, o repouso volta quando a carga cai para 15%."],
    "Controlla aggiornamenti": [.english: "Check for updates", .spanish: "Buscar actualizaciones", .french: "Rechercher les mises à jour", .german: "Nach Updates suchen", .portuguese: "Buscar atualizações"],
    "Controlla aggiornamenti...": [.english: "Check for Updates...", .spanish: "Buscar actualizaciones...", .french: "Rechercher les mises à jour...", .german: "Nach Updates suchen...", .portuguese: "Buscar atualizações..."],
    "Una volta al giorno, su GitHub": [.english: "Once a day, on GitHub", .spanish: "Una vez al día, en GitHub", .french: "Une fois par jour, sur GitHub", .german: "Einmal täglich, auf GitHub", .portuguese: "Uma vez por dia, no GitHub"],
    "Nuova versione disponibile": [.english: "New version available", .spanish: "Nueva versión disponible", .french: "Nouvelle version disponible", .german: "Neue Version verfügbar", .portuguese: "Nova versão disponível"],
    "Scarica": [.english: "Download", .spanish: "Descargar", .french: "Télécharger", .german: "Laden", .portuguese: "Baixar"],
    "Ignora questa versione": [.english: "Skip this version", .spanish: "Omitir esta versión", .french: "Ignorer cette version", .german: "Diese Version überspringen", .portuguese: "Ignorar esta versão"],
    "System Monitor è aggiornato": [.english: "System Monitor is up to date", .spanish: "System Monitor está actualizado", .french: "System Monitor est à jour", .german: "System Monitor ist aktuell", .portuguese: "O System Monitor está atualizado"],
    "Impossibile controllare gli aggiornamenti": [.english: "Unable to check for updates", .spanish: "No se pueden buscar actualizaciones", .french: "Impossible de rechercher les mises à jour", .german: "Updatesuche nicht möglich", .portuguese: "Não foi possível buscar atualizações"],
    "Controlla la connessione e riprova.": [.english: "Check your connection and try again.", .spanish: "Comprueba la conexión e inténtalo de nuevo.", .french: "Vérifiez votre connexion et réessayez.", .german: "Prüfe die Verbindung und versuche es erneut.", .portuguese: "Verifique a conexão e tente novamente."],
    "Barra dei menu": [.english: "Menu bar", .spanish: "Barra de menús", .french: "Barre des menus", .german: "Menüleiste", .portuguese: "Barra de menus"],
    "Cosa mostrare accanto all'icona": [.english: "What to show next to the icon", .spanish: "Qué mostrar junto al icono", .french: "Quoi afficher à côté de l'icône", .german: "Was neben dem Symbol erscheint", .portuguese: "O que mostrar ao lado do ícone"],
    "Solo icona": [.english: "Icon only", .spanish: "Solo icono", .french: "Icône seule", .german: "Nur Symbol", .portuguese: "Só o ícone"],
    "CPU e RAM": [.english: "CPU and RAM", .spanish: "CPU y RAM", .french: "CPU et RAM", .german: "CPU und RAM", .portuguese: "CPU e RAM"],
    "Velocità di rete": [.english: "Network speed", .spanish: "Velocidad de red", .french: "Débit réseau", .german: "Netzwerktempo", .portuguese: "Velocidade da rede"],
    "Temperatura CPU": [.english: "CPU temperature", .spanish: "Temperatura de la CPU", .french: "Température CPU", .german: "CPU-Temperatur", .portuguese: "Temperatura da CPU"],
    "Disco quasi pieno": [.english: "Disk almost full", .spanish: "Disco casi lleno", .french: "Disque presque plein", .german: "Festplatte fast voll", .portuguese: "Disco quase cheio"],
    "Quando resta meno del 10% di spazio": [.english: "When less than 10% is free", .spanish: "Cuando queda menos del 10 % libre", .french: "Quand il reste moins de 10 % d'espace", .german: "Wenn weniger als 10 % frei sind", .portuguese: "Quando resta menos de 10% de espaço"],
    "Batteria scarica": [.english: "Low battery", .spanish: "Batería baja", .french: "Batterie faible", .german: "Batterie schwach", .portuguese: "Bateria fraca"],
    "Al 20%, senza alimentatore": [.english: "At 20%, when not plugged in", .spanish: "Al 20 %, sin el adaptador", .french: "À 20 %, sans adaptateur secteur", .german: "Bei 20 %, ohne Netzteil", .portuguese: "A 20%, sem o carregador"],
    "liberi": [.english: "free", .spanish: "libres", .french: "libres", .german: "frei", .portuguese: "livres"]
]

/// Traduce un testo italiano; se manca dalla tabella lo restituisce invariato
func tr(_ italian: String) -> String {
    italianKeyed[italian]?[LocalizationManager.shared.currentLanguage] ?? italian
}
