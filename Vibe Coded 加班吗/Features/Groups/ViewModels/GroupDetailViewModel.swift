//
//  GroupDetailViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system + User stats aggregation
//

import Foundation
import Combine

/// ViewModel for group detail screen
@MainActor
class GroupDetailViewModel: ObservableObject {
    
    @Published var group: Group
    @Published var members: [GroupMember] = []
    @Published var currentMember: GroupMember?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showSettings: Bool = false
    @Published var showLeaveConfirmation: Bool = false
    
    // Check-in related
    @Published var todayCheckIn: CheckIn?
    @Published var todayWarriors: [(member: GroupMember, checkIn: CheckIn)] = []
    @Published var showConfetti: Bool = false
    @Published var successMessage: String?
    @Published var showTodaysWarriors: Bool = false
    
    // Title change tracking
    @Published var titleChange: TitleChange?
    @Published var showTitleCelebration: Bool = false
    
    private let groupService: GroupServiceProtocol
    private let authService: AuthServiceProtocol
    private let checkInService: CheckInServiceProtocol
    private let titleService = TitleService()
    
    init(
        group: Group,
        groupService: GroupServiceProtocol,
        authService: AuthServiceProtocol,
        checkInService: CheckInServiceProtocol
    ) {
        self.group = group
        self.groupService = groupService
        self.authService = authService
        self.checkInService = checkInService
    }
    
    var currentUserId: String? {
        return authService.currentUser?.id
    }
    
    var isAdmin: Bool {
        return currentMember?.role == .admin
    }
    
    var memberCount: Int {
        return members.count
    }
    
    var isCheckedInToday: Bool {
        return todayCheckIn != nil
    }
    
    var canCheckIn: Bool {
        return checkInService.canCheckIn().canCheckIn
    }
    
    var canUndoCheckIn: Bool {
        guard let checkIn = todayCheckIn else { return false }
        return checkInService.canUndo(checkIn: checkIn)
    }
    
    var checkInValidationMessage: String? {
        return checkInService.canCheckIn().reason
    }
    
    var todayWarriorsCount: Int {
        return todayWarriors.count
    }
    
    // MARK: - Title Methods
    
    /// Get the current title for a member (computed from their check-in stack)
    func getCurrentTitle(for member: GroupMember) -> Title? {
        return titleService.getCurrentTitle(for: member)
    }
    
    // MARK: - Actions
    
    func loadMembers() async {
        isLoading = true
        errorMessage = nil
        
        do {
            members = try await groupService.getGroupMembers(groupId: group.id)
            
            print("🔍 loadMembers - Total members loaded: \(members.count)")
            print("🔍 Current userId from auth: \(currentUserId ?? "nil")")
            
            // Debug: Print all member IDs and their stats
            for member in members {
                print("🔍 Member - id: \(member.id), userId: \(member.userId), name: \(member.user?.displayName ?? "unknown")")
                print("   Check-ins: \(member.totalCheckIns), Streak: \(member.currentStreak), AntiStreak: \(member.currentAntiStreak)")
            }
            
            // Find current user's membership
            if let userId = currentUserId {
                currentMember = members.first { $0.id == userId || $0.userId == userId }
                
                if let member = currentMember {
                    print("✅ Current member stats - Streak: \(member.currentStreak), Anti-streak: \(member.currentAntiStreak), Total: \(member.totalCheckIns)")
                    
                    // Get and print current title
                    if let title = getCurrentTitle(for: member) {
                        print("✅ Current title: \(title.displayName) (threshold: \(title.threshold))")
                    } else {
                        print("ℹ️ No title yet (need 3+ streak/anti-streak)")
                    }
                } else {
                    print("❌ currentMember is nil")
                }
            } else {
                print("❌ currentUserId is nil!")
            }
            
            print("✅ Loaded \(members.count) members")
        } catch {
            errorMessage = "加载成员失败"
            print("❌ Error loading members: \(error)")
        }
        
        isLoading = false
    }
    
    func loadCheckInStatus() async {
        guard let userId = currentUserId else { return }
        
        do {
            todayCheckIn = try await checkInService.getTodayCheckIn(
                userId: userId,
                groupId: group.id
            )
            
            // Load today's warriors list
            todayWarriors = try await checkInService.getTodayWarriors(groupId: group.id)
            
            print("✅ Check-in status loaded. Checked in: \(isCheckedInToday), Warriors: \(todayWarriorsCount)")
        } catch {
            print("❌ Error loading check-in status: \(error)")
        }
    }
    
    func refreshMembers() async {
        await loadMembers()
        await loadCheckInStatus()
    }
    
    func performCheckIn() async {
        guard let userId = currentUserId else { return }
        
        // Capture previous stats for title change detection
        let previousStreak = currentMember?.currentStreak ?? 0
        let previousAntiStreak = currentMember?.currentAntiStreak ?? 0
        
        isLoading = true
        errorMessage = nil
        
        do {
            let checkIn = try await checkInService.performCheckIn(
                userId: userId,
                groupId: group.id
            )
            
            todayCheckIn = checkIn
            
            // Reload members to update stats (check-in stack is updated)
            await loadMembers()
            
            // Reload the warriors list
            todayWarriors = try await checkInService.getTodayWarriors(groupId: group.id)
            
            // Check for title change
            if let member = currentMember {
                let change = titleService.checkTitleChange(
                    previousStreak: previousStreak,
                    previousAntiStreak: previousAntiStreak,
                    newStreak: member.currentStreak,
                    newAntiStreak: member.currentAntiStreak
                )
                
                if let change = change, change.hasChanged {
                    titleChange = change
                    showTitleCelebration = change.isUpgrade
                }
            }
            
            // Show success animation
            showConfetti = true
            successMessage = "加班打卡成功！💼"
            
            // Hide success message after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.successMessage = nil
            }
            
            print("✅ Check-in successful")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Check-in failed: \(error)")
        }
        
        isLoading = false
    }
    
    func undoCheckIn() async {
        guard let userId = currentUserId,
              let checkIn = todayCheckIn else { return }
        
        // Capture previous stats for title change detection
        let previousStreak = currentMember?.currentStreak ?? 0
        let previousAntiStreak = currentMember?.currentAntiStreak ?? 0
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await checkInService.undoCheckIn(
                userId: userId,
                groupId: group.id,
                checkIn: checkIn
            )
            
            todayCheckIn = nil
            
            // Reload members to update stats (check-in stack is updated)
            await loadMembers()
            
            // Reload the warriors list
            todayWarriors = try await checkInService.getTodayWarriors(groupId: group.id)
            
            // Check for title change
            if let member = currentMember {
                let change = titleService.checkTitleChange(
                    previousStreak: previousStreak,
                    previousAntiStreak: previousAntiStreak,
                    newStreak: member.currentStreak,
                    newAntiStreak: member.currentAntiStreak
                )
                
                if let change = change, change.hasChanged {
                    titleChange = change
                    showTitleCelebration = false // Don't celebrate on downgrade
                }
            }
            
            successMessage = "已撤销打卡"
            
            // Hide success message after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.successMessage = nil
            }
            
            print("✅ Check-in undone")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Undo failed: \(error)")
        }
        
        isLoading = false
    }
    
    func leaveGroup() async -> Bool {
        guard let userId = currentUserId else { return false }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await groupService.leaveGroup(groupId: group.id, userId: userId)
            print("✅ Left group successfully")
            return true
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error leaving group: \(error)")
            return false
        }
    }
    
    func showSettingsSheet() {
        showSettings = true
    }
    
    func showWarriorsSheet() {
        showTodaysWarriors = true
    }
}
