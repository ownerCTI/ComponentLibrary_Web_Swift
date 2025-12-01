// TabBar.swift
// Custom tab bar with glass effects

import SwiftUI

// MARK: - Glass Tab Bar

/// A custom tab bar with glass morphism styling
public struct GlassTabBar: View {
    
    // MARK: - Properties
    
    @Binding private var selectedIndex: Int
    private let items: [TabBarItem]
    private let style: TabBarStyle
    
    // MARK: - Initialization
    
    public init(
        selectedIndex: Binding<Int>,
        items: [TabBarItem],
        style: TabBarStyle = .floating
    ) {
        self._selectedIndex = selectedIndex
        self.items = items
        self.style = style
    }
    
    // MARK: - Body
    
    public var body: some View {
        Group {
            switch style {
            case .floating:
                floatingTabBar
            case .attached:
                attachedTabBar
            case .minimal:
                minimalTabBar
            }
        }
    }
    
    // MARK: - Floating Tab Bar
    
    private var floatingTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                tabButton(item: item, index: index)
            }
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xs)
        .background(floatingBackground)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.bottom, SpacingTokens.md)
    }
    
    private var floatingBackground: some View {
        ZStack {
            Capsule()
                .fill(.ultraThinMaterial)
            
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.15),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            Capsule()
                .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
        }
    }
    
    // MARK: - Attached Tab Bar
    
    private var attachedTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                tabButton(item: item, index: index)
            }
        }
        .padding(.top, SpacingTokens.sm)
        .padding(.bottom, SpacingTokens.md)
        .background(attachedBackground)
    }
    
    private var attachedBackground: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.1),
                    Color.white.opacity(0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
            VStack {
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(height: 0.5)
                Spacer()
            }
        }
    }
    
    // MARK: - Minimal Tab Bar
    
    private var minimalTabBar: some View {
        HStack(spacing: SpacingTokens.xl) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                minimalTabButton(item: item, index: index)
            }
        }
        .padding(.vertical, SpacingTokens.sm)
    }
    
    // MARK: - Tab Button
    
    private func tabButton(item: TabBarItem, index: Int) -> some View {
        let isSelected = selectedIndex == index
        
        return Button(action: {
            selectTab(index)
        }) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(ColorTokens.accentPrimary.opacity(0.2))
                            .frame(width: 48, height: 48)
                    }
                    
                    Image(systemName: isSelected ? item.selectedIcon : item.icon)
                        .font(.system(size: 20))
                        .foregroundColor(isSelected ? ColorTokens.accentPrimary : ColorTokens.textOnGlass.opacity(0.6))
                }
                .frame(width: 48, height: 48)
                
                Text(item.title)
                    .font(TypographyTokens.caption2)
                    .foregroundColor(isSelected ? ColorTokens.accentPrimary : ColorTokens.textOnGlass.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func minimalTabButton(item: TabBarItem, index: Int) -> some View {
        let isSelected = selectedIndex == index
        
        return Button(action: {
            selectTab(index)
        }) {
            VStack(spacing: 4) {
                Image(systemName: isSelected ? item.selectedIcon : item.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? ColorTokens.accentPrimary : ColorTokens.textOnGlass.opacity(0.5))
                
                Circle()
                    .fill(isSelected ? ColorTokens.accentPrimary : Color.clear)
                    .frame(width: 4, height: 4)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Actions
    
    private func selectTab(_ index: Int) {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        
        withAnimation(AnimationTokens.spring) {
            selectedIndex = index
        }
    }
}

// MARK: - Tab Bar Item

/// Model for tab bar items
public struct TabBarItem: Identifiable {
    public let id = UUID()
    public let title: String
    public let icon: String
    public let selectedIcon: String
    public let badge: Int?
    
    public init(
        title: String,
        icon: String,
        selectedIcon: String? = nil,
        badge: Int? = nil
    ) {
        self.title = title
        self.icon = icon
        self.selectedIcon = selectedIcon ?? icon
        self.badge = badge
    }
}

// MARK: - Tab Bar Style

/// Visual style for the tab bar
public enum TabBarStyle {
    case floating
    case attached
    case minimal
}

// MARK: - Segmented Control

/// A glass-styled segmented control
public struct GlassSegmentedControl: View {
    
    // MARK: - Properties
    
    @Binding private var selectedIndex: Int
    private let segments: [String]
    
    @Namespace private var animation
    
    // MARK: - Initialization
    
    public init(
        selectedIndex: Binding<Int>,
        segments: [String]
    ) {
        self._selectedIndex = selectedIndex
        self.segments = segments
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                segmentButton(segment: segment, index: index)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.md)
                        .fill(Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.md)
                        .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
                )
        )
    }
    
    private func segmentButton(segment: String, index: Int) -> some View {
        let isSelected = selectedIndex == index
        
        return Button(action: {
            selectSegment(index)
        }) {
            Text(segment)
                .font(TypographyTokens.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : ColorTokens.textOnGlass.opacity(0.7))
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.xs)
                .frame(maxWidth: .infinity)
                .background(
                    ZStack {
                        if isSelected {
                            RoundedRectangle(cornerRadius: RadiusTokens.sm)
                                .fill(ColorTokens.accentPrimary)
                                .matchedGeometryEffect(id: "segment", in: animation)
                        }
                    }
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func selectSegment(_ index: Int) {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        
        withAnimation(AnimationTokens.spring) {
            selectedIndex = index
        }
    }
}

// MARK: - Page Control

/// A custom page control with glass styling
public struct GlassPageControl: View {
    
    @Binding private var currentPage: Int
    private let numberOfPages: Int
    
    public init(
        currentPage: Binding<Int>,
        numberOfPages: Int
    ) {
        self._currentPage = currentPage
        self.numberOfPages = numberOfPages
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            ForEach(0..<numberOfPages, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? Color.white : Color.white.opacity(0.4))
                    .frame(
                        width: index == currentPage ? 20 : 6,
                        height: 6
                    )
                    .animation(AnimationTokens.spring, value: currentPage)
                    .onTapGesture {
                        currentPage = index
                    }
            }
        }
        .padding(SpacingTokens.xs)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.3))
        )
    }
}

// MARK: - Preview

#if DEBUG
struct TabBar_Previews: PreviewProvider {
    static let items = [
        TabBarItem(title: "Home", icon: "house", selectedIcon: "house.fill"),
        TabBarItem(title: "Search", icon: "magnifyingglass"),
        TabBarItem(title: "Library", icon: "square.stack", selectedIcon: "square.stack.fill"),
        TabBarItem(title: "Profile", icon: "person", selectedIcon: "person.fill")
    ]
    
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                GlassSegmentedControl(
                    selectedIndex: .constant(0),
                    segments: ["Day", "Week", "Month", "Year"]
                )
                .padding()
                
                Spacer()
                
                GlassPageControl(currentPage: .constant(2), numberOfPages: 5)
                
                Spacer()
                
                GlassTabBar(
                    selectedIndex: .constant(0),
                    items: items,
                    style: .floating
                )
            }
        }
    }
}
#endif

