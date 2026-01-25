//
//  TitleBadge.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Visual component for displaying user titles
/// Pill-shaped badge with emoji and name
struct TitleBadge: View {
    
    // MARK: - Properties
    
    let title: Title
    let size: BadgeSize
    let style: BadgeStyle
    
    // MARK: - Initialization
    
    init(
        title: Title,
        size: BadgeSize = .medium,
        style: BadgeStyle = .filled
    ) {
        self.title = title
        self.size = size
        self.style = style
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: size.spacing) {
            Text(title.emoji)
                .font(size.emojiFont)
            
            Text(title.name)
                .font(size.textFont)
                .fontWeight(size.fontWeight)
        }
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .background(backgroundView)
        .overlay(borderView)
        .clipShape(Capsule())
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .filled:
            // Gradient background based on title type
            LinearGradient(
                colors: gradientColors,
                startPoint: .leading,
                endPoint: .trailing
            )
            
        case .outlined:
            Color.clear
            
        case .subtle:
            backgroundColorForType
                .opacity(0.15)
        }
    }
    
    @ViewBuilder
    private var borderView: some View {
        if style == .outlined || style == .subtle {
            Capsule()
                .strokeBorder(borderColor, lineWidth: size.borderWidth)
        }
    }
    
    // MARK: - Colors
    
    private var gradientColors: [Color] {
        switch title.type {
        case .streak:
            return [
                Color(hex: "FF6B35"), // Primary orange
                Color(hex: "FF8C42")  // Lighter orange
            ]
        case .antiStreak:
            return [
                Color(hex: "5E60CE"), // Purple
                Color(hex: "7400B8")  // Deep purple
            ]
        case .milestone:
            return [
                Color(hex: "FFCE45"), // Gold
                Color(hex: "FFD700")  // Bright gold
            ]
        }
    }
    
    private var backgroundColorForType: Color {
        switch title.type {
        case .streak:
            return Color(hex: "FF6B35") // Primary
        case .antiStreak:
            return Color(hex: "5E60CE") // Purple
        case .milestone:
            return Color(hex: "FFCE45") // Accent gold
        }
    }
    
    private var borderColor: Color {
        switch title.type {
        case .streak:
            return Color(hex: "FF6B35")
        case .antiStreak:
            return Color(hex: "5E60CE")
        case .milestone:
            return Color(hex: "FFCE45")
        }
    }
    
    // MARK: - Size Configuration
    
    enum BadgeSize {
        case small
        case medium
        case large
        
        var emojiFont: Font {
            switch self {
            case .small: return .caption
            case .medium: return .body
            case .large: return .title3
            }
        }
        
        var textFont: Font {
            switch self {
            case .small: return .caption2
            case .medium: return .subheadline
            case .large: return .headline
            }
        }
        
        var fontWeight: Font.Weight {
            switch self {
            case .small: return .medium
            case .medium: return .semibold
            case .large: return .bold
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 12
            case .large: return 16
            }
        }
        
        var verticalPadding: CGFloat {
            switch self {
            case .small: return 4
            case .medium: return 6
            case .large: return 10
            }
        }
        
        var spacing: CGFloat {
            switch self {
            case .small: return 4
            case .medium: return 6
            case .large: return 8
            }
        }
        
        var borderWidth: CGFloat {
            switch self {
            case .small: return 1
            case .medium: return 1.5
            case .large: return 2
            }
        }
    }
    
    // MARK: - Style Configuration
    
    enum BadgeStyle {
        case filled   // Gradient background with white text
        case outlined // Transparent background with colored border
        case subtle   // Light tinted background with border
    }
}

// MARK: - Animated Badge Variants

/// Badge with appear animation
struct AnimatedTitleBadge: View {
    let title: Title
    let size: TitleBadge.BadgeSize
    let style: TitleBadge.BadgeStyle
    
    @State private var isVisible = false
    
    init(
        title: Title,
        size: TitleBadge.BadgeSize = .medium,
        style: TitleBadge.BadgeStyle = .filled
    ) {
        self.title = title
        self.size = size
        self.style = style
    }
    
    var body: some View {
        TitleBadge(title: title, size: size, style: style)
            .scaleEffect(isVisible ? 1.0 : 0.5)
            .opacity(isVisible ? 1.0 : 0.0)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    isVisible = true
                }
            }
    }
}

/// Badge with celebration effect (for title upgrades)
struct CelebrationTitleBadge: View {
    let title: Title
    let size: TitleBadge.BadgeSize
    
    @State private var isAnimating = false
    
    var body: some View {
        TitleBadge(title: title, size: size, style: .filled)
            .scaleEffect(isAnimating ? 1.1 : 1.0)
            .shadow(
                color: Color(hex: "FFCE45").opacity(isAnimating ? 0.6 : 0.0),
                radius: isAnimating ? 20 : 0
            )
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 0.6)
                    .repeatCount(3, autoreverses: true)
                ) {
                    isAnimating = true
                }
            }
    }
}

// MARK: - Title Comparison Badge (for change notifications)

/// Shows previous and new titles with arrow
struct TitleChangeBadge: View {
    let previousTitle: Title?
    let newTitle: Title?
    let isUpgrade: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            if let prev = previousTitle {
                TitleBadge(title: prev, size: .small, style: .outlined)
            } else {
                Text("无称号")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Image(systemName: isUpgrade ? "arrow.right.circle.fill" : "arrow.right.circle")
                .foregroundStyle(isUpgrade ? .green : .orange)
                .imageScale(.medium)
            
            if let new = newTitle {
                TitleBadge(title: new, size: .small, style: .filled)
            } else {
                Text("无称号")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Helper Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Previews

#Preview("Streak Titles") {
    VStack(spacing: 16) {
        ForEach(Title.streakTitles) { title in
            TitleBadge(title: title, size: .medium, style: .filled)
        }
    }
    .padding()
}

#Preview("Anti-Streak Titles") {
    VStack(spacing: 16) {
        ForEach(Title.antiStreakTitles) { title in
            TitleBadge(title: title, size: .medium, style: .filled)
        }
    }
    .padding()
}

#Preview("Milestone Badges") {
    VStack(spacing: 16) {
        ForEach(Title.milestoneBadges) { title in
            TitleBadge(title: title, size: .medium, style: .filled)
        }
    }
    .padding()
}

#Preview("Size Variants") {
    VStack(spacing: 16) {
        let exampleTitle = Title.streakTitles[1] // 内卷先锋
        
        TitleBadge(title: exampleTitle, size: .small, style: .filled)
        TitleBadge(title: exampleTitle, size: .medium, style: .filled)
        TitleBadge(title: exampleTitle, size: .large, style: .filled)
    }
    .padding()
}

#Preview("Style Variants") {
    VStack(spacing: 16) {
        let exampleTitle = Title.streakTitles[1]
        
        TitleBadge(title: exampleTitle, size: .medium, style: .filled)
        TitleBadge(title: exampleTitle, size: .medium, style: .outlined)
        TitleBadge(title: exampleTitle, size: .medium, style: .subtle)
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Animated Badge") {
    AnimatedTitleBadge(title: Title.streakTitles[2], size: .large)
        .padding()
}

#Preview("Celebration Badge") {
    CelebrationTitleBadge(title: Title.streakTitles[3], size: .large)
        .padding()
}

#Preview("Title Change Badge - Upgrade") {
    TitleChangeBadge(
        previousTitle: Title.streakTitles[0],
        newTitle: Title.streakTitles[1],
        isUpgrade: true
    )
    .padding()
}

#Preview("Title Change Badge - Downgrade") {
    TitleChangeBadge(
        previousTitle: Title.streakTitles[1],
        newTitle: Title.streakTitles[0],
        isUpgrade: false
    )
    .padding()
}

#Preview("Title Change Badge - New Title") {
    TitleChangeBadge(
        previousTitle: nil,
        newTitle: Title.streakTitles[0],
        isUpgrade: true
    )
    .padding()
}
