//
//  UpdateChecker.swift
//  SystemMonitor
//

import Foundation

struct AppRelease: Codable, Equatable {
    let version: String
    let page: URL

    /// Accetta solo pagine di GitHub: l'indirizzo arriva dalla rete e viene aperto nel browser
    init?(json: Data) {
        struct Response: Decodable {
            let tag_name: String
            let html_url: URL
        }
        guard let response = try? JSONDecoder().decode(Response.self, from: json),
              response.html_url.scheme == "https", response.html_url.host == "github.com" else { return nil }
        let version = response.tag_name.hasPrefix("v") ? String(response.tag_name.dropFirst()) : response.tag_name
        guard Self.numbers(in: version) != nil else { return nil }
        self.version = version
        page = response.html_url
    }

    func isNewer(than current: String) -> Bool {
        guard let new = Self.numbers(in: version), let old = Self.numbers(in: current) else { return false }
        for index in 0..<max(new.count, old.count) {
            let (a, b) = (index < new.count ? new[index] : 0, index < old.count ? old[index] : 0)
            if a != b { return a > b }
        }
        return false
    }

    private static func numbers(in version: String) -> [Int]? {
        let parts = version.split(separator: ".", omittingEmptySubsequences: false).map { Int($0) }
        return parts.contains(nil) ? nil : parts.compactMap { $0 }
    }
}

/// Da usare sul main thread
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()

    enum Outcome { case available(AppRelease), upToDate, failed }

    /// Versione più recente di quella installata e non ignorata
    @Published private(set) var available: AppRelease?

    private enum Keys {
        static let lastCheck = "lastUpdateCheck"
        static let latest = "latestRelease"
        static let skipped = "skippedVersion"
    }

    private static let maxAge: TimeInterval = 86400
    private let endpoint: URL
    private let defaults: UserDefaults
    private let currentVersion: String
    private var isChecking = false

    init(endpoint: URL = URL(string: "https://api.github.com/repos/PasqualePillitteri/SystemMonitor/releases/latest")!,
         defaults: UserDefaults = .standard,
         currentVersion: String = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "") {
        self.endpoint = endpoint
        self.defaults = defaults
        self.currentVersion = currentVersion
        // Il controllo è giornaliero: l'avviso deve ricomparire anche dopo un riavvio dell'app
        updateAvailable()
    }

    func checkIfNeeded() {
        guard PreferencesManager.shared.checksForUpdates, !isChecking else { return }
        let age = Date().timeIntervalSince(defaults.object(forKey: Keys.lastCheck) as? Date ?? .distantPast)
        // Un'età negativa indica che l'orologio è stato spostato indietro
        guard age < 0 || age >= Self.maxAge else { return }
        isChecking = true
        check { [weak self] _ in self?.isChecking = false }
    }

    func check(completion: @escaping (Outcome) -> Void) {
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: request) { data, response, _ in
            let isValid = (response as? HTTPURLResponse)?.statusCode == 200
            let release = isValid ? data.flatMap(AppRelease.init(json:)) : nil
            DispatchQueue.main.async {
                guard let release else { return completion(.failed) }
                self.defaults.set(Date(), forKey: Keys.lastCheck)
                self.defaults.set(try? JSONEncoder().encode(release), forKey: Keys.latest)
                self.updateAvailable()
                completion(release.isNewer(than: self.currentVersion) ? .available(release) : .upToDate)
            }
        }.resume()
    }

    func skip(_ release: AppRelease) {
        defaults.set(release.version, forKey: Keys.skipped)
        updateAvailable()
    }

    private func updateAvailable() {
        let latest = defaults.data(forKey: Keys.latest).flatMap { try? JSONDecoder().decode(AppRelease.self, from: $0) }
        available = latest.flatMap {
            $0.isNewer(than: currentVersion) && $0.version != defaults.string(forKey: Keys.skipped) ? $0 : nil
        }
    }
}
