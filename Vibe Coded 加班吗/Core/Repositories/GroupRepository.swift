//
//  GroupRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//  Updated: Stack-based check-in system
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
    func getGroupMembers(groupId: String, loadCheckIns: Bool) async throws -> [GroupMember]
    func getMember(userId: String, in groupId: String, loadCheckIns: Bool) async throws -> GroupMember?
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
        
        // Delete the group document
        let groupRef = db.collection(Constants.Firebase.groupsCollection).document(id)
        batch.deleteDocument(groupRef)
        
        // Delete all member documents and their check-ins subcollections
        for memberDoc in membersSnapshot.documents {
            // Delete check-ins subcollection for this member
            let checkInsSnapshot = try await memberDoc.reference
                .collection("checkIns")
                .getDocuments()
            
            for checkInDoc in checkInsSnapshot.documents {
                batch.deleteDocument(checkInDoc.reference)
            }
            
            // Delete the member document
            batch.deleteDocument(memberDoc.reference)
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
            throw error
        }
        
        // Extract group IDs
        let groupIds = snapshot.documents.compactMap { doc -> String? in
            let pathComponents = doc.reference.path.components(separatedBy: "/")
            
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
        // Only store the minimal member data (no computed fields)
        let data = member.toDictionary()
        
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
        // First, delete all check-ins for this member
        let checkInsRef = db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
            .collection("checkIns")
        
        let checkInsSnapshot = try await checkInsRef.getDocuments()
        
        let batch = db.batch()
        for doc in checkInsSnapshot.documents {
            batch.deleteDocument(doc.reference)
        }
        
        // Delete the member document
        let memberRef = db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
        batch.deleteDocument(memberRef)
        
        try await batch.commit()
        
        // Update group member count
        try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .updateData([
                "memberCount": FieldValue.increment(Int64(-1)),
                "updatedAt": FieldValue.serverTimestamp()
            ])
    }
    
    func getGroupMembers(groupId: String, loadCheckIns: Bool = true) async throws -> [GroupMember] {
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .getDocuments()
        
        print("📊 [GroupRepository] Found \(snapshot.documents.count) member documents in group \(groupId)")
        
        var members: [GroupMember] = []
        
        for doc in snapshot.documents {
            do {
                var member = try doc.data(as: GroupMember.self)
                
                // Load check-ins if requested
                if loadCheckIns {
                    let checkInsSnapshot = try await doc.reference
                        .collection("checkIns")
                        .order(by: "date", descending: true)
                        .getDocuments()
                    
                    member.checkIns = checkInsSnapshot.documents.compactMap { checkInDoc -> CheckIn? in
                        guard let data = checkInDoc.data() as? [String: Any] else { return nil }
                        return CheckIn.from(data: data, documentId: checkInDoc.documentID)
                    }
                    
                    print("   - Member \(doc.documentID): loaded \(member.checkIns.count) check-ins")
                }
                
                members.append(member)
            } catch {
                print("⚠️ [GroupRepository] Failed to decode member \(doc.documentID): \(error)")
                print("   Document data: \(doc.data())")
            }
        }
        
        return members
    }
    
    func getMember(userId: String, in groupId: String, loadCheckIns: Bool = true) async throws -> GroupMember? {
        print("🔍 [GroupRepository] Getting member \(userId) in group \(groupId)")
        
        let snapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
            .getDocument()
        
        guard snapshot.exists else {
            print("❌ [GroupRepository] Member document does not exist at path: groups/\(groupId)/members/\(userId)")
            return nil
        }
        
        do {
            var member = try snapshot.data(as: GroupMember.self)
            print("✅ [GroupRepository] Successfully decoded member: \(member.userId)")
            
            // Load check-ins if requested
            if loadCheckIns {
                let checkInsSnapshot = try await snapshot.reference
                    .collection("checkIns")
                    .order(by: "date", descending: true)
                    .getDocuments()
                
                member.checkIns = checkInsSnapshot.documents.compactMap { checkInDoc -> CheckIn? in
                    guard let data = checkInDoc.data() as? [String: Any] else { return nil }
                    return CheckIn.from(data: data, documentId: checkInDoc.documentID)
                }
                
                print("   Loaded \(member.checkIns.count) check-ins")
            }
            
            return member
        } catch {
            print("❌ [GroupRepository] Failed to decode member: \(error)")
            print("   Document data: \(snapshot.data() ?? [:])")
            return nil
        }
    }
}

// MARK: - Default Parameter Extension

extension GroupRepositoryProtocol {
    func getGroupMembers(groupId: String) async throws -> [GroupMember] {
        return try await getGroupMembers(groupId: groupId, loadCheckIns: true)
    }
    
    func getMember(userId: String, in groupId: String) async throws -> GroupMember? {
        return try await getMember(userId: userId, in: groupId, loadCheckIns: true)
    }
}
