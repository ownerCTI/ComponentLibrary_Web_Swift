// GlassPopover.swift
// Floating popover with glass effect and arrow

import SwiftUI

// MARK: - Glass Popover

/// A floating popover with glass morphism effect and directional arrow
public struct GlassPopover<Content: View>: View {
    
    // MARK: - Properties
    
    @Binding private var isPresented: Bool
    private let arrowEdge: Edge
    private let content: Content
    
    @State private var contentSize: CGSize = .zero
    
    // MARK: - Initialization
    
    public init(
        isPresented: Binding<Bool>,
        arrowEdge: Edge = .top,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.arrowEdge = arrowEdge
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack {
            if isPresented {
                popoverContent
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.9).combined(with: .opacity),
                            removal: .scale(scale: 0.95).combined(with: .opacity)
                        )
                    )
            }
        }
        .animation(AnimationTokens.spring, value: isPresented)
    }
    
    // MARK: - Popover Content
    
    private var popoverContent: some View {
        VStack(spacing: 0) {
            if arrowEdge == .bottom {
                arrow
            }
            
            HStack(spacing: 0) {
                if arrowEdge == .trailing {
                    arrow
                }
                
                content
                    .padding(SpacingTokens.md)
                    .background(
                        GeometryReader { geometry in
                            Color.clear
                                .onAppear {
                                    contentSize = geometry.size
                                }
                        }
                    )
                    .background(glassBackground)
                    .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
                    .overlay(
                        RoundedRectangle(cornerRadius: RadiusTokens.lg)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: Color.black.opacity(0.2),
                        radius: 20,
                        x: 0,
                        y: 10
                    )
                
                if arrowEdge == .leading {
                    arrow
                }
            }
            
            if arrowEdge == .top {
                arrow
            }
        }
    }
    
    // MARK: - Arrow
    
    private var arrow: some View {
        PopoverArrow(edge: arrowEdge)
            .fill(.ultraThinMaterial)
            .overlay(
                PopoverArrow(edge: arrowEdge)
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
            )
            .frame(
                width: arrowEdge.isHorizontal ? 10 : 20,
                height: arrowEdge.isHorizontal ? 20 : 10
            )
    }
    
    // MARK: - Glass Background
    
    private var glassBackground: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.15),
                    Color.white.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Popover Arrow Shape

private struct PopoverArrow: Shape {
    let edge: Edge
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        switch edge {
        case .top:
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        case .bottom:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        case .leading:
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        case .trailing:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        }
        
        path.closeSubpath()
        return path
    }
}

// MARK: - Edge Extension

extension Edge {
    var isHorizontal: Bool {
        self == .leading || self == .trailing
    }
}

// MARK: - Popover Modifier

/// View modifier for presenting a glass popover
public struct GlassPopoverModifier<PopoverContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let arrowEdge: Edge
    let popoverContent: PopoverContent
    
    public func body(content: Content) -> some View {
        content
            .overlay(alignment: alignment) {
                GlassPopover(
                    isPresented: $isPresented,
                    arrowEdge: arrowEdge
                ) {
                    popoverContent
                }
                .offset(offset)
            }
    }
    
    private var alignment: Alignment {
        switch arrowEdge {
        case .top: return .bottom
        case .bottom: return .top
        case .leading: return .trailing
        case .trailing: return .leading
        }
    }
    
    private var offset: CGSize {
        switch arrowEdge {
        case .top: return CGSize(width: 0, height: 8)
        case .bottom: return CGSize(width: 0, height: -8)
        case .leading: return CGSize(width: 8, height: 0)
        case .trailing: return CGSize(width: -8, height: 0)
        }
    }
}

extension View {
    /// Presents a glass popover attached to this view
    public func glassPopover<Content: View>(
        isPresented: Binding<Bool>,
        arrowEdge: Edge = .top,
        @ViewBuilder content: () -> Content
    ) -> some View {
        modifier(GlassPopoverModifier(
            isPresented: isPresented,
            arrowEdge: arrowEdge,
            popoverContent: content()
        ))
    }
}

// MARK: - Tooltip

/// A simple tooltip with glass styling
public struct GlassTooltip: View {
    
    private let text: String
    private let arrowEdge: Edge
    
    public init(_ text: String, arrowEdge: Edge = .bottom) {
        self.text = text
        self.arrowEdge = arrowEdge
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            if arrowEdge == .bottom {
                arrow
            }
            
            Text(text)
                .font(TypographyTokens.caption1)
                .foregroundColor(ColorTokens.textOnGlass)
                .padding(.horizontal, SpacingTokens.sm)
                .padding(.vertical, SpacingTokens.xs)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule()
                                .fill(Color.black.opacity(0.5))
                        )
                )
            
            if arrowEdge == .top {
                arrow
            }
        }
    }
    
    private var arrow: some View {
        PopoverArrow(edge: arrowEdge)
            .fill(Color.black.opacity(0.5))
            .frame(width: 12, height: 6)
    }
}

// MARK: - Context Menu

/// A glass-styled context menu
public struct GlassContextMenu<Content: View>: View {
    
    @Binding private var isPresented: Bool
    private let content: Content
    
    public init(
        isPresented: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.content = content()
    }
    
    public var body: some View {
        if isPresented {
            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .padding(.vertical, SpacingTokens.xs)
            .background(
                RoundedRectangle(cornerRadius: RadiusTokens.lg)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: RadiusTokens.lg)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.12),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: RadiusTokens.lg)
                            .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5)
                    )
            )
            .shadow(color: Color.black.opacity(0.25), radius: 20, x: 0, y: 10)
            .transition(.scale(scale: 0.9).combined(with: .opacity))
        }
    }
}

/// A menu item for GlassContextMenu
public struct GlassMenuItem: View {
    
    private let title: String
    private let icon: String?
    private let role: MenuItemRole
    private let action: () -> Void
    
    public init(
        _ title: String,
        icon: String? = nil,
        role: MenuItemRole = .default,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.role = role
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: SpacingTokens.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.body)
                        .frame(width: 20)
                }
                
                Text(title)
                    .font(TypographyTokens.body)
                
                Spacer()
            }
            .foregroundColor(role.foregroundColor)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(MenuItemButtonStyle())
    }
}

/// Role for menu items
public enum MenuItemRole {
    case `default`
    case destructive
    
    var foregroundColor: Color {
        switch self {
        case .default: return ColorTokens.textOnGlass
        case .destructive: return ColorTokens.error
        }
    }
}

/// Button style for menu items
private struct MenuItemButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                configuration.isPressed
                    ? Color.white.opacity(0.1)
                    : Color.clear
            )
    }
}

/// Divider for menu items
public struct GlassMenuDivider: View {
    public init() {}
    
    public var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.15))
            .frame(height: 0.5)
            .padding(.vertical, SpacingTokens.xxs)
    }
}

// MARK: - Preview

#if DEBUG
struct GlassPopover_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 60) {
                GlassPopover(isPresented: .constant(true), arrowEdge: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Popover Title")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("This is a glass popover with content.")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                GlassTooltip("Quick tip!", arrowEdge: .bottom)
                
                GlassContextMenu(isPresented: .constant(true)) {
                    GlassMenuItem("Edit", icon: "pencil") {}
                    GlassMenuItem("Share", icon: "square.and.arrow.up") {}
                    GlassMenuDivider()
                    GlassMenuItem("Delete", icon: "trash", role: .destructive) {}
                }
                .frame(width: 200)
            }
        }
    }
}
#endif

