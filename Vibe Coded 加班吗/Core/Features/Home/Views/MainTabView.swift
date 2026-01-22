//
//  MainTabView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// Main tab view for authenticated users
struct MainTabView: View {
    
    @EnvironmentObject var authService: AuthService
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView(authService: authService)
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(0)
            
            // Groups Tab (placeholder)
            Text("群组")
                .font(.largeTitle)
                .tabItem {
                    Label("群组", systemImage: "person.3.fill")
                }
                .tag(1)
            
            // Profile Tab (placeholder)
            Text("我的")
                .font(.largeTitle)
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
                .tag(2)
        }
        .tint(Constants.Colors.primary)
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthService())
}
