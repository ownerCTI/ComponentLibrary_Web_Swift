# ComponentLibrary 2025-12-01 

A comprehensive Swift UI Component Library designed for iOS 26+, iPadOS, macOS, and visionOS. Features modern liquid glass effects, adaptive layouts, and production-ready components.

## Features

- 🪟 **Glass Effects** - iOS 26+ liquid glass morphism with depth and blur
- 🎛️ **Adaptive Components** - Responsive design for iPhone, iPad, Mac, and Vision Pro
- 🎨 **Design System** - Consistent theming with CSS variables and Swift tokens
- ⚡ **Performance** - Optimized animations and lazy loading
- ♿ **Accessibility** - Full VoiceOver and Dynamic Type support

## Components

### Buttons
- `GlassButton` - Liquid glass effect button with haptic feedback
- `PrimaryButton` - Bold action button with gradient
- `SecondaryButton` - Subtle outlined button
- `IconButton` - Circular icon-only button

### Layout
- `AdaptiveHeader` - Responsive navigation header
- `GlassSidebar` - Collapsible sidebar with glass effect
- `FlexibleGrid` - Adaptive grid layout system

### Input
- `GlassSlider` - Custom slider with glass track
- `RichTextEditor` - Full-featured text editor
- `SearchField` - Animated search input

### Overlays
- `GlassPopover` - Floating popover with arrow
- `GlassModal` - Centered modal with backdrop blur
- `ActionSheet` - Bottom action sheet

### Media
- `SwipeGallery` - Horizontal/vertical swipeable gallery
- `MediaCard` - Glass-styled media container

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/ComponentLibrary.git", from: "1.0.0")
]
```

Or in Xcode: File → Add Package Dependencies → Enter repository URL

## Usage

```swift
import ComponentLibrary

struct ContentView: View {
    var body: some View {
        VStack {
            GlassButton("Get Started") {
                // Action
            }
            
            GlassSlider(value: $progress)
            
            SwipeGallery(items: images, axis: .horizontal)
        }
        .glassBackground()
    }
}
```

## Requirements

- iOS 17.0+ / macOS 14.0+ / visionOS 1.0+
- Xcode 15.0+
- Swift 5.9+

## License

MIT License - see LICENSE file for details.

