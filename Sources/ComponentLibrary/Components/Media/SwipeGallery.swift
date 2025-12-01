// SwipeGallery.swift
// Horizontal and vertical swipeable gallery with glass effects

import SwiftUI

// MARK: - Swipe Gallery

/// A swipeable gallery supporting horizontal and vertical scrolling
public struct SwipeGallery<Item: Identifiable, Content: View>: View {
    
    // MARK: - Properties
    
    private let items: [Item]
    private let axis: Axis
    private let spacing: CGFloat
    private let showIndicators: Bool
    private let content: (Item) -> Content
    
    @State private var currentIndex: Int = 0
    @State private var dragOffset: CGFloat = 0
    @GestureState private var isDragging = false
    
    // MARK: - Initialization
    
    public init(
        items: [Item],
        axis: Axis = .horizontal,
        spacing: CGFloat = SpacingTokens.md,
        showIndicators: Bool = true,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.axis = axis
        self.spacing = spacing
        self.showIndicators = showIndicators
        self.content = content
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            let size = axis == .horizontal ? geometry.size.width : geometry.size.height
            
            ZStack(alignment: indicatorAlignment) {
                // Gallery content
                galleryStack(size: size)
                    .gesture(dragGesture(size: size))
                
                // Page indicators
                if showIndicators && items.count > 1 {
                    pageIndicators
                        .padding(SpacingTokens.md)
                }
            }
        }
    }
    
    // MARK: - Gallery Stack
    
    @ViewBuilder
    private func galleryStack(size: CGFloat) -> some View {
        let offset = -CGFloat(currentIndex) * (size + spacing) + dragOffset
        
        if axis == .horizontal {
            HStack(spacing: spacing) {
                ForEach(items) { item in
                    content(item)
                        .frame(width: size)
                }
            }
            .offset(x: offset)
        } else {
            VStack(spacing: spacing) {
                ForEach(items) { item in
                    content(item)
                        .frame(height: size)
                }
            }
            .offset(y: offset)
        }
    }
    
    // MARK: - Drag Gesture
    
    private func dragGesture(size: CGFloat) -> some Gesture {
        DragGesture()
            .updating($isDragging) { _, state, _ in
                state = true
            }
            .onChanged { value in
                let translation = axis == .horizontal
                    ? value.translation.width
                    : value.translation.height
                dragOffset = translation
            }
            .onEnded { value in
                let translation = axis == .horizontal
                    ? value.translation.width
                    : value.translation.height
                let velocity = axis == .horizontal
                    ? value.predictedEndTranslation.width
                    : value.predictedEndTranslation.height
                
                let threshold = size * 0.25
                var newIndex = currentIndex
                
                if translation < -threshold || velocity < -size {
                    newIndex = min(currentIndex + 1, items.count - 1)
                } else if translation > threshold || velocity > size {
                    newIndex = max(currentIndex - 1, 0)
                }
                
                withAnimation(AnimationTokens.spring) {
                    currentIndex = newIndex
                    dragOffset = 0
                }
                
                triggerHaptic()
            }
    }
    
    // MARK: - Page Indicators
    
    private var pageIndicators: some View {
        Group {
            if axis == .horizontal {
                HStack(spacing: SpacingTokens.xs) {
                    indicatorDots
                }
            } else {
                VStack(spacing: SpacingTokens.xs) {
                    indicatorDots
                }
            }
        }
        .padding(SpacingTokens.xs)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(Color.black.opacity(0.2))
                )
        )
    }
    
    private var indicatorDots: some View {
        ForEach(0..<items.count, id: \.self) { index in
            Circle()
                .fill(index == currentIndex ? Color.white : Color.white.opacity(0.4))
                .frame(width: 6, height: 6)
                .scaleEffect(index == currentIndex ? 1.2 : 1.0)
                .animation(AnimationTokens.quick, value: currentIndex)
        }
    }
    
    private var indicatorAlignment: Alignment {
        axis == .horizontal ? .bottom : .trailing
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Gallery Card

/// A glass-styled card for gallery items
public struct GalleryCard<Content: View>: View {
    
    private let content: Content
    private let aspectRatio: CGFloat?
    
    public init(
        aspectRatio: CGFloat? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.aspectRatio = aspectRatio
        self.content = content()
    }
    
    public var body: some View {
        content
            .aspectRatio(aspectRatio, contentMode: .fill)
            .clipped()
            .background(
                RoundedRectangle(cornerRadius: RadiusTokens.xl)
                    .fill(.ultraThinMaterial)
            )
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
            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Image Gallery

/// A specialized gallery for images with zoom capability
public struct ImageGallery: View {
    
    // MARK: - Properties
    
    private let images: [GalleryImage]
    private let showCaptions: Bool
    
    @State private var currentIndex: Int = 0
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @GestureState private var gestureScale: CGFloat = 1.0
    
    // MARK: - Initialization
    
    public init(
        images: [GalleryImage],
        showCaptions: Bool = true
    ) {
        self.images = images
        self.showCaptions = showCaptions
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Image
                TabView(selection: $currentIndex) {
                    ForEach(0..<images.count, id: \.self) { index in
                        ZoomableImage(image: images[index].image)
                            .tag(index)
                    }
                }
                #if os(iOS)
                .tabViewStyle(.page(indexDisplayMode: .never))
                #endif
                
                // Caption and indicators
                VStack(spacing: SpacingTokens.sm) {
                    if showCaptions, let caption = images[safe: currentIndex]?.caption {
                        Text(caption)
                            .font(TypographyTokens.subheadline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, SpacingTokens.lg)
                    }
                    
                    // Page indicators
                    HStack(spacing: SpacingTokens.xs) {
                        ForEach(0..<images.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentIndex ? Color.white : Color.white.opacity(0.4))
                                .frame(width: 6, height: 6)
                        }
                    }
                    .padding(SpacingTokens.xs)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.3))
                    )
                }
                .padding(.bottom, SpacingTokens.lg)
            }
        }
        .background(Color.black)
    }
}

// MARK: - Gallery Image Model

public struct GalleryImage: Identifiable {
    public let id = UUID()
    public let image: Image
    public let caption: String?
    
    public init(image: Image, caption: String? = nil) {
        self.image = image
        self.caption = caption
    }
}

// MARK: - Zoomable Image

/// An image view with pinch-to-zoom capability
public struct ZoomableImage: View {
    
    let image: Image
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    public init(image: Image) {
        self.image = image
    }
    
    public var body: some View {
        image
            .resizable()
            .aspectRatio(contentMode: .fit)
            .scaleEffect(scale)
            .offset(offset)
            .gesture(magnificationGesture)
            .gesture(dragGesture)
            .onTapGesture(count: 2) {
                withAnimation(AnimationTokens.spring) {
                    if scale > 1 {
                        scale = 1
                        offset = .zero
                    } else {
                        scale = 2
                    }
                    lastScale = scale
                    lastOffset = offset
                }
            }
    }
    
    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                let newScale = lastScale * value
                scale = min(max(newScale, 1), 4)
            }
            .onEnded { _ in
                lastScale = scale
                if scale <= 1 {
                    withAnimation(AnimationTokens.spring) {
                        offset = .zero
                        lastOffset = .zero
                    }
                }
            }
    }
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if scale > 1 {
                    offset = CGSize(
                        width: lastOffset.width + value.translation.width,
                        height: lastOffset.height + value.translation.height
                    )
                }
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }
}

// MARK: - Carousel

/// A 3D carousel with perspective effect
public struct Carousel<Item: Identifiable, Content: View>: View {
    
    // MARK: - Properties
    
    private let items: [Item]
    private let itemWidth: CGFloat
    private let content: (Item, Bool) -> Content
    
    @State private var currentIndex: Int = 0
    @State private var dragOffset: CGFloat = 0
    
    // MARK: - Initialization
    
    public init(
        items: [Item],
        itemWidth: CGFloat = 280,
        @ViewBuilder content: @escaping (Item, Bool) -> Content
    ) {
        self.items = items
        self.itemWidth = itemWidth
        self.content = content
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            
            ZStack {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    let offset = offsetFor(index: index, centerX: centerX)
                    let scale = scaleFor(offset: offset, centerX: centerX)
                    let zIndex = zIndexFor(offset: offset, centerX: centerX)
                    
                    content(item, index == currentIndex)
                        .frame(width: itemWidth)
                        .scaleEffect(scale)
                        .offset(x: offset)
                        .zIndex(zIndex)
                        .opacity(opacityFor(offset: offset, centerX: centerX))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation.width
                    }
                    .onEnded { value in
                        let threshold = itemWidth * 0.3
                        var newIndex = currentIndex
                        
                        if value.translation.width < -threshold {
                            newIndex = min(currentIndex + 1, items.count - 1)
                        } else if value.translation.width > threshold {
                            newIndex = max(currentIndex - 1, 0)
                        }
                        
                        withAnimation(AnimationTokens.spring) {
                            currentIndex = newIndex
                            dragOffset = 0
                        }
                    }
            )
        }
    }
    
    // MARK: - Calculations
    
    private func offsetFor(index: Int, centerX: CGFloat) -> CGFloat {
        let baseOffset = CGFloat(index - currentIndex) * (itemWidth + SpacingTokens.md)
        return baseOffset + dragOffset
    }
    
    private func scaleFor(offset: CGFloat, centerX: CGFloat) -> CGFloat {
        let distance = abs(offset)
        let maxDistance = centerX
        let scale = 1 - (distance / maxDistance) * 0.3
        return max(0.7, min(1, scale))
    }
    
    private func zIndexFor(offset: CGFloat, centerX: CGFloat) -> Double {
        let distance = abs(offset)
        return Double(1000 - distance)
    }
    
    private func opacityFor(offset: CGFloat, centerX: CGFloat) -> Double {
        let distance = abs(offset)
        let maxDistance = centerX * 1.5
        return max(0.3, 1 - (distance / maxDistance))
    }
}

// MARK: - Array Extension

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Preview

#if DEBUG
struct SwipeGallery_Previews: PreviewProvider {
    struct PreviewItem: Identifiable {
        let id = UUID()
        let color: Color
        let title: String
    }
    
    static let items = [
        PreviewItem(color: .red, title: "First"),
        PreviewItem(color: .blue, title: "Second"),
        PreviewItem(color: .green, title: "Third"),
        PreviewItem(color: .orange, title: "Fourth")
    ]
    
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            SwipeGallery(items: items) { item in
                GalleryCard {
                    ZStack {
                        item.color
                        Text(item.title)
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
            }
            .frame(height: 300)
            .padding()
        }
    }
}
#endif

