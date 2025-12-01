// AdaptiveHeader.swift
// Responsive navigation header with glass effects

import SwiftUI

// MARK: - Adaptive Header

/// A responsive navigation header that adapts to device size and orientation
/// Features glass morphism styling and smooth scroll-based transitions
public struct AdaptiveHeader<LeadingContent: View, TrailingContent: View>: View {
    
    // MARK: - Properties
    
    private let title: String
    private let subtitle: String?
    private let style: HeaderStyle
    private let leadingContent: LeadingContent
    private let trailingContent: TrailingContent
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var scrollOffset: CGFloat = 0
    
    // MARK: - Initialization
    
    public init(
        title: String,
        subtitle: String? = nil,
        style: HeaderStyle = .large,
        @ViewBuilder leading: () -> LeadingContent = { EmptyView() },
        @ViewBuilder trailing: () -> TrailingContent = { EmptyView() }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.style = style
        self.leadingContent = leading()
        self.trailingContent = trailing()
    }
    
    // MARK: - Body
    
    public var body: some View {
        VStack(spacing: 0) {
            headerContent
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, style.verticalPadding)
                .frame(maxWidth: .infinity)
                .background(headerBackground)
        }
    }
    
    // MARK: - Header Content
    
    @ViewBuilder
    private var headerContent: some View {
        switch style {
        case .large:
            largeHeaderLayout
        case .inline:
            inlineHeaderLayout
        case .compact:
            compactHeaderLayout
        }
    }
    
    private var largeHeaderLayout: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            // Top bar with actions
            HStack {
                leadingContent
                Spacer()
                trailingContent
            }
            
            // Title section
            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(title)
                    .font(TypographyTokens.largeTitle)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.subheadline)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                }
            }
            .padding(.top, SpacingTokens.xs)
        }
    }
    
    private var inlineHeaderLayout: some View {
        HStack(spacing: SpacingTokens.md) {
            leadingContent
            
            VStack(alignment: horizontalSizeClass == .regular ? .center : .leading, spacing: 2) {
                Text(title)
                    .font(TypographyTokens.headline)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.caption1)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, alignment: horizontalSizeClass == .regular ? .center : .leading)
            
            trailingContent
        }
    }
    
    private var compactHeaderLayout: some View {
        HStack(spacing: SpacingTokens.sm) {
            leadingContent
            
            Text(title)
                .font(TypographyTokens.headline)
                .foregroundColor(ColorTokens.textOnGlass)
                .lineLimit(1)
            
            Spacer()
            
            trailingContent
        }
    }
    
    // MARK: - Header Background
    
    private var headerBackground: some View {
        ZStack {
            // Base blur
            Rectangle()
                .fill(.ultraThinMaterial)
            
            // Gradient overlay
            LinearGradient(
                colors: [
                    Color.white.opacity(0.12),
                    Color.white.opacity(0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Bottom border
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(height: 0.5)
            }
        }
    }
}

// MARK: - Header Style

/// Visual style variants for AdaptiveHeader
public enum HeaderStyle {
    case large
    case inline
    case compact
    
    var verticalPadding: CGFloat {
        switch self {
        case .large: return SpacingTokens.md
        case .inline: return SpacingTokens.sm
        case .compact: return SpacingTokens.xs
        }
    }
}

// MARK: - Scrollable Header

/// A header that transforms based on scroll position
public struct ScrollableHeader<Content: View>: View {
    
    private let title: String
    private let content: Content
    
    @State private var scrollOffset: CGFloat = 0
    
    public init(
        title: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.content = content()
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                // Scrollable content
                ScrollView {
                    VStack(spacing: 0) {
                        // Offset tracker
                        GeometryReader { scrollGeometry in
                            Color.clear
                                .preference(
                                    key: ScrollOffsetPreferenceKey.self,
                                    value: scrollGeometry.frame(in: .named("scroll")).minY
                                )
                        }
                        .frame(height: 0)
                        
                        // Large title
                        VStack(alignment: .leading) {
                            Text(title)
                                .font(TypographyTokens.largeTitle)
                                .foregroundColor(ColorTokens.textOnGlass)
                                .opacity(largeTitleOpacity)
                                .scaleEffect(largeTitleScale, anchor: .leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, SpacingTokens.md)
                        .padding(.top, 60)
                        .padding(.bottom, SpacingTokens.md)
                        
                        // Main content
                        content
                    }
                }
                .coordinateSpace(name: "scroll")
                .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                    scrollOffset = value
                }
                
                // Sticky header
                stickyHeader
            }
        }
    }
    
    private var stickyHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(TypographyTokens.headline)
                    .foregroundColor(ColorTokens.textOnGlass)
                    .opacity(inlineHeaderOpacity)
                
                Spacer()
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .background(
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .opacity(headerBackgroundOpacity)
            )
            
            Spacer()
        }
    }
    
    private var largeTitleOpacity: Double {
        let threshold: CGFloat = 30
        return max(0, min(1, 1 + scrollOffset / threshold))
    }
    
    private var largeTitleScale: CGFloat {
        let scale = 1 + (scrollOffset * 0.001)
        return min(1.1, max(0.9, scale))
    }
    
    private var inlineHeaderOpacity: Double {
        let threshold: CGFloat = 50
        return max(0, min(1, -scrollOffset / threshold - 0.5))
    }
    
    private var headerBackgroundOpacity: Double {
        let threshold: CGFloat = 30
        return max(0, min(1, -scrollOffset / threshold))
    }
}

// MARK: - Scroll Offset Preference Key

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Page Header

/// A full-width page header with hero styling
public struct PageHeader: View {
    
    private let title: String
    private let subtitle: String?
    private let backgroundImage: Image?
    
    public init(
        title: String,
        subtitle: String? = nil,
        backgroundImage: Image? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.backgroundImage = backgroundImage
    }
    
    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background
            if let backgroundImage = backgroundImage {
                backgroundImage
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0),
                                Color.black.opacity(0.6)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            } else {
                LinearGradient(
                    colors: [
                        Color(hex: "667eea"),
                        Color(hex: "764ba2")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            
            // Content
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                Text(title)
                    .font(TypographyTokens.largeTitle)
                    .foregroundColor(.white)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.body)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(SpacingTokens.lg)
        }
        .frame(height: 200)
        .clipped()
    }
}

// MARK: - Section Header

/// A section header for grouped content
public struct SectionHeader: View {
    
    private let title: String
    private let action: (() -> Void)?
    private let actionTitle: String?
    
    public init(
        _ title: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }
    
    public var body: some View {
        HStack {
            Text(title)
                .font(TypographyTokens.title3)
                .foregroundColor(ColorTokens.textPrimary)
            
            Spacer()
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(TypographyTokens.subheadline)
                        .foregroundColor(ColorTokens.accentPrimary)
                }
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm)
    }
}

// MARK: - Preview

#if DEBUG
struct AdaptiveHeader_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                AdaptiveHeader(
                    title: "Library",
                    subtitle: "Your collection",
                    style: .large,
                    leading: {
                        GlassIconButton(icon: "line.3.horizontal", style: .secondary) {}
                    },
                    trailing: {
                        GlassIconButton(icon: "magnifyingglass", style: .secondary) {}
                    }
                )
                
                AdaptiveHeader(
                    title: "Now Playing",
                    style: .inline,
                    leading: {
                        GlassIconButton(icon: "chevron.left", style: .secondary, size: 36) {}
                    },
                    trailing: {
                        GlassIconButton(icon: "ellipsis", style: .secondary, size: 36) {}
                    }
                )
                
                Spacer()
            }
        }
    }
}
#endif

