// GlassEmptyState.swift
// Empty state and placeholder views

import SwiftUI

// MARK: - Glass Empty State

/// An empty state view with glass styling
public struct GlassEmptyState: View {
    
    // MARK: - Properties
    
    private let icon: String
    private let title: String
    private let message: String?
    private let actionTitle: String?
    private let action: (() -> Void)?
    
    // MARK: - Initialization
    
    public init(
        icon: String,
        title: String,
        message: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    // MARK: - Body
    
    public var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            // Icon
            iconView
            
            // Text content
            VStack(spacing: SpacingTokens.xs) {
                Text(title)
                    .font(TypographyTokens.title3)
                    .foregroundColor(ColorTokens.textOnGlass)
                    .multilineTextAlignment(.center)
                
                if let message = message {
                    Text(message)
                        .font(TypographyTokens.body)
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
            }
            
            // Action button
            if let actionTitle = actionTitle, let action = action {
                GlassButton(actionTitle, style: .primary, action: action)
            }
        }
        .padding(SpacingTokens.xl)
        .frame(maxWidth: 320)
    }
    
    // MARK: - Icon View
    
    private var iconView: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 80, height: 80)
                .overlay(
                    Circle()
                        .fill(Color.white.opacity(0.1))
                )
            
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
        }
    }
}

// MARK: - Preset Empty States

extension GlassEmptyState {
    
    /// Empty search results
    public static func noSearchResults(
        query: String,
        onClear: (() -> Void)? = nil
    ) -> GlassEmptyState {
        GlassEmptyState(
            icon: "magnifyingglass",
            title: "No Results",
            message: "No results found for \"\(query)\"",
            actionTitle: onClear != nil ? "Clear Search" : nil,
            action: onClear
        )
    }
    
    /// Empty list
    public static func emptyList(
        itemType: String,
        onAdd: (() -> Void)? = nil
    ) -> GlassEmptyState {
        GlassEmptyState(
            icon: "tray",
            title: "No \(itemType)",
            message: "You don't have any \(itemType.lowercased()) yet.",
            actionTitle: onAdd != nil ? "Add \(itemType)" : nil,
            action: onAdd
        )
    }
    
    /// No internet connection
    public static func noConnection(
        onRetry: (() -> Void)? = nil
    ) -> GlassEmptyState {
        GlassEmptyState(
            icon: "wifi.slash",
            title: "No Connection",
            message: "Please check your internet connection and try again.",
            actionTitle: onRetry != nil ? "Retry" : nil,
            action: onRetry
        )
    }
    
    /// Error state
    public static func error(
        message: String? = nil,
        onRetry: (() -> Void)? = nil
    ) -> GlassEmptyState {
        GlassEmptyState(
            icon: "exclamationmark.triangle",
            title: "Something Went Wrong",
            message: message ?? "An unexpected error occurred. Please try again.",
            actionTitle: onRetry != nil ? "Try Again" : nil,
            action: onRetry
        )
    }
    
    /// No notifications
    public static var noNotifications: GlassEmptyState {
        GlassEmptyState(
            icon: "bell.slash",
            title: "No Notifications",
            message: "You're all caught up! Check back later for updates."
        )
    }
    
    /// No favorites
    public static func noFavorites(
        onBrowse: (() -> Void)? = nil
    ) -> GlassEmptyState {
        GlassEmptyState(
            icon: "heart",
            title: "No Favorites",
            message: "Items you favorite will appear here.",
            actionTitle: onBrowse != nil ? "Browse Items" : nil,
            action: onBrowse
        )
    }
}

// MARK: - Glass Placeholder

/// A placeholder view for loading content
public struct GlassPlaceholder: View {
    
    private let type: PlaceholderType
    
    public init(type: PlaceholderType = .card) {
        self.type = type
    }
    
    public var body: some View {
        switch type {
        case .card:
            cardPlaceholder
        case .list:
            listPlaceholder
        case .profile:
            profilePlaceholder
        case .media:
            mediaPlaceholder
        }
    }
    
    private var cardPlaceholder: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            SkeletonView(cornerRadius: RadiusTokens.lg)
                .frame(height: 150)
            
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                SkeletonView()
                    .frame(height: 20)
                    .frame(maxWidth: .infinity)
                
                SkeletonView()
                    .frame(height: 16)
                    .frame(width: 200)
            }
        }
        .padding(SpacingTokens.md)
        .background(
            RoundedRectangle(cornerRadius: RadiusTokens.xl)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var listPlaceholder: some View {
        VStack(spacing: SpacingTokens.md) {
            ForEach(0..<5, id: \.self) { _ in
                HStack(spacing: SpacingTokens.sm) {
                    SkeletonView(cornerRadius: RadiusTokens.full)
                        .frame(width: 44, height: 44)
                    
                    VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                        SkeletonView()
                            .frame(height: 16)
                            .frame(maxWidth: 150)
                        
                        SkeletonView()
                            .frame(height: 12)
                            .frame(maxWidth: 100)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    private var profilePlaceholder: some View {
        VStack(spacing: SpacingTokens.lg) {
            SkeletonView(cornerRadius: RadiusTokens.full)
                .frame(width: 100, height: 100)
            
            VStack(spacing: SpacingTokens.xs) {
                SkeletonView()
                    .frame(height: 24)
                    .frame(width: 150)
                
                SkeletonView()
                    .frame(height: 16)
                    .frame(width: 100)
            }
            
            HStack(spacing: SpacingTokens.xl) {
                ForEach(0..<3, id: \.self) { _ in
                    VStack(spacing: SpacingTokens.xxs) {
                        SkeletonView()
                            .frame(height: 20)
                            .frame(width: 40)
                        
                        SkeletonView()
                            .frame(height: 12)
                            .frame(width: 50)
                    }
                }
            }
        }
    }
    
    private var mediaPlaceholder: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: SpacingTokens.xs),
                GridItem(.flexible(), spacing: SpacingTokens.xs),
                GridItem(.flexible(), spacing: SpacingTokens.xs)
            ],
            spacing: SpacingTokens.xs
        ) {
            ForEach(0..<9, id: \.self) { _ in
                SkeletonView(cornerRadius: RadiusTokens.sm)
                    .aspectRatio(1, contentMode: .fill)
            }
        }
    }
    
    public enum PlaceholderType {
        case card
        case list
        case profile
        case media
    }
}

// MARK: - Coming Soon

/// A "coming soon" placeholder
public struct GlassComingSoon: View {
    
    private let feature: String
    
    public init(feature: String) {
        self.feature = feature
    }
    
    public var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 80, height: 80)
                
                Image(systemName: "sparkles")
                    .font(.system(size: 32))
                    .foregroundColor(ColorTokens.accentPrimary)
            }
            
            VStack(spacing: SpacingTokens.xs) {
                Text("Coming Soon")
                    .font(TypographyTokens.title3)
                    .foregroundColor(ColorTokens.textOnGlass)
                
                Text("\(feature) is currently in development.")
                    .font(TypographyTokens.body)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(SpacingTokens.xl)
    }
}

// MARK: - Preview

#if DEBUG
struct GlassEmptyState_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    GlassEmptyState(
                        icon: "folder",
                        title: "No Documents",
                        message: "Your documents will appear here.",
                        actionTitle: "Create Document"
                    ) {}
                    
                    GlassEmptyState.noSearchResults(query: "SwiftUI")
                    
                    GlassPlaceholder(type: .card)
                        .frame(width: 300)
                    
                    GlassComingSoon(feature: "Dark Mode")
                }
                .padding()
            }
        }
    }
}
#endif

