//
//  TodaysWarriorsView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system
//

import SwiftUI
import Combine

/// View showing members who checked in today
struct TodaysWarriorsView: View {
    
    let groupId: String
    @StateObject private var viewModel: TodaysWarriorsViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(groupId: String) {
        self.groupId = groupId
        let groupRepository = FirebaseGroupRepository()
        let userRepository = FirebaseUserRepository()
        let userStatsService = UserStatsService(
            userRepository: userRepository,
            groupRepository: groupRepository
        )
        let checkInService = CheckInService(
            checkInRepository: FirebaseCheckInRepository(),
            groupRepository: groupRepository,
            userStatsService: userStatsService
        )
        _viewModel = StateObject(
            wrappedValue: TodaysWarriorsViewModel(
                groupId: groupId,
                checkInService: checkInService
            )
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView("加载中...")
                } else if viewModel.warriors.isEmpty {
                    emptyState
                } else {
                    warriorsList
                }
            }
            .navigationTitle("今日加班战士")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(Constants.Colors.primary)
                }
            }
            .task {
                await viewModel.loadWarriors()
            }
            .refreshable {
                await viewModel.loadWarriors()
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Text("😴")
                .font(.system(size: 80))
            
            Text("还没有人加班")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.primary)
            
            Text("成为第一个打卡的勇士吧！")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Warriors List
    
    private var warriorsList: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header with count
                HStack {
                    Text("共 \(viewModel.warriors.count) 人正在加班")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal, Constants.UI.padding)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                // List of warriors
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.warriors.enumerated()), id: \.element.member.id) { index, warrior in
                        WarriorRow(
                            member: warrior.member,
                            checkIn: warrior.checkIn,
                            rank: index + 1
                        )
                        
                        if index < viewModel.warriors.count - 1 {
                            Divider()
                                .padding(.leading, 70)
                        }
                    }
                }
                .background(Constants.Colors.cardBackground)
                .cornerRadius(Constants.UI.cornerRadius)
                .padding(.horizontal, Constants.UI.padding)
            }
            .padding(.bottom, 40)
        }
    }
}

/// Single warrior row
struct WarriorRow: View {
    let member: GroupMember
    let checkIn: CheckIn
    let rank: Int
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("\(rank)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(rankColor)
            }
            
            // User avatar
            UserAvatarView(
                user: member.user,
                size: 44
            )
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(member.user?.displayName ?? "用户")
                        .font(.system(size: 16, weight: .semibold))
                    
                    if member.role == .admin {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 12))
                            .foregroundColor(Constants.Colors.accent)
                    }
                }
                
                HStack(spacing: 4) {
                    Text(DateUtils.displayTime(from: checkIn.checkedInAt))
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    
                    // Show streak if > 0
                    if member.currentStreak > 1 {
                        Text("🔥\(member.currentStreak)")
                            .font(.system(size: 12))
                            .foregroundColor(Constants.Colors.primary)
                    }
                }
            }
            
            Spacer()
            
            // Medal for top 3
            if rank <= 3 {
                Text(medalEmoji(for: rank))
                    .font(.system(size: 32))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Helpers
    
    private var rankColor: Color {
        switch rank {
        case 1:
            return Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
        case 2:
            return Color(red: 0.75, green: 0.75, blue: 0.75) // Silver
        case 3:
            return Color(red: 0.80, green: 0.50, blue: 0.20) // Bronze
        default:
            return Constants.Colors.primary
        }
    }
    
    private func medalEmoji(for rank: Int) -> String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return ""
        }
    }
}

// MARK: - ViewModel

@MainActor
class TodaysWarriorsViewModel: ObservableObject {
    
    @Published var warriors: [(member: GroupMember, checkIn: CheckIn)] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let groupId: String
    private let checkInService: CheckInServiceProtocol
    
    init(groupId: String, checkInService: CheckInServiceProtocol) {
        self.groupId = groupId
        self.checkInService = checkInService
    }
    
    func loadWarriors() async {
        isLoading = true
        errorMessage = nil
        
        do {
            warriors = try await checkInService.getTodayWarriors(groupId: groupId)
            print("✅ Loaded \(warriors.count) warriors")
        } catch {
            errorMessage = "加载失败"
            print("❌ Error loading warriors: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Preview

#Preview {
    TodaysWarriorsView(groupId: "group123")
}
