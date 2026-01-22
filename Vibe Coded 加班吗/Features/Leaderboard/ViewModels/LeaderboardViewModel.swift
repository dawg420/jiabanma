//
//  LeaderboardViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import Foundation
import Combine

/// ViewModel for managing leaderboard state
@MainActor
class LeaderboardViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var leaderboard: [RankedMember] = []
    @Published var selectedType: LeaderboardType = .total
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUserRank: Int?
    
    // MARK: - Private Properties
    
    private let leaderboardService: LeaderboardServiceProtocol
    private let groupId: String
    private let currentUserId: String
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init(
        groupId: String,
        currentUserId: String,
        leaderboardService: LeaderboardServiceProtocol? = nil
    ) {
        self.groupId = groupId
        self.currentUserId = currentUserId
        self.leaderboardService = leaderboardService ?? LeaderboardService()
        
        // Observe type changes and reload
        setupTypeObserver()
    }
    
    // MARK: - Public Methods
    
    func loadLeaderboard() async {
        isLoading = true
        errorMessage = nil
        
        do {
            leaderboard = try await leaderboardService.getLeaderboard(
                groupId: groupId,
                type: selectedType
            )
            
            // Find current user's rank
            currentUserRank = leaderboard.first(where: { $0.member.userId == currentUserId })?.rank
            
            isLoading = false
        } catch {
            errorMessage = "加载排行榜失败：\(error.localizedDescription)"
            isLoading = false
            print("❌ Error loading leaderboard: \(error)")
        }
    }
    
    func refresh() async {
        await loadLeaderboard()
    }
    
    func changeLeaderboardType(_ type: LeaderboardType) {
        selectedType = type
    }
    
    func isCurrentUser(_ member: GroupMember) -> Bool {
        return member.userId == currentUserId
    }
    
    // MARK: - Private Methods
    
    private func setupTypeObserver() {
        $selectedType
            .dropFirst() // Skip initial value
            .sink { [weak self] _ in
                Task {
                    await self?.loadLeaderboard()
                }
            }
            .store(in: &cancellables)
    }
}
