// GlassAvatar.swift
// Avatar components with status indicators

import SwiftUI

// MARK: - Glass Avatar

/// An avatar component with glass styling and status indicator
public struct GlassAvatar: View {
    
    // MARK: - Properties
    
    private let image: Image?
    private let initials: String?
    private let size: AvatarSize
    private let status: AvatarStatus?
    private let borderColor: Color?
    
    // MARK: - Initialization
    
    public init(
        image: Image? = nil,
        initials: String? = nil,
        size: AvatarSize = .medium,
        status: AvatarStatus? = nil,
        borderColor: Color? = nil
    ) {
        self.image = image
        self.initials = initials
        self.size = size
        self.status = status
        self.borderColor = borderColor
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Avatar
            avatarContent
                .frame(width: size.dimension, height: size.dimension)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .strokeBorder(
                            borderColor ?? Color.white.opacity(0.3),
                            lineWidth: size.borderWidth
                        )
                )
                .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
            
            // Status indicator
            if let status = status {
                statusIndicator(status)
                    .offset(x: size.statusOffset, y: size.statusOffset)
            }
        }
    }
    
    // MARK: - Avatar Content
    
    @ViewBuilder
    private var avatarContent: some View {
        if let image = image {
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else if let initials = initials {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(hex: gradientColors.0),
                        Color(hex: gradientColors.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Initials
                Text(initials.prefix(2).uppercased())
                    .font(.system(size: size.fontSize, weight: .semibold))
                    .foregroundColor(.white)
            }
        } else {
            ZStack {
                Color.gray.opacity(0.3)
                
                Image(systemName: "person.fill")
                    .font(.system(size: size.fontSize))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
    
    // MARK: - Status Indicator
    
    private func statusIndicator(_ status: AvatarStatus) -> some View {
        Circle()
            .fill(status.color)
            .frame(width: size.statusSize, height: size.statusSize)
            .overlay(
                Circle()
                    .strokeBorder(Color.white, lineWidth: 2)
            )
    }
    
    // MARK: - Gradient Colors
    
    private var gradientColors: (String, String) {
        guard let initials = initials, let firstChar = initials.first else {
            return ("6366F1", "8B5CF6")
        }
        
        let colors: [(String, String)] = [
            ("FF6B6B", "FF8E53"),
            ("4ECDC4", "44A08D"),
            ("667eea", "764ba2"),
            ("f093fb", "f5576c"),
            ("4facfe", "00f2fe"),
            ("43e97b", "38f9d7"),
            ("fa709a", "fee140"),
            ("a8edea", "fed6e3")
        ]
        
        let index = Int(firstChar.asciiValue ?? 0) % colors.count
        return colors[index]
    }
}

// MARK: - Avatar Size

/// Size variants for avatars
public enum AvatarSize {
    case small
    case medium
    case large
    case extraLarge
    case custom(CGFloat)
    
    var dimension: CGFloat {
        switch self {
        case .small: return 32
        case .medium: return 44
        case .large: return 64
        case .extraLarge: return 96
        case .custom(let size): return size
        }
    }
    
    var fontSize: CGFloat {
        switch self {
        case .small: return 12
        case .medium: return 16
        case .large: return 24
        case .extraLarge: return 36
        case .custom(let size): return size * 0.4
        }
    }
    
    var statusSize: CGFloat {
        switch self {
        case .small: return 10
        case .medium: return 12
        case .large: return 16
        case .extraLarge: return 20
        case .custom(let size): return size * 0.2
        }
    }
    
    var statusOffset: CGFloat {
        switch self {
        case .small: return 0
        case .medium: return 0
        case .large: return 2
        case .extraLarge: return 4
        case .custom(let size): return size * 0.05
        }
    }
    
    var borderWidth: CGFloat {
        switch self {
        case .small: return 1.5
        case .medium: return 2
        case .large: return 2.5
        case .extraLarge: return 3
        case .custom(let size): return size * 0.03
        }
    }
}

// MARK: - Avatar Status

/// Status indicator for avatars
public enum AvatarStatus {
    case online
    case offline
    case busy
    case away
    case doNotDisturb
    
    var color: Color {
        switch self {
        case .online: return ColorTokens.success
        case .offline: return Color.gray
        case .busy: return ColorTokens.error
        case .away: return ColorTokens.warning
        case .doNotDisturb: return ColorTokens.error
        }
    }
}

// MARK: - Avatar Group

/// A group of overlapping avatars
public struct GlassAvatarGroup: View {
    
    private let avatars: [AvatarData]
    private let size: AvatarSize
    private let maxVisible: Int
    private let overlap: CGFloat
    
    public init(
        avatars: [AvatarData],
        size: AvatarSize = .medium,
        maxVisible: Int = 4,
        overlap: CGFloat = 0.3
    ) {
        self.avatars = avatars
        self.size = size
        self.maxVisible = maxVisible
        self.overlap = overlap
    }
    
    public var body: some View {
        HStack(spacing: -size.dimension * overlap) {
            ForEach(Array(visibleAvatars.enumerated()), id: \.element.id) { index, avatar in
                GlassAvatar(
                    image: avatar.image,
                    initials: avatar.initials,
                    size: size,
                    borderColor: .white
                )
                .zIndex(Double(visibleAvatars.count - index))
            }
            
            if remainingCount > 0 {
                remainingCountBadge
                    .zIndex(0)
            }
        }
    }
    
    private var visibleAvatars: [AvatarData] {
        Array(avatars.prefix(maxVisible))
    }
    
    private var remainingCount: Int {
        max(0, avatars.count - maxVisible)
    }
    
    private var remainingCountBadge: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.8), Color.gray.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("+\(remainingCount)")
                .font(.system(size: size.fontSize * 0.8, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(width: size.dimension, height: size.dimension)
        .overlay(
            Circle()
                .strokeBorder(Color.white, lineWidth: size.borderWidth)
        )
    }
}

/// Data model for avatar group
public struct AvatarData: Identifiable {
    public let id: String
    public let image: Image?
    public let initials: String?
    public let name: String?
    
    public init(id: String = UUID().uuidString, image: Image? = nil, initials: String? = nil, name: String? = nil) {
        self.id = id
        self.image = image
        self.initials = initials
        self.name = name
    }
}

// MARK: - Avatar with Label

/// Avatar with name and subtitle
public struct GlassAvatarWithLabel: View {
    
    private let image: Image?
    private let initials: String?
    private let name: String
    private let subtitle: String?
    private let size: AvatarSize
    private let status: AvatarStatus?
    
    public init(
        image: Image? = nil,
        initials: String? = nil,
        name: String,
        subtitle: String? = nil,
        size: AvatarSize = .medium,
        status: AvatarStatus? = nil
    ) {
        self.image = image
        self.initials = initials
        self.name = name
        self.subtitle = subtitle
        self.size = size
        self.status = status
    }
    
    public var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            GlassAvatar(
                image: image,
                initials: initials ?? String(name.prefix(1)),
                size: size,
                status: status
            )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(TypographyTokens.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(TypographyTokens.caption1)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                }
            }
        }
    }
}

// MARK: - Editable Avatar

/// Avatar with edit overlay
public struct GlassEditableAvatar: View {
    
    @Binding private var image: Image?
    private let initials: String?
    private let size: AvatarSize
    private let onEdit: () -> Void
    
    public init(
        image: Binding<Image?>,
        initials: String? = nil,
        size: AvatarSize = .large,
        onEdit: @escaping () -> Void
    ) {
        self._image = image
        self.initials = initials
        self.size = size
        self.onEdit = onEdit
    }
    
    public var body: some View {
        Button(action: onEdit) {
            ZStack {
                GlassAvatar(
                    image: image,
                    initials: initials,
                    size: size
                )
                
                // Edit overlay
                Circle()
                    .fill(Color.black.opacity(0.4))
                    .frame(width: size.dimension, height: size.dimension)
                    .overlay(
                        Image(systemName: "camera.fill")
                            .font(.system(size: size.fontSize * 0.8))
                            .foregroundColor(.white)
                    )
                    .opacity(0.8)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

#if DEBUG
struct GlassAvatar_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Sizes
                HStack(spacing: 16) {
                    GlassAvatar(initials: "JD", size: .small)
                    GlassAvatar(initials: "AB", size: .medium, status: .online)
                    GlassAvatar(initials: "XY", size: .large, status: .busy)
                    GlassAvatar(initials: "MN", size: .extraLarge, status: .away)
                }
                
                // Avatar group
                GlassAvatarGroup(
                    avatars: [
                        AvatarData(initials: "JD"),
                        AvatarData(initials: "AB"),
                        AvatarData(initials: "CD"),
                        AvatarData(initials: "EF"),
                        AvatarData(initials: "GH"),
                        AvatarData(initials: "IJ")
                    ],
                    size: .medium
                )
                
                // Avatar with label
                GlassAvatarWithLabel(
                    initials: "JD",
                    name: "John Doe",
                    subtitle: "Software Engineer",
                    status: .online
                )
                
                // Placeholder avatar
                GlassAvatar(size: .large)
            }
            .padding()
        }
    }
}
#endif

