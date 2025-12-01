// FlexibleLayout.swift
// Adaptive layout system for iPhone, iPad, Mac, and desktop

import SwiftUI

// MARK: - Adaptive Stack

/// A stack that adapts between horizontal and vertical based on size class
public struct AdaptiveStack<Content: View>: View {
    
    // MARK: - Properties
    
    private let horizontalAlignment: HorizontalAlignment
    private let verticalAlignment: VerticalAlignment
    private let spacing: CGFloat
    private let content: Content
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // MARK: - Initialization
    
    public init(
        horizontalAlignment: HorizontalAlignment = .center,
        verticalAlignment: VerticalAlignment = .center,
        spacing: CGFloat = SpacingTokens.md,
        @ViewBuilder content: () -> Content
    ) {
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.spacing = spacing
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                HStack(alignment: verticalAlignment, spacing: spacing) {
                    content
                }
            } else {
                VStack(alignment: horizontalAlignment, spacing: spacing) {
                    content
                }
            }
        }
    }
}

// MARK: - Flexible Grid

/// An adaptive grid that adjusts columns based on available width
public struct FlexibleGrid<Item: Identifiable, Content: View>: View {
    
    // MARK: - Properties
    
    private let items: [Item]
    private let minItemWidth: CGFloat
    private let spacing: CGFloat
    private let content: (Item) -> Content
    
    // MARK: - Initialization
    
    public init(
        items: [Item],
        minItemWidth: CGFloat = 150,
        spacing: CGFloat = SpacingTokens.md,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.minItemWidth = minItemWidth
        self.spacing = spacing
        self.content = content
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            let columns = calculateColumns(for: geometry.size.width)
            
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns),
                spacing: spacing
            ) {
                ForEach(items) { item in
                    content(item)
                }
            }
        }
    }
    
    private func calculateColumns(for width: CGFloat) -> Int {
        max(1, Int(width / (minItemWidth + spacing)))
    }
}

// MARK: - Responsive Container

/// A container that provides responsive padding and max-width constraints
public struct ResponsiveContainer<Content: View>: View {
    
    // MARK: - Properties
    
    private let maxWidth: CGFloat
    private let content: Content
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // MARK: - Initialization
    
    public init(
        maxWidth: CGFloat = 1200,
        @ViewBuilder content: () -> Content
    ) {
        self.maxWidth = maxWidth
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            ScrollView {
                content
                    .frame(maxWidth: min(geometry.size.width, maxWidth))
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, responsivePadding)
            }
        }
    }
    
    private var responsivePadding: CGFloat {
        horizontalSizeClass == .regular ? SpacingTokens.xl : SpacingTokens.md
    }
}

// MARK: - Split View

/// A responsive split view for master-detail layouts
public struct AdaptiveSplitView<Master: View, Detail: View>: View {
    
    // MARK: - Properties
    
    private let master: Master
    private let detail: Detail
    private let masterWidth: CGFloat
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showMaster = true
    
    // MARK: - Initialization
    
    public init(
        masterWidth: CGFloat = 320,
        @ViewBuilder master: () -> Master,
        @ViewBuilder detail: () -> Detail
    ) {
        self.masterWidth = masterWidth
        self.master = master()
        self.detail = detail()
    }
    
    // MARK: - Body
    
    public var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                regularLayout
            } else {
                compactLayout
            }
        }
    }
    
    private var regularLayout: some View {
        HStack(spacing: 0) {
            master
                .frame(width: masterWidth)
                .background(
                    Rectangle()
                        .fill(.ultraThinMaterial)
                )
            
            Divider()
            
            detail
                .frame(maxWidth: .infinity)
        }
    }
    
    private var compactLayout: some View {
        NavigationStack {
            master
                .navigationDestination(isPresented: .constant(false)) {
                    detail
                }
        }
    }
}

// MARK: - Card Grid

/// A grid of glass cards with consistent styling
public struct CardGrid<Item: Identifiable, Content: View>: View {
    
    // MARK: - Properties
    
    private let items: [Item]
    private let columns: [GridItem]
    private let spacing: CGFloat
    private let content: (Item) -> Content
    
    // MARK: - Initialization
    
    public init(
        items: [Item],
        columns: Int = 2,
        spacing: CGFloat = SpacingTokens.md,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns)
        self.spacing = spacing
        self.content = content
    }
    
    // MARK: - Body
    
    public var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(items) { item in
                GlassCard {
                    content(item)
                }
            }
        }
    }
}

// MARK: - Masonry Layout

/// A Pinterest-style masonry layout
public struct MasonryLayout<Item: Identifiable, Content: View>: View {
    
    // MARK: - Properties
    
    private let items: [Item]
    private let columns: Int
    private let spacing: CGFloat
    private let content: (Item) -> Content
    
    // MARK: - Initialization
    
    public init(
        items: [Item],
        columns: Int = 2,
        spacing: CGFloat = SpacingTokens.md,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.columns = columns
        self.spacing = spacing
        self.content = content
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            ForEach(0..<columns, id: \.self) { column in
                LazyVStack(spacing: spacing) {
                    ForEach(itemsForColumn(column)) { item in
                        content(item)
                    }
                }
            }
        }
    }
    
    private func itemsForColumn(_ column: Int) -> [Item] {
        items.enumerated()
            .filter { $0.offset % columns == column }
            .map { $0.element }
    }
}

// MARK: - Desktop Layout

/// A desktop-optimized layout with sidebar and content areas
public struct DesktopLayout<Sidebar: View, Content: View, Inspector: View>: View {
    
    // MARK: - Properties
    
    @Binding private var showSidebar: Bool
    @Binding private var showInspector: Bool
    private let sidebarWidth: CGFloat
    private let inspectorWidth: CGFloat
    private let sidebar: Sidebar
    private let content: Content
    private let inspector: Inspector
    
    // MARK: - Initialization
    
    public init(
        showSidebar: Binding<Bool>,
        showInspector: Binding<Bool>,
        sidebarWidth: CGFloat = 250,
        inspectorWidth: CGFloat = 300,
        @ViewBuilder sidebar: () -> Sidebar,
        @ViewBuilder content: () -> Content,
        @ViewBuilder inspector: () -> Inspector
    ) {
        self._showSidebar = showSidebar
        self._showInspector = showInspector
        self.sidebarWidth = sidebarWidth
        self.inspectorWidth = inspectorWidth
        self.sidebar = sidebar()
        self.content = content()
        self.inspector = inspector()
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: 0) {
            // Sidebar
            if showSidebar {
                sidebar
                    .frame(width: sidebarWidth)
                    .background(
                        Rectangle()
                            .fill(.ultraThinMaterial)
                    )
                    .transition(.move(edge: .leading))
                
                Divider()
            }
            
            // Main content
            content
                .frame(maxWidth: .infinity)
            
            // Inspector
            if showInspector {
                Divider()
                
                inspector
                    .frame(width: inspectorWidth)
                    .background(
                        Rectangle()
                            .fill(.ultraThinMaterial)
                    )
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(AnimationTokens.smooth, value: showSidebar)
        .animation(AnimationTokens.smooth, value: showInspector)
    }
}

// MARK: - Floating Panel

/// A floating panel that can be positioned anywhere
public struct FloatingPanel<Content: View>: View {
    
    // MARK: - Properties
    
    @Binding private var position: CGPoint
    private let size: CGSize
    private let content: Content
    
    @GestureState private var dragOffset: CGSize = .zero
    
    // MARK: - Initialization
    
    public init(
        position: Binding<CGPoint>,
        size: CGSize = CGSize(width: 300, height: 400),
        @ViewBuilder content: () -> Content
    ) {
        self._position = position
        self.size = size
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        content
            .frame(width: size.width, height: size.height)
            .background(panelBackground)
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.xl))
            .overlay(
                RoundedRectangle(cornerRadius: RadiusTokens.xl)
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
            .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
            .position(
                x: position.x + dragOffset.width,
                y: position.y + dragOffset.height
            )
            .gesture(dragGesture)
    }
    
    private var panelBackground: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.12),
                    Color.white.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var dragGesture: some Gesture {
        DragGesture()
            .updating($dragOffset) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                position.x += value.translation.width
                position.y += value.translation.height
            }
    }
}

// MARK: - Aspect Ratio Container

/// A container that maintains aspect ratio while filling available space
public struct AspectRatioContainer<Content: View>: View {
    
    private let aspectRatio: CGFloat
    private let content: Content
    
    public init(
        aspectRatio: CGFloat = 16/9,
        @ViewBuilder content: () -> Content
    ) {
        self.aspectRatio = aspectRatio
        self.content = content()
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = width / aspectRatio
            
            content
                .frame(width: width, height: min(height, geometry.size.height))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Safe Area Reader

/// Provides safe area insets to child views
public struct SafeAreaReader<Content: View>: View {
    
    private let content: (EdgeInsets) -> Content
    
    public init(@ViewBuilder content: @escaping (EdgeInsets) -> Content) {
        self.content = content
    }
    
    public var body: some View {
        GeometryReader { geometry in
            content(geometry.safeAreaInsets)
        }
    }
}

// MARK: - Preview

#if DEBUG
struct FlexibleLayout_Previews: PreviewProvider {
    struct PreviewItem: Identifiable {
        let id = UUID()
        let title: String
        let color: Color
    }
    
    static let items = [
        PreviewItem(title: "Item 1", color: .red),
        PreviewItem(title: "Item 2", color: .blue),
        PreviewItem(title: "Item 3", color: .green),
        PreviewItem(title: "Item 4", color: .orange),
        PreviewItem(title: "Item 5", color: .purple),
        PreviewItem(title: "Item 6", color: .pink)
    ]
    
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ResponsiveContainer {
                VStack(spacing: 20) {
                    Text("Flexible Grid")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    FlexibleGrid(items: items, minItemWidth: 120) { item in
                        GlassCard {
                            VStack {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 40, height: 40)
                                Text(item.title)
                                    .foregroundColor(.white)
                            }
                            .frame(height: 100)
                        }
                    }
                }
            }
        }
    }
}
#endif

