//
//  RootView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI

/// Root view that manages authentication state and navigation
struct RootView: View {
    
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        ZStack {
            switch authService.authState {
            case .loading:
                SplashView()
                
            case .authenticated:
                MainTabView(authService: authService)
                
            case .unauthenticated:
                LoginView()
            }
        }
        .animation(.easeInOut, value: authService.authState)
        .hideKeyboardOnTap()
    }
}

#Preview("Loading State") {
    let authService = AuthService()
    return RootView()
        .environmentObject(authService)
}

#Preview("Unauthenticated State") {
    let authService = AuthService()
    authService.authState = .unauthenticated
    return RootView()
        .environmentObject(authService)
}
