//
//  MemberProfileViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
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
    
    private let checkInRepository: CheckInRepositoryProtocol
    
    // MARK: - Initialization
    
    init(
        member: GroupMember,
        checkInRepository: CheckInRepositoryProtocol? = nil
    ) {
        self.member = member
        self.checkInRepository = checkInRepository ?? FirebaseCheckInRepository()
    }
    
    // MARK: - Public Methods
    
    func loadCheckInHistory() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Fetch check-ins for the last 90 days (approximately 3 months)
            let calendar = Calendar.current
            let endDate = Date()
            guard let startDate = calendar.date(byAdding: .day, value: -90, to: endDate) else {
                isLoading = false
                return
            }
            
            let checkIns = try await checkInRepository.getUserCheckIns(
                userId: member.userId,
                groupId: member.groupId,
                startDate: startDate,
                endDate: endDate
            )
            
            // Extract active check-in dates
            checkInDates = Set(checkIns.filter { $0.isActive }.map { $0.date })
            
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
