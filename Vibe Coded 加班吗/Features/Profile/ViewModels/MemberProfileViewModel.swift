//
//  MemberProfileViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//  Updated: Stack-based check-in system
//

import Foundation
import Combine

/// ViewModel for member profile
@MainActor
class MemberProfileViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var member: GroupMember
    @Published var checkInDates: Set<String> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let groupRepository: GroupRepositoryProtocol
    
    // MARK: - Initialization
    
    init(
        member: GroupMember,
        groupRepository: GroupRepositoryProtocol? = nil
    ) {
        self.member = member
        self.groupRepository = groupRepository ?? FirebaseGroupRepository()
        
        // Extract check-in dates from member's check-in stack
        self.checkInDates = Set(member.checkIns.map { $0.date })
    }
    
    // MARK: - Public Methods
    
    func loadCheckInHistory() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Reload member with full check-in stack
            if let updatedMember = try await groupRepository.getMember(
                userId: member.userId,
                in: member.groupId,
                loadCheckIns: true
            ) {
                member = updatedMember
                
                // Preserve user info
                if member.user == nil {
                    let userRepo = FirebaseUserRepository()
                    if let user = try? await userRepo.getUser(id: member.userId) {
                        member.user = user
                    }
                }
                
                // Extract all check-in dates
                checkInDates = Set(member.checkIns.map { $0.date })
                
                print("✅ Loaded \(checkInDates.count) check-in dates for profile")
            }
            
            isLoading = false
        } catch {
            errorMessage = "加载打卡历史失败"
            isLoading = false
            print("❌ Error loading check-in history: \(error)")
        }
    }
    
    // MARK: - Computed Properties
    
    var displayName: String {
        member.user?.displayName ?? "Unknown"
    }
    
    var avatarURL: String? {
        member.user?.avatarURL
    }
    
    var bio: String? {
        member.user?.bio
    }
    
    var stats: [(title: String, value: String)] {
        return [
            ("总加班", "\(member.totalCheckIns)天"),
            ("当前连续", "\(member.currentStreak)天"),
            ("最长连续", "\(member.longestStreak)天"),
            ("当前摸鱼", "\(member.currentAntiStreak)天")
        ]
    }
}
