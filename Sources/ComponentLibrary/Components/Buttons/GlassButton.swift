// GlassButton.swift
// iOS 26+ Liquid Glass Button with haptic feedback

import SwiftUI

// MARK: - Glass Button

/// A button with liquid glass morphism effect and haptic feedback
/// Designed for iOS 26+ with modern visual aesthetics
public struct GlassButton: View {
    
    // MARK: - Properties
    
    private let title: String
    private let icon: String?
    private let style: GlassButtonStyle
    private let size: GlassButtonSize
    private let isLoading: Bool
    private let action: () -> Void
    
    @State private var isPressed = false
    @Environment(\.isEnabled) private var isEnabled
    
    // MARK: - Initialization
    
    public init(
        _ title: String,
        icon: String? = nil,
        style: GlassButtonStyle = .primary,
        size: GlassButtonSize = .medium,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.isLoading = isLoading
        self.action = action
    }
    
    // MARK: - Body
    
    public var body: some View {
        Button(action: handleTap) {
            buttonContent
        }
        .buttonStyle(GlassButtonPressStyle(isPressed: $isPressed, style: style))
        .disabled(!isEnabled || isLoading)
    }
    
    // MARK: - Button Content
    
    private var buttonContent: some View {
        HStack(spacing: SpacingTokens.xs) {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: style.foregroundColor))
                    .scaleEffect(0.8)
            } else if let icon = icon {
                Image(systemName: icon)
                    .font(size.iconFont)
            }
            
            if !title.isEmpty {
                Text(title)
                    .font(size.font)
                    .fontWeight(.semibold)
            }
        }
        .foregroundColor(isEnabled ? style.foregroundColor : style.foregroundColor.opacity(0.5))
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .frame(minWidth: size.minWidth, minHeight: size.minHeight)
        .background(buttonBackground)
        .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .strokeBorder(style.borderGradient, lineWidth: 1)
        )
        .shadow(
            color: style.shadowColor.opacity(isPressed ? 0.1 : 0.2),
            radius: isPressed ? 4 : 8,
            x: 0,
            y: isPressed ? 2 : 4
        )
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(AnimationTokens.quick, value: isPressed)
    }
    
    // MARK: - Button Background
    
    @ViewBuilder
    private var buttonBackground: some View {
        ZStack {
            // Base material
            style.backgroundMaterial
            
            // Gradient overlay
            LinearGradient(
                colors: style.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Inner highlight
            LinearGradient(
                colors: [
                    Color.white.opacity(0.3),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .center
            )
        }
        .opacity(isEnabled ? 1.0 : 0.5)
    }
    
    // MARK: - Actions
    
    private func handleTap() {
        triggerHaptic()
        action()
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Glass Button Style

/// Visual style variants for GlassButton
public enum GlassButtonStyle {
    case primary
    case secondary
    case tertiary
    case accent
    case destructive
    case ghost
    
    var gradientColors: [Color] {
        switch self {
        case .primary:
            return [
                Color(hex: "007AFF").opacity(0.8),
                Color(hex: "0055CC").opacity(0.9)
            ]
        case .secondary:
            return [
                Color.white.opacity(0.15),
                Color.white.opacity(0.08)
            ]
        case .tertiary:
            return [
                Color.white.opacity(0.08),
                Color.white.opacity(0.04)
            ]
        case .accent:
            return [
                Color(hex: "5856D6").opacity(0.8),
                Color(hex: "4240A8").opacity(0.9)
            ]
        case .destructive:
            return [
                Color(hex: "FF3B30").opacity(0.8),
                Color(hex: "CC2F26").opacity(0.9)
            ]
        case .ghost:
            return [Color.clear, Color.clear]
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary, .accent, .destructive:
            return .white
        case .secondary, .tertiary:
            return ColorTokens.textPrimary
        case .ghost:
            return ColorTokens.accentPrimary
        }
    }
    
    var borderGradient: LinearGradient {
        switch self {
        case .primary, .accent, .destructive:
            return LinearGradient(
                colors: [
                    Color.white.opacity(0.4),
                    Color.white.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .secondary, .tertiary:
            return LinearGradient(
                colors: [
                    Color.white.opacity(0.25),
                    Color.white.opacity(0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .ghost:
            return LinearGradient(
                colors: [Color.clear, Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var shadowColor: Color {
        switch self {
        case .primary:
            return Color(hex: "007AFF")
        case .accent:
            return Color(hex: "5856D6")
        case .destructive:
            return Color(hex: "FF3B30")
        default:
            return Color.black
        }
    }
    
    @ViewBuilder
    var backgroundMaterial: some View {
        switch self {
        case .ghost:
            Color.clear
        default:
            Rectangle().fill(.ultraThinMaterial)
        }
    }
}

// MARK: - Glass Button Size

/// Size variants for GlassButton
public enum GlassButtonSize {
    case small
    case medium
    case large
    case extraLarge
    
    var font: Font {
        switch self {
        case .small: return .subheadline
        case .medium: return .body
        case .large: return .headline
        case .extraLarge: return .title3
        }
    }
    
    var iconFont: Font {
        switch self {
        case .small: return .caption
        case .medium: return .body
        case .large: return .headline
        case .extraLarge: return .title3
        }
    }
    
    var horizontalPadding: CGFloat {
        switch self {
        case .small: return SpacingTokens.sm
        case .medium: return SpacingTokens.md
        case .large: return SpacingTokens.lg
        case .extraLarge: return SpacingTokens.xl
        }
    }
    
    var verticalPadding: CGFloat {
        switch self {
        case .small: return SpacingTokens.xs
        case .medium: return SpacingTokens.sm
        case .large: return SpacingTokens.md
        case .extraLarge: return SpacingTokens.lg
        }
    }
    
    var minWidth: CGFloat {
        switch self {
        case .small: return 60
        case .medium: return 80
        case .large: return 100
        case .extraLarge: return 120
        }
    }
    
    var minHeight: CGFloat {
        switch self {
        case .small: return 32
        case .medium: return 44
        case .large: return 52
        case .extraLarge: return 60
        }
    }
    
    var cornerRadius: CGFloat {
        switch self {
        case .small: return RadiusTokens.md
        case .medium: return RadiusTokens.lg
        case .large: return RadiusTokens.xl
        case .extraLarge: return RadiusTokens.xxl
        }
    }
}

// MARK: - Glass Button Press Style

/// Custom button style for press animations
private struct GlassButtonPressStyle: ButtonStyle {
    @Binding var isPressed: Bool
    let style: GlassButtonStyle
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - Icon Button

/// Circular icon-only button with glass effect
public struct GlassIconButton: View {
    private let icon: String
    private let style: GlassButtonStyle
    private let size: CGFloat
    private let action: () -> Void
    
    @State private var isPressed = false
    @Environment(\.isEnabled) private var isEnabled
    
    public init(
        icon: String,
        style: GlassButtonStyle = .secondary,
        size: CGFloat = 44,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.style = style
        self.size = size
        self.action = action
    }
    
    public var body: some View {
        Button(action: handleTap) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4))
                .foregroundColor(isEnabled ? style.foregroundColor : style.foregroundColor.opacity(0.5))
                .frame(width: size, height: size)
                .background(
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: style.gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Circle()
                            .strokeBorder(style.borderGradient, lineWidth: 1)
                    }
                )
                .clipShape(Circle())
                .shadow(
                    color: style.shadowColor.opacity(isPressed ? 0.1 : 0.15),
                    radius: isPressed ? 2 : 6,
                    x: 0,
                    y: isPressed ? 1 : 3
                )
                .scaleEffect(isPressed ? 0.92 : 1.0)
                .animation(AnimationTokens.quick, value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isEnabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private func handleTap() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        action()
    }
}

// MARK: - Pill Button

/// Capsule-shaped button for tags and filters
public struct GlassPillButton: View {
    private let title: String
    private let icon: String?
    private let isSelected: Bool
    private let action: () -> Void
    
    @State private var isPressed = false
    
    public init(
        _ title: String,
        icon: String? = nil,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }
    
    public var body: some View {
        Button(action: handleTap) {
            HStack(spacing: SpacingTokens.xxs) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption)
                }
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : ColorTokens.textPrimary)
            .padding(.horizontal, SpacingTokens.sm)
            .padding(.vertical, SpacingTokens.xs)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? AnyShapeStyle(ColorTokens.accentPrimary)
                            : AnyShapeStyle(.ultraThinMaterial)
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected
                            ? Color.white.opacity(0.3)
                            : Color.white.opacity(0.15),
                        lineWidth: 1
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(AnimationTokens.quick, value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
    
    private func handleTap() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        action()
    }
}

// MARK: - Preview

#if DEBUG
struct GlassButton_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.purple, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                GlassButton("Primary Button", icon: "star.fill", style: .primary) {}
                GlassButton("Secondary", style: .secondary) {}
                GlassButton("Accent", icon: "heart.fill", style: .accent) {}
                GlassButton("Destructive", icon: "trash", style: .destructive) {}
                GlassButton("Loading...", style: .primary, isLoading: true) {}
                
                HStack(spacing: 16) {
                    GlassIconButton(icon: "plus", style: .primary) {}
                    GlassIconButton(icon: "heart.fill", style: .accent) {}
                    GlassIconButton(icon: "share", style: .secondary) {}
                }
                
                HStack(spacing: 8) {
                    GlassPillButton("All", isSelected: true) {}
                    GlassPillButton("Photos", icon: "photo") {}
                    GlassPillButton("Videos", icon: "video") {}
                }
            }
            .padding()
        }
    }
}
#endif

