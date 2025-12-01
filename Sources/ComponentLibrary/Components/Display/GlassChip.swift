// GlassChip.swift
// Chip/tag components with glass styling

import SwiftUI

// MARK: - Glass Chip

/// A chip/tag component with glass morphism styling
public struct GlassChip: View {
    
    // MARK: - Properties
    
    private let label: String
    private let icon: String?
    private let style: ChipStyle
    private let isSelected: Bool
    private let isDismissible: Bool
    private let onTap: (() -> Void)?
    private let onDismiss: (() -> Void)?
    
    @State private var isPressed = false
    
    // MARK: - Initialization
    
    public init(
        _ label: String,
        icon: String? = nil,
        style: ChipStyle = .default,
        isSelected: Bool = false,
        isDismissible: Bool = false,
        onTap: (() -> Void)? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        self.label = label
        self.icon = icon
        self.style = style
        self.isSelected = isSelected
        self.isDismissible = isDismissible
        self.onTap = onTap
        self.onDismiss = onDismiss
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: SpacingTokens.xxs) {
            // Icon
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: style.iconSize))
                    .foregroundColor(foregroundColor)
            }
            
            // Label
            Text(label)
                .font(style.font)
                .foregroundColor(foregroundColor)
            
            // Dismiss button
            if isDismissible {
                Button(action: { onDismiss?() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(foregroundColor.opacity(0.7))
                        .frame(width: 16, height: 16)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.2))
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, style.horizontalPadding)
        .padding(.vertical, style.verticalPadding)
        .background(chipBackground)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(borderColor, lineWidth: 1)
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(AnimationPresets.quick, value: isPressed)
        .onTapGesture {
            if onTap != nil {
                triggerHaptic()
                onTap?()
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if onTap != nil { isPressed = true }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityAddTraits(onTap != nil ? .isButton : [])
        .accessibilityValue(isSelected ? "Selected" : "")
    }
    
    // MARK: - Background
    
    @ViewBuilder
    private var chipBackground: some View {
        if isSelected {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [style.selectedColor, style.selectedColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        } else {
            ZStack {
                Capsule()
                    .fill(.ultraThinMaterial)
                
                Capsule()
                    .fill(Color.white.opacity(0.1))
            }
        }
    }
    
    // MARK: - Colors
    
    private var foregroundColor: Color {
        isSelected ? .white : ColorTokens.textOnGlass
    }
    
    private var borderColor: Color {
        isSelected
            ? Color.white.opacity(0.3)
            : Color.white.opacity(0.15)
    }
    
    // MARK: - Haptic
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Chip Style

/// Style configuration for chips
public struct ChipStyle {
    public let font: Font
    public let iconSize: CGFloat
    public let horizontalPadding: CGFloat
    public let verticalPadding: CGFloat
    public let selectedColor: Color
    
    public init(
        font: Font = TypographyTokens.caption1,
        iconSize: CGFloat = 12,
        horizontalPadding: CGFloat = SpacingTokens.sm,
        verticalPadding: CGFloat = SpacingTokens.xs,
        selectedColor: Color = ColorTokens.accentPrimary
    ) {
        self.font = font
        self.iconSize = iconSize
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.selectedColor = selectedColor
    }
    
    public static let `default` = ChipStyle()
    
    public static let small = ChipStyle(
        font: TypographyTokens.caption2,
        iconSize: 10,
        horizontalPadding: SpacingTokens.xs,
        verticalPadding: SpacingTokens.xxs
    )
    
    public static let large = ChipStyle(
        font: TypographyTokens.subheadline,
        iconSize: 14,
        horizontalPadding: SpacingTokens.md,
        verticalPadding: SpacingTokens.sm
    )
}

// MARK: - Chip Group

/// A group of selectable chips
public struct GlassChipGroup<T: Hashable>: View {
    
    @Binding private var selection: Set<T>
    private let options: [(value: T, label: String, icon: String?)]
    private let allowsMultipleSelection: Bool
    private let style: ChipStyle
    
    public init(
        selection: Binding<Set<T>>,
        options: [(value: T, label: String, icon: String?)],
        allowsMultipleSelection: Bool = true,
        style: ChipStyle = .default
    ) {
        self._selection = selection
        self.options = options
        self.allowsMultipleSelection = allowsMultipleSelection
        self.style = style
    }
    
    public var body: some View {
        FlowLayout(spacing: SpacingTokens.xs) {
            ForEach(options, id: \.value) { option in
                GlassChip(
                    option.label,
                    icon: option.icon,
                    style: style,
                    isSelected: selection.contains(option.value),
                    onTap: {
                        toggleSelection(option.value)
                    }
                )
            }
        }
    }
    
    private func toggleSelection(_ value: T) {
        if allowsMultipleSelection {
            if selection.contains(value) {
                selection.remove(value)
            } else {
                selection.insert(value)
            }
        } else {
            selection = [value]
        }
    }
}

// MARK: - Flow Layout

/// A layout that wraps items to new lines
public struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    public init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }
    
    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: CGPoint(
                    x: bounds.minX + result.positions[index].x,
                    y: bounds.minY + result.positions[index].y
                ),
                proposal: .unspecified
            )
        }
    }
    
    private struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            var maxX: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
                maxX = max(maxX, currentX)
            }
            
            size = CGSize(width: maxX - spacing, height: currentY + lineHeight)
        }
    }
}

// MARK: - Status Chip

/// A chip for displaying status
public struct GlassStatusChip: View {
    
    private let status: Status
    private let label: String?
    
    public init(status: Status, label: String? = nil) {
        self.status = status
        self.label = label
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.xxs) {
            Circle()
                .fill(status.color)
                .frame(width: 8, height: 8)
            
            Text(label ?? status.defaultLabel)
                .font(TypographyTokens.caption1)
                .foregroundColor(ColorTokens.textOnGlass)
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xxs)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(status.color.opacity(0.15))
                )
        )
        .overlay(
            Capsule()
                .strokeBorder(status.color.opacity(0.3), lineWidth: 1)
        )
    }
    
    public enum Status {
        case success
        case warning
        case error
        case info
        case pending
        case inactive
        
        var color: Color {
            switch self {
            case .success: return ColorTokens.success
            case .warning: return ColorTokens.warning
            case .error: return ColorTokens.error
            case .info: return ColorTokens.accentPrimary
            case .pending: return Color.orange
            case .inactive: return Color.gray
            }
        }
        
        var defaultLabel: String {
            switch self {
            case .success: return "Success"
            case .warning: return "Warning"
            case .error: return "Error"
            case .info: return "Info"
            case .pending: return "Pending"
            case .inactive: return "Inactive"
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassChip_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Basic chips
                HStack(spacing: 8) {
                    GlassChip("Swift", icon: "swift")
                    GlassChip("iOS", isSelected: true)
                    GlassChip("Removable", isDismissible: true, onDismiss: {})
                }
                
                // Sizes
                HStack(spacing: 8) {
                    GlassChip("Small", style: .small)
                    GlassChip("Default")
                    GlassChip("Large", style: .large)
                }
                
                // Status chips
                HStack(spacing: 8) {
                    GlassStatusChip(status: .success)
                    GlassStatusChip(status: .warning)
                    GlassStatusChip(status: .error)
                    GlassStatusChip(status: .pending)
                }
                
                // Chip group
                GlassChipGroup(
                    selection: .constant(Set(["swift"])),
                    options: [
                        (value: "swift", label: "Swift", icon: "swift"),
                        (value: "swiftui", label: "SwiftUI", icon: nil),
                        (value: "uikit", label: "UIKit", icon: nil),
                        (value: "combine", label: "Combine", icon: nil)
                    ]
                )
            }
            .padding()
        }
    }
}
#endif

