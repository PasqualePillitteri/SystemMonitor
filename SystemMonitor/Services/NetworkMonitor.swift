//
//  NetworkMonitor.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import Foundation
import SystemConfiguration
import CoreWLAN

class NetworkMonitor {

    private struct Interface {
        var ipAddress: String?
        var bytesReceived: UInt32 = 0
        var bytesSent: UInt32 = 0
    }

    private let wifiClient = CWWiFiClient.shared()
    private var previousStats: NetworkStats?
    private var cachedSSID: (ip: String?, ssid: String?, date: Date)?

    func getNetworkInfo() -> NetworkInfo {
        let interfaces = readInterfaces()
        let wifi = wifiClient.interface()
        let wifiName = wifi?.interfaceName
        let primary = primaryInterfaceName()

        // La connessione cablata ha la precedenza solo se è quella usata dal sistema
        if let primary, primary.hasPrefix("en"), primary != wifiName, let interface = interfaces[primary],
           interface.ipAddress != nil {
            return ethernetInfo(name: primary, interface: interface)
        }

        if let wifi, let wifiName, wifi.powerOn() {
            let interface = interfaces[wifiName] ?? Interface()
            let ssid = wifi.ssid()
            // Senza permesso di localizzazione l'SSID è nil: basta avere un IP
            if ssid != nil || interface.ipAddress != nil {
                let speeds = speeds(name: wifiName, interface: interface)
                return NetworkInfo(
                    isConnected: true,
                    networkName: ssid ?? fallbackSSID(ip: interface.ipAddress),
                    interfaceName: wifiName,
                    localIPAddress: interface.ipAddress,
                    uploadSpeed: speeds.upload,
                    downloadSpeed: speeds.download,
                    signalStrength: wifi.rssiValue(),
                    networkType: .wifi
                )
            }
        }

        // Con una VPN l'interfaccia primaria è virtuale: cerca quella cablata sottostante
        let wired = interfaces
            .filter { name, interface in
                guard name.hasPrefix("en"), name != wifiName, let ip = interface.ipAddress else { return false }
                return !ip.hasPrefix("169.254.")
            }
            .min { $0.key < $1.key }
        if let wired {
            return ethernetInfo(name: wired.key, interface: wired.value)
        }

        previousStats = nil
        return .disconnected
    }

    private func ethernetInfo(name: String, interface: Interface) -> NetworkInfo {
        let speeds = speeds(name: name, interface: interface)
        return NetworkInfo(
            isConnected: true,
            networkName: "Ethernet",
            interfaceName: name,
            localIPAddress: interface.ipAddress,
            uploadSpeed: speeds.upload,
            downloadSpeed: speeds.download,
            signalStrength: nil,
            networkType: .ethernet
        )
    }

    private func primaryInterfaceName() -> String? {
        let state = SCDynamicStoreCopyValue(nil, "State:/Network/Global/IPv4" as CFString) as? [String: Any]
        return state?["PrimaryInterface"] as? String
    }

    // airport non esiste più nei macOS recenti; dove c'è, avviarlo a ogni secondo sarebbe uno spreco
    private func fallbackSSID(ip: String?) -> String? {
        if let cachedSSID, cachedSSID.ip == ip, Date().timeIntervalSince(cachedSSID.date) < 30 {
            return cachedSSID.ssid
        }

        let airport = "/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport"
        var ssid: String?
        if FileManager.default.isExecutableFile(atPath: airport),
           let output = CommandRunner.output(of: airport, ["-I"]) {
            ssid = output.components(separatedBy: "\n")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .first { $0.hasPrefix("SSID:") }
                .map { $0.dropFirst(5).trimmingCharacters(in: .whitespaces) }
            if ssid?.isEmpty == true { ssid = nil }
        }
        cachedSSID = (ip, ssid, Date())
        return ssid
    }

    private func readInterfaces() -> [String: Interface] {
        var first: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&first) == 0 else { return [:] }
        defer { freeifaddrs(first) }

        var interfaces: [String: Interface] = [:]
        for entry in sequence(first: first, next: { $0?.pointee.ifa_next }) {
            // ifa_addr può essere NULL
            guard let item = entry?.pointee, let address = item.ifa_addr else { continue }
            let name = String(cString: item.ifa_name)

            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(address, socklen_t(address.pointee.sa_len), &host, socklen_t(host.count),
                               nil, 0, NI_NUMERICHOST) == 0 {
                    interfaces[name, default: Interface()].ipAddress = String(cString: host)
                }
            case AF_LINK:
                if let data = item.ifa_data?.assumingMemoryBound(to: if_data.self).pointee {
                    interfaces[name, default: Interface()].bytesReceived = data.ifi_ibytes
                    interfaces[name, default: Interface()].bytesSent = data.ifi_obytes
                }
            default:
                break
            }
        }
        return interfaces
    }

    private func speeds(name: String, interface: Interface) -> (upload: Double, download: Double) {
        let current = NetworkStats(interfaceName: name, bytesReceived: interface.bytesReceived,
                                   bytesSent: interface.bytesSent, timestamp: Date())
        defer { previousStats = current }

        // Dopo una pausa (popover chiuso) la media sull'intero periodo non sarebbe la velocità attuale
        guard let previous = previousStats, previous.interfaceName == name else { return (0, 0) }
        let elapsed = current.timestamp.timeIntervalSince(previous.timestamp)
        guard elapsed > 0, elapsed < 10 else { return (0, 0) }

        // Contatori a 32 bit: tollera l'overflow, scarta l'azzeramento dell'interfaccia
        func rate(_ now: UInt32, _ before: UInt32) -> Double {
            let delta = now &- before
            return delta > UInt32(Int32.max) ? 0 : Double(delta) / elapsed
        }
        return (rate(current.bytesSent, previous.bytesSent), rate(current.bytesReceived, previous.bytesReceived))
    }
}
