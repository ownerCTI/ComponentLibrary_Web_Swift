// ThemeManager.swift
// Centralized theming system with brand customization

import SwiftUI

// MARK: - Theme Protocol

/// Protocol defining the structure of a theme
public protocol ComponentTheme {
    // Brand Colors
    var primaryColor: Color { get }
    var secondaryColor: Color { get }
    var accentColor: Color { get }
    var backgroundColor: Color { get }
    
    // Semantic Colors
    var successColor: Color { get }
    var warningColor: Color { get }
    var errorColor: Color { get }
    var infoColor: Color { get }
    
    // Text Colors
    var textPrimary: Color { get }
    var textSecondary: Color { get }
    var textTertiary: Color { get }
    var textOnPrimary: Color { get }
    var textOnGlass: Color { get }
    
    // Glass Colors
    var glassBackground: Color { get }
    var glassBorder: Color { get }
    var glassTint: Color { get }
    
    // Typography
    var fontFamily: String? { get }
    var headingWeight: Font.Weight { get }
    var bodyWeight: Font.Weight { get }
    
    // Spacing Scale
    var spacingScale: CGFloat { get }
    
    // Corner Radius
    var cornerRadiusSmall: CGFloat { get }
    var cornerRadiusMedium: CGFloat { get }
    var cornerRadiusLarge: CGFloat { get }
    
    // Shadows
    var shadowColor: Color { get }
    var shadowRadius: CGFloat { get }
    
    // Animation
    var animationDuration: Double { get }
    var springResponse: Double { get }
    var springDamping: Double { get }
    
    // Haptics
    var hapticsEnabled: Bool { get }
    
    // Accessibility
    var reduceMotion: Bool { get }
    var highContrast: Bool { get }
}

// MARK: - Default Theme

/// Default theme with standard iOS styling
public struct DefaultTheme: ComponentTheme {
    public init() {}
    
    // Brand Colors
    public var primaryColor: Color { Color(hex: "007AFF") }
    public var secondaryColor: Color { Color(hex: "5856D6") }
    public var accentColor: Color { Color(hex: "FF9500") }
    public var backgroundColor: Color { Color(hex: "1C1C1E") }
    
    // Semantic Colors
    public var successColor: Color { Color(hex: "34C759") }
    public var warningColor: Color { Color(hex: "FF9500") }
    public var errorColor: Color { Color(hex: "FF3B30") }
    public var infoColor: Color { Color(hex: "5AC8FA") }
    
    // Text Colors
    public var textPrimary: Color { .primary }
    public var textSecondary: Color { .secondary }
    public var textTertiary: Color { Color.secondary.opacity(0.6) }
    public var textOnPrimary: Color { .white }
    public var textOnGlass: Color { .white.opacity(0.95) }
    
    // Glass Colors
    public var glassBackground: Color { Color.white.opacity(0.15) }
    public var glassBorder: Color { Color.white.opacity(0.25) }
    public var glassTint: Color { .white }
    
    // Typography
    public var fontFamily: String? { nil }
    public var headingWeight: Font.Weight { .bold }
    public var bodyWeight: Font.Weight { .regular }
    
    // Spacing Scale
    public var spacingScale: CGFloat { 1.0 }
    
    // Corner Radius
    public var cornerRadiusSmall: CGFloat { 8 }
    public var cornerRadiusMedium: CGFloat { 12 }
    public var cornerRadiusLarge: CGFloat { 20 }
    
    // Shadows
    public var shadowColor: Color { Color.black.opacity(0.15) }
    public var shadowRadius: CGFloat { 10 }
    
    // Animation
    public var animationDuration: Double { 0.3 }
    public var springResponse: Double { 0.4 }
    public var springDamping: Double { 0.7 }
    
    // Haptics
    public var hapticsEnabled: Bool { true }
    
    // Accessibility
    public var reduceMotion: Bool { false }
    public var highContrast: Bool { false }
}

// MARK: - Dark Theme

/// Dark theme variant
public struct DarkTheme: ComponentTheme {
    public init() {}
    
    public var primaryColor: Color { Color(hex: "0A84FF") }
    public var secondaryColor: Color { Color(hex: "5E5CE6") }
    public var accentColor: Color { Color(hex: "FF9F0A") }
    public var backgroundColor: Color { Color(hex: "000000") }
    
    public var successColor: Color { Color(hex: "30D158") }
    public var warningColor: Color { Color(hex: "FF9F0A") }
    public var errorColor: Color { Color(hex: "FF453A") }
    public var infoColor: Color { Color(hex: "64D2FF") }
    
    public var textPrimary: Color { .white }
    public var textSecondary: Color { Color.white.opacity(0.7) }
    public var textTertiary: Color { Color.white.opacity(0.5) }
    public var textOnPrimary: Color { .white }
    public var textOnGlass: Color { .white }
    
    public var glassBackground: Color { Color.white.opacity(0.1) }
    public var glassBorder: Color { Color.white.opacity(0.2) }
    public var glassTint: Color { .white }
    
    public var fontFamily: String? { nil }
    public var headingWeight: Font.Weight { .bold }
    public var bodyWeight: Font.Weight { .regular }
    
    public var spacingScale: CGFloat { 1.0 }
    
    public var cornerRadiusSmall: CGFloat { 8 }
    public var cornerRadiusMedium: CGFloat { 12 }
    public var cornerRadiusLarge: CGFloat { 20 }
    
    public var shadowColor: Color { Color.black.opacity(0.3) }
    public var shadowRadius: CGFloat { 15 }
    
    public var animationDuration: Double { 0.3 }
    public var springResponse: Double { 0.4 }
    public var springDamping: Double { 0.7 }
    
    public var hapticsEnabled: Bool { true }
    
    public var reduceMotion: Bool { false }
    public var highContrast: Bool { false }
}

// MARK: - Light Theme

/// Light theme variant
public struct LightTheme: ComponentTheme {
    public init() {}
    
    public var primaryColor: Color { Color(hex: "007AFF") }
    public var secondaryColor: Color { Color(hex: "5856D6") }
    public var accentColor: Color { Color(hex: "FF9500") }
    public var backgroundColor: Color { Color(hex: "F2F2F7") }
    
    public var successColor: Color { Color(hex: "34C759") }
    public var warningColor: Color { Color(hex: "FF9500") }
    public var errorColor: Color { Color(hex: "FF3B30") }
    public var infoColor: Color { Color(hex: "5AC8FA") }
    
    public var textPrimary: Color { Color(hex: "1C1C1E") }
    public var textSecondary: Color { Color(hex: "3C3C43").opacity(0.6) }
    public var textTertiary: Color { Color(hex: "3C3C43").opacity(0.4) }
    public var textOnPrimary: Color { .white }
    public var textOnGlass: Color { Color(hex: "1C1C1E") }
    
    public var glassBackground: Color { Color.white.opacity(0.7) }
    public var glassBorder: Color { Color.black.opacity(0.1) }
    public var glassTint: Color { .white }
    
    public var fontFamily: String? { nil }
    public var headingWeight: Font.Weight { .bold }
    public var bodyWeight: Font.Weight { .regular }
    
    public var spacingScale: CGFloat { 1.0 }
    
    public var cornerRadiusSmall: CGFloat { 8 }
    public var cornerRadiusMedium: CGFloat { 12 }
    public var cornerRadiusLarge: CGFloat { 20 }
    
    public var shadowColor: Color { Color.black.opacity(0.1) }
    public var shadowRadius: CGFloat { 8 }
    
    public var animationDuration: Double { 0.3 }
    public var springResponse: Double { 0.4 }
    public var springDamping: Double { 0.7 }
    
    public var hapticsEnabled: Bool { true }
    
    public var reduceMotion: Bool { false }
    public var highContrast: Bool { false }
}

// MARK: - Theme Environment Key

private struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: ComponentTheme = DefaultTheme()
}

extension EnvironmentValues {
    public var componentTheme: ComponentTheme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}

// MARK: - Theme Modifier

/// View modifier to apply a theme
public struct ThemeModifier: ViewModifier {
    let theme: ComponentTheme
    
    public func body(content: Content) -> some View {
        content
            .environment(\.componentTheme, theme)
    }
}

extension View {
    /// Applies a component theme to the view hierarchy
    public func componentTheme(_ theme: ComponentTheme) -> some View {
        modifier(ThemeModifier(theme: theme))
    }
}

// MARK: - Theme Manager

/// Observable theme manager for dynamic theme switching
@MainActor
public class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()
    
    @Published public var currentTheme: ComponentTheme = DefaultTheme()
    @Published public var colorScheme: ColorScheme = .dark
    
    private init() {
        // Observe system appearance changes
        #if os(iOS)
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateForSystemAppearance()
        }
        #endif
    }
    
    public func setTheme(_ theme: ComponentTheme) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentTheme = theme
        }
    }
    
    public func setColorScheme(_ scheme: ColorScheme) {
        colorScheme = scheme
        switch scheme {
        case .dark:
            setTheme(DarkTheme())
        case .light:
            setTheme(LightTheme())
        @unknown default:
            setTheme(DefaultTheme())
        }
    }
    
    private func updateForSystemAppearance() {
        #if os(iOS)
        let isDark = UITraitCollection.current.userInterfaceStyle == .dark
        colorScheme = isDark ? .dark : .light
        #endif
    }
}

// MARK: - Themed View Wrapper

/// Wrapper view that provides theme context
public struct ThemedView<Content: View>: View {
    @StateObject private var themeManager = ThemeManager.shared
    let content: Content
    
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    public var body: some View {
        content
            .environment(\.componentTheme, themeManager.currentTheme)
            .preferredColorScheme(themeManager.colorScheme)
    }
}

// MARK: - Custom Theme Builder

/// Builder for creating custom themes
public struct CustomThemeBuilder {
    private var theme = MutableTheme()
    
    public init() {}
    
    public func primaryColor(_ color: Color) -> CustomThemeBuilder {
        var builder = self
        builder.theme.primaryColor = color
        return builder
    }
    
    public func secondaryColor(_ color: Color) -> CustomThemeBuilder {
        var builder = self
        builder.theme.secondaryColor = color
        return builder
    }
    
    public func accentColor(_ color: Color) -> CustomThemeBuilder {
        var builder = self
        builder.theme.accentColor = color
        return builder
    }
    
    public func backgroundColor(_ color: Color) -> CustomThemeBuilder {
        var builder = self
        builder.theme.backgroundColor = color
        return builder
    }
    
    public func glassTint(_ color: Color) -> CustomThemeBuilder {
        var builder = self
        builder.theme.glassTint = color
        return builder
    }
    
    public func fontFamily(_ family: String) -> CustomThemeBuilder {
        var builder = self
        builder.theme.fontFamily = family
        return builder
    }
    
    public func cornerRadius(small: CGFloat, medium: CGFloat, large: CGFloat) -> CustomThemeBuilder {
        var builder = self
        builder.theme.cornerRadiusSmall = small
        builder.theme.cornerRadiusMedium = medium
        builder.theme.cornerRadiusLarge = large
        return builder
    }
    
    public func hapticsEnabled(_ enabled: Bool) -> CustomThemeBuilder {
        var builder = self
        builder.theme.hapticsEnabled = enabled
        return builder
    }
    
    public func build() -> ComponentTheme {
        return theme
    }
}

// MARK: - Mutable Theme

private struct MutableTheme: ComponentTheme {
    var primaryColor: Color = Color(hex: "007AFF")
    var secondaryColor: Color = Color(hex: "5856D6")
    var accentColor: Color = Color(hex: "FF9500")
    var backgroundColor: Color = Color(hex: "1C1C1E")
    
    var successColor: Color = Color(hex: "34C759")
    var warningColor: Color = Color(hex: "FF9500")
    var errorColor: Color = Color(hex: "FF3B30")
    var infoColor: Color = Color(hex: "5AC8FA")
    
    var textPrimary: Color = .primary
    var textSecondary: Color = .secondary
    var textTertiary: Color = Color.secondary.opacity(0.6)
    var textOnPrimary: Color = .white
    var textOnGlass: Color = .white.opacity(0.95)
    
    var glassBackground: Color = Color.white.opacity(0.15)
    var glassBorder: Color = Color.white.opacity(0.25)
    var glassTint: Color = .white
    
    var fontFamily: String? = nil
    var headingWeight: Font.Weight = .bold
    var bodyWeight: Font.Weight = .regular
    
    var spacingScale: CGFloat = 1.0
    
    var cornerRadiusSmall: CGFloat = 8
    var cornerRadiusMedium: CGFloat = 12
    var cornerRadiusLarge: CGFloat = 20
    
    var shadowColor: Color = Color.black.opacity(0.15)
    var shadowRadius: CGFloat = 10
    
    var animationDuration: Double = 0.3
    var springResponse: Double = 0.4
    var springDamping: Double = 0.7
    
    var hapticsEnabled: Bool = true
    
    var reduceMotion: Bool = false
    var highContrast: Bool = false
}

