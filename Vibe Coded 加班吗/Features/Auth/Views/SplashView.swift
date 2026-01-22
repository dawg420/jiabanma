//
//  SplashView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// Splash screen shown while checking authentication state
struct SplashView: View {
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Constants.Colors.primary, Constants.Colors.secondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // App icon/logo
                Text("💼")
                    .font(.system(size: 80))
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                
                // App name
                Text(Constants.App.name)
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                
                Text(Constants.App.nameEnglish)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                // Loading indicator
                ProgressView()
                    .tint(.white)
                    .padding(.top, 20)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    SplashView()
}
