// AnimationPresets.swift
// Animation presets and micro-interactions

import SwiftUI

// MARK: - Animation Presets

/// Collection of pre-defined animations
public struct AnimationPresets {
    
    // MARK: - Timing Curves
    
    /// Quick micro-interaction (0.15s)
    public static let quick = Animation.easeOut(duration: 0.15)
    
    /// Standard transition (0.25s)
    public static let standard = Animation.easeInOut(duration: 0.25)
    
    /// Smooth transition (0.35s)
    public static let smooth = Animation.easeInOut(duration: 0.35)
    
    /// Slow emphasis (0.5s)
    public static let slow = Animation.easeInOut(duration: 0.5)
    
    // MARK: - Spring Animations
    
    /// Snappy spring
    public static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.7)
    
    /// Bouncy spring
    public static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6)
    
    /// Gentle spring
    public static let gentle = Animation.spring(response: 0.5, dampingFraction: 0.8)
    
    /// Elastic spring
    public static let elastic = Animation.spring(response: 0.6, dampingFraction: 0.5)
    
    // MARK: - Interactive Animations
    
    /// Button press
    public static let buttonPress = Animation.easeOut(duration: 0.1)
    
    /// Button release
    public static let buttonRelease = Animation.spring(response: 0.3, dampingFraction: 0.6)
    
    /// Modal presentation
    public static let modalPresent = Animation.spring(response: 0.4, dampingFraction: 0.75)
    
    /// Modal dismissal
    public static let modalDismiss = Animation.easeIn(duration: 0.2)
    
    /// Page transition
    public static let pageTransition = Animation.spring(response: 0.35, dampingFraction: 0.85)
    
    // MARK: - Attention Animations
    
    /// Pulse animation
    public static let pulse = Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true)
    
    /// Shake animation
    public static let shake = Animation.spring(response: 0.2, dampingFraction: 0.2)
    
    /// Wiggle animation
    public static let wiggle = Animation.easeInOut(duration: 0.1).repeatCount(3, autoreverses: true)
}

// MARK: - Transition Presets

/// Collection of pre-defined transitions
public struct TransitionPresets {
    
    /// Fade in/out
    public static let fade = AnyTransition.opacity
    
    /// Scale with fade
    public static let scaleAndFade = AnyTransition.scale.combined(with: .opacity)
    
    /// Slide from bottom
    public static let slideUp = AnyTransition.move(edge: .bottom).combined(with: .opacity)
    
    /// Slide from top
    public static let slideDown = AnyTransition.move(edge: .top).combined(with: .opacity)
    
    /// Slide from leading
    public static let slideFromLeading = AnyTransition.move(edge: .leading).combined(with: .opacity)
    
    /// Slide from trailing
    public static let slideFromTrailing = AnyTransition.move(edge: .trailing).combined(with: .opacity)
    
    /// Modal presentation (scale up with fade)
    public static let modal = AnyTransition.asymmetric(
        insertion: .scale(scale: 0.9).combined(with: .opacity),
        removal: .scale(scale: 0.95).combined(with: .opacity)
    )
    
    /// Action sheet (slide up)
    public static let actionSheet = AnyTransition.asymmetric(
        insertion: .move(edge: .bottom),
        removal: .move(edge: .bottom)
    )
    
    /// Toast notification
    public static let toast = AnyTransition.asymmetric(
        insertion: .move(edge: .top).combined(with: .opacity),
        removal: .move(edge: .top).combined(with: .opacity)
    )
    
    /// Popover
    public static let popover = AnyTransition.asymmetric(
        insertion: .scale(scale: 0.8, anchor: .top).combined(with: .opacity),
        removal: .scale(scale: 0.9, anchor: .top).combined(with: .opacity)
    )
}

// MARK: - Shimmer Effect

/// Shimmer loading effect
public struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    let duration: Double
    let delay: Double
    
    public init(duration: Double = 1.5, delay: Double = 0) {
        self.duration = duration
        self.delay = delay
    }
    
    public func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.3),
                            Color.white.opacity(0)
                        ],
                        startPoint: .init(x: phase - 0.5, y: 0.5),
                        endPoint: .init(x: phase + 0.5, y: 0.5)
                    )
                    .blendMode(.overlay)
                }
            )
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(
                        .linear(duration: duration)
                        .repeatForever(autoreverses: false)
                    ) {
                        phase = 1.5
                    }
                }
            }
    }
}

extension View {
    /// Adds shimmer loading effect
    public func shimmer(duration: Double = 1.5, delay: Double = 0) -> some View {
        modifier(ShimmerModifier(duration: duration, delay: delay))
    }
}

// MARK: - Skeleton Loading

/// Skeleton placeholder view
public struct SkeletonView: View {
    let cornerRadius: CGFloat
    
    @State private var isAnimating = false
    
    public init(cornerRadius: CGFloat = 8) {
        self.cornerRadius = cornerRadius
    }
    
    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                LinearGradient(
                    colors: [
                        Color.gray.opacity(0.3),
                        Color.gray.opacity(0.1),
                        Color.gray.opacity(0.3)
                    ],
                    startPoint: .init(x: isAnimating ? 1 : -1, y: 0.5),
                    endPoint: .init(x: isAnimating ? 2 : 0, y: 0.5)
                )
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    isAnimating = true
                }
            }
    }
}

/// Skeleton text placeholder
public struct SkeletonText: View {
    let lines: Int
    let lastLineWidth: CGFloat
    
    public init(lines: Int = 3, lastLineWidth: CGFloat = 0.7) {
        self.lines = lines
        self.lastLineWidth = lastLineWidth
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<lines, id: \.self) { index in
                SkeletonView()
                    .frame(height: 16)
                    .frame(
                        maxWidth: index == lines - 1 ? .infinity : .infinity,
                        alignment: .leading
                    )
                    .scaleEffect(
                        x: index == lines - 1 ? lastLineWidth : 1,
                        y: 1,
                        anchor: .leading
                    )
            }
        }
    }
}

// MARK: - Pulse Animation

/// Pulsing animation modifier
public struct PulseModifier: ViewModifier {
    @State private var isPulsing = false
    
    let minScale: CGFloat
    let maxScale: CGFloat
    let duration: Double
    
    public init(minScale: CGFloat = 0.95, maxScale: CGFloat = 1.05, duration: Double = 1.0) {
        self.minScale = minScale
        self.maxScale = maxScale
        self.duration = duration
    }
    
    public func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? maxScale : minScale)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    /// Adds pulsing animation
    public func pulse(min: CGFloat = 0.95, max: CGFloat = 1.05, duration: Double = 1.0) -> some View {
        modifier(PulseModifier(minScale: min, maxScale: max, duration: duration))
    }
}

// MARK: - Shake Animation

/// Shake animation modifier
public struct ShakeModifier: ViewModifier {
    @Binding var trigger: Bool
    let amount: CGFloat
    let shakesPerUnit: Int
    
    public init(trigger: Binding<Bool>, amount: CGFloat = 10, shakesPerUnit: Int = 3) {
        self._trigger = trigger
        self.amount = amount
        self.shakesPerUnit = shakesPerUnit
    }
    
    public func body(content: Content) -> some View {
        content
            .offset(x: trigger ? 0 : 0)
            .modifier(ShakeEffect(amount: trigger ? amount : 0, shakesPerUnit: shakesPerUnit))
            .animation(AnimationPresets.shake, value: trigger)
            .onChange(of: trigger) { _, newValue in
                if newValue {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        trigger = false
                    }
                }
            }
    }
}

private struct ShakeEffect: GeometryEffect {
    var amount: CGFloat
    var shakesPerUnit: Int
    
    var animatableData: CGFloat {
        get { amount }
        set { amount = newValue }
    }
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(CGFloat(shakesPerUnit) * .pi * amount)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

extension View {
    /// Adds shake animation triggered by binding
    public func shake(trigger: Binding<Bool>, amount: CGFloat = 10) -> some View {
        modifier(ShakeModifier(trigger: trigger, amount: amount))
    }
}

// MARK: - Success Checkmark

/// Animated success checkmark
public struct SuccessCheckmark: View {
    @State private var isAnimating = false
    
    let size: CGFloat
    let color: Color
    let strokeWidth: CGFloat
    
    public init(size: CGFloat = 60, color: Color = .green, strokeWidth: CGFloat = 4) {
        self.size = size
        self.color = color
        self.strokeWidth = strokeWidth
    }
    
    public var body: some View {
        ZStack {
            // Circle
            Circle()
                .stroke(color.opacity(0.3), lineWidth: strokeWidth)
                .frame(width: size, height: size)
            
            // Animated circle
            Circle()
                .trim(from: 0, to: isAnimating ? 1 : 0)
                .stroke(color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
            
            // Checkmark
            CheckmarkShape()
                .trim(from: 0, to: isAnimating ? 1 : 0)
                .stroke(color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round))
                .frame(width: size * 0.4, height: size * 0.4)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                isAnimating = true
            }
        }
    }
}

private struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX * 0.8, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

// MARK: - Ripple Effect

/// Ripple effect for button presses
public struct RippleModifier: ViewModifier {
    @State private var ripples: [Ripple] = []
    
    let color: Color
    
    public init(color: Color = .white.opacity(0.3)) {
        self.color = color
    }
    
    public func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    ZStack {
                        ForEach(ripples) { ripple in
                            Circle()
                                .fill(color)
                                .frame(width: ripple.size, height: ripple.size)
                                .position(ripple.position)
                                .opacity(ripple.opacity)
                        }
                    }
                }
                .clipped()
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        addRipple(at: value.location)
                    }
            )
    }
    
    private func addRipple(at position: CGPoint) {
        let ripple = Ripple(position: position)
        ripples.append(ripple)
        
        withAnimation(.easeOut(duration: 0.6)) {
            if let index = ripples.firstIndex(where: { $0.id == ripple.id }) {
                ripples[index].size = 200
                ripples[index].opacity = 0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            ripples.removeAll { $0.id == ripple.id }
        }
    }
}

private struct Ripple: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat = 0
    var opacity: Double = 0.5
}

extension View {
    /// Adds ripple effect on tap
    public func rippleEffect(color: Color = .white.opacity(0.3)) -> some View {
        modifier(RippleModifier(color: color))
    }
}

// MARK: - Staggered Animation

/// Staggered animation for list items
public struct StaggeredAnimationModifier: ViewModifier {
    let index: Int
    let baseDelay: Double
    let animation: Animation
    
    @State private var isVisible = false
    
    public init(index: Int, baseDelay: Double = 0.05, animation: Animation = .spring(response: 0.4, dampingFraction: 0.8)) {
        self.index = index
        self.baseDelay = baseDelay
        self.animation = animation
    }
    
    public func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : 20)
            .onAppear {
                withAnimation(animation.delay(Double(index) * baseDelay)) {
                    isVisible = true
                }
            }
    }
}

extension View {
    /// Applies staggered animation based on index
    public func staggeredAnimation(index: Int, delay: Double = 0.05) -> some View {
        modifier(StaggeredAnimationModifier(index: index, baseDelay: delay))
    }
}

// MARK: - Typing Animation

/// Typing animation for text
public struct TypingAnimationModifier: ViewModifier {
    let text: String
    let speed: Double
    
    @State private var displayedText = ""
    @State private var currentIndex = 0
    
    public init(text: String, speed: Double = 0.05) {
        self.text = text
        self.speed = speed
    }
    
    public func body(content: Content) -> some View {
        Text(displayedText)
            .onAppear {
                animateText()
            }
    }
    
    private func animateText() {
        guard currentIndex < text.count else { return }
        
        let index = text.index(text.startIndex, offsetBy: currentIndex)
        displayedText += String(text[index])
        currentIndex += 1
        
        DispatchQueue.main.asyncAfter(deadline: .now() + speed) {
            animateText()
        }
    }
}

extension View {
    /// Applies typing animation to text
    public func typingAnimation(text: String, speed: Double = 0.05) -> some View {
        modifier(TypingAnimationModifier(text: text, speed: speed))
    }
}

