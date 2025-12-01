// Exports.swift
// Public API exports for ComponentLibrary

import SwiftUI

// MARK: - Theme Exports

public typealias Colors = ColorTokens
public typealias Spacing = SpacingTokens
public typealias Typography = TypographyTokens
public typealias Radius = RadiusTokens
public typealias Shadows = ShadowTokens
public typealias Animations = AnimationTokens
public typealias Blur = BlurTokens

// MARK: - Component Type Aliases

// Buttons (Note: Not aliasing Button/TextField to avoid SwiftUI conflicts)
public typealias CLButton = GlassButton
public typealias CLIconButton = GlassIconButton
public typealias CLPillButton = GlassPillButton

// Input
public typealias CLTextField = GlassTextField
public typealias CLTextEditor = GlassTextEditor
public typealias CLSearchField = GlassSearchField
public typealias CLCodeEditor = GlassCodeEditor

// Overlays
public typealias CLModal = GlassModal
public typealias CLPopover = GlassPopover
public typealias CLActionSheet = GlassActionSheet
public typealias CLAlert = GlassAlert

// Navigation
public typealias CLSidebar = GlassSidebar
public typealias CLTabBar = GlassTabBar
public typealias CLSegmentedControl = GlassSegmentedControl
public typealias CLPageControl = GlassPageControl

// Feedback
public typealias CLToast = GlassToast
public typealias CLLoadingIndicator = GlassLoadingIndicator
public typealias CLProgressBar = GlassProgressBar
public typealias CLBadge = GlassBadge

// Layout
public typealias CLCard = GlassCard
public typealias CLGallery = SwipeGallery

