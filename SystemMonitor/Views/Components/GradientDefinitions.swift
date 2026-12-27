//
//  GradientDefinitions.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Livelli

/// Il blu indica dati normali e pulsanti: gli avvisi hanno colori propri
enum AlertLevel {
    case normal, warning, critical

    init(_ value: Double, warning: Double, critical: Double) {
        self = value > critical ? .critical : value > warning ? .warning : .normal
    }

    var color: Color? {
        switch self {
        case .normal: return nil
        case .warning: return .alertWarning
        case .critical: return .alertCritical
        }
    }
}

extension Color {
    static let alertWarning = themed(light: "c2570c", dark: "f59e42")
    static let alertCritical = themed(light: "dc2626", dark: "f87171")

    private static func themed(light: String, dark: String) -> Color {
        let colors = (light: NSColor(Color(hex: light)), dark: NSColor(Color(hex: dark)))
        return Color(nsColor: NSColor(name: nil) {
            $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? colors.dark : colors.light
        })
    }
}

// MARK: - App Gradients

struct AppGradients {
    static func colorsForUsage(_ usage: Double) -> [Color] {
        // Method style - Gray and orange only
        if usage > 50 {
            return [Color(hex: "0099e5"), Color(hex: "0099e5")]  // Orange accent
        } else {
            return [Color(hex: "3a3a3a"), Color(hex: "2a2a2a")]  // Gray
        }
    }

    static func gradientForCoreColor(_ type: CoreGradientColors) -> LinearGradient {
        let colors = type.colors.map { Color(hex: $0) }
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Glass Background (Theme-aware)

struct GlassBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = 16
    var isHovered: Bool = false

    func body(content: Content) -> some View {
        let isDark = colorScheme == .dark

        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isDark
                        ? (isHovered ? Color.white.opacity(0.1) : Color.white.opacity(0.05))
                        : (isHovered ? Color.white.opacity(0.95) : Color.white.opacity(0.8))
                    )
                    .shadow(
                        color: isDark ? .black.opacity(0.2) : .black.opacity(0.08),
                        radius: isDark ? 10 : 8,
                        x: 0,
                        y: isDark ? 5 : 4
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: isDark
                                ? [.white.opacity(isHovered ? 0.2 : 0.15), .white.opacity(0.05)]
                                : [.black.opacity(isHovered ? 0.1 : 0.06), .black.opacity(0.02)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassBackground(cornerRadius: CGFloat = 16, isHovered: Bool = false) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius, isHovered: isHovered))
    }
}
