// GlassToggle.swift
// Custom toggle switch with glass styling

import SwiftUI

// MARK: - Glass Toggle

/// A custom toggle switch with glass morphism styling
public struct GlassToggle: View {
    
    // MARK: - Properties
    
    @Binding private var isOn: Bool
    private let label: String?
    private let style: ToggleStyle
    private let onColor: Color
    private let offColor: Color
    
    @State private var dragOffset: CGFloat = 0
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // MARK: - Initialization
    
    public init(
        isOn: Binding<Bool>,
        label: String? = nil,
        style: ToggleStyle = .default,
        onColor: Color = ColorTokens.accentPrimary,
        offColor: Color = Color.gray.opacity(0.3)
    ) {
        self._isOn = isOn
        self.label = label
        self.style = style
        self.onColor = onColor
        self.offColor = offColor
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            if let label = label {
                Text(label)
                    .font(TypographyTokens.body)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                Spacer()
            }
            
            toggleControl
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Toggle")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            toggle()
        }
    }
    
    // MARK: - Toggle Control
    
    private var toggleControl: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            // Track
            Capsule()
                .fill(trackColor)
                .frame(width: style.width, height: style.height)
                .overlay(
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isOn ? 0.3 : 0.15),
                                    Color.white.opacity(isOn ? 0.1 : 0.05)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
            
            // Thumb
            Circle()
                .fill(.white)
                .frame(width: style.thumbSize, height: style.thumbSize)
                .overlay(
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white, Color.white.opacity(0.9)],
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
                                colors: [Color.white.opacity(0.8), Color.gray.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.5
                        )
                )
                .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
                .padding(style.thumbPadding)
                .offset(x: dragOffset)
        }
        .frame(width: style.width, height: style.height)
        .contentShape(Rectangle())
        .onTapGesture {
            toggle()
        }
        .gesture(dragGesture)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
    
    // MARK: - Track Color
    
    private var trackColor: some ShapeStyle {
        if isOn {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [onColor, onColor.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        } else {
            return AnyShapeStyle(offColor)
        }
    }
    
    // MARK: - Drag Gesture
    
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let maxOffset = style.width - style.thumbSize - style.thumbPadding * 2
                let offset = isOn ? value.translation.width : value.translation.width
                dragOffset = max(-maxOffset, min(maxOffset, offset))
            }
            .onEnded { value in
                let threshold = style.width / 4
                if isOn {
                    if value.translation.width < -threshold {
                        toggle()
                    }
                } else {
                    if value.translation.width > threshold {
                        toggle()
                    }
                }
                withAnimation(reduceMotion ? .none : AnimationPresets.snappy) {
                    dragOffset = 0
                }
            }
    }
    
    // MARK: - Toggle Action
    
    private func toggle() {
        guard isEnabled else { return }
        
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        #endif
        
        withAnimation(reduceMotion ? .none : AnimationPresets.snappy) {
            isOn.toggle()
            dragOffset = 0
        }
    }
    
    // MARK: - Toggle Style
    
    public enum ToggleStyle {
        case small
        case `default`
        case large
        
        var width: CGFloat {
            switch self {
            case .small: return 44
            case .default: return 51
            case .large: return 60
            }
        }
        
        var height: CGFloat {
            switch self {
            case .small: return 26
            case .default: return 31
            case .large: return 36
            }
        }
        
        var thumbSize: CGFloat {
            switch self {
            case .small: return 22
            case .default: return 27
            case .large: return 32
            }
        }
        
        var thumbPadding: CGFloat {
            return 2
        }
    }
}

// MARK: - Glass Checkbox

/// A checkbox with glass styling
public struct GlassCheckbox: View {
    
    @Binding private var isChecked: Bool
    private let label: String?
    private let size: CGFloat
    private let checkColor: Color
    
    @Environment(\.isEnabled) private var isEnabled
    
    public init(
        isChecked: Binding<Bool>,
        label: String? = nil,
        size: CGFloat = 24,
        checkColor: Color = ColorTokens.accentPrimary
    ) {
        self._isChecked = isChecked
        self.label = label
        self.size = size
        self.checkColor = checkColor
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            checkboxControl
            
            if let label = label {
                Text(label)
                    .font(TypographyTokens.body)
                    .foregroundColor(ColorTokens.textOnGlass)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            toggle()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Checkbox")
        .accessibilityValue(isChecked ? "Checked" : "Unchecked")
        .accessibilityAddTraits(.isButton)
    }
    
    private var checkboxControl: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: size * 0.2)
                .fill(isChecked ? checkColor : Color.white.opacity(0.1))
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.2)
                        .strokeBorder(
                            isChecked ? checkColor : Color.white.opacity(0.3),
                            lineWidth: 2
                        )
                )
            
            // Checkmark
            if isChecked {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.6, weight: .bold))
                    .foregroundColor(.white)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(AnimationPresets.snappy, value: isChecked)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
    
    private func toggle() {
        guard isEnabled else { return }
        
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        
        isChecked.toggle()
    }
}

// MARK: - Glass Radio Button

/// A radio button with glass styling
public struct GlassRadioButton: View {
    
    @Binding private var isSelected: Bool
    private let label: String?
    private let size: CGFloat
    private let selectedColor: Color
    
    @Environment(\.isEnabled) private var isEnabled
    
    public init(
        isSelected: Binding<Bool>,
        label: String? = nil,
        size: CGFloat = 24,
        selectedColor: Color = ColorTokens.accentPrimary
    ) {
        self._isSelected = isSelected
        self.label = label
        self.size = size
        self.selectedColor = selectedColor
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            radioControl
            
            if let label = label {
                Text(label)
                    .font(TypographyTokens.body)
                    .foregroundColor(ColorTokens.textOnGlass)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            select()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? "Radio button")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityAddTraits(.isButton)
    }
    
    private var radioControl: some View {
        ZStack {
            // Outer circle
            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .strokeBorder(
                            isSelected ? selectedColor : Color.white.opacity(0.3),
                            lineWidth: 2
                        )
                )
            
            // Inner circle
            if isSelected {
                Circle()
                    .fill(selectedColor)
                    .frame(width: size * 0.5, height: size * 0.5)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(AnimationPresets.snappy, value: isSelected)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
    
    private func select() {
        guard isEnabled, !isSelected else { return }
        
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
        
        isSelected = true
    }
}

// MARK: - Radio Group

/// A group of radio buttons
public struct GlassRadioGroup<T: Hashable>: View {
    
    @Binding private var selection: T
    private let options: [(value: T, label: String)]
    private let axis: Axis
    
    public init(
        selection: Binding<T>,
        options: [(value: T, label: String)],
        axis: Axis = .vertical
    ) {
        self._selection = selection
        self.options = options
        self.axis = axis
    }
    
    public var body: some View {
        Group {
            if axis == .vertical {
                VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                    radioButtons
                }
            } else {
                HStack(spacing: SpacingTokens.md) {
                    radioButtons
                }
            }
        }
    }
    
    private var radioButtons: some View {
        ForEach(options, id: \.value) { option in
            GlassRadioButton(
                isSelected: Binding(
                    get: { selection == option.value },
                    set: { if $0 { selection = option.value } }
                ),
                label: option.label
            )
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassToggle_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                GlassToggle(isOn: .constant(true), label: "Notifications")
                GlassToggle(isOn: .constant(false), label: "Dark Mode")
                GlassToggle(isOn: .constant(true), style: .large)
                
                Divider().background(Color.white.opacity(0.3))
                
                GlassCheckbox(isChecked: .constant(true), label: "Remember me")
                GlassCheckbox(isChecked: .constant(false), label: "Accept terms")
                
                Divider().background(Color.white.opacity(0.3))
                
                GlassRadioGroup(
                    selection: .constant("option1"),
                    options: [
                        (value: "option1", label: "Option 1"),
                        (value: "option2", label: "Option 2"),
                        (value: "option3", label: "Option 3")
                    ]
                )
            }
            .padding()
        }
    }
}
#endif

