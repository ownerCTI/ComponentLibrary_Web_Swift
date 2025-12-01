// ComponentShowcase.swift
// Demo view showcasing all components

import SwiftUI

// MARK: - Component Showcase

/// A comprehensive showcase of all ComponentLibrary components
public struct ComponentShowcase: View {
    
    @State private var selectedTab = 0
    @State private var showSidebar = true
    @State private var sliderValue: Double = 0.5
    @State private var searchText = ""
    @State private var textEditorContent = ""
    @State private var showModal = false
    @State private var showActionSheet = false
    @State private var toasts: [ToastItem] = []
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Background
            backgroundGradient
            
            // Content
            ScrollView {
                VStack(spacing: SpacingTokens.xl) {
                    // Header
                    showcaseHeader
                    
                    // Sections
                    buttonSection
                    inputSection
                    sliderSection
                    cardSection
                    feedbackSection
                    navigationSection
                }
                .padding(SpacingTokens.lg)
            }
            
            // Modal
            GlassModal(isPresented: $showModal, title: "Example Modal") {
                VStack(spacing: SpacingTokens.md) {
                    Text("This is a glass modal with custom content.")
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.8))
                    
                    GlassButton("Close", style: .primary) {
                        showModal = false
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            // Action Sheet
            GlassActionSheet(isPresented: $showActionSheet, title: "Choose an Action") {
                VStack(spacing: SpacingTokens.sm) {
                    actionSheetButton("Share", icon: "square.and.arrow.up")
                    actionSheetButton("Copy Link", icon: "link")
                    actionSheetButton("Save to Library", icon: "bookmark")
                    
                    Divider()
                        .background(Color.white.opacity(0.2))
                    
                    actionSheetButton("Cancel", icon: nil, isDestructive: true) {
                        showActionSheet = false
                    }
                }
            }
        }
        .toastContainer(toasts: $toasts)
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(hex: "1a1a2e"),
                Color(hex: "16213e"),
                Color(hex: "0f3460")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    // MARK: - Header
    
    private var showcaseHeader: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Text("ComponentLibrary")
                .font(TypographyTokens.largeTitle)
                .foregroundColor(.white)
            
            Text("A comprehensive Swift UI component library with glass morphism effects")
                .font(TypographyTokens.body)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Button Section
    
    private var buttonSection: some View {
        showcaseSection("Buttons") {
            VStack(spacing: SpacingTokens.md) {
                HStack(spacing: SpacingTokens.sm) {
                    GlassButton("Primary", style: .primary) {}
                    GlassButton("Secondary", style: .secondary) {}
                }
                
                HStack(spacing: SpacingTokens.sm) {
                    GlassButton("Accent", icon: "heart.fill", style: .accent) {}
                    GlassButton("Destructive", icon: "trash", style: .destructive) {}
                }
                
                HStack(spacing: SpacingTokens.md) {
                    GlassIconButton(icon: "plus", style: .primary) {}
                    GlassIconButton(icon: "heart.fill", style: .accent) {}
                    GlassIconButton(icon: "share", style: .secondary) {}
                    GlassIconButton(icon: "ellipsis", style: .secondary) {}
                }
                
                HStack(spacing: SpacingTokens.xs) {
                    GlassPillButton("All", isSelected: true) {}
                    GlassPillButton("Photos", icon: "photo") {}
                    GlassPillButton("Videos", icon: "video") {}
                }
            }
        }
    }
    
    // MARK: - Input Section
    
    private var inputSection: some View {
        showcaseSection("Input Fields") {
            VStack(spacing: SpacingTokens.md) {
                GlassSearchField(text: $searchText, placeholder: "Search components...")
                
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
                    text: $textEditorContent,
                    placeholder: "Write your thoughts...",
                    minHeight: 100
                )
            }
        }
    }
    
    // MARK: - Slider Section
    
    private var sliderSection: some View {
        showcaseSection("Sliders") {
            VStack(spacing: SpacingTokens.lg) {
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Text("Default Slider")
                        .font(TypographyTokens.caption1)
                        .foregroundColor(.white.opacity(0.7))
                    GlassSlider(value: $sliderValue, showValue: true)
                }
                
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Text("Large Slider")
                        .font(TypographyTokens.caption1)
                        .foregroundColor(.white.opacity(0.7))
                    GlassSlider(value: .constant(0.7), style: .large)
                }
                
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Text("Range Slider")
                        .font(TypographyTokens.caption1)
                        .foregroundColor(.white.opacity(0.7))
                    GlassRangeSlider(
                        lowerValue: .constant(25),
                        upperValue: .constant(75)
                    )
                }
            }
        }
    }
    
    // MARK: - Card Section
    
    private var cardSection: some View {
        showcaseSection("Cards & Overlays") {
            VStack(spacing: SpacingTokens.md) {
                GlassCard {
                    HStack {
                        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                            Text("Glass Card")
                                .font(TypographyTokens.headline)
                                .foregroundColor(.white)
                            
                            Text("A beautiful glass morphism card component")
                                .font(TypographyTokens.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        GlassIconButton(icon: "chevron.right", style: .secondary, size: 36) {}
                    }
                }
                
                HStack(spacing: SpacingTokens.md) {
                    GlassButton("Show Modal", style: .secondary) {
                        showModal = true
                    }
                    
                    GlassButton("Action Sheet", style: .secondary) {
                        showActionSheet = true
                    }
                }
            }
        }
    }
    
    // MARK: - Feedback Section
    
    private var feedbackSection: some View {
        showcaseSection("Feedback") {
            VStack(spacing: SpacingTokens.md) {
                HStack(spacing: SpacingTokens.md) {
                    GlassButton("Success Toast", style: .secondary, size: .small) {
                        addToast(.success, "Success!", "Operation completed successfully.")
                    }
                    
                    GlassButton("Error Toast", style: .secondary, size: .small) {
                        addToast(.error, "Error", "Something went wrong.")
                    }
                }
                
                GlassProgressBar(progress: 0.65)
                
                HStack {
                    Text("Notifications")
                        .foregroundColor(.white)
                    GlassBadge(count: 12)
                    
                    Spacer()
                    
                    GlassLoadingIndicator()
                        .scaleEffect(0.6)
                }
            }
        }
    }
    
    // MARK: - Navigation Section
    
    private var navigationSection: some View {
        showcaseSection("Navigation") {
            VStack(spacing: SpacingTokens.md) {
                GlassSegmentedControl(
                    selectedIndex: .constant(0),
                    segments: ["Day", "Week", "Month"]
                )
                
                GlassPageControl(currentPage: .constant(2), numberOfPages: 5)
            }
        }
    }
    
    // MARK: - Helper Views
    
    private func showcaseSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            Text(title)
                .font(TypographyTokens.title3)
                .foregroundColor(.white)
            
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func actionSheetButton(
        _ title: String,
        icon: String?,
        isDestructive: Bool = false,
        action: @escaping () -> Void = {}
    ) -> some View {
        Button(action: action) {
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                        .frame(width: 24)
                }
                
                Text(title)
                
                Spacer()
            }
            .font(TypographyTokens.body)
            .foregroundColor(isDestructive ? ColorTokens.error : ColorTokens.textOnGlass)
            .padding(.vertical, SpacingTokens.sm)
        }
    }
    
    private func addToast(_ type: ToastType, _ title: String, _ message: String) {
        let toast = ToastItem(type: type, title: title, message: message)
        toasts.append(toast)
    }
}

// MARK: - Preview

#if DEBUG
struct ComponentShowcase_Previews: PreviewProvider {
    static var previews: some View {
        ComponentShowcase()
    }
}
#endif

