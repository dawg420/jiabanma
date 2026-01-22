//
//  LeaderboardView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI
import Combine

/// Main leaderboard view displaying rankings
struct LeaderboardView: View {
    
    @StateObject private var viewModel: LeaderboardViewModel
    @State private var selectedMember: GroupMember?
    @State private var showMemberProfile = false
    
    init(groupId: String, currentUserId: String) {
        _viewModel = StateObject(wrappedValue: LeaderboardViewModel(
            groupId: groupId,
            currentUserId: currentUserId
        ))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Segmented Control for leaderboard type
            leaderboardTypePicker
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 12)
            
            // Content
            if viewModel.isLoading && viewModel.leaderboard.isEmpty {
                loadingView
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else if viewModel.leaderboard.isEmpty {
                emptyView
            } else {
                leaderboardList
            }
        }
        .navigationTitle("排行榜")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadLeaderboard()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .sheet(isPresented: $showMemberProfile) {
            if let member = selectedMember {
                MemberProfileView(member: member)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var leaderboardTypePicker: some View {
        Picker("排行榜类型", selection: $viewModel.selectedType) {
            Text("总加班").tag(LeaderboardType.total)
            Text("连续加班").tag(LeaderboardType.streak)
            Text("摸鱼天数").tag(LeaderboardType.antiStreak)
        }
        .pickerStyle(.segmented)
    }
    
    private var leaderboardList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                // Current User Rank Card (if not in top visible)
                if let rank = viewModel.currentUserRank, rank > 3 {
                    currentUserRankCard(rank: rank)
                        .padding(.horizontal)
                        .padding(.top, 8)
                }
                
                // Leaderboard rows
                ForEach(viewModel.leaderboard) { rankedMember in
                    LeaderboardRow(
                        rankedMember: rankedMember,
                        isCurrentUser: viewModel.isCurrentUser(rankedMember.member),
                        onTap: {
                            selectedMember = rankedMember.member
                            showMemberProfile = true
                        }
                    )
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 12)
        }
    }
    
    private func currentUserRankCard(rank: Int) -> some View {
        HStack {
            Image(systemName: "person.fill")
                .foregroundColor(Constants.Colors.primary)
            
            Text("你的排名：")
                .font(.subheadline)
                .foregroundColor(Constants.Colors.textSecondary)
            
            Text("#\(rank)")
                .font(.headline)
                .foregroundColor(Constants.Colors.primary)
            
            Spacer()
            
            Image(systemName: "arrow.down")
                .foregroundColor(Constants.Colors.textSecondary)
                .font(.caption)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                .fill(Constants.Colors.primary.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                .stroke(Constants.Colors.primary, lineWidth: 1)
        )
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("加载排行榜中...")
                .font(.subheadline)
                .foregroundColor(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(Constants.Colors.error)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(Constants.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: {
                Task {
                    await viewModel.refresh()
                }
            }) {
                Text("重试")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 120, height: 44)
                    .background(Constants.Colors.primary)
                    .cornerRadius(Constants.UI.cornerRadius)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: emptyStateIcon)
                .font(.system(size: 64))
                .foregroundColor(Constants.Colors.textSecondary.opacity(0.5))
            
            Text(viewModel.selectedType.emptyMessage)
                .font(.headline)
                .foregroundColor(Constants.Colors.textSecondary)
            
            Text(emptyStateSubtitle)
                .font(.subheadline)
                .foregroundColor(Constants.Colors.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Computed Properties
    
    private var emptyStateIcon: String {
        switch viewModel.selectedType {
        case .total:
            return "chart.bar.fill"
        case .streak:
            return "flame.fill"
        case .antiStreak:
            return "figure.surfing"
        }
    }
    
    private var emptyStateSubtitle: String {
        switch viewModel.selectedType {
        case .total:
            return "开始你的第一次加班打卡吧！"
        case .streak:
            return "连续打卡，成为加班之王！"
        case .antiStreak:
            return "继续保持，大家都在努力工作！"
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        LeaderboardView(groupId: "group1", currentUserId: "user1")
    }
}
