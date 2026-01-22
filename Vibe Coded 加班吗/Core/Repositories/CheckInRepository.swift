//
//  CheckInRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import FirebaseFirestore

/// Protocol for check-in repository operations
protocol CheckInRepositoryProtocol {
    func createCheckIn(userId: String, groupId: String, date: String) async throws
    func undoCheckIn(userId: String, groupId: String, date: String) async throws
    func getCheckIn(userId: String, groupId: String, date: String) async throws -> CheckIn?
    func getGroupCheckIns(groupId: String, date: String) async throws -> [CheckIn]
    func getUserCheckIns(userId: String, groupId: String, startDate: String, endDate: String) async throws -> [CheckIn]
}

/// Firebase implementation of CheckInRepository
class FirebaseCheckInRepository: CheckInRepositoryProtocol {
    
    private let db = Firestore.firestore()
    
    /// Create a check-in document
    func createCheckIn(userId: String, groupId: String, date: String) async throws {
        let documentId = "\(userId)_\(groupId)_\(date)"
        let checkIn = CheckIn(userId: userId, groupId: groupId, date: date)
        
        try await db.collection(Constants.Firebase.checkInsCollection)
            .document(documentId)
            .setData(checkIn.toDictionary())
        
        print("✅ CheckIn created: \(documentId)")
    }
    
    /// Undo a check-in by setting undoneAt timestamp
    func undoCheckIn(userId: String, groupId: String, date: String) async throws {
        let documentId = "\(userId)_\(groupId)_\(date)"
        
        try await db.collection(Constants.Firebase.checkInsCollection)
            .document(documentId)
            .updateData([
                "undoneAt": Timestamp(date: Date())
            ])
        
        print("✅ CheckIn undone: \(documentId)")
    }
    
    /// Get a specific check-in
    func getCheckIn(userId: String, groupId: String, date: String) async throws -> CheckIn? {
        let documentId = "\(userId)_\(groupId)_\(date)"
        
        let document = try await db.collection(Constants.Firebase.checkInsCollection)
            .document(documentId)
            .getDocument()
        
        guard document.exists,
              let data = document.data() else {
            return nil
        }
        
        return try parseCheckIn(documentId: documentId, data: data)
    }
    
    /// Get all check-ins for a group on a specific date
    func getGroupCheckIns(groupId: String, date: String) async throws -> [CheckIn] {
        let snapshot = try await db.collection(Constants.Firebase.checkInsCollection)
            .whereField("groupId", isEqualTo: groupId)
            .whereField("date", isEqualTo: date)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try parseCheckIn(documentId: document.documentID, data: document.data())
        }
        .filter { $0.isActive } // Only return active check-ins
    }
    
    /// Get user's check-ins for a group within a date range
    func getUserCheckIns(userId: String, groupId: String, startDate: String, endDate: String) async throws -> [CheckIn] {
        let snapshot = try await db.collection(Constants.Firebase.checkInsCollection)
            .whereField("userId", isEqualTo: userId)
            .whereField("groupId", isEqualTo: groupId)
            .whereField("date", isGreaterThanOrEqualTo: startDate)
            .whereField("date", isLessThanOrEqualTo: endDate)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try parseCheckIn(documentId: document.documentID, data: document.data())
        }
        .filter { $0.isActive } // Only return active check-ins
    }
    
    // MARK: - Private Helpers
    
    private func parseCheckIn(documentId: String, data: [String: Any]) throws -> CheckIn {
        // Parse the document ID to get userId, groupId, and date
        let components = documentId.split(separator: "_")
        guard components.count == 3 else {
            throw NSError(domain: "CheckInRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid document ID format"])
        }
        
        let userId = String(components[0])
        let groupId = String(components[1])
        let date = String(components[2])
        
        guard let checkedInAtTimestamp = data["checkedInAt"] as? Timestamp else {
            throw NSError(domain: "CheckInRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Missing checkedInAt field"])
        }
        
        let undoneAt: Date? = (data["undoneAt"] as? Timestamp)?.dateValue()
        
        return CheckIn(
            userId: userId,
            groupId: groupId,
            date: date,
            checkedInAt: checkedInAtTimestamp.dateValue(),
            undoneAt: undoneAt
        )
    }
}
