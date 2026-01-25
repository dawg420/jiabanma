//
//  TitleCelebrationView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Celebration modal shown when user earns or upgrades a title
struct TitleCelebrationView: View {
    let titleChange: TitleChange?
    @Environment(\.dismiss) private var dismiss
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Celebration emoji
            Text("🎉")
                .font(.system(size: 80))
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6).repeatForever(autoreverses: true), value: isAnimating)
            
            // Title
            Text(celebrationTitle)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            // Title change badge
            if let change = titleChange {
                TitleChangeBadge(
                    previousTitle: change.previousTitle,
                    newTitle: change.newTitle,
                    isUpgrade: change.isUpgrade
                )
                .padding(.horizontal)
            }
            
            // Description
            VStack(spacing: 8) {
                if let newTitle = titleChange?.newTitle {
                    Text(newTitle.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    encouragementText
                } else if let change = titleChange, !change.isUpgrade {
                    Text("称号已更新")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Dismiss button
            Button {
                dismiss()
            } label: {
                Text(buttonText)
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(buttonColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .presentationDetents([.height(450)])
        .presentationDragIndicator(.visible)
        .onAppear {
            isAnimating = true
        }
    }
    
    // MARK: - Computed Properties
    
    private var celebrationTitle: String {
        if let change = titleChange {
            if change.isUpgrade {
                return "称号升级！"
            } else if change.previousTitle != nil && change.newTitle != nil {
                return "称号已更新"
            } else if change.newTitle != nil {
                return "获得新称号！"
            } else {
                return "称号已失去"
            }
        }
        return "称号变化"
    }
    
    @ViewBuilder
    private var encouragementText: some View {
        if let change = titleChange, change.isUpgrade {
            if let newTitle = change.newTitle {
                switch newTitle.threshold {
                case 3:
                    Text("你已迈出加班的第一步！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                case 5:
                    Text("继续努力，向下一个称号前进！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                case 7:
                    Text("你真是个牛马！保持下去！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                case 10:
                    Text("战神降临！你就是加班之王！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                case 15:
                    Text("007传奇！无人能及！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                case 30:
                    Text("永动机成就达成！你已经超越人类！")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                default:
                    Text("继续加油！💪")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            } else {
                Text("继续加油！💪")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private var buttonText: String {
        if let change = titleChange, change.isUpgrade {
            return "太棒了！"
        } else {
            return "知道了"
        }
    }
    
    private var buttonColor: Color {
        if let change = titleChange, change.isUpgrade {
            return Color(hex: "FF6B35") // Primary orange
        } else {
            return Color(hex: "5E60CE") // Purple
        }
    }
}

// MARK: - Previews

#Preview("Title Upgrade - First Title") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: nil,
            newTitle: Title.streakTitles[0], // 卷王学徒
            isUpgrade: true
        )
    )
}

#Preview("Title Upgrade - Next Tier") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[0], // 卷王学徒
            newTitle: Title.streakTitles[1], // 内卷先锋
            isUpgrade: true
        )
    )
}

#Preview("Title Upgrade - Max Tier") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[4], // 007传奇
            newTitle: Title.streakTitles[5], // 永动机
            isUpgrade: true
        )
    )
}

#Preview("Title Downgrade") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[1], // 内卷先锋
            newTitle: Title.streakTitles[0], // 卷王学徒
            isUpgrade: false
        )
    )
}

#Preview("Title Lost") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[0], // 卷王学徒
            newTitle: nil,
            isUpgrade: false
        )
    )
}

#Preview("Switch to Anti-Streak") {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[0], // 卷王学徒
            newTitle: Title.antiStreakTitles[0], // 摸鱼达人
            isUpgrade: false
        )
    )
}
