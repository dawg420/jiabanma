//
//  Vibe_Coded____App.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import FirebaseCore

@main
struct JiabanMaApp: App {
    
    // Register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Create auth service as StateObject with cleanup service injected
    @StateObject private var authService: AuthService = {
        let groupService = GroupService()
        return AuthService(cleanupService: groupService)
    }()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authService)
        }
    }
}
