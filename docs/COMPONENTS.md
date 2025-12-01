# ComponentLibrary - Component Documentation

## Overview

ComponentLibrary is a comprehensive Swift UI component library designed for iOS 17+, iPadOS, macOS 14+, and visionOS. It features modern liquid glass morphism effects, adaptive layouts, and production-ready components.

## Table of Contents

1. [Design System](#design-system)
2. [Buttons](#buttons)
3. [Input Fields](#input-fields)
4. [Sliders](#sliders)
5. [Overlays](#overlays)
6. [Navigation](#navigation)
7. [Layout](#layout)
8. [Media](#media)
9. [Feedback](#feedback)

---

## Design System

### Color Tokens

```swift
// Glass Colors
ColorTokens.glassBackground    // Primary glass background
ColorTokens.glassSecondary     // Secondary glass layer
ColorTokens.glassBorder        // Glass border highlight
ColorTokens.glassShadow        // Glass shadow color

// Accent Colors
ColorTokens.accentPrimary      // Primary brand accent (#007AFF)
ColorTokens.accentSecondary    // Secondary accent (#5856D6)
ColorTokens.success            // Success state (#34C759)
ColorTokens.warning            // Warning state (#FF9500)
ColorTokens.error              // Error state (#FF3B30)

// Text Colors
ColorTokens.textPrimary        // Primary text
ColorTokens.textSecondary      // Secondary text
ColorTokens.textOnGlass        // Text on glass surfaces
```

### Spacing Tokens

```swift
SpacingTokens.xxs   // 4pt
SpacingTokens.xs    // 8pt
SpacingTokens.sm    // 12pt
SpacingTokens.md    // 16pt (default)
SpacingTokens.lg    // 24pt
SpacingTokens.xl    // 32pt
SpacingTokens.xxl   // 48pt
SpacingTokens.xxxl  // 64pt
```

### Typography Tokens

```swift
TypographyTokens.largeTitle    // 34pt Bold
TypographyTokens.title1        // 28pt Bold
TypographyTokens.title2        // 22pt Semibold
TypographyTokens.title3        // 20pt Semibold
TypographyTokens.headline      // 17pt Semibold
TypographyTokens.body          // 17pt Regular
TypographyTokens.callout       // 16pt Regular
TypographyTokens.subheadline   // 15pt Regular
TypographyTokens.footnote      // 13pt Regular
TypographyTokens.caption1      // 12pt Regular
TypographyTokens.caption2      // 11pt Regular
```

### Glass Effect

```swift
// Apply glass background to any view
myView.glassBackground(
    intensity: .medium,      // .ultraLight, .light, .medium, .heavy, .ultra
    cornerRadius: 16,
    borderWidth: 1,
    shadowEnabled: true
)

// Use GlassCard for pre-styled containers
GlassCard(intensity: .medium) {
    // Your content
}
```

---

## Buttons

### GlassButton

Primary button with liquid glass effect and haptic feedback.

```swift
GlassButton("Get Started", icon: "arrow.right", style: .primary) {
    // Action
}

// Available styles
GlassButton("Primary", style: .primary) {}
GlassButton("Secondary", style: .secondary) {}
GlassButton("Accent", style: .accent) {}
GlassButton("Destructive", style: .destructive) {}
GlassButton("Ghost", style: .ghost) {}

// Sizes
GlassButton("Small", size: .small) {}
GlassButton("Medium", size: .medium) {}    // Default
GlassButton("Large", size: .large) {}
GlassButton("Extra Large", size: .extraLarge) {}

// Loading state
GlassButton("Loading...", isLoading: true) {}
```

### GlassIconButton

Circular icon-only button.

```swift
GlassIconButton(icon: "plus", style: .primary, size: 44) {
    // Action
}
```

### GlassPillButton

Capsule-shaped button for tags and filters.

```swift
GlassPillButton("Photos", icon: "photo", isSelected: true) {
    // Action
}
```

---

## Input Fields

### GlassTextField

Single-line text input with glass styling.

```swift
@State private var email = ""

GlassTextField(
    text: $email,
    placeholder: "Email address",
    icon: "envelope",
    keyboardType: .emailAddress
)

// Secure field
GlassTextField(
    text: $password,
    placeholder: "Password",
    icon: "lock",
    isSecure: true
)
```

### GlassTextEditor

Multi-line text editor with placeholder support.

```swift
@State private var notes = ""

GlassTextEditor(
    text: $notes,
    placeholder: "Write your notes...",
    minHeight: 100,
    maxHeight: 300
)
```

### GlassSearchField

Animated search input.

```swift
@State private var searchQuery = ""

GlassSearchField(text: $searchQuery, placeholder: "Search...") {
    // On submit
}
```

### GlassCodeEditor

Code editor with line numbers.

```swift
@State private var code = "func hello() {\n    print(\"Hello\")\n}"

GlassCodeEditor(
    code: $code,
    language: "swift",
    showLineNumbers: true
)
```

---

## Sliders

### GlassSlider

Custom slider with haptic feedback.

```swift
@State private var volume: Double = 0.5

GlassSlider(
    value: $volume,
    in: 0...1,
    step: 0.1,
    showValue: true
) { isEditing in
    // Editing changed
}

// Custom style
GlassSlider(value: $volume, style: .large)
GlassSlider(value: $volume, style: .accent)
GlassSlider(value: $volume, style: .success)
```

### GlassRangeSlider

Dual-thumb range selection.

```swift
@State private var minPrice: Double = 20
@State private var maxPrice: Double = 80

GlassRangeSlider(
    lowerValue: $minPrice,
    upperValue: $maxPrice,
    in: 0...100
)
```

### GlassVerticalSlider

Vertical orientation slider.

```swift
GlassVerticalSlider(value: $volume, in: 0...1)
    .frame(height: 200)
```

---

## Overlays

### GlassModal

Centered modal with backdrop blur.

```swift
@State private var showModal = false

Button("Show Modal") {
    showModal = true
}
.glassModal(isPresented: $showModal, title: "Settings") {
    // Modal content
}
```

### GlassAlert

Pre-styled alert dialog.

```swift
GlassAlert(
    isPresented: $showAlert,
    title: "Delete Item?",
    message: "This action cannot be undone.",
    primaryAction: AlertAction(title: "Delete", isDestructive: true) {
        // Delete action
    },
    secondaryAction: AlertAction(title: "Cancel")
)
```

### GlassActionSheet

Bottom action sheet.

```swift
Button("Show Actions") {
    showActionSheet = true
}
.glassActionSheet(isPresented: $showActionSheet, title: "Options") {
    // Action buttons
}
```

### GlassPopover

Floating popover with arrow.

```swift
Button("Info") {
    showPopover = true
}
.glassPopover(isPresented: $showPopover, arrowEdge: .bottom) {
    Text("Additional information")
}
```

### GlassTooltip

Simple tooltip.

```swift
GlassTooltip("Quick tip!", arrowEdge: .bottom)
```

---

## Navigation

### GlassSidebar

Collapsible sidebar navigation.

```swift
@State private var showSidebar = true

GlassSidebar(
    isExpanded: $showSidebar,
    width: 280,
    menu: {
        SidebarHeader(title: "John Doe", subtitle: "Premium")
        
        SidebarSection("Main") {
            SidebarMenuItem("Home", icon: "house.fill", isSelected: true) {}
            SidebarMenuItem("Search", icon: "magnifyingglass") {}
            SidebarMenuItem("Notifications", icon: "bell.fill", badge: 3) {}
        }
    },
    content: {
        // Main content
    }
)
```

### GlassTabBar

Custom tab bar with glass styling.

```swift
@State private var selectedTab = 0

let items = [
    TabBarItem(title: "Home", icon: "house", selectedIcon: "house.fill"),
    TabBarItem(title: "Search", icon: "magnifyingglass"),
    TabBarItem(title: "Profile", icon: "person", selectedIcon: "person.fill")
]

GlassTabBar(
    selectedIndex: $selectedTab,
    items: items,
    style: .floating  // .floating, .attached, .minimal
)
```

### GlassSegmentedControl

Segmented control with animation.

```swift
@State private var selectedSegment = 0

GlassSegmentedControl(
    selectedIndex: $selectedSegment,
    segments: ["Day", "Week", "Month", "Year"]
)
```

### GlassPageControl

Custom page indicator.

```swift
GlassPageControl(currentPage: $currentPage, numberOfPages: 5)
```

---

## Layout

### AdaptiveStack

Stack that adapts between horizontal and vertical.

```swift
AdaptiveStack(spacing: 16) {
    // Content - horizontal on iPad, vertical on iPhone
}
```

### FlexibleGrid

Grid that adjusts columns based on width.

```swift
FlexibleGrid(items: myItems, minItemWidth: 150) { item in
    // Item view
}
```

### ResponsiveContainer

Container with responsive padding and max-width.

```swift
ResponsiveContainer(maxWidth: 1200) {
    // Content
}
```

### AdaptiveSplitView

Master-detail layout.

```swift
AdaptiveSplitView(masterWidth: 320) {
    // Master view
} detail: {
    // Detail view
}
```

### DesktopLayout

Desktop-optimized layout with sidebar and inspector.

```swift
DesktopLayout(
    showSidebar: $showSidebar,
    showInspector: $showInspector
) {
    // Sidebar
} content: {
    // Main content
} inspector: {
    // Inspector panel
}
```

### FloatingPanel

Draggable floating panel.

```swift
@State private var panelPosition = CGPoint(x: 200, y: 200)

FloatingPanel(position: $panelPosition, size: CGSize(width: 300, height: 400)) {
    // Panel content
}
```

---

## Media

### SwipeGallery

Swipeable gallery with indicators.

```swift
SwipeGallery(
    items: myItems,
    axis: .horizontal,  // or .vertical
    spacing: 16,
    showIndicators: true
) { item in
    // Item view
}
```

### GalleryCard

Glass-styled card for gallery items.

```swift
GalleryCard(aspectRatio: 16/9) {
    Image("photo")
        .resizable()
        .aspectRatio(contentMode: .fill)
}
```

### ImageGallery

Full-featured image gallery with zoom.

```swift
let images = [
    GalleryImage(image: Image("photo1"), caption: "Beach sunset"),
    GalleryImage(image: Image("photo2"), caption: "Mountain view")
]

ImageGallery(images: images, showCaptions: true)
```

### Carousel

3D carousel with perspective effect.

```swift
Carousel(items: myItems, itemWidth: 280) { item, isSelected in
    // Item view
}
```

---

## Feedback

### GlassToast

Toast notifications.

```swift
@State private var toasts: [ToastItem] = []

// Add toast
toasts.append(ToastItem(
    type: .success,
    title: "Success!",
    message: "Your changes have been saved.",
    duration: 3.0
))

// Container
myView.toastContainer(toasts: $toasts)
```

### GlassLoadingIndicator

Loading spinner.

```swift
GlassLoadingIndicator(message: "Loading...")
```

### GlassProgressBar

Progress bar.

```swift
GlassProgressBar(progress: 0.65, showLabel: true)
```

### GlassBadge

Notification badge.

```swift
GlassBadge(count: 12, maxCount: 99)
```

---

## Best Practices

1. **Use Design Tokens**: Always use `ColorTokens`, `SpacingTokens`, etc. for consistency.

2. **Adaptive Design**: Use `AdaptiveStack` and `FlexibleGrid` for responsive layouts.

3. **Haptic Feedback**: Components include haptic feedback by default on iOS.

4. **Accessibility**: All components support VoiceOver and Dynamic Type.

5. **Dark Mode**: Components automatically adapt to light/dark mode.

6. **Performance**: Use lazy loading for large lists and galleries.

---

## Requirements

- iOS 17.0+ / macOS 14.0+ / visionOS 1.0+
- Xcode 15.0+
- Swift 5.9+

## License

MIT License

