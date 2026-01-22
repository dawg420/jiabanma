//
//  HomeView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// Main home view showing user's groups
struct HomeView: View {
    
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: HomeViewModel
    @State private var selectedGroup: Group?
    
    init(authService: AuthService) {
        let groupService = GroupService(
            groupRepository: FirebaseGroupRepository(),
            userRepository: FirebaseUserRepository()
        )
        _viewModel = StateObject(
            wrappedValue: HomeViewModel(
                groupService: groupService,
                authService: authService
            )
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                if viewModel.isLoading && !viewModel.hasGroups {
                    // Loading state
                    ProgressView("加载中...")
                        .tint(Constants.Colors.primary)
                } else if viewModel.hasGroups {
                    // Group list
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.groups) { group in
                                GroupCard(group: group)
                                    .onTapGesture {
                                        selectedGroup = group
                                    }
                            }
                        }
                        .padding(.horizontal, Constants.UI.padding)
                        .padding(.top, 16)
                    }
                    .refreshable {
                        await viewModel.refreshGroups()
                    }
                } else {
                    // Empty state
                    EmptyGroupsView(
                        onCreateGroup: { viewModel.showCreateGroupSheet() },
                        onJoinGroup: { viewModel.showJoinGroupSheet() }
                    )
                }
            }
            .navigationTitle("首页")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            viewModel.showCreateGroupSheet()
                        } label: {
                            Label("创建群组", systemImage: "plus.circle")
                        }
                        
                        Button {
                            viewModel.showJoinGroupSheet()
                        } label: {
                            Label("加入群组", systemImage: "person.badge.plus")
                        }
                        
                        #if DEBUG
                        Divider()
                        
                        Button {
                            viewModel.showDiagnostics = true
                        } label: {
                            Label("🔍 Diagnostics", systemImage: "ant.fill")
                        }
                        #endif
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Constants.Colors.primary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showCreateGroup) {
                CreateGroupView(authService: authService) {
                    Task {
                        await viewModel.refreshGroups()
                    }
                }
            }
            .sheet(isPresented: $viewModel.showJoinGroup) {
                JoinGroupView(authService: authService) {
                    Task {
                        await viewModel.refreshGroups()
                    }
                }
            }
            .sheet(isPresented: $viewModel.showDiagnostics) {
                DiagnosticView()
                    .environmentObject(authService)
            }
            .navigationDestination(item: $selectedGroup) { group in
                GroupDetailView(group: group, authService: authService)
            }
            .task {
                await viewModel.loadGroups()
            }
        }
    }
}

/// Card component for displaying a group
struct GroupCard: View {
    let group: Group
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Group name
            HStack {
                Text(group.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            
            // Description (if exists)
            if let description = group.description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            // Stats
            HStack(spacing: 20) {
                StatBadge(
                    icon: "person.2.fill",
                    value: "\(group.memberCount)",
                    label: "成员"
                )
                
                StatBadge(
                    icon: "clock.fill",
                    value: "\(group.checkInStartHour):00",
                    label: "打卡时间"
                )
                
                Spacer()
            }
        }
        .padding(16)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

/// Small stat badge component
struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(Constants.Colors.primary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
    }
}

/// Empty state when user has no groups
struct EmptyGroupsView: View {
    let onCreateGroup: () -> Void
    let onJoinGroup: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: "person.3.fill")
                .font(.system(size: 80))
                .foregroundColor(Constants.Colors.primary.opacity(0.3))
            
            // Text
            VStack(spacing: 8) {
                Text("还没有群组")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("创建或加入一个群组\n开始记录你的加班时光")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Action buttons
            VStack(spacing: 12) {
                Button {
                    onCreateGroup()
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("创建群组")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.UI.buttonHeight)
                    .background(Constants.Colors.primary)
                    .foregroundColor(.white)
                    .cornerRadius(Constants.UI.cornerRadius)
                }
                
                Button {
                    onJoinGroup()
                } label: {
                    HStack {
                        Image(systemName: "person.badge.plus")
                        Text("加入群组")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.UI.buttonHeight)
                    .background(Color.clear)
                    .foregroundColor(Constants.Colors.primary)
                    .cornerRadius(Constants.UI.cornerRadius)
                    .overlay(
                        RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                            .stroke(Constants.Colors.primary, lineWidth: 2)
                    )
                }
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

#Preview {
    HomeView(authService: AuthService())
        .environmentObject(AuthService())
}
