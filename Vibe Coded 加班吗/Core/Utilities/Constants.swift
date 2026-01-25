//
//  Constants.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Removed top-level checkInsCollection (now nested under members)
//

import SwiftUI

/// Global constants for the app
enum Constants {
    
    // MARK: - App Info
    enum App {
        static let name = "加班吗"
        static let nameEnglish = "Jiābān Ma"
        static let version = "1.0.0"
    }
    
    // MARK: - Colors
    enum Colors {
        /// Primary color - Energetic Orange (#FF6B35)
        static let primary = Color(red: 1.0, green: 0.42, blue: 0.21)
        
        /// Secondary color - Deep Navy (#1A1A2E)
        static let secondary = Color(red: 0.10, green: 0.10, blue: 0.18)
        
        /// Accent color - Gold (#FFCE45)
        static let accent = Color(red: 1.0, green: 0.81, blue: 0.27)
        
        /// Success green
        static let success = Color.green
        
        /// Error red
        static let error = Color.red
        
        /// Background colors
        static let backgroundLight = Color(.systemBackground)
        static let backgroundDark = Color(.systemGroupedBackground)
        
        /// Card background
        static let cardBackground = Color(.secondarySystemGroupedBackground)
        
        /// Text colors
        static let textPrimary = Color.primary
        static let textSecondary = Color.secondary
    }
    
    // MARK: - Strings
    enum Strings {
        // Auth
        static let loginTitle = "欢迎来到加班吗"
        static let loginSubtitle = "记录你的加班时光"
        static let phoneNumberPlaceholder = "输入手机号"
        static let verifyOTPTitle = "验证码"
        static let verifyOTPSubtitle = "请输入发送到手机的验证码"
        static let resendCode = "重新发送"
        static let continueButton = "继续"
        static let verifyButton = "验证"
        
        // Common
        static let cancel = "取消"
        static let confirm = "确认"
        static let done = "完成"
        static let save = "保存"
        static let delete = "删除"
        static let edit = "编辑"
        static let loading = "加载中..."
        static let error = "错误"
        static let success = "成功"
        
        // Errors
        static let genericError = "出错了，请稍后再试"
        static let networkError = "网络连接失败"
        static let invalidPhoneNumber = "请输入有效的手机号"
        static let invalidOTP = "验证码不正确"
        static let authenticationFailed = "认证失败"
    }
    
    // MARK: - UI Constants
    enum UI {
        static let cornerRadius: CGFloat = 12
        static let buttonHeight: CGFloat = 54
        static let spacing: CGFloat = 16
        static let padding: CGFloat = 20
        
        // Check-in button
        static let jiabanButtonSize: CGFloat = 120
        
        // Avatar sizes
        static let avatarSmall: CGFloat = 32
        static let avatarMedium: CGFloat = 48
        static let avatarLarge: CGFloat = 80
        
        // Animations
        static let animationDuration: Double = 0.3
        static let pulseAnimationDuration: Double = 1.5
    }
    
    // MARK: - Firebase Collection Names
    enum Firebase {
        static let usersCollection = "users"
        static let groupsCollection = "groups"
        static let membersSubcollection = "members"
        // Note: checkIns is now a subcollection under each member
        // Path: groups/{groupId}/members/{userId}/checkIns/{date}
        static let checkInsSubcollection = "checkIns"
    }
    
    // MARK: - Check-In Settings
    enum CheckIn {
        /// Check-in window start hour (24-hour format)
        static let startHour = 8 // 8:00 AM
        
        /// Check-in window end hour (24-hour format, next day)
        static let endHour = 1 // 1:00 AM
        
        /// Undo time limit in minutes
        static let undoTimeLimit = 30
    }
    
    // MARK: - Group Settings
    enum Group {
        /// Invite code length
        static let inviteCodeLength = 6
        
        /// Maximum group name length
        static let maxNameLength = 30
        
        /// Maximum description length
        static let maxDescriptionLength = 200
    }
    
    // MARK: - User Defaults Keys
    enum UserDefaultsKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let currentUserId = "currentUserId"
        static let notificationsEnabled = "notificationsEnabled"
    }
}
