// RichTextEditor.swift
// Full-featured text editor with glass styling

import SwiftUI

// MARK: - Glass Text Editor

/// A glass-styled text editor with placeholder support
public struct GlassTextEditor: View {
    
    // MARK: - Properties
    
    @Binding private var text: String
    private let placeholder: String
    private let minHeight: CGFloat
    private let maxHeight: CGFloat?
    
    @FocusState private var isFocused: Bool
    @State private var textHeight: CGFloat = 0
    
    // MARK: - Initialization
    
    public init(
        text: Binding<String>,
        placeholder: String = "Enter text...",
        minHeight: CGFloat = 100,
        maxHeight: CGFloat? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.minHeight = minHeight
        self.maxHeight = maxHeight
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack(alignment: .topLeading) {
            // Placeholder
            if text.isEmpty {
                Text(placeholder)
                    .font(TypographyTokens.body)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.4))
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.vertical, SpacingTokens.sm + 8)
                    .allowsHitTesting(false)
            }
            
            // Text editor
            TextEditor(text: $text)
                .font(TypographyTokens.body)
                .foregroundColor(ColorTokens.textOnGlass)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, SpacingTokens.xs)
                .padding(.vertical, SpacingTokens.xs)
                .focused($isFocused)
        }
        .frame(minHeight: minHeight, maxHeight: maxHeight)
        .background(editorBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .strokeBorder(
                    isFocused
                        ? ColorTokens.accentPrimary.opacity(0.6)
                        : Color.white.opacity(0.2),
                    lineWidth: isFocused ? 2 : 1
                )
        )
        .animation(AnimationTokens.quick, value: isFocused)
    }
    
    // MARK: - Background
    
    private var editorBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
            
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.04)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

// MARK: - Glass Text Field

/// A single-line text field with glass styling
public struct GlassTextField: View {
    
    // MARK: - Properties
    
    @Binding private var text: String
    private let placeholder: String
    private let icon: String?
    private let isSecure: Bool
    #if os(iOS)
    private let keyboardType: UIKeyboardType
    #endif
    private let onSubmit: (() -> Void)?
    
    @FocusState private var isFocused: Bool
    @State private var isSecureVisible = false
    
    // MARK: - Initialization
    
    #if os(iOS)
    public init(
        text: Binding<String>,
        placeholder: String = "",
        icon: String? = nil,
        isSecure: Bool = false,
        keyboardType: UIKeyboardType = .default,
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.icon = icon
        self.isSecure = isSecure
        self.keyboardType = keyboardType
        self.onSubmit = onSubmit
    }
    #else
    public init(
        text: Binding<String>,
        placeholder: String = "",
        icon: String? = nil,
        isSecure: Bool = false,
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.icon = icon
        self.isSecure = isSecure
        self.onSubmit = onSubmit
    }
    #endif
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            // Leading icon
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
                    .frame(width: 20)
            }
            
            // Text field
            Group {
                if isSecure && !isSecureVisible {
                    SecureField(placeholder, text: $text)
                } else {
                    #if os(iOS)
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                    #else
                    TextField(placeholder, text: $text)
                    #endif
                }
            }
            .font(TypographyTokens.body)
            .foregroundColor(ColorTokens.textOnGlass)
            .focused($isFocused)
            .onSubmit {
                onSubmit?()
            }
            
            // Secure toggle or clear button
            if isSecure {
                Button(action: { isSecureVisible.toggle() }) {
                    Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                        .font(.system(size: 14))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
                }
            } else if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.4))
                }
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm)
        .background(fieldBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .strokeBorder(
                    isFocused
                        ? ColorTokens.accentPrimary.opacity(0.6)
                        : Color.white.opacity(0.2),
                    lineWidth: isFocused ? 2 : 1
                )
        )
        .animation(AnimationTokens.quick, value: isFocused)
    }
    
    // MARK: - Background
    
    private var fieldBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
            
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.04)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

// MARK: - Glass Search Field

/// An animated search field with glass styling
public struct GlassSearchField: View {
    
    // MARK: - Properties
    
    @Binding private var text: String
    private let placeholder: String
    private let onSubmit: (() -> Void)?
    
    @FocusState private var isFocused: Bool
    @State private var isExpanded = false
    
    // MARK: - Initialization
    
    public init(
        text: Binding<String>,
        placeholder: String = "Search...",
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
            
            TextField(placeholder, text: $text)
                .font(TypographyTokens.body)
                .foregroundColor(ColorTokens.textOnGlass)
                .focused($isFocused)
                .onSubmit {
                    onSubmit?()
                }
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                    triggerHaptic()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.4))
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, SpacingTokens.md)
        .padding(.vertical, SpacingTokens.sm)
        .background(searchBackground)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(
                    isFocused
                        ? ColorTokens.accentPrimary.opacity(0.6)
                        : Color.white.opacity(0.2),
                    lineWidth: isFocused ? 2 : 1
                )
        )
        .animation(AnimationTokens.smooth, value: isFocused)
        .animation(AnimationTokens.quick, value: text.isEmpty)
    }
    
    // MARK: - Background
    
    private var searchBackground: some View {
        ZStack {
            Capsule()
                .fill(.ultraThinMaterial)
            
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Rich Text Toolbar

/// A formatting toolbar for rich text editing
public struct RichTextToolbar: View {
    
    // MARK: - Properties
    
    @Binding private var isBold: Bool
    @Binding private var isItalic: Bool
    @Binding private var isUnderline: Bool
    @Binding private var textAlignment: TextAlignment
    
    // MARK: - Initialization
    
    public init(
        isBold: Binding<Bool>,
        isItalic: Binding<Bool>,
        isUnderline: Binding<Bool>,
        textAlignment: Binding<TextAlignment>
    ) {
        self._isBold = isBold
        self._isItalic = isItalic
        self._isUnderline = isUnderline
        self._textAlignment = textAlignment
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(spacing: SpacingTokens.xs) {
            // Text style buttons
            Group {
                toolbarButton(icon: "bold", isActive: isBold) {
                    isBold.toggle()
                }
                
                toolbarButton(icon: "italic", isActive: isItalic) {
                    isItalic.toggle()
                }
                
                toolbarButton(icon: "underline", isActive: isUnderline) {
                    isUnderline.toggle()
                }
            }
            
            Divider()
                .frame(height: 20)
                .background(Color.white.opacity(0.2))
            
            // Alignment buttons
            Group {
                toolbarButton(icon: "text.alignleft", isActive: textAlignment == .leading) {
                    textAlignment = .leading
                }
                
                toolbarButton(icon: "text.aligncenter", isActive: textAlignment == .center) {
                    textAlignment = .center
                }
                
                toolbarButton(icon: "text.alignright", isActive: textAlignment == .trailing) {
                    textAlignment = .trailing
                }
            }
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xs)
        .background(toolbarBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
    }
    
    // MARK: - Toolbar Button
    
    private func toolbarButton(
        icon: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: {
            triggerHaptic()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: isActive ? .bold : .regular))
                .foregroundColor(isActive ? ColorTokens.accentPrimary : ColorTokens.textOnGlass.opacity(0.7))
                .frame(width: 32, height: 32)
                .background(
                    RoundedRectangle(cornerRadius: RadiusTokens.sm)
                        .fill(isActive ? ColorTokens.accentPrimary.opacity(0.2) : Color.clear)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Background
    
    private var toolbarBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .fill(.ultraThinMaterial)
            
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .fill(Color.white.opacity(0.08))
            
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
        }
    }
    
    private func triggerHaptic() {
        #if os(iOS)
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        #endif
    }
}

// MARK: - Code Editor

/// A code editor with syntax highlighting support
public struct GlassCodeEditor: View {
    
    // MARK: - Properties
    
    @Binding private var code: String
    private let language: String
    private let showLineNumbers: Bool
    
    @FocusState private var isFocused: Bool
    
    // MARK: - Initialization
    
    public init(
        code: Binding<String>,
        language: String = "swift",
        showLineNumbers: Bool = true
    ) {
        self._code = code
        self.language = language
        self.showLineNumbers = showLineNumbers
    }
    
    // MARK: - Body
    
    public var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Line numbers
            if showLineNumbers {
                lineNumbers
            }
            
            // Code editor
            ScrollView(.horizontal, showsIndicators: false) {
                TextEditor(text: $code)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(ColorTokens.textOnGlass)
                    .scrollContentBackground(.hidden)
                    .focused($isFocused)
                    .frame(minWidth: 300)
            }
        }
        .padding(SpacingTokens.sm)
        .background(codeBackground)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
        .overlay(
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .strokeBorder(
                    isFocused
                        ? ColorTokens.accentPrimary.opacity(0.6)
                        : Color.white.opacity(0.15),
                    lineWidth: 1
                )
        )
    }
    
    // MARK: - Line Numbers
    
    private var lineNumbers: some View {
        let lines = code.components(separatedBy: .newlines)
        
        return VStack(alignment: .trailing, spacing: 0) {
            ForEach(0..<max(1, lines.count), id: \.self) { index in
                Text("\(index + 1)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.4))
                    .frame(height: 20)
            }
        }
        .padding(.trailing, SpacingTokens.sm)
        .padding(.leading, SpacingTokens.xs)
        .background(Color.white.opacity(0.03))
    }
    
    // MARK: - Background
    
    private var codeBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(Color.black.opacity(0.3))
            
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
                .opacity(0.5)
        }
    }
}

// MARK: - Preview

#if DEBUG
struct RichTextEditor_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                GlassSearchField(text: .constant(""))
                
                GlassTextField(
                    text: .constant(""),
                    placeholder: "Email address",
                    icon: "envelope"
                )
                
                GlassTextField(
                    text: .constant(""),
                    placeholder: "Password",
                    icon: "lock",
                    isSecure: true
                )
                
                GlassTextEditor(
                    text: .constant(""),
                    placeholder: "Write your thoughts..."
                )
                .frame(height: 150)
                
                RichTextToolbar(
                    isBold: .constant(true),
                    isItalic: .constant(false),
                    isUnderline: .constant(false),
                    textAlignment: .constant(.leading)
                )
            }
            .padding()
        }
    }
}
#endif

