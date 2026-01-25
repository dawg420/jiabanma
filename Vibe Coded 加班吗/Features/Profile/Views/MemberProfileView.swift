//
//  MemberProfileView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI
import Combine

/// View for displaying a member's profile and statistics
struct MemberProfileView: View {
    
    @StateObject private var viewModel: MemberProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Services
    private let titleService = TitleService()
    
    init(member: GroupMember) {
        _viewModel = StateObject(wrappedValue: MemberProfileViewModel(member: member))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with avatar and name
                    headerSection
                    
                    // Statistics grid
                    statsGrid
                    
                    // Calendar heatmap
                    if !viewModel.checkInDates.isEmpty {
                        CalendarHeatmap(checkInDates: viewModel.checkInDates)
                            .padding(.horizontal)
                    }
                    
                    // Loading state
                    if viewModel.isLoading {
                        ProgressView("加载打卡历史...")
                            .padding()
                    }
                    
                    // Error state
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(Constants.Colors.error)
                            .padding()
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
            .navigationTitle("个人资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadCheckInHistory()
            }
        }
    }
    
    // MARK: - Subviews
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Avatar
            avatar
            
            // Display Name
            Text(viewModel.displayName)
                .font(.title2)
                .fontWeight(.bold)
            
            // Current Title Badge
            if let title = titleService.getCurrentTitle(for: viewModel.member) {
                AnimatedTitleBadge(title: title, size: .large, style: .filled)
            }
            
            // Milestone Badge (optional)
            if let milestone = titleService.getMilestoneBadge(for: viewModel.member) {
                VStack(spacing: 8) {
                    Text("里程碑成就")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    TitleBadge(title: milestone, size: .medium, style: .filled)
                }
                .padding(.top, 4)
            }
            
            // Bio
            if let bio = viewModel.bio, !bio.isEmpty {
                Text(bio)
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
    
    private var avatar: some View {
        ZStack {
            if let avatarURL = viewModel.avatarURL,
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
        .frame(width: Constants.UI.avatarLarge, height: Constants.UI.avatarLarge)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Constants.Colors.primary, Constants.Colors.accent],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
        )
        .shadow(color: Constants.Colors.primary.opacity(0.3), radius: 10, x: 0, y: 5)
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
                Text(viewModel.displayName.prefix(1).uppercased())
                    .font(.system(size: 36))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            )
    }
    
    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ForEach(viewModel.stats, id: \.title) { stat in
                statCard(title: stat.title, value: stat.value)
            }
        }
        .padding(.horizontal)
    }
    
    private func statCard(title: String, value: String) -> some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.primary)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
    }
}

// MARK: - Preview

#Preview {
    MemberProfileView(
        member: GroupMember(
            id: "1",
            userId: "user1",
            groupId: "group1",
            totalCheckIns: 42,
            currentStreak: 7,
            longestStreak: 15,
            user: User(
                id: "user1",
                displayName: "张三",
                phoneNumber: "+86 138 0000 0000",
                bio: "努力加班，努力生活 💼"
            )
        )
    )
}
