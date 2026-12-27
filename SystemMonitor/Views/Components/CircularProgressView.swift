//
//  CircularProgressView.swift
//  SystemMonitor
//
//  Created on 2026-01-16
//

import SwiftUI

// Method colors
private let methodOrange = Color(hex: "0099e5")

struct CircularProgressView: View {
    let progress: Double
    let title: String
    let subtitle: String
    var size: CGFloat = 140
    var lineWidth: CGFloat = 8
    @Environment(\.colorScheme) private var colorScheme

    @State private var animatedProgress: Double = 0

    var body: some View {
        let isDark = colorScheme == .dark

        VStack(spacing: 8) {
            ZStack {
                // Blockit style - Background circle (thin gray)
                Circle()
                    .stroke(
                        isDark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.15),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )

                // Progress circle - Blockit orange
                Circle()
                    .trim(from: 0, to: animatedProgress / 100)
                    .stroke(
                        methodOrange,
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                // Center content
                VStack(spacing: 2) {
                    Text(String(format: "%.0f", progress))
                        .font(.geist(size * 0.28, weight: .bold))
                        .foregroundColor(.primary)
                    Text("%")
                        .font(.geist(size * 0.12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: size, height: size)

            VStack(spacing: 2) {
                Text(title)
                    .font(.geist(14, weight: .semibold))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.geist(11, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animatedProgress = progress
            }
        }
        // Breve: a ogni campione un'animazione lunga terrebbe occupata la CPU
        .onChange(of: progress.rounded()) { newValue in
            withAnimation(.easeOut(duration: 0.25)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    ZStack {
        Color(hex: "111111").ignoresSafeArea()
        CircularProgressView(
            progress: 65,
            title: "CPU",
            subtitle: "8 Cores"
        )
    }
}
