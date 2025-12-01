// GlassEffect.swift
// iOS 26+ Liquid Glass Effect System

import SwiftUI

// MARK: - Glass Effect Modifier

/// Applies liquid glass morphism effect to any view
public struct GlassEffectModifier: ViewModifier {
    let intensity: GlassIntensity
    let cornerRadius: CGFloat
    let borderWidth: CGFloat
    let shadowEnabled: Bool
    
    public init(
        intensity: GlassIntensity = .medium,
        cornerRadius: CGFloat = RadiusTokens.xl,
        borderWidth: CGFloat = 1,
        shadowEnabled: Bool = true
    ) {
        self.intensity = intensity
        self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth
        self.shadowEnabled = shadowEnabled
    }
    
    public func body(content: Content) -> some View {
        content
            .background(
                GlassBackgroundView(
                    intensity: intensity,
                    cornerRadius: cornerRadius,
                    borderWidth: borderWidth
                )
            )
            .if(shadowEnabled) { view in
                view.shadow(
                    color: ShadowTokens.lg.color,
                    radius: ShadowTokens.lg.radius,
                    x: ShadowTokens.lg.x,
                    y: ShadowTokens.lg.y
                )
            }
    }
}

// MARK: - Glass Intensity

/// Defines the intensity level of the glass effect
public enum GlassIntensity {
    case ultraLight
    case light
    case medium
    case heavy
    case ultra
    
    var blurRadius: CGFloat {
        switch self {
        case .ultraLight: return BlurTokens.light * 0.5
        case .light: return BlurTokens.light
        case .medium: return BlurTokens.medium
        case .heavy: return BlurTokens.heavy
        case .ultra: return BlurTokens.ultra
        }
    }
    
    var backgroundOpacity: CGFloat {
        switch self {
        case .ultraLight: return 0.05
        case .light: return 0.1
        case .medium: return 0.15
        case .heavy: return 0.25
        case .ultra: return 0.35
        }
    }
    
    var borderOpacity: CGFloat {
        switch self {
        case .ultraLight: return 0.1
        case .light: return 0.15
        case .medium: return 0.25
        case .heavy: return 0.35
        case .ultra: return 0.45
        }
    }
}

// MARK: - Glass Background View

/// The visual glass background with blur and gradient effects
public struct GlassBackgroundView: View {
    let intensity: GlassIntensity
    let cornerRadius: CGFloat
    let borderWidth: CGFloat
    
    @Environment(\.colorScheme) private var colorScheme
    
    public init(
        intensity: GlassIntensity = .medium,
        cornerRadius: CGFloat = RadiusTokens.xl,
        borderWidth: CGFloat = 1
    ) {
        self.intensity = intensity
        self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth
    }
    
    public var body: some View {
        ZStack {
            // Base blur layer
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.ultraThinMaterial)
            
            // Gradient overlay for depth
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            glassColor.opacity(intensity.backgroundOpacity * 1.5),
                            glassColor.opacity(intensity.backgroundOpacity * 0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Inner highlight (top-left light source)
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(intensity.borderOpacity * 0.8),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
            
            // Border stroke
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(intensity.borderOpacity),
                            Color.white.opacity(intensity.borderOpacity * 0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: borderWidth
                )
        }
    }
    
    private var glassColor: Color {
        colorScheme == .dark ? Color.white : Color.white
    }
}

// MARK: - Glass Card

/// A pre-styled glass card container
public struct GlassCard<Content: View>: View {
    let content: Content
    let intensity: GlassIntensity
    let cornerRadius: CGFloat
    let padding: CGFloat
    
    public init(
        intensity: GlassIntensity = .medium,
        cornerRadius: CGFloat = RadiusTokens.xl,
        padding: CGFloat = SpacingTokens.md,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.intensity = intensity
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    public var body: some View {
        content
            .padding(padding)
            .glassBackground(
                intensity: intensity,
                cornerRadius: cornerRadius
            )
    }
}

// MARK: - Frosted Glass

/// A frosted glass effect with customizable tint
public struct FrostedGlass: View {
    let tint: Color
    let intensity: GlassIntensity
    let cornerRadius: CGFloat
    
    public init(
        tint: Color = .white,
        intensity: GlassIntensity = .medium,
        cornerRadius: CGFloat = RadiusTokens.xl
    ) {
        self.tint = tint
        self.intensity = intensity
        self.cornerRadius = cornerRadius
    }
    
    public var body: some View {
        ZStack {
            // Blur background
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.ultraThinMaterial)
            
            // Tint overlay
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(tint.opacity(intensity.backgroundOpacity))
            
            // Noise texture overlay for realism
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    Color.white.opacity(0.02)
                )
            
            // Border
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    tint.opacity(intensity.borderOpacity),
                    lineWidth: 0.5
                )
        }
    }
}

// MARK: - View Extension

extension View {
    /// Applies glass background effect to the view
    public func glassBackground(
        intensity: GlassIntensity = .medium,
        cornerRadius: CGFloat = RadiusTokens.xl,
        borderWidth: CGFloat = 1,
        shadowEnabled: Bool = true
    ) -> some View {
        modifier(GlassEffectModifier(
            intensity: intensity,
            cornerRadius: cornerRadius,
            borderWidth: borderWidth,
            shadowEnabled: shadowEnabled
        ))
    }
    
    /// Conditional modifier application
    @ViewBuilder
    func `if`<Transform: View>(
        _ condition: Bool,
        transform: (Self) -> Transform
    ) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Glass Shimmer Effect

/// Animated shimmer effect for loading states
public struct GlassShimmer: View {
    @State private var phase: CGFloat = 0
    
    let cornerRadius: CGFloat
    
    public init(cornerRadius: CGFloat = RadiusTokens.xl) {
        self.cornerRadius = cornerRadius
    }
    
    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.1),
                        Color.white.opacity(0.3),
                        Color.white.opacity(0.1)
                    ],
                    startPoint: .init(x: phase - 0.5, y: 0.5),
                    endPoint: .init(x: phase + 0.5, y: 0.5)
                )
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1.5
                }
            }
    }
}

