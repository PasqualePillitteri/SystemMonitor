//
//  Font+Geist.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI

extension Font {
    /// Font Geist con fallback automatico
    static func geist(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let fontName: String
        switch weight {
        case .medium:
            fontName = "Geist-Medium"
        case .semibold:
            fontName = "Geist-SemiBold"
        case .bold, .heavy, .black:
            fontName = "Geist-Bold"
        default:
            fontName = "Geist-Regular"
        }

        // Usa custom font se disponibile, altrimenti system
        return .custom(fontName, size: size)
    }
}
