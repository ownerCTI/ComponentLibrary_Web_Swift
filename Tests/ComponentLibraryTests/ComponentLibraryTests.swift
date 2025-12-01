// ComponentLibraryTests.swift
// Unit tests for ComponentLibrary

import XCTest
import SwiftUI
@testable import ComponentLibrary

final class ComponentLibraryTests: XCTestCase {
    
    // MARK: - Design Token Tests
    
    func testColorTokensExist() {
        // Verify color tokens are properly defined
        XCTAssertNotNil(ColorTokens.accentPrimary)
        XCTAssertNotNil(ColorTokens.accentSecondary)
        XCTAssertNotNil(ColorTokens.success)
        XCTAssertNotNil(ColorTokens.warning)
        XCTAssertNotNil(ColorTokens.error)
        XCTAssertNotNil(ColorTokens.glassBackground)
    }
    
    func testSpacingTokensValues() {
        // Verify spacing follows 4pt grid
        XCTAssertEqual(SpacingTokens.xxs, 4)
        XCTAssertEqual(SpacingTokens.xs, 8)
        XCTAssertEqual(SpacingTokens.sm, 12)
        XCTAssertEqual(SpacingTokens.md, 16)
        XCTAssertEqual(SpacingTokens.lg, 24)
        XCTAssertEqual(SpacingTokens.xl, 32)
        XCTAssertEqual(SpacingTokens.xxl, 48)
    }
    
    func testRadiusTokensValues() {
        // Verify radius tokens are properly defined
        XCTAssertEqual(RadiusTokens.sm, 4)
        XCTAssertEqual(RadiusTokens.md, 8)
        XCTAssertEqual(RadiusTokens.lg, 12)
        XCTAssertEqual(RadiusTokens.xl, 16)
        XCTAssertEqual(RadiusTokens.xxl, 20)
    }
    
    func testBlurTokensValues() {
        // Verify blur tokens are properly defined
        XCTAssertEqual(BlurTokens.light, 10)
        XCTAssertEqual(BlurTokens.medium, 20)
        XCTAssertEqual(BlurTokens.heavy, 30)
        XCTAssertEqual(BlurTokens.ultra, 50)
    }
    
    // MARK: - Color Hex Extension Tests
    
    func testColorHexInitialization() {
        // Test 6-digit hex
        let blue = Color(hex: "007AFF")
        XCTAssertNotNil(blue)
        
        // Test 3-digit hex
        let red = Color(hex: "F00")
        XCTAssertNotNil(red)
        
        // Test 8-digit hex (with alpha)
        let transparent = Color(hex: "80FFFFFF")
        XCTAssertNotNil(transparent)
    }
    
    // MARK: - Glass Intensity Tests
    
    func testGlassIntensityValues() {
        // Verify blur radius increases with intensity
        XCTAssertLessThan(GlassIntensity.ultraLight.blurRadius, GlassIntensity.light.blurRadius)
        XCTAssertLessThan(GlassIntensity.light.blurRadius, GlassIntensity.medium.blurRadius)
        XCTAssertLessThan(GlassIntensity.medium.blurRadius, GlassIntensity.heavy.blurRadius)
        XCTAssertLessThan(GlassIntensity.heavy.blurRadius, GlassIntensity.ultra.blurRadius)
    }
    
    func testGlassIntensityOpacity() {
        // Verify background opacity increases with intensity
        XCTAssertLessThan(GlassIntensity.ultraLight.backgroundOpacity, GlassIntensity.light.backgroundOpacity)
        XCTAssertLessThan(GlassIntensity.light.backgroundOpacity, GlassIntensity.medium.backgroundOpacity)
        XCTAssertLessThan(GlassIntensity.medium.backgroundOpacity, GlassIntensity.heavy.backgroundOpacity)
    }
    
    // MARK: - Button Style Tests
    
    func testGlassButtonStyleColors() {
        // Verify each style has appropriate colors
        XCTAssertEqual(GlassButtonStyle.primary.foregroundColor, .white)
        XCTAssertEqual(GlassButtonStyle.accent.foregroundColor, .white)
        XCTAssertEqual(GlassButtonStyle.destructive.foregroundColor, .white)
    }
    
    func testGlassButtonSizeValues() {
        // Verify size hierarchy
        XCTAssertLessThan(GlassButtonSize.small.minHeight, GlassButtonSize.medium.minHeight)
        XCTAssertLessThan(GlassButtonSize.medium.minHeight, GlassButtonSize.large.minHeight)
        XCTAssertLessThan(GlassButtonSize.large.minHeight, GlassButtonSize.extraLarge.minHeight)
    }
    
    // MARK: - Toast Type Tests
    
    func testToastTypeIcons() {
        XCTAssertEqual(ToastType.success.icon, "checkmark.circle.fill")
        XCTAssertEqual(ToastType.error.icon, "xmark.circle.fill")
        XCTAssertEqual(ToastType.warning.icon, "exclamationmark.triangle.fill")
        XCTAssertEqual(ToastType.info.icon, "info.circle.fill")
    }
    
    func testToastTypeColors() {
        XCTAssertEqual(ToastType.success.color, ColorTokens.success)
        XCTAssertEqual(ToastType.error.color, ColorTokens.error)
        XCTAssertEqual(ToastType.warning.color, ColorTokens.warning)
        XCTAssertEqual(ToastType.info.color, ColorTokens.accentPrimary)
    }
    
    // MARK: - Toast Item Tests
    
    func testToastItemEquality() {
        let toast1 = ToastItem(type: .success, title: "Test")
        let toast2 = ToastItem(type: .success, title: "Test")
        
        // Different IDs should not be equal
        XCTAssertNotEqual(toast1, toast2)
        
        // Same toast should be equal to itself
        XCTAssertEqual(toast1, toast1)
    }
    
    func testToastItemDefaultDuration() {
        let toast = ToastItem(type: .info, title: "Test")
        XCTAssertEqual(toast.duration, 3.0)
    }
    
    // MARK: - Tab Bar Item Tests
    
    func testTabBarItemCreation() {
        let item = TabBarItem(title: "Home", icon: "house", selectedIcon: "house.fill")
        
        XCTAssertEqual(item.title, "Home")
        XCTAssertEqual(item.icon, "house")
        XCTAssertEqual(item.selectedIcon, "house.fill")
        XCTAssertNil(item.badge)
    }
    
    func testTabBarItemDefaultSelectedIcon() {
        let item = TabBarItem(title: "Search", icon: "magnifyingglass")
        
        // When no selectedIcon is provided, it should default to icon
        XCTAssertEqual(item.selectedIcon, "magnifyingglass")
    }
    
    // MARK: - Alert Action Tests
    
    func testAlertActionCreation() {
        var handlerCalled = false
        let action = AlertAction(title: "OK", isDestructive: false) {
            handlerCalled = true
        }
        
        XCTAssertEqual(action.title, "OK")
        XCTAssertFalse(action.isDestructive)
        
        action.handler()
        XCTAssertTrue(handlerCalled)
    }
    
    // MARK: - Gallery Image Tests
    
    func testGalleryImageCreation() {
        let image = GalleryImage(image: Image(systemName: "photo"), caption: "Test Caption")
        
        XCTAssertNotNil(image.id)
        XCTAssertEqual(image.caption, "Test Caption")
    }
    
    // MARK: - Slider Style Tests
    
    func testSliderStyleDefaults() {
        let defaultStyle = SliderStyle.default
        
        XCTAssertEqual(defaultStyle.trackHeight, 6)
        XCTAssertEqual(defaultStyle.thumbSize, 24)
    }
    
    func testSliderStyleLarge() {
        let largeStyle = SliderStyle.large
        
        XCTAssertEqual(largeStyle.trackHeight, 8)
        XCTAssertEqual(largeStyle.thumbSize, 28)
    }
    
    // MARK: - Shadow Config Tests
    
    func testShadowConfigCreation() {
        let shadow = ShadowConfig(color: .black, radius: 10, x: 0, y: 5)
        
        XCTAssertEqual(shadow.radius, 10)
        XCTAssertEqual(shadow.x, 0)
        XCTAssertEqual(shadow.y, 5)
    }
    
    // MARK: - Header Style Tests
    
    func testHeaderStylePadding() {
        XCTAssertGreaterThan(HeaderStyle.large.verticalPadding, HeaderStyle.inline.verticalPadding)
        XCTAssertGreaterThan(HeaderStyle.inline.verticalPadding, HeaderStyle.compact.verticalPadding)
    }
    
    // MARK: - Menu Item Role Tests
    
    func testMenuItemRoleColors() {
        XCTAssertEqual(MenuItemRole.default.foregroundColor, ColorTokens.textOnGlass)
        XCTAssertEqual(MenuItemRole.destructive.foregroundColor, ColorTokens.error)
    }
    
    // MARK: - Array Safe Subscript Tests
    
    func testArraySafeSubscript() {
        let array = [1, 2, 3]
        
        XCTAssertEqual(array[safe: 0], 1)
        XCTAssertEqual(array[safe: 2], 3)
        XCTAssertNil(array[safe: 5])
        XCTAssertNil(array[safe: -1])
    }
    
    // MARK: - Edge Extension Tests
    
    func testEdgeIsHorizontal() {
        XCTAssertTrue(Edge.leading.isHorizontal)
        XCTAssertTrue(Edge.trailing.isHorizontal)
        XCTAssertFalse(Edge.top.isHorizontal)
        XCTAssertFalse(Edge.bottom.isHorizontal)
    }
}

