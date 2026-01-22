//
//  AuthService.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import Combine
import FirebaseAuth

/// Authentication state
enum AuthState: Equatable {
    case authenticated(User)
    case unauthenticated
    case loading
    
    static func == (lhs: AuthState, rhs: AuthState) -> Bool {
        switch (lhs, rhs) {
        case (.authenticated(let user1), .authenticated(let user2)):
            return user1.id == user2.id
        case (.unauthenticated, .unauthenticated):
            return true
        case (.loading, .loading):
            return true
        default:
            return false
        }
    }
    
    var description: String {
        switch self {
        case .authenticated(let user):
            return "Authenticated: \(user.displayName)"
        case .unauthenticated:
            return "Unauthenticated"
        case .loading:
            return "Loading..."
        }
    }
}

/// Protocol for authentication service
protocol AuthServiceProtocol {
    var currentUser: User? { get }
    var isAuthenticated: Bool { get }
    
    func sendVerificationCode(phoneNumber: String) async throws -> String
    func verifyCode(verificationID: String, code: String) async throws -> User
    func signOut() throws
    func deleteAccount() async throws
}

/// Firebase implementation of authentication service
@MainActor
class AuthService: ObservableObject, AuthServiceProtocol {
    
    @Published var authState: AuthState = .loading
    
    private let auth = Auth.auth()
    private let userRepository: UserRepositoryProtocol
    
    var currentUser: User? {
        if case .authenticated(let user) = authState {
            return user
        }
        return nil
    }
    
    var isAuthenticated: Bool {
        if case .authenticated = authState {
            return true
        }
        return false
    }
    
    init(userRepository: UserRepositoryProtocol? = nil) {
        self.userRepository = userRepository ?? FirebaseUserRepository()
        
        // Check if user is already authenticated
        Task {
            await checkAuthState()
        }
    }
    
    /// Check current authentication state
    func checkAuthState() async {
        guard let firebaseUser = auth.currentUser else {
            authState = .unauthenticated
            return
        }
        
        do {
            if let user = try await userRepository.getUser(id: firebaseUser.uid) {
                authState = .authenticated(user)
            } else {
                authState = .unauthenticated
            }
        } catch {
            print("Error checking auth state: \(error)")
            authState = .unauthenticated
        }
    }
    
    /// Send verification code to phone number
    func sendVerificationCode(phoneNumber: String) async throws -> String {
        // Format phone number with country code (+86 for China)
        let formattedPhone = phoneNumber.hasPrefix("+") ? phoneNumber : "+86\(phoneNumber)"
        
        return try await withCheckedThrowingContinuation { continuation in
            PhoneAuthProvider.provider().verifyPhoneNumber(formattedPhone, uiDelegate: nil) { verificationID, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let verificationID = verificationID else {
                    continuation.resume(throwing: NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No verification ID received"]))
                    return
                }
                
                continuation.resume(returning: verificationID)
            }
        }
    }
    
    /// Verify SMS code and sign in
    func verifyCode(verificationID: String, code: String) async throws -> User {
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: code
        )
        
        let authResult = try await auth.signIn(with: credential)
        let firebaseUser = authResult.user
        
        // Check if user profile exists
        if let existingUser = try await userRepository.getUser(id: firebaseUser.uid) {
            authState = .authenticated(existingUser)
            return existingUser
        }
        
        // Create new user profile
        let newUser = User(
            id: firebaseUser.uid,
            displayName: "用户\(String(firebaseUser.uid.prefix(6)))",
            phoneNumber: firebaseUser.phoneNumber ?? ""
        )
        
        try await userRepository.createUser(newUser)
        authState = .authenticated(newUser)
        
        return newUser
    }
    
    /// Sign out current user
    func signOut() throws {
        try auth.signOut()
        authState = .unauthenticated
        
        // Clear user defaults
        UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.currentUserId)
    }
    
    /// Delete user account
    func deleteAccount() async throws {
        guard let firebaseUser = auth.currentUser else {
            throw NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user signed in"])
        }
        
        // Delete user data from Firestore
        try await userRepository.deleteUser(id: firebaseUser.uid)
        
        // Delete Firebase Auth user
        try await firebaseUser.delete()
        
        authState = .unauthenticated
    }
}
