// DesignTokens.swift
// Design system tokens for consistent theming across all components

import SwiftUI

// MARK: - Color Tokens

/// Design system color palette with semantic naming
public struct ColorTokens {
    
    // MARK: - Glass Colors
    
    /// Primary glass background with subtle opacity
    public static let glassBackground = Color.white.opacity(0.15)
    
    /// Secondary glass layer for depth
    public static let glassSecondary = Color.white.opacity(0.08)
    
    /// Glass border highlight
    public static let glassBorder = Color.white.opacity(0.25)
    
    /// Glass shadow color
    public static let glassShadow = Color.black.opacity(0.15)
    
    // MARK: - Accent Colors
    
    /// Primary brand accent
    public static let accentPrimary = Color(hex: "007AFF")
    
    /// Secondary accent for highlights
    public static let accentSecondary = Color(hex: "5856D6")
    
    /// Success state color
    public static let success = Color(hex: "34C759")
    
    /// Warning state color
    public static let warning = Color(hex: "FF9500")
    
    /// Error state color
    public static let error = Color(hex: "FF3B30")
    
    // MARK: - Text Colors
    
    /// Primary text color
    public static let textPrimary = Color.primary
    
    /// Secondary text color
    public static let textSecondary = Color.secondary
    
    /// Tertiary/muted text color
    public static let textTertiary = Color.secondary.opacity(0.6)
    
    /// Text on glass surfaces
    public static let textOnGlass = Color.white.opacity(0.95)
    
    // MARK: - Surface Colors
    
    /// Elevated surface background
    #if os(iOS)
    public static let surfaceElevated = Color(UIColor.secondarySystemBackground)
    #else
    public static let surfaceElevated = Color.gray.opacity(0.1)
    #endif
    
    /// Grouped content background
    #if os(iOS)
    public static let surfaceGrouped = Color(UIColor.systemGroupedBackground)
    #else
    public static let surfaceGrouped = Color.gray.opacity(0.05)
    #endif
}

// MARK: - Spacing Tokens

/// Consistent spacing values based on 4pt grid
public struct SpacingTokens {
    /// 4pt - Minimal spacing
    public static let xxs: CGFloat = 4
    
    /// 8pt - Extra small spacing
    public static let xs: CGFloat = 8
    
    /// 12pt - Small spacing
    public static let sm: CGFloat = 12
    
    /// 16pt - Medium spacing (default)
    public static let md: CGFloat = 16
    
    /// 24pt - Large spacing
    public static let lg: CGFloat = 24
    
    /// 32pt - Extra large spacing
    public static let xl: CGFloat = 32
    
    /// 48pt - 2X large spacing
    public static let xxl: CGFloat = 48
    
    /// 64pt - 3X large spacing
    public static let xxxl: CGFloat = 64
}

// MARK: - Typography Tokens

/// Typography scale with semantic naming
public struct TypographyTokens {
    
    /// Large title - 34pt Bold
    public static let largeTitle = Font.largeTitle.weight(.bold)
    
    /// Title 1 - 28pt Bold
    public static let title1 = Font.title.weight(.bold)
    
    /// Title 2 - 22pt Semibold
    public static let title2 = Font.title2.weight(.semibold)
    
    /// Title 3 - 20pt Semibold
    public static let title3 = Font.title3.weight(.semibold)
    
    /// Headline - 17pt Semibold
    public static let headline = Font.headline
    
    /// Body - 17pt Regular
    public static let body = Font.body
    
    /// Callout - 16pt Regular
    public static let callout = Font.callout
    
    /// Subheadline - 15pt Regular
    public static let subheadline = Font.subheadline
    
    /// Footnote - 13pt Regular
    public static let footnote = Font.footnote
    
    /// Caption 1 - 12pt Regular
    public static let caption1 = Font.caption
    
    /// Caption 2 - 11pt Regular
    public static let caption2 = Font.caption2
}

// MARK: - Radius Tokens

/// Corner radius values for consistent rounding
public struct RadiusTokens {
    /// 4pt - Small radius
    public static let sm: CGFloat = 4
    
    /// 8pt - Medium radius
    public static let md: CGFloat = 8
    
    /// 12pt - Large radius
    public static let lg: CGFloat = 12
    
    /// 16pt - Extra large radius
    public static let xl: CGFloat = 16
    
    /// 20pt - 2X large radius
    public static let xxl: CGFloat = 20
    
    /// 28pt - Pill/capsule radius
    public static let pill: CGFloat = 28
    
    /// Full circle radius
    public static let full: CGFloat = 9999
}

// MARK: - Shadow Tokens

/// Shadow configurations for elevation
public struct ShadowTokens {
    
    /// Small elevation shadow
    public static let sm = ShadowConfig(
        color: ColorTokens.glassShadow,
        radius: 4,
        x: 0,
        y: 2
    )
    
    /// Medium elevation shadow
    public static let md = ShadowConfig(
        color: ColorTokens.glassShadow,
        radius: 8,
        x: 0,
        y: 4
    )
    
    /// Large elevation shadow
    public static let lg = ShadowConfig(
        color: ColorTokens.glassShadow,
        radius: 16,
        x: 0,
        y: 8
    )
    
    /// Extra large elevation shadow
    public static let xl = ShadowConfig(
        color: ColorTokens.glassShadow,
        radius: 24,
        x: 0,
        y: 12
    )
    
    /// Glass glow effect
    public static let glow = ShadowConfig(
        color: ColorTokens.accentPrimary.opacity(0.3),
        radius: 20,
        x: 0,
        y: 0
    )
}

/// Shadow configuration model
public struct ShadowConfig {
    public let color: Color
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat
    
    public init(color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
        self.color = color
        self.radius = radius
        self.x = x
        self.y = y
    }
}

// MARK: - Animation Tokens

/// Animation timing configurations
public struct AnimationTokens {
    /// Quick micro-interaction - 0.15s
    public static let quick = Animation.easeOut(duration: 0.15)
    
    /// Standard transition - 0.25s
    public static let standard = Animation.easeInOut(duration: 0.25)
    
    /// Smooth transition - 0.35s
    public static let smooth = Animation.easeInOut(duration: 0.35)
    
    /// Slow emphasis - 0.5s
    public static let slow = Animation.easeInOut(duration: 0.5)
    
    /// Spring bounce
    public static let spring = Animation.spring(response: 0.4, dampingFraction: 0.7)
    
    /// Gentle spring
    public static let gentleSpring = Animation.spring(response: 0.5, dampingFraction: 0.8)
    
    /// Bouncy spring
    public static let bouncySpring = Animation.spring(response: 0.35, dampingFraction: 0.6)
}

// MARK: - Blur Tokens

/// Blur intensity values for glass effects
public struct BlurTokens {
    /// Light blur - 10pt
    public static let light: CGFloat = 10
    
    /// Medium blur - 20pt
    public static let medium: CGFloat = 20
    
    /// Heavy blur - 30pt
    public static let heavy: CGFloat = 30
    
    /// Ultra blur - 50pt
    public static let ultra: CGFloat = 50
}

// MARK: - Color Extension

extension Color {
    /// Initialize Color from hex string
    public init(hex: String) {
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
            (a, r, g, b) = (255, 0, 0, 0)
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

