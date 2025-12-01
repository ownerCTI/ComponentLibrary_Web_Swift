# Theming

Customize the appearance of ComponentLibrary with themes and design tokens.

## Overview

ComponentLibrary includes a comprehensive theming system that allows you to customize colors, typography, spacing, and more across all components.

## Built-in Themes

The library includes several pre-built themes:

- ``DefaultTheme`` - Standard iOS styling
- ``DarkTheme`` - Optimized for dark mode
- ``LightTheme`` - Optimized for light mode

### Applying a Theme

Use the `.componentTheme()` modifier to apply a theme:

```swift
ContentView()
    .componentTheme(DarkTheme())
```

## Design Tokens

### Color Tokens

Access consistent colors throughout your app:

```swift
// Brand colors
ColorTokens.accentPrimary
ColorTokens.accentSecondary

// Semantic colors
ColorTokens.success
ColorTokens.warning
ColorTokens.error

// Glass colors
ColorTokens.glassBackground
ColorTokens.glassBorder
ColorTokens.textOnGlass
```

### Spacing Tokens

Use consistent spacing based on a 4pt grid:

```swift
SpacingTokens.xxs   // 4pt
SpacingTokens.xs    // 8pt
SpacingTokens.sm    // 12pt
SpacingTokens.md    // 16pt
SpacingTokens.lg    // 24pt
SpacingTokens.xl    // 32pt
SpacingTokens.xxl   // 48pt
```

### Typography Tokens

Consistent typography across components:

```swift
TypographyTokens.largeTitle
TypographyTokens.title1
TypographyTokens.headline
TypographyTokens.body
TypographyTokens.caption1
```

### Radius Tokens

Consistent corner radii:

```swift
RadiusTokens.sm     // 4pt
RadiusTokens.md     // 8pt
RadiusTokens.lg     // 12pt
RadiusTokens.xl     // 16pt
RadiusTokens.xxl    // 20pt
RadiusTokens.pill   // 28pt
```

## Creating Custom Themes

### Using CustomThemeBuilder

The easiest way to create a custom theme:

```swift
let brandTheme = CustomThemeBuilder()
    .primaryColor(Color(hex: "FF6B6B"))
    .secondaryColor(Color(hex: "4ECDC4"))
    .accentColor(Color(hex: "FFE66D"))
    .backgroundColor(Color(hex: "1A1A2E"))
    .glassTint(Color(hex: "FF6B6B"))
    .fontFamily("Avenir Next")
    .cornerRadius(small: 6, medium: 12, large: 20)
    .hapticsEnabled(true)
    .build()
```

### Implementing ComponentTheme Protocol

For full control, implement the ``ComponentTheme`` protocol:

```swift
struct MyBrandTheme: ComponentTheme {
    var primaryColor: Color { Color(hex: "FF6B6B") }
    var secondaryColor: Color { Color(hex: "4ECDC4") }
    // ... implement all required properties
}
```

## Dynamic Theme Switching

Use ``ThemeManager`` for runtime theme changes:

```swift
struct SettingsView: View {
    @StateObject private var themeManager = ThemeManager.shared
    
    var body: some View {
        Toggle("Dark Mode", isOn: Binding(
            get: { themeManager.colorScheme == .dark },
            set: { themeManager.setColorScheme($0 ? .dark : .light) }
        ))
    }
}
```

## Glass Effects

Customize glass intensity on any view:

```swift
myView.glassBackground(
    intensity: .medium,    // .ultraLight, .light, .medium, .heavy, .ultra
    cornerRadius: 20,
    borderWidth: 1,
    shadowEnabled: true
)
```

## Accessibility

Themes automatically adapt for accessibility:

- High contrast mode
- Reduced motion
- Reduced transparency
- Dynamic type

Components respect system accessibility settings automatically.

