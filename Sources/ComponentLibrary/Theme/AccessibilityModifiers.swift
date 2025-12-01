// AccessibilityModifiers.swift
// Accessibility enhancements for all components

import SwiftUI

// MARK: - Accessibility Configuration

/// Configuration for component accessibility
public struct AccessibilityConfig {
    public let label: String?
    public let hint: String?
    public let value: String?
    public let traits: AccessibilityTraits
    public let isElement: Bool
    public let sortPriority: Double
    
    public init(
        label: String? = nil,
        hint: String? = nil,
        value: String? = nil,
        traits: AccessibilityTraits = [],
        isElement: Bool = true,
        sortPriority: Double = 0
    ) {
        self.label = label
        self.hint = hint
        self.value = value
        self.traits = traits
        self.isElement = isElement
        self.sortPriority = sortPriority
    }
}

// MARK: - Accessible Modifier

/// Comprehensive accessibility modifier
public struct AccessibleModifier: ViewModifier {
    let config: AccessibilityConfig
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
    public func body(content: Content) -> some View {
        content
            .accessibilityElement(children: config.isElement ? .ignore : .contain)
            .accessibilityLabel(config.label ?? "")
            .accessibilityHint(config.hint ?? "")
            .accessibilityValue(config.value ?? "")
            .accessibilityAddTraits(config.traits)
            .accessibilitySortPriority(config.sortPriority)
    }
}

extension View {
    /// Applies comprehensive accessibility configuration
    public func accessible(_ config: AccessibilityConfig) -> some View {
        modifier(AccessibleModifier(config: config))
    }
    
    /// Quick accessibility label and hint
    public func accessible(label: String, hint: String? = nil) -> some View {
        accessible(AccessibilityConfig(label: label, hint: hint))
    }
}

// MARK: - Reduce Motion Support

/// Modifier that respects reduce motion preferences
public struct ReduceMotionModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let animation: Animation
    let reducedAnimation: Animation
    
    public func body(content: Content) -> some View {
        content
            .animation(reduceMotion ? reducedAnimation : animation, value: UUID())
    }
}

extension View {
    /// Applies animation that respects reduce motion
    public func accessibleAnimation(
        _ animation: Animation = .default,
        reduced: Animation = .linear(duration: 0.01)
    ) -> some View {
        modifier(ReduceMotionModifier(animation: animation, reducedAnimation: reduced))
    }
}

// MARK: - High Contrast Support

/// Modifier for high contrast mode
public struct HighContrastModifier: ViewModifier {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.colorSchemeContrast) private var contrast
    
    let normalOpacity: Double
    let highContrastOpacity: Double
    
    public func body(content: Content) -> some View {
        content
            .opacity(contrast == .increased ? highContrastOpacity : normalOpacity)
    }
}

extension View {
    /// Adjusts opacity for high contrast mode
    public func highContrastOpacity(normal: Double = 1.0, increased: Double = 1.0) -> some View {
        modifier(HighContrastModifier(normalOpacity: normal, highContrastOpacity: increased))
    }
}

// MARK: - Minimum Touch Target

/// Ensures minimum touch target size (44x44pt)
public struct MinimumTouchTargetModifier: ViewModifier {
    let minSize: CGFloat
    
    public func body(content: Content) -> some View {
        content
            .frame(minWidth: minSize, minHeight: minSize)
            .contentShape(Rectangle())
    }
}

extension View {
    /// Ensures minimum touch target size for accessibility
    public func minimumTouchTarget(_ size: CGFloat = 44) -> some View {
        modifier(MinimumTouchTargetModifier(minSize: size))
    }
}

// MARK: - Reduce Transparency Support

/// Modifier that handles reduce transparency preference
public struct ReduceTransparencyModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    
    let normalMaterial: Material
    let solidColor: Color
    
    public func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(solidColor)
        } else {
            content
                .background(normalMaterial)
        }
    }
}

extension View {
    /// Provides solid background when reduce transparency is enabled
    public func accessibleBackground(
        material: Material = .ultraThinMaterial,
        solid: Color = Color(hex: "2C2C2E")
    ) -> some View {
        modifier(ReduceTransparencyModifier(normalMaterial: material, solidColor: solid))
    }
}

// MARK: - Focus State Management

/// Observable focus state for keyboard navigation
@MainActor
public class FocusManager: ObservableObject {
    @Published public var focusedElement: String?
    
    public init() {}
    
    public func focus(_ element: String) {
        focusedElement = element
    }
    
    public func clearFocus() {
        focusedElement = nil
    }
    
    public func isFocused(_ element: String) -> Bool {
        focusedElement == element
    }
}

// MARK: - Voice Over Announcements

/// Utility for VoiceOver announcements
public struct VoiceOverAnnouncement {
    /// Announces a message to VoiceOver
    public static func announce(_ message: String) {
        #if os(iOS)
        UIAccessibility.post(notification: .announcement, argument: message)
        #endif
    }
    
    /// Announces screen change
    public static func screenChanged(focus: Any? = nil) {
        #if os(iOS)
        UIAccessibility.post(notification: .screenChanged, argument: focus)
        #endif
    }
    
    /// Announces layout change
    public static func layoutChanged(focus: Any? = nil) {
        #if os(iOS)
        UIAccessibility.post(notification: .layoutChanged, argument: focus)
        #endif
    }
}

// MARK: - Accessible Button Style

/// Button style with enhanced accessibility
public struct AccessibleButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let hapticFeedback: Bool
    
    public init(hapticFeedback: Bool = true) {
        self.hapticFeedback = hapticFeedback
    }
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1.0)
            .opacity(isEnabled ? 1.0 : 0.5)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed && hapticFeedback {
                    triggerHaptic()
                }
            }
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Accessible Slider

/// Accessibility wrapper for sliders
public struct AccessibleSliderModifier: ViewModifier {
    let label: String
    let value: Double
    let range: ClosedRange<Double>
    let step: Double?
    
    public func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(formattedValue)
            .accessibilityAdjustableAction { direction in
                // This is handled by the parent component
            }
    }
    
    private var formattedValue: String {
        let percentage = (value - range.lowerBound) / (range.upperBound - range.lowerBound) * 100
        return "\(Int(percentage))%"
    }
}

// MARK: - Dynamic Type Support

/// Modifier for dynamic type scaling
public struct DynamicTypeModifier: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    let baseSize: CGFloat
    let minimumSize: CGFloat
    let maximumSize: CGFloat
    
    public func body(content: Content) -> some View {
        content
            .font(.system(size: scaledSize))
    }
    
    private var scaledSize: CGFloat {
        let scale = dynamicTypeScale
        let scaled = baseSize * scale
        return min(maximumSize, max(minimumSize, scaled))
    }
    
    private var dynamicTypeScale: CGFloat {
        switch dynamicTypeSize {
        case .xSmall: return 0.8
        case .small: return 0.9
        case .medium: return 1.0
        case .large: return 1.1
        case .xLarge: return 1.2
        case .xxLarge: return 1.3
        case .xxxLarge: return 1.4
        case .accessibility1: return 1.6
        case .accessibility2: return 1.8
        case .accessibility3: return 2.0
        case .accessibility4: return 2.2
        case .accessibility5: return 2.4
        @unknown default: return 1.0
        }
    }
}

extension View {
    /// Applies dynamic type scaling with constraints
    public func dynamicTypeScaled(
        base: CGFloat,
        minimum: CGFloat = 10,
        maximum: CGFloat = 50
    ) -> some View {
        modifier(DynamicTypeModifier(
            baseSize: base,
            minimumSize: minimum,
            maximumSize: maximum
        ))
    }
}

// MARK: - Semantic Colors for Accessibility

/// Semantic color helper for accessibility
public struct SemanticColors {
    /// Returns appropriate color based on context
    public static func forState(
        _ state: ComponentState,
        in theme: ComponentTheme
    ) -> Color {
        switch state {
        case .normal:
            return theme.primaryColor
        case .success:
            return theme.successColor
        case .warning:
            return theme.warningColor
        case .error:
            return theme.errorColor
        case .disabled:
            return theme.textTertiary
        }
    }
}

/// Component state for semantic coloring
public enum ComponentState {
    case normal
    case success
    case warning
    case error
    case disabled
}

// MARK: - Accessibility Rotor

/// Custom rotor item for VoiceOver navigation
public struct AccessibilityRotorItem: Identifiable {
    public let id: String
    public let label: String
    public let textRange: Range<String.Index>?
    
    public init(id: String, label: String, textRange: Range<String.Index>? = nil) {
        self.id = id
        self.label = label
        self.textRange = textRange
    }
}

