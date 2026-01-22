//
//  GroupDetailViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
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
    @Published var todayWarriorsCount: Int = 0
    @Published var showConfetti: Bool = false
    @Published var successMessage: String?
    @Published var showTodaysWarriors: Bool = false
    
    private let groupService: GroupServiceProtocol
    private let authService: AuthServiceProtocol
    private let checkInService: CheckInServiceProtocol
    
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
        return todayCheckIn?.isActive ?? false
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
    
    // MARK: - Actions
    
    func loadMembers() async {
        isLoading = true
        errorMessage = nil
        
        do {
            members = try await groupService.getGroupMembers(groupId: group.id)
            
            // Find current user's membership
            if let userId = currentUserId {
                currentMember = members.first { $0.id == userId }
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
            
            // Load today's warriors count
            let warriors = try await checkInService.getTodayWarriors(groupId: group.id)
            todayWarriorsCount = warriors.count
            
            print("✅ Check-in status loaded. Checked in: \(isCheckedInToday)")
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
        
        isLoading = true
        errorMessage = nil
        
        do {
            let checkIn = try await checkInService.performCheckIn(
                userId: userId,
                groupId: group.id
            )
            
            todayCheckIn = checkIn
            todayWarriorsCount += 1
            
            // Show success animation
            showConfetti = true
            successMessage = "加班打卡成功！💼"
            
            // Hide success message after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.successMessage = nil
            }
            
            // Reload members to update stats
            await loadMembers()
            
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
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await checkInService.undoCheckIn(
                userId: userId,
                groupId: group.id,
                checkIn: checkIn
            )
            
            todayCheckIn = nil
            todayWarriorsCount = max(0, todayWarriorsCount - 1)
            
            successMessage = "已撤销打卡"
            
            // Hide success message after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.successMessage = nil
            }
            
            // Reload members to update stats
            await loadMembers()
            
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
