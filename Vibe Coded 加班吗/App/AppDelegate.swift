//
//  AppDelegate.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import UIKit
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        
        // Configure Firebase
        FirebaseApp.configure()
        
        // Configure Firebase Auth settings
        #if DEBUG
        // For development, allow app verification to be disabled
        Auth.auth().settings?.isAppVerificationDisabledForTesting = false
        #endif
        
        print("✅ Firebase configured successfully")
        
        return true
    }
    
    // MARK: - Remote Notifications (for future use)
    
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        // Will be used for push notifications in Phase 7
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
    }
    
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification notification: [AnyHashable : Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        // Will be used for push notifications in Phase 7
        if Auth.auth().canHandleNotification(notification) {
            completionHandler(.noData)
            return
        }
    }
}
