// GlassToast.swift
// Toast notifications with glass styling

import SwiftUI

// MARK: - Toast Type

/// Type of toast notification
public enum ToastType {
    case success
    case error
    case warning
    case info
    
    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .success: return ColorTokens.success
        case .error: return ColorTokens.error
        case .warning: return ColorTokens.warning
        case .info: return ColorTokens.accentPrimary
        }
    }
}

// MARK: - Toast Model

/// Model for toast notification
public struct ToastItem: Identifiable, Equatable {
    public let id = UUID()
    public let type: ToastType
    public let title: String
    public let message: String?
    public let duration: TimeInterval
    
    public init(
        type: ToastType,
        title: String,
        message: String? = nil,
        duration: TimeInterval = 3.0
    ) {
        self.type = type
        self.title = title
        self.message = message
        self.duration = duration
    }
    
    public static func == (lhs: ToastItem, rhs: ToastItem) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Glass Toast View

/// A single toast notification view
public struct GlassToast: View {
    
    let toast: ToastItem
    let onDismiss: () -> Void
    
    @State private var isVisible = false
    
    public init(toast: ToastItem, onDismiss: @escaping () -> Void) {
        self.toast = toast
        self.onDismiss = onDismiss
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            // Icon
            Image(systemName: toast.type.icon)
                .font(.system(size: 20))
                .foregroundColor(toast.type.color)
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(TypographyTokens.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                if let message = toast.message {
                    Text(message)
                        .font(TypographyTokens.caption1)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                }
            }
            
            Spacer()
            
            // Dismiss button
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.5))
            }
        }
        .padding(SpacingTokens.md)
        .background(toastBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            toast.type.color.opacity(0.5),
                            Color.white.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
        .offset(y: isVisible ? 0 : -100)
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            withAnimation(AnimationTokens.spring) {
                isVisible = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration) {
                dismiss()
            }
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.height < -50 {
                        dismiss()
                    }
                }
        )
    }
    
    private var toastBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
            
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
        }
    }
    
    private func dismiss() {
        withAnimation(AnimationTokens.smooth) {
            isVisible = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onDismiss()
        }
    }
}

// MARK: - Toast Container

/// Container for managing multiple toast notifications
public struct ToastContainer: View {
    
    @Binding var toasts: [ToastItem]
    
    public init(toasts: Binding<[ToastItem]>) {
        self._toasts = toasts
    }
    
    public var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            ForEach(toasts) { toast in
                GlassToast(toast: toast) {
                    removeToast(toast)
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .move(edge: .top).combined(with: .opacity)
                ))
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.top, SpacingTokens.md)
        .frame(maxWidth: 400)
    }
    
    private func removeToast(_ toast: ToastItem) {
        withAnimation {
            toasts.removeAll { $0.id == toast.id }
        }
    }
}

// MARK: - Toast Modifier

/// View modifier for presenting toasts
public struct ToastModifier: ViewModifier {
    @Binding var toasts: [ToastItem]
    
    public func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            ToastContainer(toasts: $toasts)
        }
    }
}

extension View {
    /// Adds toast notification support to the view
    public func toastContainer(toasts: Binding<[ToastItem]>) -> some View {
        modifier(ToastModifier(toasts: toasts))
    }
}

// MARK: - Loading Indicator

/// A glass-styled loading indicator
public struct GlassLoadingIndicator: View {
    
    private let message: String?
    
    @State private var isAnimating = false
    
    public init(message: String? = nil) {
        self.message = message
    }
    
    public var body: some View {
        VStack(spacing: SpacingTokens.md) {
            // Spinner
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 3)
                
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(
                        LinearGradient(
                            colors: [ColorTokens.accentPrimary, ColorTokens.accentSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
            }
            .frame(width: 40, height: 40)
            
            // Message
            if let message = message {
                Text(message)
                    .font(TypographyTokens.subheadline)
                    .foregroundColor(ColorTokens.textOnGlass)
            }
        }
        .padding(SpacingTokens.lg)
        .background(
            RoundedRectangle(cornerRadius: RadiusTokens.xl)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.xl)
                        .fill(Color.white.opacity(0.08))
                )
        )
        .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
        .onAppear {
            withAnimation(
                .linear(duration: 1)
                .repeatForever(autoreverses: false)
            ) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Progress Indicator

/// A glass-styled progress bar
public struct GlassProgressBar: View {
    
    private let progress: Double
    private let showLabel: Bool
    
    public init(progress: Double, showLabel: Bool = true) {
        self.progress = max(0, min(1, progress))
        self.showLabel = showLabel
    }
    
    public var body: some View {
        VStack(alignment: .trailing, spacing: SpacingTokens.xs) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                        )
                    
                    // Progress fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [ColorTokens.accentPrimary, ColorTokens.accentSecondary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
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
                        .animation(AnimationTokens.smooth, value: progress)
                }
            }
            .frame(height: 8)
            
            // Label
            if showLabel {
                Text("\(Int(progress * 100))%")
                    .font(TypographyTokens.caption2)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
            }
        }
    }
}

// MARK: - Badge

/// A notification badge
public struct GlassBadge: View {
    
    private let count: Int
    private let maxCount: Int
    
    public init(count: Int, maxCount: Int = 99) {
        self.count = count
        self.maxCount = maxCount
    }
    
    public var body: some View {
        if count > 0 {
            Text(count > maxCount ? "\(maxCount)+" : "\(count)")
                .font(TypographyTokens.caption2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, count > 9 ? SpacingTokens.xs : 0)
                .frame(minWidth: 18, minHeight: 18)
                .background(
                    Capsule()
                        .fill(ColorTokens.error)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassToast_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                GlassToast(
                    toast: ToastItem(type: .success, title: "Success!", message: "Your changes have been saved."),
                    onDismiss: {}
                )
                
                GlassToast(
                    toast: ToastItem(type: .error, title: "Error", message: "Something went wrong."),
                    onDismiss: {}
                )
                
                GlassLoadingIndicator(message: "Loading...")
                
                GlassProgressBar(progress: 0.65)
                    .frame(width: 200)
                
                HStack {
                    Text("Notifications")
                        .foregroundColor(.white)
                    GlassBadge(count: 5)
                }
            }
            .padding()
        }
    }
}
#endif

