//
//  Color+Theme.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

// MARK: - Method Style Colors

extension Color {
    /// Grigio chiaro in tema scuro, grigio scuro in tema chiaro (altrimenti sparisce sullo sfondo)
    static let methodGray = Color(nsColor: NSColor(name: nil) { appearance in
        let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return NSColor(Color(hex: isDark ? "E4E4E4" : "4a4a4a"))
    })

    /// Per i colori definiti nei modelli, pensati solo per lo sfondo scuro
    var readable: Color {
        self == Color(hex: "E4E4E4") ? .methodGray : self
    }
}
