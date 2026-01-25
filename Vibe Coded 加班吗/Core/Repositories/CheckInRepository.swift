//
//  CheckInRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import Foundation
import FirebaseFirestore

/// Protocol for check-in repository operations
protocol CheckInRepositoryProtocol {
    func createCheckIn(userId: String, groupId: String, date: String) async throws
    func getCheckIn(userId: String, groupId: String, date: String) async throws -> CheckIn?
    func undoCheckIn(userId: String, groupId: String, date: String) async throws
    func getGroupCheckIns(groupId: String, date: String) async throws -> [CheckIn]
    func getUserCheckIns(userId: String, groupId: String, startDate: Date, endDate: Date) async throws -> [CheckIn]
}

/// Firebase implementation of check-in repository
class FirebaseCheckInRepository: CheckInRepositoryProtocol {
    
    private let db = Firestore.firestore()
    
    // MARK: - Create
    
    func createCheckIn(userId: String, groupId: String, date: String) async throws {
        let docId = "\(userId)_\(groupId)_\(date)"
        let checkIn = CheckIn(userId: userId, groupId: groupId, date: date)
        
        try await db.collection(Constants.Firebase.checkInsCollection)
            .document(docId)
            .setData(checkIn.toDictionary())
    }
    
    // MARK: - Read
    
    func getCheckIn(userId: String, groupId: String, date: String) async throws -> CheckIn? {
        let docId = "\(userId)_\(groupId)_\(date)"
        let document = try await db.collection(Constants.Firebase.checkInsCollection)
            .document(docId)
            .getDocument()
        
        guard document.exists,
              let data = document.data() else {
            return nil
        }
        
        return try parseCheckIn(from: data)
    }
    
    func getGroupCheckIns(groupId: String, date: String) async throws -> [CheckIn] {
        let snapshot = try await db.collection(Constants.Firebase.checkInsCollection)
            .whereField("groupId", isEqualTo: groupId)
            .whereField("date", isEqualTo: date)
            .getDocuments()
        
        // Filter out undone check-ins in code (Firestore doesn't support null equality queries)
        return try snapshot.documents.compactMap { doc in
            let checkIn = try parseCheckIn(from: doc.data())
            return checkIn.isActive ? checkIn : nil
        }
    }
    
    func getUserCheckIns(userId: String, groupId: String, startDate: Date, endDate: Date) async throws -> [CheckIn] {
        // Convert dates to date strings
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let startDateString = formatter.string(from: startDate)
        let endDateString = formatter.string(from: endDate)
        
        let snapshot = try await db.collection(Constants.Firebase.checkInsCollection)
            .whereField("userId", isEqualTo: userId)
            .whereField("groupId", isEqualTo: groupId)
            .whereField("date", isGreaterThanOrEqualTo: startDateString)
            .whereField("date", isLessThanOrEqualTo: endDateString)
            .getDocuments()
        
        return try snapshot.documents.compactMap { doc in
            try parseCheckIn(from: doc.data())
        }
    }
    
    // MARK: - Update
    
    func undoCheckIn(userId: String, groupId: String, date: String) async throws {
        let docId = "\(userId)_\(groupId)_\(date)"
        
        try await db.collection(Constants.Firebase.checkInsCollection)
            .document(docId)
            .updateData([
                "undoneAt": Timestamp(date: Date())
            ])
    }
    
    // MARK: - Helper Methods
    
    private func parseCheckIn(from data: [String: Any]) throws -> CheckIn {
        guard let userId = data["userId"] as? String,
              let groupId = data["groupId"] as? String,
              let date = data["date"] as? String,
              let checkedInAtTimestamp = data["checkedInAt"] as? Timestamp else {
            throw NSError(
                domain: "CheckInRepository",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Invalid check-in data"]
            )
        }
        
        let checkedInAt = checkedInAtTimestamp.dateValue()
        let undoneAt = (data["undoneAt"] as? Timestamp)?.dateValue()
        
        return CheckIn(
            userId: userId,
            groupId: groupId,
            date: date,
            checkedInAt: checkedInAt,
            undoneAt: undoneAt
        )
    }
}
