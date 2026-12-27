//
//  BluetoothMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import IOBluetooth

class BluetoothMonitor {

    func getConnectedDevices() -> [BluetoothDevice] {
        var devices: [BluetoothDevice] = []

        // Ottieni tutti i dispositivi Bluetooth paired
        guard let pairedDevices = IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] else {
            return devices
        }

        let batteryLevels = readBatteryLevels()

        for device in pairedDevices {
            // Filtra solo i dispositivi connessi
            guard device.isConnected() else { continue }

            let name = device.name ?? tr("Dispositivo sconosciuto")
            let address = device.addressString ?? name
            let deviceType = BluetoothDeviceType.fromDeviceName(name)

            let btDevice = BluetoothDevice(
                id: address,
                name: name,
                deviceType: deviceType,
                isConnected: true,
                batteryLevel: batteryLevels[normalized(address)],
                signalStrength: nil
            )

            devices.append(btDevice)
        }

        // Ordina per nome
        devices.sort { $0.name.lowercased() < $1.name.lowercased() }

        return devices
    }

    /// Livelli batteria dei dispositivi Apple nel registro IOKit, per indirizzo normalizzato
    private func readBatteryLevels() -> [String: Int] {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault,
                                           IOServiceMatching("AppleDeviceManagementHIDEventService"),
                                           &iterator) == kIOReturnSuccess else { return [:] }
        defer { IOObjectRelease(iterator) }

        var levels: [String: Int] = [:]
        while case let service = IOIteratorNext(iterator), service != IO_OBJECT_NULL {
            defer { IOObjectRelease(service) }

            func property(_ key: String) -> Any? {
                IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
            }
            if let address = property("DeviceAddress") as? String, let battery = property("BatteryPercent") as? Int {
                levels[normalized(address)] = battery
            }
        }
        return levels
    }

    // Il separatore cambia secondo la fonte: "-" oppure ":"
    private func normalized(_ address: String) -> String {
        address.lowercased().filter(\.isHexDigit)
    }

    // Verifica se il Bluetooth e attivo
    func isBluetoothEnabled() -> Bool {
        // Verifica lo stato del controller Bluetooth
        guard let controller = IOBluetoothHostController.default() else {
            return false
        }
        return controller.powerState == kBluetoothHCIPowerStateON
    }
}
