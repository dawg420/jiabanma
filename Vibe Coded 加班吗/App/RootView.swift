//
//  RootView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// Root view that handles navigation based on auth state
struct RootView: View {
    
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        switch authService.authState {
        case .loading:
            SplashView()
            
        case .unauthenticated:
            LoginView()
            
        case .authenticated:
            MainTabView()
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AuthService())
}
