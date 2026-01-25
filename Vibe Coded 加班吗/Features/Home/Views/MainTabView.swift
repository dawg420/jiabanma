//
//  MainTabView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Main tab bar navigation for authenticated users
struct MainTabView: View {
    
    @StateObject private var authService: AuthService
    @State private var selectedTab = 0
    
    init(authService: AuthService) {
        _authService = StateObject(wrappedValue: authService)
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView(authService: authService)
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(0)
            
            // Profile Tab
            if let user = authService.currentUser {
                MyProfileView(user: user, authService: authService)
                    .tabItem {
                        Label("我的", systemImage: "person.fill")
                    }
                    .tag(2)
            }
        }
        .tint(Constants.Colors.primary)
    }
}

// MARK: - Placeholder Views

/// Placeholder for Home Tab (to be replaced with actual HomeView from Phase 2/3)
private struct HomeTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "house.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Constants.Colors.primary)
                
                Text("首页")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("群组和打卡功能将在后续开发")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .navigationTitle("加班吗")
        }
    }
}

/// Placeholder for Leaderboard Tab (to be replaced with actual LeaderboardView from Phase 4)
private struct LeaderboardTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Constants.Colors.primary)
                
                Text("排行榜")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("排行榜功能将在后续开发")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .navigationTitle("排行榜")
        }
    }
}

// MARK: - Preview

#Preview {
    let authService = AuthService()
    return MainTabView(authService: authService)
}
