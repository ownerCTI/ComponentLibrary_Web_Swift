// GlassSidebar.swift
// Collapsible sidebar navigation with glass effect

import SwiftUI

// MARK: - Glass Sidebar

/// A collapsible sidebar with glass morphism styling
/// Adapts to different device sizes and orientations
public struct GlassSidebar<Content: View, MenuContent: View>: View {
    
    // MARK: - Properties
    
    @Binding private var isExpanded: Bool
    private let width: CGFloat
    private let menuContent: MenuContent
    private let content: Content
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var dragOffset: CGFloat = 0
    
    // MARK: - Initialization
    
    public init(
        isExpanded: Binding<Bool>,
        width: CGFloat = 280,
        @ViewBuilder menu: () -> MenuContent,
        @ViewBuilder content: () -> Content
    ) {
        self._isExpanded = isExpanded
        self.width = width
        self.menuContent = menu()
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Main content
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(x: contentOffset)
                
                // Overlay for compact mode
                if horizontalSizeClass == .compact && isExpanded {
                    Color.black
                        .opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(AnimationTokens.smooth) {
                                isExpanded = false
                            }
                        }
                }
                
                // Sidebar
                sidebarContent
                    .frame(width: width)
                    .offset(x: sidebarOffset)
                    .gesture(dragGesture)
            }
        }
    }
    
    // MARK: - Sidebar Content
    
    private var sidebarContent: some View {
        VStack(spacing: 0) {
            menuContent
        }
        .frame(maxHeight: .infinity)
        .background(sidebarBackground)
        .clipShape(
            RoundedCornerSidebar(
                radius: horizontalSizeClass == .compact ? RadiusTokens.xxl : 0,
                corners: [.topRight, .bottomRight]
            )
        )
        .shadow(
            color: Color.black.opacity(0.2),
            radius: 20,
            x: 5,
            y: 0
        )
    }
    
    // MARK: - Sidebar Background
    
    private var sidebarBackground: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.12),
                    Color.white.opacity(0.05)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            
            // Right edge highlight
            HStack {
                Spacer()
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 1)
            }
        }
    }
    
    // MARK: - Offsets
    
    private var sidebarOffset: CGFloat {
        if horizontalSizeClass == .regular {
            return isExpanded ? 0 : -width
        } else {
            let baseOffset = isExpanded ? 0 : -width
            return baseOffset + dragOffset
        }
    }
    
    private var contentOffset: CGFloat {
        if horizontalSizeClass == .regular {
            return isExpanded ? width : 0
        }
        return 0
    }
    
    // MARK: - Drag Gesture
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if isExpanded {
                    dragOffset = min(0, value.translation.width)
                } else {
                    dragOffset = max(0, min(width, value.translation.width))
                }
            }
            .onEnded { value in
                let threshold = width * 0.3
                withAnimation(AnimationTokens.spring) {
                    if isExpanded {
                        if value.translation.width < -threshold {
                            isExpanded = false
                        }
                    } else {
                        if value.translation.width > threshold {
                            isExpanded = true
                        }
                    }
                    dragOffset = 0
                }
            }
    }
}

// MARK: - Rounded Corner Shape for Sidebar

private struct RoundedCornerSidebar: Shape {
    var radius: CGFloat = .infinity
    var topRight: Bool = false
    var bottomRight: Bool = false
    
    init(radius: CGFloat, corners: Set<Corner> = []) {
        self.radius = radius
        self.topRight = corners.contains(.topRight)
        self.bottomRight = corners.contains(.bottomRight)
    }
    
    enum Corner: Hashable {
        case topRight, bottomRight
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let tr = topRight ? radius : 0
        let br = bottomRight ? radius : 0
        
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        if tr > 0 {
            path.addArc(center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr), radius: tr, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        if br > 0 {
            path.addArc(center: CGPoint(x: rect.maxX - br, y: rect.maxY - br), radius: br, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Sidebar Menu Item

/// A navigation item for the sidebar menu
public struct SidebarMenuItem: View {
    
    private let title: String
    private let icon: String
    private let isSelected: Bool
    private let badge: Int?
    private let action: () -> Void
    
    public init(
        _ title: String,
        icon: String,
        isSelected: Bool = false,
        badge: Int? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.badge = badge
        self.action = action
    }
    
    public var body: some View {
        Button(action: {
            triggerHaptic()
            action()
        }) {
            HStack(spacing: SpacingTokens.sm) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .frame(width: 24)
                    .foregroundColor(isSelected ? .white : ColorTokens.textOnGlass.opacity(0.8))
                
                Text(title)
                    .font(TypographyTokens.body)
                    .foregroundColor(isSelected ? .white : ColorTokens.textOnGlass.opacity(0.9))
                
                Spacer()
                
                if let badge = badge, badge > 0 {
                    Text("\(badge)")
                        .font(TypographyTokens.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, SpacingTokens.xs)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(ColorTokens.accentPrimary)
                        )
                }
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .background(
                RoundedRectangle(cornerRadius: RadiusTokens.md)
                    .fill(isSelected ? ColorTokens.accentPrimary : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Sidebar Section

/// A section header for grouping sidebar items
public struct SidebarSection<Content: View>: View {
    
    private let title: String?
    private let content: Content
    
    public init(
        _ title: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.content = content()
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
            if let title = title {
                Text(title.uppercased())
                    .font(TypographyTokens.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.5))
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.top, SpacingTokens.md)
                    .padding(.bottom, SpacingTokens.xxs)
            }
            
            content
        }
    }
}

// MARK: - Sidebar Header

/// A header component for the sidebar with user info or branding
public struct SidebarHeader: View {
    
    private let title: String
    private let subtitle: String?
    private let image: Image?
    
    public init(
        title: String,
        subtitle: String? = nil,
        image: Image? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.image = image
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            if let image = image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(TypographyTokens.headline)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.caption1)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                }
            }
            
            Spacer()
        }
        .padding(SpacingTokens.md)
        .background(
            Rectangle()
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Sidebar Footer

/// A footer component for the sidebar
public struct SidebarFooter<Content: View>: View {
    
    private let content: Content
    
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.white.opacity(0.1))
            
            content
                .padding(SpacingTokens.md)
        }
    }
}

// MARK: - Collapsible Sidebar Item

/// A sidebar item that can expand to show sub-items
public struct CollapsibleSidebarItem<Content: View>: View {
    
    private let title: String
    private let icon: String
    private let content: Content
    
    @State private var isExpanded = false
    
    public init(
        _ title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: {
                withAnimation(AnimationTokens.smooth) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: SpacingTokens.sm) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .frame(width: 24)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.8))
                    
                    Text(title)
                        .font(TypographyTokens.body)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.9))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.5))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            
            // Expandable content
            if isExpanded {
                content
                    .padding(.leading, SpacingTokens.xl)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassSidebar_Previews: PreviewProvider {
    static var previews: some View {
        GlassSidebar(
            isExpanded: .constant(true),
            menu: {
                VStack(spacing: 0) {
                    SidebarHeader(
                        title: "John Doe",
                        subtitle: "Premium Member"
                    )
                    
                    ScrollView {
                        VStack(spacing: 0) {
                            SidebarSection("Main") {
                                SidebarMenuItem("Home", icon: "house.fill", isSelected: true) {}
                                SidebarMenuItem("Search", icon: "magnifyingglass") {}
                                SidebarMenuItem("Notifications", icon: "bell.fill", badge: 3) {}
                            }
                            
                            SidebarSection("Library") {
                                SidebarMenuItem("Favorites", icon: "heart.fill") {}
                                SidebarMenuItem("Downloads", icon: "arrow.down.circle.fill") {}
                                SidebarMenuItem("History", icon: "clock.fill") {}
                            }
                        }
                    }
                    
                    Spacer()
                    
                    SidebarFooter {
                        SidebarMenuItem("Settings", icon: "gearshape.fill") {}
                    }
                }
            },
            content: {
                ZStack {
                    LinearGradient(
                        colors: [Color.indigo, Color.purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    Text("Main Content")
                        .foregroundColor(.white)
                }
            }
        )
    }
}
#endif

