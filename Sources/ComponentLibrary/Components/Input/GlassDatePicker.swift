// GlassDatePicker.swift
// Date and time pickers with glass styling

import SwiftUI

// MARK: - Glass Date Picker

/// A date picker with glass morphism styling
public struct GlassDatePicker: View {
    
    // MARK: - Properties
    
    @Binding private var selection: Date
    private let label: String?
    private let displayedComponents: DatePickerComponents
    private let range: ClosedRange<Date>?
    
    @State private var isExpanded = false
    
    // MARK: - Initialization
    
    public init(
        selection: Binding<Date>,
        label: String? = nil,
        displayedComponents: DatePickerComponents = [.date],
        in range: ClosedRange<Date>? = nil
    ) {
        self._selection = selection
        self.label = label
        self.displayedComponents = displayedComponents
        self.range = range
    }
    
    // MARK: - Body
    
    public var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            if let label = label {
                Text(label)
                    .font(TypographyTokens.caption1)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
            }
            
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    Text(formattedDate)
                        .font(TypographyTokens.body)
                        .foregroundColor(ColorTokens.textOnGlass)
                    
                    Spacer()
                    
                    Image(systemName: "calendar")
                        .font(.system(size: 16))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
                .background(fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.lg)
                        .strokeBorder(
                            isExpanded
                                ? ColorTokens.accentPrimary.opacity(0.6)
                                : Color.white.opacity(0.2),
                            lineWidth: isExpanded ? 2 : 1
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            if isExpanded {
                datePickerContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(AnimationPresets.smooth, value: isExpanded)
    }
    
    // MARK: - Date Picker Content
    
    private var datePickerContent: some View {
        VStack {
            if let range = range {
                DatePicker(
                    "",
                    selection: $selection,
                    in: range,
                    displayedComponents: displayedComponents
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
            } else {
                DatePicker(
                    "",
                    selection: $selection,
                    displayedComponents: displayedComponents
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
            }
        }
        .padding(SpacingTokens.md)
        .background(
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.lg)
                        .fill(Color.white.opacity(0.08))
                )
        )
        .tint(ColorTokens.accentPrimary)
    }
    
    // MARK: - Background
    
    private var fieldBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
            
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(Color.white.opacity(0.08))
        }
    }
    
    // MARK: - Formatted Date
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        
        if displayedComponents.contains(.date) && displayedComponents.contains(.hourAndMinute) {
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
        } else if displayedComponents.contains(.date) {
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
        } else {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
        }
        
        return formatter.string(from: selection)
    }
}

// MARK: - Glass Time Picker

/// A time picker with glass morphism styling
public struct GlassTimePicker: View {
    
    @Binding private var selection: Date
    private let label: String?
    
    @State private var isExpanded = false
    
    public init(
        selection: Binding<Date>,
        label: String? = nil
    ) {
        self._selection = selection
        self.label = label
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            if let label = label {
                Text(label)
                    .font(TypographyTokens.caption1)
                    .foregroundColor(ColorTokens.textOnGlass.opacity(0.7))
            }
            
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    Text(formattedTime)
                        .font(TypographyTokens.body)
                        .foregroundColor(ColorTokens.textOnGlass)
                    
                    Spacer()
                    
                    Image(systemName: "clock")
                        .font(.system(size: 16))
                        .foregroundColor(ColorTokens.textOnGlass.opacity(0.6))
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
                .background(fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.lg)
                        .strokeBorder(
                            isExpanded
                                ? ColorTokens.accentPrimary.opacity(0.6)
                                : Color.white.opacity(0.2),
                            lineWidth: isExpanded ? 2 : 1
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            if isExpanded {
                DatePicker(
                    "",
                    selection: $selection,
                    displayedComponents: .hourAndMinute
                )
                #if os(iOS)
                .datePickerStyle(.wheel)
                #else
                .datePickerStyle(.graphical)
                #endif
                .labelsHidden()
                .padding(SpacingTokens.md)
                .background(
                    RoundedRectangle(cornerRadius: RadiusTokens.lg)
                        .fill(.ultraThinMaterial)
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(AnimationPresets.smooth, value: isExpanded)
    }
    
    private var fieldBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(.ultraThinMaterial)
            
            RoundedRectangle(cornerRadius: RadiusTokens.lg)
                .fill(Color.white.opacity(0.08))
        }
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: selection)
    }
}

// MARK: - Inline Date Picker

/// An inline date picker for compact spaces
public struct GlassInlineDatePicker: View {
    
    @Binding private var selection: Date
    private let displayedComponents: DatePickerComponents
    
    public init(
        selection: Binding<Date>,
        displayedComponents: DatePickerComponents = [.date]
    ) {
        self._selection = selection
        self.displayedComponents = displayedComponents
    }
    
    public var body: some View {
        DatePicker(
            "",
            selection: $selection,
            displayedComponents: displayedComponents
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .tint(ColorTokens.accentPrimary)
        .padding(SpacingTokens.sm)
        .background(
            RoundedRectangle(cornerRadius: RadiusTokens.md)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: RadiusTokens.md)
                        .fill(Color.white.opacity(0.08))
                )
        )
    }
}

// MARK: - Date Range Picker

/// A date range picker for selecting start and end dates
public struct GlassDateRangePicker: View {
    
    @Binding private var startDate: Date
    @Binding private var endDate: Date
    private let startLabel: String
    private let endLabel: String
    
    @State private var isStartExpanded = false
    @State private var isEndExpanded = false
    
    public init(
        startDate: Binding<Date>,
        endDate: Binding<Date>,
        startLabel: String = "Start Date",
        endLabel: String = "End Date"
    ) {
        self._startDate = startDate
        self._endDate = endDate
        self.startLabel = startLabel
        self.endLabel = endLabel
    }
    
    public var body: some View {
        VStack(spacing: SpacingTokens.md) {
            // Start Date
            GlassDatePicker(
                selection: $startDate,
                label: startLabel
            )
            
            // End Date
            GlassDatePicker(
                selection: $endDate,
                label: endLabel
            )
        }
    }
}

// MARK: - Preview

#if DEBUG
struct GlassDatePicker_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LinearGradient(
                colors: [Color.indigo, Color.purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    GlassDatePicker(
                        selection: .constant(Date()),
                        label: "Select Date"
                    )
                    
                    GlassTimePicker(
                        selection: .constant(Date()),
                        label: "Select Time"
                    )
                    
                    GlassDatePicker(
                        selection: .constant(Date()),
                        label: "Date & Time",
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    
                    GlassInlineDatePicker(selection: .constant(Date()))
                }
                .padding()
            }
        }
    }
}
#endif

