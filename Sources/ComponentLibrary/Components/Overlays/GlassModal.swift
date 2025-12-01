// GlassModal.swift
// Centered modal with backdrop blur and glass effect

import SwiftUI

// MARK: - Glass Modal

/// A centered modal overlay with glass morphism effect and backdrop blur
public struct GlassModal<Content: View>: View {
    
    // MARK: - Properties
    
    @Binding private var isPresented: Bool
    private let title: String?
    private let showCloseButton: Bool
    private let dismissOnBackgroundTap: Bool
    private let content: Content
    
    @State private var backgroundOpacity: Double = 0
    @State private var modalScale: CGFloat = 0.9
    @State private var modalOpacity: Double = 0
    
    // MARK: - Initialization
    
    public init(
        isPresented: Binding<Bool>,
        title: String? = nil,
        showCloseButton: Bool = true,
        dismissOnBackgroundTap: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.title = title
        self.showCloseButton = showCloseButton
        self.dismissOnBackgroundTap = dismissOnBackgroundTap
        self.content = content()
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack {
            if isPresented {
                // Backdrop
                backdrop
                
                // Modal
                modalContent
            }
        }
        .onChange(of: isPresented) { _, newValue in
            if newValue {
                showModal()
            }
        }
    }
    
    // MARK: - Backdrop
    
    private var backdrop: some View {
        Color.black
            .opacity(backgroundOpacity)
            .ignoresSafeArea()
            .onTapGesture {
                if dismissOnBackgroundTap {
                    dismiss()
                }
            }
            .transition(.opacity)
    }
    
    // MARK: - Modal Content
    
    private var modalContent: some View {
        VStack(spacing: 0) {
            // Header
            if title != nil || showCloseButton {
                modalHeader
            }
            
            // Content
            content
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.bottom, SpacingTokens.lg)
                .padding(.top, title == nil && !showCloseButton ? SpacingTokens.lg : 0)
        }
        .frame(maxWidth: 400)
        .background(modalBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.xxl))
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.xxl)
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
        .shadow(color: Color.black.opacity(0.3), radius: 30, x: 0, y: 20)
        .scaleEffect(modalScale)
        .opacity(modalOpacity)
        .padding(SpacingTokens.lg)
    }
    
    // MARK: - Modal Header
    
    private var modalHeader: some View {
        HStack {
            if let title = title {
                Text(title)
                    .font(TypographyTokens.headline)
                    .foregroundColor(ColorTokens.textOnGlass)
            }
            
            Spacer()
            
            if showCloseButton {
                Button(action: dismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.1))
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.top, SpacingTokens.lg)
        .padding(.bottom, SpacingTokens.md)
    }
    
    // MARK: - Modal Background
    
    private var modalBackground: some View {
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
    
    // MARK: - Animations
    
    private func showModal() {
        withAnimation(.easeOut(duration: 0.2)) {
            backgroundOpacity = 0.5
        }
        withAnimation(AnimationTokens.spring) {
            modalScale = 1.0
            modalOpacity = 1.0
        }
    }
    
    private func dismiss() {
        withAnimation(.easeIn(duration: 0.15)) {
            backgroundOpacity = 0
            modalScale = 0.95
            modalOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            isPresented = false
        }
    }
}

// MARK: - Alert Modal

/// A pre-styled alert modal with title, message, and actions
public struct GlassAlert: View {
    
    @Binding private var isPresented: Bool
    private let title: String
    private let message: String?
    private let primaryAction: AlertAction
    private let secondaryAction: AlertAction?
    
    public init(
        isPresented: Binding<Bool>,
        title: String,
        message: String? = nil,
        primaryAction: AlertAction,
        secondaryAction: AlertAction? = nil
    ) {
        self._isPresented = isPresented
        self.title = title
        self.message = message
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
    }
    
    public var body: some View {
        GlassModal(
            isPresented: $isPresented,
            showCloseButton: false,
            dismissOnBackgroundTap: false
        ) {
            VStack(spacing: SpacingTokens.lg) {
                // Title and message
                VStack(spacing: SpacingTokens.xs) {
                    Text(title)
                        .font(TypographyTokens.title3)
                        .foregroundColor(ColorTokens.textOnGlass)
                        .multilineTextAlignment(.center)
                    
                    if let message = message {
                        Text(message)
                            .font(TypographyTokens.body)
                            .foregroundColor(ColorTokens.textOnGlass.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Actions
                HStack(spacing: SpacingTokens.sm) {
                    if let secondaryAction = secondaryAction {
                        GlassButton(
                            secondaryAction.title,
                            style: .secondary,
                            size: .medium
                        ) {
                            secondaryAction.handler()
                            isPresented = false
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                    GlassButton(
                        primaryAction.title,
                        style: primaryAction.isDestructive ? .destructive : .primary,
                        size: .medium
                    ) {
                        primaryAction.handler()
                        isPresented = false
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

/// Action configuration for alerts
public struct AlertAction {
    public let title: String
    public let isDestructive: Bool
    public let handler: () -> Void
    
    public init(
        title: String,
        isDestructive: Bool = false,
        handler: @escaping () -> Void = {}
    ) {
        self.title = title
        self.isDestructive = isDestructive
        self.handler = handler
    }
}

// MARK: - Action Sheet

/// A bottom action sheet with glass styling
public struct GlassActionSheet<Content: View>: View {
    
    @Binding private var isPresented: Bool
    private let title: String?
    private let content: Content
    
    @State private var offset: CGFloat = 500
    @State private var backgroundOpacity: Double = 0
    
    public init(
        isPresented: Binding<Bool>,
        title: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.title = title
        self.content = content()
    }
    
    public var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                // Backdrop
                Color.black
                    .opacity(backgroundOpacity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismiss()
                    }
                
                // Sheet
                sheetContent
                    .offset(y: offset)
                    .gesture(dragGesture)
            }
        }
        .onChange(of: isPresented) { _, newValue in
            if newValue {
                show()
            }
        }
    }
    
    private var sheetContent: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule()
                .fill(Color.white.opacity(0.4))
                .frame(width: 36, height: 5)
                .padding(.top, SpacingTokens.sm)
                .padding(.bottom, SpacingTokens.md)
            
            // Title
            if let title = title {
                Text(title)
                    .font(TypographyTokens.headline)
                    .foregroundColor(ColorTokens.textOnGlass)
                    .padding(.bottom, SpacingTokens.md)
            }
            
            // Content
            content
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.bottom, SpacingTokens.xl)
        }
        .frame(maxWidth: .infinity)
        .background(sheetBackground)
        #if os(iOS)
        .clipShape(
            RoundedCorner(radius: RadiusTokens.xxl, corners: [.topLeft, .topRight])
        )
        #else
        .clipShape(
            RoundedCorner(radius: RadiusTokens.xxl, corners: [.topLeft, .topRight])
        )
        #endif
    }
    
    private var sheetBackground: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.15),
                    Color.white.opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
    
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if value.translation.height > 0 {
                    offset = value.translation.height
                }
            }
            .onEnded { value in
                if value.translation.height > 100 {
                    dismiss()
                } else {
                    withAnimation(AnimationTokens.spring) {
                        offset = 0
                    }
                }
            }
    }
    
    private func show() {
        withAnimation(.easeOut(duration: 0.2)) {
            backgroundOpacity = 0.5
        }
        withAnimation(AnimationTokens.spring) {
            offset = 0
        }
    }
    
    private func dismiss() {
        withAnimation(.easeIn(duration: 0.2)) {
            backgroundOpacity = 0
            offset = 500
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isPresented = false
        }
    }
}

// MARK: - Rounded Corner Shape

#if os(iOS)
private struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
#else
private struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var topLeft: Bool = true
    var topRight: Bool = true
    var bottomLeft: Bool = true
    var bottomRight: Bool = true
    
    init(radius: CGFloat, corners: [Corner] = [.topLeft, .topRight, .bottomLeft, .bottomRight]) {
        self.radius = radius
        self.topLeft = corners.contains(.topLeft)
        self.topRight = corners.contains(.topRight)
        self.bottomLeft = corners.contains(.bottomLeft)
        self.bottomRight = corners.contains(.bottomRight)
    }
    
    enum Corner {
        case topLeft, topRight, bottomLeft, bottomRight
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let tl = topLeft ? radius : 0
        let tr = topRight ? radius : 0
        let bl = bottomLeft ? radius : 0
        let br = bottomRight ? radius : 0
        
        path.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr), radius: tr, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        path.addArc(center: CGPoint(x: rect.maxX - br, y: rect.maxY - br), radius: br, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + bl, y: rect.maxY - bl), radius: bl, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        path.addArc(center: CGPoint(x: rect.minX + tl, y: rect.minY + tl), radius: tl, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.closeSubpath()
        
        return path
    }
}
#endif

// MARK: - Full Screen Cover

/// A full-screen modal with glass background
public struct GlassFullScreenCover<Content: View>: View {
    
    @Binding private var isPresented: Bool
    private let content: Content
    
    @State private var opacity: Double = 0
    
    public init(
        isPresented: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.content = content()
    }
    
    public var body: some View {
        if isPresented {
            ZStack {
                // Background
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                
                // Content
                content
            }
            .opacity(opacity)
            .onAppear {
                withAnimation(AnimationTokens.smooth) {
                    opacity = 1
                }
            }
        }
    }
}

// MARK: - View Extension

extension View {
    /// Presents a glass modal
    public func glassModal<Content: View>(
        isPresented: Binding<Bool>,
        title: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ZStack {
            self
            
            GlassModal(
                isPresented: isPresented,
                title: title,
                content: content
            )
        }
    }
    
    /// Presents a glass action sheet
    public func glassActionSheet<Content: View>(
        isPresented: Binding<Bool>,
        title: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ZStack {
            self
            
            GlassActionSheet(
                isPresented: isPresented,
                title: title,
                content: content
            )
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassModal_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            GlassModal(isPresented: .constant(true), title: "Settings") {
                VStack(spacing: 16) {
                    Text("Configure your preferences")
                        .foregroundColor(.white.opacity(0.8))
                    
                    GlassButton("Save Changes", style: .primary) {}
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
#endif

