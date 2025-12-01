// GlassSlider.swift
// Custom slider with glass track and haptic feedback

import SwiftUI

// MARK: - Glass Slider

/// A custom slider with glass morphism styling and haptic feedback
public struct GlassSlider: View {
    
    // MARK: - Properties
    
    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let step: Double?
    private let style: SliderStyle
    private let showValue: Bool
    private let onEditingChanged: ((Bool) -> Void)?
    
    @State private var isDragging = false
    @GestureState private var dragOffset: CGFloat = 0
    
    // MARK: - Initialization
    
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        style: SliderStyle = .default,
        showValue: Bool = false,
        onEditingChanged: ((Bool) -> Void)? = nil
    ) {
        self._value = value
        self.range = range
        self.step = step
        self.style = style
        self.showValue = showValue
        self.onEditingChanged = onEditingChanged
    }
    
    // MARK: - Body
    
    public var body: some View {
        GeometryReader { geometry in
            let trackWidth = geometry.size.width
            let thumbPosition = thumbPositionFor(width: trackWidth)
            
            ZStack(alignment: .leading) {
                // Track background
                trackBackground
                
                // Filled track
                filledTrack(width: thumbPosition)
                
                // Thumb
                thumb
                    .offset(x: thumbPosition - style.thumbSize / 2)
            }
            .frame(height: style.trackHeight)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        handleDrag(gesture: gesture, trackWidth: trackWidth)
                    }
                    .onEnded { _ in
                        handleDragEnd()
                    }
            )
        }
        .frame(height: style.thumbSize)
        .overlay(alignment: .top) {
            if showValue && isDragging {
                valueLabel
                    .offset(y: -40)
            }
        }
    }
    
    // MARK: - Track Background
    
    private var trackBackground: some View {
        Capsule()
            .fill(.ultraThinMaterial)
            .overlay(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.1),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5)
            )
            .frame(height: style.trackHeight)
    }
    
    // MARK: - Filled Track
    
    private func filledTrack(width: CGFloat) -> some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: style.trackGradient,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: max(style.trackHeight, width), height: style.trackHeight)
            .overlay(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.4),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
    }
    
    // MARK: - Thumb
    
    private var thumb: some View {
        Circle()
            .fill(.white)
            .frame(width: style.thumbSize, height: style.thumbSize)
            .overlay(
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white,
                                Color.white.opacity(0.9)
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: style.thumbSize
                        )
                    )
            )
            .overlay(
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.8),
                                Color.gray.opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
            .scaleEffect(isDragging ? 1.15 : 1.0)
            .animation(AnimationTokens.quick, value: isDragging)
    }
    
    // MARK: - Value Label
    
    private var valueLabel: some View {
        Text(String(format: "%.0f", value))
            .font(TypographyTokens.caption1)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, SpacingTokens.xs)
            .padding(.vertical, SpacingTokens.xxs)
            .background(
                Capsule()
                    .fill(style.trackGradient.first ?? ColorTokens.accentPrimary)
            )
            .transition(.scale.combined(with: .opacity))
    }
    
    // MARK: - Calculations
    
    private func thumbPositionFor(width: CGFloat) -> CGFloat {
        let normalizedValue = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
        return CGFloat(normalizedValue) * (width - style.thumbSize) + style.thumbSize / 2
    }
    
    private func valueFor(position: CGFloat, trackWidth: CGFloat) -> Double {
        let normalizedPosition = (position - style.thumbSize / 2) / (trackWidth - style.thumbSize)
        let clampedPosition = max(0, min(1, Double(normalizedPosition)))
        var newValue = range.lowerBound + clampedPosition * (range.upperBound - range.lowerBound)
        
        if let step = step {
            newValue = (newValue / step).rounded() * step
        }
        
        return max(range.lowerBound, min(range.upperBound, newValue))
    }
    
    // MARK: - Gesture Handling
    
    private func handleDrag(gesture: DragGesture.Value, trackWidth: CGFloat) {
        if !isDragging {
            isDragging = true
            onEditingChanged?(true)
            triggerHaptic(.light)
        }
        
        let newValue = valueFor(position: gesture.location.x, trackWidth: trackWidth)
        
        if let step = step {
            let oldSteppedValue = (value / step).rounded() * step
            let newSteppedValue = (newValue / step).rounded() * step
            if oldSteppedValue != newSteppedValue {
                triggerHaptic(.light)
            }
        }
        
        value = newValue
    }
    
    private func handleDragEnd() {
        isDragging = false
        onEditingChanged?(false)
        triggerHaptic(.medium)
    }
    
    private enum HapticStyle {
        case light
        case medium
        case heavy
    }
    
    private func triggerHaptic(_ style: HapticStyle) {
        #if os(iOS)
        let feedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle
        switch style {
        case .light: feedbackStyle = .light
        case .medium: feedbackStyle = .medium
        case .heavy: feedbackStyle = .heavy
        }
        let impactFeedback = UIImpactFeedbackGenerator(style: feedbackStyle)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Slider Style

/// Visual style configuration for GlassSlider
public struct SliderStyle {
    public let trackHeight: CGFloat
    public let thumbSize: CGFloat
    public let trackGradient: [Color]
    
    public init(
        trackHeight: CGFloat = 6,
        thumbSize: CGFloat = 24,
        trackGradient: [Color] = [Color(hex: "007AFF"), Color(hex: "5856D6")]
    ) {
        self.trackHeight = trackHeight
        self.thumbSize = thumbSize
        self.trackGradient = trackGradient
    }
    
    public static let `default` = SliderStyle()
    
    public static let large = SliderStyle(
        trackHeight: 8,
        thumbSize: 28
    )
    
    public static let accent = SliderStyle(
        trackGradient: [Color(hex: "FF6B6B"), Color(hex: "FF8E53")]
    )
    
    public static let success = SliderStyle(
        trackGradient: [Color(hex: "11998E"), Color(hex: "38EF7D")]
    )
}

// MARK: - Range Slider

/// A dual-thumb range slider for selecting a range of values
public struct GlassRangeSlider: View {
    
    @Binding private var lowerValue: Double
    @Binding private var upperValue: Double
    private let range: ClosedRange<Double>
    private let style: SliderStyle
    
    @State private var isDraggingLower = false
    @State private var isDraggingUpper = false
    
    public init(
        lowerValue: Binding<Double>,
        upperValue: Binding<Double>,
        in range: ClosedRange<Double> = 0...100,
        style: SliderStyle = .default
    ) {
        self._lowerValue = lowerValue
        self._upperValue = upperValue
        self.range = range
        self.style = style
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let trackWidth = geometry.size.width
            let lowerPosition = positionFor(value: lowerValue, trackWidth: trackWidth)
            let upperPosition = positionFor(value: upperValue, trackWidth: trackWidth)
            
            ZStack(alignment: .leading) {
                // Track background
                trackBackground
                
                // Filled range
                filledRange(from: lowerPosition, to: upperPosition)
                
                // Lower thumb
                thumb(isDragging: isDraggingLower)
                    .offset(x: lowerPosition - style.thumbSize / 2)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                handleLowerDrag(gesture: gesture, trackWidth: trackWidth)
                            }
                            .onEnded { _ in
                                isDraggingLower = false
                            }
                    )
                
                // Upper thumb
                thumb(isDragging: isDraggingUpper)
                    .offset(x: upperPosition - style.thumbSize / 2)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { gesture in
                                handleUpperDrag(gesture: gesture, trackWidth: trackWidth)
                            }
                            .onEnded { _ in
                                isDraggingUpper = false
                            }
                    )
            }
            .frame(height: style.trackHeight)
        }
        .frame(height: style.thumbSize)
    }
    
    private var trackBackground: some View {
        Capsule()
            .fill(.ultraThinMaterial)
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5)
            )
            .frame(height: style.trackHeight)
    }
    
    private func filledRange(from: CGFloat, to: CGFloat) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: style.trackGradient,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: to - from, height: style.trackHeight)
            .offset(x: from)
    }
    
    private func thumb(isDragging: Bool) -> some View {
        Circle()
            .fill(.white)
            .frame(width: style.thumbSize, height: style.thumbSize)
            .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
            .scaleEffect(isDragging ? 1.15 : 1.0)
            .animation(AnimationTokens.quick, value: isDragging)
    }
    
    private func positionFor(value: Double, trackWidth: CGFloat) -> CGFloat {
        let normalizedValue = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
        return CGFloat(normalizedValue) * (trackWidth - style.thumbSize) + style.thumbSize / 2
    }
    
    private func valueFor(position: CGFloat, trackWidth: CGFloat) -> Double {
        let normalizedPosition = (position - style.thumbSize / 2) / (trackWidth - style.thumbSize)
        let clampedPosition = max(0, min(1, Double(normalizedPosition)))
        return range.lowerBound + clampedPosition * (range.upperBound - range.lowerBound)
    }
    
    private func handleLowerDrag(gesture: DragGesture.Value, trackWidth: CGFloat) {
        isDraggingLower = true
        let newValue = valueFor(position: gesture.location.x, trackWidth: trackWidth)
        lowerValue = min(newValue, upperValue - 1)
    }
    
    private func handleUpperDrag(gesture: DragGesture.Value, trackWidth: CGFloat) {
        isDraggingUpper = true
        let newValue = valueFor(position: gesture.location.x, trackWidth: trackWidth)
        upperValue = max(newValue, lowerValue + 1)
    }
}

// MARK: - Vertical Slider

/// A vertical orientation slider
public struct GlassVerticalSlider: View {
    
    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let style: SliderStyle
    
    @State private var isDragging = false
    
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double> = 0...1,
        style: SliderStyle = .default
    ) {
        self._value = value
        self.range = range
        self.style = style
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let trackHeight = geometry.size.height
            let thumbPosition = thumbPositionFor(height: trackHeight)
            
            ZStack(alignment: .bottom) {
                // Track background
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5)
                    )
                    .frame(width: style.trackHeight)
                
                // Filled track
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: style.trackGradient,
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: style.trackHeight, height: thumbPosition)
                
                // Thumb
                Circle()
                    .fill(.white)
                    .frame(width: style.thumbSize, height: style.thumbSize)
                    .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                    .scaleEffect(isDragging ? 1.15 : 1.0)
                    .offset(y: -(thumbPosition - style.thumbSize / 2))
            }
            .frame(width: style.thumbSize)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        isDragging = true
                        let position = trackHeight - gesture.location.y
                        let normalizedPosition = (position - style.thumbSize / 2) / (trackHeight - style.thumbSize)
                        let clampedPosition = max(0, min(1, Double(normalizedPosition)))
                        value = range.lowerBound + clampedPosition * (range.upperBound - range.lowerBound)
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )
        }
        .frame(width: style.thumbSize)
    }
    
    private func thumbPositionFor(height: CGFloat) -> CGFloat {
        let normalizedValue = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
        return CGFloat(normalizedValue) * (height - style.thumbSize) + style.thumbSize / 2
    }
}

// MARK: - Preview

#if DEBUG
struct GlassSlider_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.purple, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Default Slider")
                        .foregroundColor(.white)
                    GlassSlider(value: .constant(0.5), showValue: true)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Large Accent Slider")
                        .foregroundColor(.white)
                    GlassSlider(
                        value: .constant(0.7),
                        style: .large
                    )
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Range Slider")
                        .foregroundColor(.white)
                    GlassRangeSlider(
                        lowerValue: .constant(20),
                        upperValue: .constant(80)
                    )
                }
                
                HStack(spacing: 40) {
                    VStack {
                        Text("Volume")
                            .foregroundColor(.white)
                            .font(.caption)
                        GlassVerticalSlider(value: .constant(0.6))
                            .frame(height: 150)
                    }
                    
                    VStack {
                        Text("Bass")
                            .foregroundColor(.white)
                            .font(.caption)
                        GlassVerticalSlider(
                            value: .constant(0.4),
                            style: .accent
                        )
                        .frame(height: 150)
                    }
                }
            }
            .padding(SpacingTokens.lg)
        }
    }
}
#endif

