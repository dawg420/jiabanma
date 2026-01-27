//
//  GroupDetailView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// Detailed view of a group
struct GroupDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: GroupDetailViewModel
    
    // MARK: - Services
    private let titleService = TitleService()
    
    init(group: Group, authService: AuthService) {
        let groupRepository = FirebaseGroupRepository()
        let userRepository = FirebaseUserRepository()
        let groupService = GroupService(
            groupRepository: groupRepository,
            userRepository: userRepository
        )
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
            wrappedValue: GroupDetailViewModel(
                group: group,
                groupService: groupService,
                authService: authService,
                checkInService: checkInService
            )
        )
    }
    
    var body: some View {
        ZStack {
            // Background
            Constants.Colors.backgroundLight
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Group header
                    GroupHeaderCard(
                        group: viewModel.group,
                        isAdmin: viewModel.isAdmin
                    )
                    
                    // Check-in section
                    checkInSection
                    
                    // Your Title section
                    yourTitleSection
                    
                    // Today's warriors section (always visible)
                    todaysWarriorsSection
                    
                    // Leaderboard button
                    leaderboardButton
                    
                    // Members section
                    MembersSection(
                        members: viewModel.members,
                        isLoading: viewModel.isLoading
                    )
                }
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .refreshable {
                await viewModel.refreshMembers()
            }
            
            // Confetti overlay
            if viewModel.showConfetti {
                ConfettiView(isActive: viewModel.showConfetti)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            viewModel.showConfetti = false
                        }
                    }
            }
            
            // Success toast
            if let message = viewModel.successMessage {
                VStack {
                    Spacer()
                    Text(message)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Constants.Colors.success)
                        .cornerRadius(25)
                        .shadow(radius: 10)
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: viewModel.successMessage)
            }
        }
        .navigationTitle(viewModel.group.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.showSettingsSheet()
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundColor(Constants.Colors.primary)
                }
            }
        }
        .sheet(isPresented: $viewModel.showSettings) {
            GroupSettingsView(
                group: viewModel.group,
                isAdmin: viewModel.isAdmin,
                onLeave: {
                    Task {
                        let success = await viewModel.leaveGroup()
                        if success {
                            dismiss()
                        }
                    }
                },
                onDelete: {
                    // Group was deleted, dismiss this view
                    dismiss()
                },
                onUpdate: { updatedGroup in
                    // Update the local group
                    viewModel.group = updatedGroup
                }
            )
        }
        .sheet(isPresented: $viewModel.showTodaysWarriors) {
            TodaysWarriorsView(groupId: viewModel.group.id)
        }
        .sheet(isPresented: $viewModel.showTitleCelebration) {
            TitleCelebrationView(titleChange: viewModel.titleChange)
                .onDisappear {
                    viewModel.titleChange = nil
                }
        }
        .alert("错误", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("确定", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .alert("称号已更新", isPresented: .constant(viewModel.titleChange != nil && !viewModel.showTitleCelebration)) {
            Button("确定") {
                viewModel.titleChange = nil
            }
        } message: {
            if let change = viewModel.titleChange {
                if let newTitle = change.newTitle {
                    Text("你的称号变为：\(newTitle.displayName)")
                } else {
                    Text("你失去了称号")
                }
            }
        }
        .task {
            await viewModel.loadMembers()
            await viewModel.loadCheckInStatus()
        }
    }
    
    // MARK: - Check-in Section
    
    private var checkInSection: some View {
        VStack(spacing: 16) {
            // The big button
            JiabanButton(
                isCheckedIn: viewModel.isCheckedInToday,
                canCheckIn: viewModel.canCheckIn
            ) {
                Task {
                    await viewModel.performCheckIn()
                }
            }
            
            // Undo button (if within 30 minutes)
            if viewModel.canUndoCheckIn {
                Button {
                    Task {
                        await viewModel.undoCheckIn()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.uturn.backward")
                        Text("撤销打卡")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Constants.Colors.error)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Constants.Colors.error.opacity(0.1))
                    .cornerRadius(20)
                }
            }
            
            // Check-in info
            if let checkIn = viewModel.todayCheckIn {
                Text("打卡时间：\(DateUtils.displayTime(from: checkIn.checkedInAt))")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            } else if !viewModel.canCheckIn, let message = viewModel.checkInValidationMessage {
                Text(message)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
        .padding(.horizontal, Constants.UI.padding)
    }
    
    // MARK: - Today's Warriors Section
    
    private var todaysWarriorsSection: some View {
        Button {
            viewModel.showWarriorsSheet()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("今日加班战士")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    if viewModel.todayWarriorsCount == 0 {
                        Text("今天还没有人打卡")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    } else if viewModel.todayWarriorsCount == 1 {
                        Text("已有 1 人打卡")
                            .font(.system(size: 13))
                            .foregroundColor(Constants.Colors.primary)
                    } else {
                        Text("已有 \(viewModel.todayWarriorsCount) 人打卡")
                            .font(.system(size: 13))
                            .foregroundColor(Constants.Colors.primary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .padding(.horizontal, Constants.UI.padding)
        }
    }
    
    // MARK: - Your Title Section
    
    private var yourTitleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(Constants.Colors.accent)
                Text("当前称号")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
            }
            
            if let currentMember = viewModel.currentMember {
                // Debug: Print member stats
                let _ = print("📊 yourTitleSection - Member found: \(currentMember.userId)")
                let _ = print("📊 Streak: \(currentMember.currentStreak), Anti-streak: \(currentMember.currentAntiStreak)")
                let _ = print("📊 LastCheckIn: \(currentMember.lastCheckInDate ?? "nil")")
                
                if let title = titleService.getCurrentTitle(for: currentMember) {
                    let _ = print("✅ Title found: \(title.displayName)")
                    HStack(alignment: .top, spacing: 12) {
                        TitleBadge(title: title, size: .medium, style: .filled)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(title.description)
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                        
                        if title.type == .streak {
                            Text("连续加班 \(currentMember.currentStreak) 天")
                                .font(.caption2)
                                .foregroundColor(Constants.Colors.primary)
                        } else if title.type == .antiStreak {
                            Text("连续摸鱼 \(currentMember.currentAntiStreak) 天")
                                .font(.caption2)
                                .foregroundColor(Color(hex: "5E60CE"))
                        }
                    }
                }
                .padding()
                .background(Constants.Colors.cardBackground)
                .cornerRadius(Constants.UI.cornerRadius)
            } else {
                let _ = print("⚠️ No title - streak/anti-streak < 3")
                HStack {
                    Text("连续加班3天即可获得首个称号！")
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.textSecondary)
                    Spacer()
                    Image(systemName: "flame.fill")
                        .foregroundColor(Constants.Colors.accent.opacity(0.5))
                }
                .padding()
                .background(Constants.Colors.cardBackground)
                .cornerRadius(Constants.UI.cornerRadius)
            }
        } else {
            let _ = print("❌ No currentMember found in viewModel")
            HStack {
                Text("连续加班3天即可获得首个称号！")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                Spacer()
                Image(systemName: "flame.fill")
                    .foregroundColor(Constants.Colors.accent.opacity(0.5))
            }
            .padding()
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
        }
        }
        .padding(.horizontal, Constants.UI.padding)
    }
    
    // MARK: - Leaderboard Button
    
    private var leaderboardButton: some View {
        NavigationLink {
            if let currentUserId = viewModel.currentUserId {
                LeaderboardView(groupId: viewModel.group.id, currentUserId: currentUserId)
            }
        } label: {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Constants.Colors.accent)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("排行榜")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("查看成员排名")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .padding(.horizontal, Constants.UI.padding)
        }
    }
}

/// Group header card showing main info
struct GroupHeaderCard: View {
    let group: Group
    let isAdmin: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Description
            if let description = group.description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
            
            // Stats grid
            HStack(spacing: 20) {
                InfoItem(
                    icon: "person.2.fill",
                    title: "成员",
                    value: "\(group.memberCount)"
                )
                
                InfoItem(
                    icon: "clock.fill",
                    title: "打卡时间",
                    value: "\(group.checkInStartHour):00"
                )
                
                InfoItem(
                    icon: group.createdBy == "" ? "calendar" : "crown.fill",
                    title: isAdmin ? "管理员" : "创建于",
                    value: isAdmin ? "你" : group.createdAt.formatted(.dateTime.month().day())
                )
            }
            
            // Invite code (only for admin)
            if isAdmin {
                Divider()
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("邀请码")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Text(group.inviteCode)
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(Constants.Colors.primary)
                    }
                    
                    Spacer()
                    
                    Button {
                        UIPasteboard.general.string = group.inviteCode
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.on.doc")
                            Text("复制")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Constants.Colors.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Constants.Colors.primary.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding(16)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
        .padding(.horizontal, Constants.UI.padding)
    }
}

/// Info item component
struct InfoItem: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Constants.Colors.primary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Members list section
struct MembersSection: View {
    let members: [GroupMember]
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("成员 (\(members.count))")
                .font(.system(size: 18, weight: .bold))
                .padding(.horizontal, Constants.UI.padding)
            
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if members.isEmpty {
                Text("暂无成员")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                VStack(spacing: 0) {
                    ForEach(members) { member in
                        MemberRow(member: member)
                        
                        if member.id != members.last?.id {
                            Divider()
                                .padding(.leading, 60)
                        }
                    }
                }
                .background(Constants.Colors.cardBackground)
                .cornerRadius(Constants.UI.cornerRadius)
                .padding(.horizontal, Constants.UI.padding)
            }
        }
    }
}

/// Single member row
struct MemberRow: View {
    let member: GroupMember
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            UserAvatarView(
                user: member.user,
                size: 44
            )
            
            // Info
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
                
                Text("加入于 \(member.joinedAt.formatted(.dateTime.month().day()))")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Stats (placeholder)
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(member.totalCheckIns)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Constants.Colors.primary)
                
                Text("次打卡")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    NavigationStack {
        GroupDetailView(
            group: Group(
                id: "1",
                name: "产品组",
                description: "我们是最卷的产品组",
                inviteCode: "ABC123",
                createdBy: "user1",
                createdAt: Date(),
                memberCount: 5,
                checkInStartHour: 18
            ),
            authService: AuthService()
        )
    }
}
