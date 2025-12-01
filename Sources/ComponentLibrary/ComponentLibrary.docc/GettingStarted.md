# Getting Started

Learn how to integrate ComponentLibrary into your SwiftUI project.

## Overview

ComponentLibrary is a Swift Package that provides a comprehensive set of UI components with glass morphism effects. This guide will help you get started quickly.

## Installation

### Swift Package Manager

Add ComponentLibrary to your project using Swift Package Manager:

1. In Xcode, go to **File → Add Package Dependencies**
2. Enter the repository URL: `https://github.com/ownerCTI/ComponentLibrary_Web_Swift.git`
3. Select the version you want to use
4. Click **Add Package**

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/ownerCTI/ComponentLibrary_Web_Swift.git", from: "1.0.0")
]
```

## Basic Usage

Import the library and start using components:

```swift
import SwiftUI
import ComponentLibrary

struct ContentView: View {
    @State private var searchText = ""
    @State private var sliderValue = 0.5
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [.indigo, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Search field
                GlassSearchField(text: $searchText)
                
                // Glass button
                GlassButton("Get Started", icon: "arrow.right") {
                    // Action
                }
                
                // Slider
                GlassSlider(value: $sliderValue)
            }
            .padding()
        }
    }
}
```

## Applying a Theme

Use the theming system to customize the look and feel:

```swift
import ComponentLibrary

struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .componentTheme(DarkTheme())
        }
    }
}
```

## Creating a Custom Theme

Build your own theme with the theme builder:

```swift
let myTheme = CustomThemeBuilder()
    .primaryColor(Color.blue)
    .accentColor(Color.orange)
    .glassTint(Color.cyan)
    .cornerRadius(small: 8, medium: 16, large: 24)
    .build()
```

## Next Steps

- Explore the component catalog in ``ComponentShowcase``
- Learn about theming in <doc:Theming>
- Check out individual component documentation

