//
//  PreferencesView.swift
//  SystemMonitor
//
//  Created on 2026-01-17
//

import SwiftUI
import UserNotifications

struct PreferencesView: View {
    @ObservedObject var preferences = PreferencesManager.shared
    @ObservedObject var themeManager = ThemeManager.shared
    @ObservedObject var localizationManager = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented
    @Environment(\.colorScheme) private var colorScheme
    @State private var showResetAlert = false

    var body: some View {
        let isDark = themeManager.resolvedColorScheme(for: colorScheme) == .dark

        VStack(spacing: 0) {
            // Header
            PreferencesHeaderView(onClose: close, isDark: isDark)

            // Content
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    // Lingua
                    LanguageSettingsCard(localizationManager: localizationManager, isDark: isDark)

                    // Aspetto
                    AppearanceSettingsCard(themeManager: themeManager, isDark: isDark)

                    // Generale
                    GeneralSettingsCard(preferences: preferences, isDark: isDark)

                    // Aggiornamento
                    RefreshSettingsCard(preferences: preferences, isDark: isDark)

                    // Notifiche
                    NotificationSettingsCard(preferences: preferences, isDark: isDark)

                    // Temperatura
                    TemperatureSettingsCard(preferences: preferences, isDark: isDark)

                    // Strumenti AI
                    AIToolsSettingsCard(preferences: preferences, isDark: isDark)

                    // Reset
                    ResetSettingsCard(showResetAlert: $showResetAlert, isDark: isDark)

                    // Supporto
                    SupportCard(isDark: isDark)
                }
                .padding(16)
                // Le card con input invariati non si ridisegnano al cambio lingua
                .id(localizationManager.currentLanguage)
            }

            // Footer
            PreferencesFooterView(isDark: isDark)
        }
        .transaction { transaction in
            if themeManager.reduceAnimations {
                transaction.animation = nil
                transaction.disablesAnimations = true
            }
        }
        .frame(width: 400, height: 560)
        .background(ThemedPreferencesBackground(isDark: isDark))
        .preferredColorScheme(themeManager.currentTheme.colorScheme)
        .alert(LocalizationManager.shared.string(.resetConfirmTitle), isPresented: $showResetAlert) {
            Button(LocalizationManager.shared.string(.cancel), role: .cancel) { }
            Button(LocalizationManager.shared.string(.reset), role: .destructive) {
                preferences.resetToDefaults()
                themeManager.currentTheme = .system
                themeManager.reduceAnimations = false
            }
        } message: {
            Text(LocalizationManager.shared.string(.resetConfirmMessage))
        }
    }

    // dismiss non chiude la finestra aperta da AppDelegate con il menu
    private func close() {
        if isPresented {
            dismiss()
        } else {
            NSApp.keyWindow?.performClose(nil)
        }
    }
}

// MARK: - Themed Background

struct ThemedPreferencesBackground: View {
    let isDark: Bool

    var body: some View {
        if isDark {
            LinearGradient(
                colors: [Color(hex: "111111"), Color(hex: "16213e"), Color(hex: "0f0f23")],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            LinearGradient(
                colors: [Color(hex: "f0f4f8"), Color(hex: "e2e8f0"), Color(hex: "cbd5e1")],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

// MARK: - Header

struct PreferencesHeaderView: View {
    let onClose: () -> Void
    let isDark: Bool

    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "6b7280"), Color(hex: "0099e5")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(LocalizationManager.shared.string(.preferences))
                    .font(.geist(16, weight: .bold))
                    .foregroundColor(isDark ? .white : Color(hex: "111111"))
            }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(isDark ? .white.opacity(0.5) : .black.opacity(0.3))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - Language Settings

struct LanguageSettingsCard: View {
    @ObservedObject var localizationManager: LocalizationManager
    let isDark: Bool

    var body: some View {
        SettingsCard(
            title: LocalizationManager.shared.string(.language),
            icon: "globe",
            gradientColors: [Color(hex: "3a3a3a"), Color(hex: "E4E4E4")],
            isDark: isDark
        ) {
            VStack(alignment: .leading, spacing: 10) {
                Text(LocalizationManager.shared.string(.languageDesc))
                    .font(.geist(11, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))

                // Language grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(AppLanguage.allCases) { language in
                        LanguageButton(
                            language: language,
                            isSelected: localizationManager.currentLanguage == language,
                            isDark: isDark
                        ) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                localizationManager.currentLanguage = language
                            }
                        }
                    }
                }
            }
        }
    }
}

struct LanguageButton: View {
    let language: AppLanguage
    let isSelected: Bool
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(language.flag)
                    .font(.geist(20))

                Text(language.displayName)
                    .font(.geist(10, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected
                        ? (isDark ? .white : Color(hex: "3a3a3a"))
                        : (isDark ? .white.opacity(0.6) : Color(hex: "525252")))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected
                        ? (isDark ? Color(hex: "3a3a3a").opacity(0.3) : Color(hex: "3a3a3a").opacity(0.15))
                        : (isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.5)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.methodGray : Color.clear, lineWidth: 1.5)
            )
            .scaleEffect(isHovered ? 1.03 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - Appearance Settings

struct AppearanceSettingsCard: View {
    @ObservedObject var themeManager: ThemeManager
    let isDark: Bool

    var body: some View {
        SettingsCard(title: LocalizationManager.shared.string(.appearance), icon: "paintbrush.fill", gradientColors: [Color(hex: "6b7280"), Color(hex: "0099e5")], isDark: isDark) {
            VStack(spacing: 14) {
                // Theme Selector
                VStack(alignment: .leading, spacing: 8) {
                    Text(LocalizationManager.shared.string(.theme))
                        .font(.geist(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.8) : Color(hex: "262626"))

                    HStack(spacing: 8) {
                        ForEach(AppTheme.allCases) { theme in
                            ThemeButton(
                                theme: theme,
                                isSelected: themeManager.currentTheme == theme,
                                isDark: isDark
                            ) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    themeManager.currentTheme = theme
                                }
                            }
                        }
                    }
                }

                Divider()
                    .background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                // Reduce Animations Toggle
                SettingsToggle(
                    title: LocalizationManager.shared.string(.reducedAnimations),
                    subtitle: LocalizationManager.shared.string(.disableMotion),
                    isOn: $themeManager.reduceAnimations,
                    isDark: isDark
                )
            }
        }
    }
}

struct ThemeButton: View {
    let theme: AppTheme
    let isSelected: Bool
    let isDark: Bool
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected
                            ? LinearGradient(colors: [Color(hex: "6b7280"), Color(hex: "3a3a3a")], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [isDark ? Color.white.opacity(0.1) : Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 36, height: 36)
                        .shadow(color: isSelected ? Color(hex: "6b7280").opacity(0.4) : .clear, radius: 6, x: 0, y: 3)

                    Image(systemName: theme.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isSelected ? .white : (isDark ? .white.opacity(0.6) : Color(hex: "262626")))
                }
                .scaleEffect(isHovered ? 1.05 : 1.0)

                Text(theme.localizedName)
                    .font(.geist(10, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected
                        ? Color(hex: "6b7280")
                        : (isDark ? .white.opacity(0.6) : Color(hex: "262626")))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected
                        ? (isDark ? Color.white.opacity(0.08) : Color(hex: "6b7280").opacity(0.1))
                        : Color.clear
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

// MARK: - General Settings

struct GeneralSettingsCard: View {
    @ObservedObject var preferences: PreferencesManager
    let isDark: Bool

    var body: some View {
        SettingsCard(title: LocalizationManager.shared.string(.general), icon: "macwindow", gradientColors: [Color(hex: "6b7280"), Color(hex: "3a3a3a")], isDark: isDark) {
            VStack(spacing: 14) {
                SettingsToggle(
                    title: LocalizationManager.shared.string(.launchAtLogin),
                    subtitle: LocalizationManager.shared.string(.launchAtLoginDesc),
                    isOn: $preferences.launchAtLogin,
                    isDark: isDark
                )

                Divider().background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                SettingsToggle(
                    title: LocalizationManager.shared.string(.showInDock),
                    subtitle: LocalizationManager.shared.string(.showInDockDesc),
                    isOn: $preferences.showInDock,
                    isDark: isDark
                )

                Divider().background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                SettingsToggle(
                    title: LocalizationManager.shared.string(.compactMode),
                    subtitle: LocalizationManager.shared.string(.compactModeDesc),
                    isOn: $preferences.compactMode,
                    isDark: isDark
                )

                Divider().background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("Barra dei menu"))
                            .font(.geist(12, weight: .medium))
                            .foregroundColor(isDark ? .white.opacity(0.9) : Color(hex: "111111"))
                        Text(tr("Cosa mostrare accanto all'icona"))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))
                    }
                    Spacer()
                    Picker(tr("Barra dei menu"), selection: $preferences.menuBarContent) {
                        ForEach(MenuBarContent.allCases, id: \.self) { content in
                            Text(content.displayName).tag(content)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }

                Divider().background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                SettingsToggle(
                    title: tr("Controlla aggiornamenti"),
                    subtitle: tr("Una volta al giorno, su GitHub"),
                    isOn: $preferences.checksForUpdates,
                    isDark: isDark
                )
            }
        }
    }
}

// MARK: - Refresh Settings

struct RefreshSettingsCard: View {
    @ObservedObject var preferences: PreferencesManager
    let isDark: Bool

    var body: some View {
        SettingsCard(title: LocalizationManager.shared.string(.refresh), icon: "arrow.clockwise", gradientColors: [Color(hex: "E4E4E4"), Color(hex: "3a3a3a")], isDark: isDark) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(LocalizationManager.shared.string(.refreshInterval))
                        .font(.geist(12, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.8) : Color(hex: "262626"))

                    Spacer()

                    Text(String(format: "%.1fs", preferences.refreshInterval))
                        .font(.geist(12, weight: .bold))
                        .foregroundColor(.methodGray)
                }

                Slider(value: $preferences.refreshInterval, in: 0.5...5.0, step: 0.5)
                    .tint(.methodGray)

                HStack {
                    Text("0.5s")
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))

                    Spacer()

                    Text(LocalizationManager.shared.string(.fasterMoreCPU))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))

                    Spacer()

                    Text("5.0s")
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))
                }
            }
        }
    }
}

// MARK: - Notification Settings

struct NotificationSettingsCard: View {
    private var statsIsAppleSilicon: Bool {
        #if arch(arm64)
        return true
        #else
        return false
        #endif
    }

    @ObservedObject var preferences: PreferencesManager
    let isDark: Bool
    @State private var isDenied = false

    var body: some View {
        SettingsCard(title: LocalizationManager.shared.string(.notifications), icon: "bell.fill", gradientColors: [Color(hex: "0099e5"), Color(hex: "0099e5")], isDark: isDark) {
            VStack(spacing: 14) {
                SettingsToggle(
                    title: LocalizationManager.shared.string(.enableNotifications),
                    subtitle: LocalizationManager.shared.string(.alertsThreshold),
                    isOn: $preferences.enableNotifications,
                    isDark: isDark
                )

                if preferences.enableNotifications && isDenied {
                    Button(action: openNotificationSettings) {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(tr("Notifiche disattivate: apri Impostazioni di Sistema"))
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .font(.geist(10, weight: .semibold))
                        .foregroundColor(Color(hex: "0099e5"))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                if preferences.enableNotifications {
                    SettingsToggle(
                        title: tr("Sessione AI terminata"),
                        subtitle: tr("Avvisa quando smette di lavorare e aspetta te"),
                        isOn: $preferences.notifyAISessions,
                        isDark: isDark
                    )

                    SettingsToggle(
                        title: tr("Disco quasi pieno"),
                        subtitle: tr("Quando resta meno del 10% di spazio"),
                        isOn: $preferences.notifyDisk,
                        isDark: isDark
                    )

                    SettingsToggle(
                        title: tr("Batteria scarica"),
                        subtitle: tr("Al 20%, senza alimentatore"),
                        isOn: $preferences.notifyBattery,
                        isDark: isDark
                    )

                    Divider().background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))

                    ThresholdSlider(
                        title: LocalizationManager.shared.string(.cpuThreshold),
                        value: $preferences.cpuAlertThreshold,
                        range: 0...100,
                        format: { "\(Int($0))%" },
                        color: Color(hex: "6b7280"),
                        isDark: isDark
                    )

                    ThresholdSlider(
                        title: LocalizationManager.shared.string(.ramThreshold),
                        value: $preferences.ramAlertThreshold,
                        range: 0...100,
                        format: { "\(Int($0))%" },
                        color: Color(hex: "0099e5"),
                        isDark: isDark
                    )

                    if statsIsAppleSilicon {
                        Text(tr("Avviso temperatura non disponibile: su Apple Silicon i valori sono stimati"))
                            .font(.geist(10, weight: .medium))
                            .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))
                    } else {
                        ThresholdSlider(
                            title: LocalizationManager.shared.string(.tempThreshold),
                            value: $preferences.tempAlertThreshold,
                            range: 0...100,
                            format: preferences.formatTemperature,
                            color: Color(hex: "0099e5"),
                            isDark: isDark
                        )
                    }

                    Text(LocalizationManager.shared.string(.setToZeroDisable))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))
                }
            }
        }
        .onAppear(perform: checkPermission)
        .onChange(of: preferences.enableNotifications) { _ in checkPermission() }
        // Il permesso si cambia fuori dall'app: ricontrolla al ritorno
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            checkPermission()
        }
    }

    private func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let denied = settings.authorizationStatus == .denied
            DispatchQueue.main.async { isDenied = denied }
        }
    }

    private func openNotificationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - Temperature Settings

struct TemperatureSettingsCard: View {
    @ObservedObject var preferences: PreferencesManager
    let isDark: Bool

    var body: some View {
        SettingsCard(title: LocalizationManager.shared.string(.temperatureUnit), icon: "thermometer.medium", gradientColors: [Color(hex: "0099e5"), Color(hex: "F2C94C")], isDark: isDark) {
            HStack {
                Text(LocalizationManager.shared.string(.measurementUnit))
                    .font(.geist(12, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.8) : Color(hex: "262626"))

                Spacer()

                Picker("", selection: $preferences.temperatureUnit) {
                    ForEach(TemperatureUnit.allCases, id: \.self) { unit in
                        Text(unit.displayName).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
            }
        }
    }
}

// MARK: - AI Tools Settings

struct AIToolsSettingsCard: View {
    @ObservedObject var preferences: PreferencesManager
    let isDark: Bool
    @State private var name = ""
    @State private var command = ""

    private var newTool: AITool? {
        guard let tool = AITool.custom(name: name, command: command),
              !preferences.customAITools.contains(where: { $0.id == tool.id }) else { return nil }
        return tool
    }

    var body: some View {
        SettingsCard(title: tr("Strumenti AI"), icon: "terminal", gradientColors: [Color(hex: "6b7280"), Color(hex: "3a3a3a")], isDark: isDark) {
            VStack(alignment: .leading, spacing: 10) {
                Text(tr("Già riconosciuti:") + " " + AITool.builtIn.map(\.name).joined(separator: ", "))
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.5) : Color(hex: "525252"))
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(preferences.customAITools) { tool in
                    HStack {
                        Text(tool.name)
                            .font(.geist(12, weight: .medium))
                        Text(tool.command)
                            .font(.system(size: 11, design: .monospaced))
                            .opacity(0.6)
                        Spacer()
                        Button {
                            preferences.customAITools.removeAll { $0.id == tool.id }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.plain)
                        .help(tr("Rimuovi"))
                        .accessibilityLabel(tr("Rimuovi") + " " + tool.name)
                    }
                    .foregroundColor(isDark ? .white.opacity(0.8) : Color(hex: "262626"))
                }

                HStack(spacing: 8) {
                    TextField(tr("Nome"), text: $name)
                    TextField(tr("Comando, es. goose"), text: $command)
                        .onSubmit(add)
                    Button(tr("Aggiungi"), action: add)
                        .disabled(newTool == nil)
                }
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 11))

                if !command.isEmpty, newTool == nil {
                    Text(tr("Comando già presente o troppo generico"))
                        .font(.geist(10, weight: .medium))
                        .foregroundColor(.orange)
                }
            }
        }
    }

    private func add() {
        guard let newTool else { return }
        preferences.customAITools.append(newTool)
        name = ""
        command = ""
    }
}

// MARK: - Reset Settings

struct ResetSettingsCard: View {
    @Binding var showResetAlert: Bool
    let isDark: Bool

    var body: some View {
        Button(action: { showResetAlert = true }) {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .semibold))

                Text(LocalizationManager.shared.string(.resetPreferencesDesc))
                    .font(.geist(12, weight: .medium))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(isDark ? .white.opacity(0.3) : Color(hex: "525252"))
            }
            .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "262626"))
            .padding(14)
            .background(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Footer

struct PreferencesFooterView: View {
    let isDark: Bool

    var body: some View {
        VStack(spacing: 4) {
            Rectangle()
                .fill(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                .frame(height: 1)

            Text("System Monitor v\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")")
                .font(.geist(10, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.3) : Color(hex: "525252"))
                .padding(.vertical, 8)
        }
    }
}

// MARK: - Reusable Components

struct SettingsCard<Content: View>: View {
    let title: String
    let icon: String
    let gradientColors: [Color]
    let isDark: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 24, height: 24)

                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text(title)
                    .font(.geist(13, weight: .semibold))
                    .foregroundColor(isDark ? .white : Color(hex: "111111"))
            }

            content()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.8))
                .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.04),
                    lineWidth: 1
                )
        )
    }
}

struct SettingsToggle: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let isDark: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.geist(12, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.9) : Color(hex: "111111"))

                Text(subtitle)
                    .font(.geist(10, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "525252"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(AccentSwitchStyle())
    }
}

/// L'interruttore di sistema diventa grigio quando la finestra non è attiva, e acceso e spento si confondono
struct AccentSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: { configuration.isOn.toggle() }) {
            HStack(spacing: 0) {
                configuration.label

                Capsule()
                    .fill(configuration.isOn ? Color(hex: "0099e5") : Color.primary.opacity(0.18))
                    .frame(width: 38, height: 22)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle()
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 1)
                            .padding(2)
                    }
                    .animation(ThemeManager.shared.reduceAnimations ? nil : .easeOut(duration: 0.15), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

struct ThresholdSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: (Double) -> String
    let color: Color
    let isDark: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.geist(11, weight: .medium))
                    .foregroundColor(isDark ? .white.opacity(0.7) : Color(hex: "262626"))

                Spacer()

                Text(value == 0 ? "Off" : format(value))
                    .font(.geist(11, weight: .bold))
                    .foregroundColor(value == 0 ? (isDark ? .white.opacity(0.6) : Color(hex: "525252")) : color)
            }

            Slider(value: $value, in: range, step: 5)
                .tint(color)
        }
    }
}

// MARK: - Support Card

struct SupportCard: View {
    let isDark: Bool
    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "0099e5"), Color(hex: "ee5a24")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 24, height: 24)

                    Image(systemName: "heart.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                }

                Text(LocalizationManager.shared.string(.supportDev))
                    .font(.geist(13, weight: .semibold))
                    .foregroundColor(isDark ? .white : Color(hex: "111111"))
            }

            Text(LocalizationManager.shared.string(.supportMessage))
                .font(.geist(11, weight: .medium))
                .foregroundColor(isDark ? .white.opacity(0.6) : Color(hex: "64748b"))

            Button(action: {
                if let url = URL(string: "https://paypal.me/pasqualepillitteri") {
                    NSWorkspace.shared.open(url)
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 14, weight: .semibold))

                    Text(LocalizationManager.shared.string(.buyCoffee))
                        .font(.geist(12, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "0099e5"), Color(hex: "ee5a24")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: Color(hex: "0099e5").opacity(isHovered ? 0.5 : 0.3), radius: isHovered ? 10 : 6, x: 0, y: 4)
                .scaleEffect(isHovered ? 1.02 : 1.0)
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.15)) {
                    isHovered = hovering
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.white.opacity(0.05) : Color.white.opacity(0.8))
                .shadow(color: isDark ? .clear : .black.opacity(0.06), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.04),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    PreferencesView()
}
