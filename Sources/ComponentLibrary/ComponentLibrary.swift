// ComponentLibrary.swift
// Main entry point for the ComponentLibrary package

import SwiftUI

/// ComponentLibrary provides a comprehensive set of UI components
/// designed for iOS 26+, iPadOS, macOS, and visionOS with modern
/// glass morphism effects and adaptive layouts.
public struct ComponentLibrary {
    public static let version = "1.0.0"
    
    public init() {}
}

// MARK: - Public Exports

// Re-export all public components for easy access
@_exported import struct SwiftUI.Color
@_exported import struct SwiftUI.Font

