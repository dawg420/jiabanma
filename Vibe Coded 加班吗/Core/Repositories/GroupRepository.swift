//
//  GroupRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import FirebaseFirestore

/// Protocol for group repository operations
protocol GroupRepositoryProtocol {
    func createGroup(_ group: Group) async throws
    func getGroup(id: String) async throws -> Group?
    func updateGroup(_ group: Group) async throws
    func deleteGroup(id: String) async throws
    func getUserGroups(userId: String) async throws -> [Group]
    func getGroupByInviteCode(_ code: String) async throws -> Group?
    
    // Member operations
    func addMember(_ member: GroupMember, to groupId: String) async throws
    func removeMember(userId: String, from groupId: String) async throws
    func getGroupMembers(groupId: String) async throws -> [GroupMember]
    func updateMember(_ member: GroupMember, in groupId: String) async throws
    func getMember(userId: String, in groupId: String) async throws -> GroupMember?
}

/// Firebase implementation of group repository
class FirebaseGroupRepository: GroupRepositoryProtocol {
    
    private let db = Firestore.firestore()
    
    // MARK: - Group Operations
    
    func createGroup(_ group: Group) async throws {
        let data = try Firestore.Encoder().encode(group)
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(group.id)
            .setData(data)
    }
    
    func getGroup(id: String) async throws -> Group? {
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(id)
            .getDocument()
        
        guard snapshot.exists else { return nil }
        return try snapshot.data(as: Group.self)
    }
    
    func updateGroup(_ group: Group) async throws {
        let data = try Firestore.Encoder().encode(group)
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(group.id)
            .setData(data, merge: true)
    }
    
    func deleteGroup(id: String) async throws {
        // Get all members first
        let membersSnapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(id)
            .collection(Constants.Firebase.membersSubcollection)
            .getDocuments()
        
        // Use a batch to delete everything atomically
        let batch = db.batch()
        
        // IMPORTANT: Delete the group document FIRST (while admin still exists)
        let groupRef = db.collection(Constants.Firebase.groupsCollection).document(id)
        batch.deleteDocument(groupRef)
        
        // Then queue member deletions
        for doc in membersSnapshot.documents {
            batch.deleteDocument(doc.reference)
        }
        
        // Commit all deletes together
        try await batch.commit()
    }
    
    func getUserGroups(userId: String) async throws -> [Group] {
        print("🔍 [GroupRepository] Fetching groups for user: \(userId)")
        
        // Get all group memberships for user
        let membershipQuery = db.collectionGroup(Constants.Firebase.membersSubcollection)
            .whereField("userId", isEqualTo: userId)
        
        let snapshot: QuerySnapshot
        do {
            snapshot = try await membershipQuery.getDocuments()
            print("📊 [GroupRepository] Found \(snapshot.documents.count) membership documents")
        } catch {
            print("❌ [GroupRepository] Error fetching memberships: \(error)")
            print("   Error details: \(error.localizedDescription)")
            if let firestoreError = error as NSError? {
                print("   Error code: \(firestoreError.code)")
                print("   Error domain: \(firestoreError.domain)")
            }
            throw error
        }
        
        // Extract group IDs
        let groupIds = snapshot.documents.compactMap { doc -> String? in
            // Document path is "groups/{groupId}/members/{memberId}"
            // Path components: [0]="groups", [1]="{groupId}", [2]="members", [3]="{userId}"
            let pathComponents = doc.reference.path.components(separatedBy: "/")
            
            // Find "groups" in the path and get the next component
            if let groupsIndex = pathComponents.firstIndex(of: "groups"),
               groupsIndex + 1 < pathComponents.count {
                let groupId = pathComponents[groupsIndex + 1]
                print("   - Member doc path: \(doc.reference.path) → Group ID: \(groupId)")
                return groupId
            }
            
            print("   ⚠️ Could not extract group ID from path: \(doc.reference.path)")
            return nil
        }
        
        print("📋 [GroupRepository] Extracted group IDs: \(groupIds)")
        
        // Fetch all groups
        var groups: [Group] = []
        for groupId in groupIds {
            print("   Fetching group: \(groupId)")
            if let group = try await getGroup(id: groupId) {
                print("   ✅ Got group: \(group.name)")
                groups.append(group)
            } else {
                print("   ⚠️ Group not found: \(groupId)")
            }
        }
        
        print("✅ [GroupRepository] Returning \(groups.count) groups")
        return groups.sorted { $0.createdAt > $1.createdAt }
    }
    
    func getGroupByInviteCode(_ code: String) async throws -> Group? {
        print("🔍 [GroupRepository] Looking up invite code: \(code)")
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .whereField("inviteCode", isEqualTo: code)
            .limit(to: 1)
            .getDocuments()
        
        print("📊 [GroupRepository] Found \(snapshot.documents.count) groups with code \(code)")
        guard let document = snapshot.documents.first else { 
            print("❌ [GroupRepository] No group found with invite code: \(code)")
            return nil 
        }
        
        let group = try document.data(as: Group.self)
        print("✅ [GroupRepository] Found group: \(group.name) (ID: \(group.id))")
        return group
    }
    
    // MARK: - Member Operations
    
    func addMember(_ member: GroupMember, to groupId: String) async throws {
        let data = try Firestore.Encoder().encode(member)
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(member.userId)
            .setData(data)
        
        // Update group member count
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .updateData([
                "memberCount": FieldValue.increment(Int64(1)),
                "updatedAt": FieldValue.serverTimestamp()
            ])
    }
    
    func removeMember(userId: String, from groupId: String) async throws {
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .updateData([
                "memberCount": FieldValue.increment(Int64(-1)),
                "updatedAt": FieldValue.serverTimestamp()
            ])
        
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
            .delete()
    }
    
    func getGroupMembers(groupId: String) async throws -> [GroupMember] {
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .getDocuments()
        
        return try snapshot.documents.compactMap { doc in
            try doc.data(as: GroupMember.self)
        }
    }
    
    func updateMember(_ member: GroupMember, in groupId: String) async throws {
        let data = try Firestore.Encoder().encode(member)
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(member.userId)
            .setData(data, merge: true)
    }
    
    func getMember(userId: String, in groupId: String) async throws -> GroupMember? {
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
            .getDocument()
        
        guard snapshot.exists else { return nil }
        return try snapshot.data(as: GroupMember.self)
    }
}
