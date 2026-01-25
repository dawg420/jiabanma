//
//  CheckInRepository.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//  Updated: Stack-based check-in system with nested path
//
//  Path: Groups/{groupId}/Members/{memberId}/CheckIns/{date}
//

import Foundation
import FirebaseFirestore

/// Protocol for check-in repository operations
protocol CheckInRepositoryProtocol {
    /// Add a check-in to the stack (push)
    func pushCheckIn(userId: String, groupId: String) async throws -> CheckIn
    
    /// Remove the most recent check-in from the stack (pop/undo)
    func popCheckIn(userId: String, groupId: String, date: String) async throws
    
    /// Get today's check-in if exists
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn?
    
    /// Get all check-ins for a member (the full stack)
    func getCheckInStack(userId: String, groupId: String) async throws -> [CheckIn]
    
    /// Get check-ins within a date range
    func getCheckIns(userId: String, groupId: String, startDate: Date, endDate: Date) async throws -> [CheckIn]
    
    /// Get all members who checked in today for a group
    func getTodayCheckIns(groupId: String) async throws -> [(userId: String, checkIn: CheckIn)]
}

/// Firebase implementation of check-in repository
/// New path structure: Groups/{groupId}/Members/{memberId}/CheckIns/{date}
class FirebaseCheckInRepository: CheckInRepositoryProtocol {
    
    private let db = Firestore.firestore()
    
    // MARK: - Path Helpers
    
    /// Get reference to a member's check-ins subcollection
    private func checkInsCollection(groupId: String, userId: String) -> CollectionReference {
        return db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .document(userId)
            .collection("checkIns")
    }
    
    /// Get reference to a specific check-in document
    private func checkInDocument(groupId: String, userId: String, date: String) -> DocumentReference {
        return checkInsCollection(groupId: groupId, userId: userId).document(date)
    }
    
    // MARK: - Push (Check In)
    
    func pushCheckIn(userId: String, groupId: String) async throws -> CheckIn {
        let dateString = DateUtils.checkInDateString()
        let checkIn = CheckIn(date: dateString, checkedInAt: Date())
        
        // Use date as document ID
        let docRef = checkInDocument(groupId: groupId, userId: userId, date: dateString)
        
        try await docRef.setData(checkIn.toDictionary())
        
        print("✅ [CheckInRepository] Pushed check-in for \(userId) on \(dateString)")
        return checkIn
    }
    
    // MARK: - Pop (Undo Check In)
    
    func popCheckIn(userId: String, groupId: String, date: String) async throws {
        let docRef = checkInDocument(groupId: groupId, userId: userId, date: date)
        
        // Verify the document exists before deleting
        let doc = try await docRef.getDocument()
        guard doc.exists else {
            throw CheckInRepositoryError.checkInNotFound
        }
        
        try await docRef.delete()
        
        print("✅ [CheckInRepository] Popped check-in for \(userId) on \(date)")
    }
    
    // MARK: - Get Today's Check-In
    
    func getTodayCheckIn(userId: String, groupId: String) async throws -> CheckIn? {
        let todayStr = DateUtils.checkInDateString()
        let docRef = checkInDocument(groupId: groupId, userId: userId, date: todayStr)
        
        let doc = try await docRef.getDocument()
        
        guard doc.exists, let data = doc.data() else {
            return nil
        }
        
        return CheckIn.from(data: data, documentId: doc.documentID)
    }
    
    // MARK: - Get Full Stack
    
    func getCheckInStack(userId: String, groupId: String) async throws -> [CheckIn] {
        let collRef = checkInsCollection(groupId: groupId, userId: userId)
        
        // Get all check-ins, ordered by date descending
        let snapshot = try await collRef
            .order(by: "date", descending: true)
            .getDocuments()
        
        let checkIns = snapshot.documents.compactMap { doc -> CheckIn? in
            guard let data = doc.data() as? [String: Any] else { return nil }
            return CheckIn.from(data: data, documentId: doc.documentID)
        }
        
        print("📊 [CheckInRepository] Loaded \(checkIns.count) check-ins for \(userId)")
        return checkIns
    }
    
    // MARK: - Get Check-Ins in Date Range
    
    func getCheckIns(userId: String, groupId: String, startDate: Date, endDate: Date) async throws -> [CheckIn] {
        let startStr = DateUtils.stringFromDate(startDate)
        let endStr = DateUtils.stringFromDate(endDate)
        
        let collRef = checkInsCollection(groupId: groupId, userId: userId)
        
        let snapshot = try await collRef
            .whereField("date", isGreaterThanOrEqualTo: startStr)
            .whereField("date", isLessThanOrEqualTo: endStr)
            .order(by: "date", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc -> CheckIn? in
            guard let data = doc.data() as? [String: Any] else { return nil }
            return CheckIn.from(data: data, documentId: doc.documentID)
        }
    }
    
    // MARK: - Get Today's Check-Ins for Group
    
    func getTodayCheckIns(groupId: String) async throws -> [(userId: String, checkIn: CheckIn)] {
        let todayStr = DateUtils.checkInDateString()
        
        // First, get all members of the group
        let membersSnapshot = try await db.collection(Constants.Firebase.groupsCollection)
            .document(groupId)
            .collection(Constants.Firebase.membersSubcollection)
            .getDocuments()
        
        var results: [(userId: String, checkIn: CheckIn)] = []
        
        // For each member, check if they have today's check-in
        for memberDoc in membersSnapshot.documents {
            let userId = memberDoc.documentID
            
            let checkInDoc = try await checkInDocument(groupId: groupId, userId: userId, date: todayStr)
                .getDocument()
            
            if checkInDoc.exists, let data = checkInDoc.data(),
               let checkIn = CheckIn.from(data: data, documentId: checkInDoc.documentID) {
                results.append((userId: userId, checkIn: checkIn))
            }
        }
        
        // Sort by check-in time (earliest first)
        results.sort { $0.checkIn.checkedInAt < $1.checkIn.checkedInAt }
        
        print("📊 [CheckInRepository] Found \(results.count) check-ins for today in group \(groupId)")
        return results
    }
}

// MARK: - Errors

enum CheckInRepositoryError: LocalizedError {
    case checkInNotFound
    case alreadyCheckedIn
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .checkInNotFound:
            return "打卡记录不存在"
        case .alreadyCheckedIn:
            return "今天已经打过卡了"
        case .invalidData:
            return "数据格式错误"
        }
    }
}
