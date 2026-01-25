//
//  LeaderboardRow.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Row component for displaying a member in the leaderboard
struct LeaderboardRow: View {
    let rankedMember: RankedMember
    let isCurrentUser: Bool
    let onTap: () -> Void
    
    // MARK: - Services
    private let titleService = TitleService()
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Rank Badge
                rankBadge
                
                // Avatar
                avatar
                
                // User Info
                VStack(alignment: .leading, spacing: 4) {
                    // Name and Title Badge
                    Text(rankedMember.member.user?.displayName ?? "Unknown")
                        .font(.headline)
                        .foregroundColor(isCurrentUser ? Constants.Colors.primary : Constants.Colors.textPrimary)
                    
                    // Title Badge
                    if let title = titleService.getCurrentTitle(for: rankedMember.member) {
                        TitleBadge(title: title, size: .small, style: .filled)
                    }
                    
                    Text(scoreText)
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                
                Spacer()
                
                // Score Display
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(rankedMember.score)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(isCurrentUser ? Constants.Colors.primary : Constants.Colors.textPrimary)
                    
                    Text("天")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                    .fill(isCurrentUser ? Constants.Colors.primary.opacity(0.1) : Constants.Colors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                    .stroke(isCurrentUser ? Constants.Colors.primary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Subviews
    
    private var rankBadge: some View {
        ZStack {
            if let medal = rankedMember.medal {
                // Medal emoji for top 3
                Text(medal)
                    .font(.system(size: 32))
            } else {
                // Number for others
                Circle()
                    .fill(Constants.Colors.secondary.opacity(0.1))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text("#\(rankedMember.rank)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Constants.Colors.textSecondary)
                    )
            }
        }
        .frame(width: 40, height: 40)
    }
    
    private var avatar: some View {
        ZStack {
            if let avatarURL = rankedMember.member.user?.avatarURL,
               let url = URL(string: avatarURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        defaultAvatar
                    @unknown default:
                        defaultAvatar
                    }
                }
            } else {
                defaultAvatar
            }
        }
        .frame(width: Constants.UI.avatarMedium, height: Constants.UI.avatarMedium)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(isCurrentUser ? Constants.Colors.primary : Color.gray.opacity(0.2), lineWidth: 2)
        )
    }
    
    private var defaultAvatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Constants.Colors.primary, Constants.Colors.accent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Text(rankedMember.member.user?.displayName.prefix(1).uppercased() ?? "?")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            )
    }
    
    private var scoreText: String {
        let member = rankedMember.member
        
        if rankedMember.score == 0 {
            return "还未开始"
        }
        
        // Add longest streak info if available and relevant
        if member.longestStreak > 0 && member.longestStreak > member.currentStreak {
            return "最长连续 \(member.longestStreak) 天"
        }
        
        return "总共 \(member.totalCheckIns) 次"
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        LeaderboardRow(
            rankedMember: RankedMember(
                id: "1",
                member: GroupMember(
                    id: "1",
                    userId: "user1",
                    groupId: "group1",
                    totalCheckIns: 42,
                    currentStreak: 7,
                    longestStreak: 10,
                    user: User(
                        id: "user1",
                        displayName: "张三",
                        phoneNumber: "+86 138 0000 0000"
                    )
                ),
                rank: 1,
                score: 42
            ),
            isCurrentUser: false,
            onTap: {}
        )
        
        LeaderboardRow(
            rankedMember: RankedMember(
                id: "2",
                member: GroupMember(
                    id: "2",
                    userId: "user2",
                    groupId: "group1",
                    totalCheckIns: 35,
                    currentStreak: 5,
                    longestStreak: 8,
                    user: User(
                        id: "user2",
                        displayName: "李四",
                        phoneNumber: "+86 138 0000 0001"
                    )
                ),
                rank: 2,
                score: 35
            ),
            isCurrentUser: true,
            onTap: {}
        )
        
        LeaderboardRow(
            rankedMember: RankedMember(
                id: "3",
                member: GroupMember(
                    id: "3",
                    userId: "user3",
                    groupId: "group1",
                    totalCheckIns: 28,
                    currentStreak: 3,
                    longestStreak: 6,
                    user: User(
                        id: "user3",
                        displayName: "王五",
                        phoneNumber: "+86 138 0000 0002"
                    )
                ),
                rank: 3,
                score: 28
            ),
            isCurrentUser: false,
            onTap: {}
        )
        
        LeaderboardRow(
            rankedMember: RankedMember(
                id: "4",
                member: GroupMember(
                    id: "4",
                    userId: "user4",
                    groupId: "group1",
                    totalCheckIns: 20,
                    currentStreak: 2,
                    longestStreak: 5,
                    user: User(
                        id: "user4",
                        displayName: "赵六",
                        phoneNumber: "+86 138 0000 0003"
                    )
                ),
                rank: 4,
                score: 20
            ),
            isCurrentUser: false,
            onTap: {}
        )
    }
    .padding()
}
