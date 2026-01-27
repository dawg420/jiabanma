//
//  UserRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import FirebaseFirestore

/// Protocol for user repository
protocol UserRepositoryProtocol {
    func getUser(id: String) async throws -> User?
    func createUser(_ user: User) async throws
    func updateUser(_ user: User) async throws
    func deleteUser(id: String) async throws
    func userExists(id: String) async throws -> Bool
    
    // MARK: - Stats Management
    
    /// Update user's aggregated stats (called after check-in changes)
    func updateUserStats(userId: String, totalCheckIns: Int, currentStreak: Int, longestStreak: Int) async throws
    
    /// Add a group ID to user's groupIds array
    func addGroupToUser(userId: String, groupId: String) async throws
    
    /// Remove a group ID from user's groupIds array
    func removeGroupFromUser(userId: String, groupId: String) async throws
}

/// Firebase implementation of user repository
class FirebaseUserRepository: UserRepositoryProtocol {
    
    private let db = Firestore.firestore()
    private var usersCollection: CollectionReference {
        db.collection(Constants.Firebase.usersCollection)
    }
    
    func getUser(id: String) async throws -> User? {
        let document = try await usersCollection.document(id).getDocument()
        
        guard document.exists, let data = document.data() else {
            return nil
        }
        
        return try parseUser(id: id, data: data)
    }
    
    func createUser(_ user: User) async throws {
        try await usersCollection.document(user.id).setData(user.toDictionary())
    }
    
    func updateUser(_ user: User) async throws {
        var updateData = user.toDictionary()
        updateData["updatedAt"] = Date()
        
        try await usersCollection.document(user.id).updateData(updateData)
    }
    
    func deleteUser(id: String) async throws {
        try await usersCollection.document(id).delete()
    }
    
    func userExists(id: String) async throws -> Bool {
        let document = try await usersCollection.document(id).getDocument()
        return document.exists
    }
    
    // MARK: - Stats Management
    
    func updateUserStats(userId: String, totalCheckIns: Int, currentStreak: Int, longestStreak: Int) async throws {
        try await usersCollection.document(userId).updateData([
            "totalCheckIns": totalCheckIns,
            "currentStreak": currentStreak,
            "longestStreak": longestStreak,
            "updatedAt": FieldValue.serverTimestamp()
        ])
        
        print("✅ [UserRepository] Updated user stats for \(userId): total=\(totalCheckIns), streak=\(currentStreak), longest=\(longestStreak)")
    }
    
    func addGroupToUser(userId: String, groupId: String) async throws {
        try await usersCollection.document(userId).updateData([
            "groupIds": FieldValue.arrayUnion([groupId]),
            "updatedAt": FieldValue.serverTimestamp()
        ])
        
        print("✅ [UserRepository] Added group \(groupId) to user \(userId)")
    }
    
    func removeGroupFromUser(userId: String, groupId: String) async throws {
        try await usersCollection.document(userId).updateData([
            "groupIds": FieldValue.arrayRemove([groupId]),
            "updatedAt": FieldValue.serverTimestamp()
        ])
        
        print("✅ [UserRepository] Removed group \(groupId) from user \(userId)")
    }
    
    // MARK: - Private Helpers
    
    private func parseUser(id: String, data: [String: Any]) throws -> User {
        guard let displayName = data["displayName"] as? String,
              let phoneNumber = data["phoneNumber"] as? String,
              let createdAtTimestamp = data["createdAt"] as? Timestamp,
              let updatedAtTimestamp = data["updatedAt"] as? Timestamp else {
            throw NSError(domain: "UserRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid user data"])
        }
        
        let avatarURL = data["avatarURL"] as? String
        let bio = data["bio"] as? String
        let fcmToken = data["fcmToken"] as? String
        
        // Parse aggregated stats (default to 0 if not present)
        let totalCheckIns = data["totalCheckIns"] as? Int ?? 0
        let currentStreak = data["currentStreak"] as? Int ?? 0
        let longestStreak = data["longestStreak"] as? Int ?? 0
        let groupIds = data["groupIds"] as? [String] ?? []
        
        return User(
            id: id,
            displayName: displayName,
            phoneNumber: phoneNumber,
            avatarURL: avatarURL,
            bio: bio,
            createdAt: createdAtTimestamp.dateValue(),
            updatedAt: updatedAtTimestamp.dateValue(),
            fcmToken: fcmToken,
            totalCheckIns: totalCheckIns,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            groupIds: groupIds
        )
    }
}
