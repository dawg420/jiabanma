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
        
        return User(
            id: id,
            displayName: displayName,
            phoneNumber: phoneNumber,
            avatarURL: avatarURL,
            bio: bio,
            createdAt: createdAtTimestamp.dateValue(),
            updatedAt: updatedAtTimestamp.dateValue(),
            fcmToken: fcmToken
        )
    }
}
