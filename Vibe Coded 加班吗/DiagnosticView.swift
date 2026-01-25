//
//  DiagnosticView.swift
//  加班吗 (Jiābān Ma)
//
//  Temporary diagnostic view for debugging
//  Updated: Stack-based check-in system
//

import SwiftUI
import FirebaseFirestore

struct DiagnosticView: View {
    @EnvironmentObject var authService: AuthService
    @State private var logs: [String] = []
    @State private var isRunning = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("🔍 Diagnostics")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.bottom, 8)
                    
                    Button {
                        Task {
                            await runDiagnostics()
                        }
                    } label: {
                        HStack {
                            if isRunning {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text("Run Diagnostics")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isRunning)
                    
                    Divider()
                    
                    ForEach(Array(logs.enumerated()), id: \.offset) { index, log in
                        Text(log)
                            .font(.system(size: 12, design: .monospaced))
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("Diagnostics")
        }
    }
    
    func addLog(_ message: String) {
        print("🔍 \(message)")
        logs.append("[\(Date().formatted(date: .omitted, time: .standard))] \(message)")
    }
    
    func runDiagnostics() async {
        isRunning = true
        logs.removeAll()
        
        addLog("Starting diagnostics...")
        addLog("📦 Database Structure: Groups → Members → CheckIns")
        
        // 1. Check authentication
        guard let currentUser = authService.currentUser else {
            addLog("❌ ERROR: No user logged in!")
            isRunning = false
            return
        }
        addLog("✅ User logged in: \(currentUser.id)")
        
        let db = Firestore.firestore()
        
        // 2. Check groups collection
        addLog("\n📁 Checking groups collection...")
        do {
            let groupsSnapshot = try await db.collection("groups").limit(to: 5).getDocuments()
            addLog("✅ Found \(groupsSnapshot.documents.count) groups")
            
            for doc in groupsSnapshot.documents {
                let data = doc.data()
                let name = data["name"] as? String ?? "Unknown"
                let inviteCode = data["inviteCode"] as? String ?? "No code"
                let memberCount = data["memberCount"] as? Int ?? 0
                addLog("   - \(name) (Code: \(inviteCode), Members: \(memberCount))")
                
                // 3. Check members subcollection
                addLog("     📂 Checking members...")
                let membersSnapshot = try await doc.reference.collection("members").getDocuments()
                addLog("     Found \(membersSnapshot.documents.count) members")
                
                for memberDoc in membersSnapshot.documents {
                    let memberData = memberDoc.data()
                    let userId = memberData["userId"] as? String ?? "Unknown"
                    let role = memberData["role"] as? String ?? "Unknown"
                    addLog("       👤 User: \(userId) (Role: \(role))")
                    
                    // 4. Check checkIns subcollection for this member
                    let checkInsSnapshot = try await memberDoc.reference.collection("checkIns")
                        .order(by: "date", descending: true)
                        .limit(to: 5)
                        .getDocuments()
                    
                    addLog("       📋 CheckIns: \(checkInsSnapshot.documents.count) (showing latest 5)")
                    
                    for checkInDoc in checkInsSnapshot.documents {
                        let checkInData = checkInDoc.data()
                        let date = checkInData["date"] as? String ?? checkInDoc.documentID
                        addLog("         - \(date)")
                    }
                    
                    // 5. Test computed stats
                    let allCheckIns = try await memberDoc.reference.collection("checkIns").getDocuments()
                    let checkIns: [CheckIn] = allCheckIns.documents.compactMap { doc in
                        guard let data = doc.data() as? [String: Any] else { return nil }
                        return CheckIn.from(data: data, documentId: doc.documentID)
                    }
                    
                    addLog("       📊 Computed Stats:")
                    addLog("         Total: \(checkIns.count)")
                    addLog("         Current Streak: \(checkIns.currentStreak)")
                    addLog("         Longest Streak: \(checkIns.longestStreak)")
                    
                    let joinedAt = (memberData["joinedAt"] as? Timestamp)?.dateValue() ?? Date()
                    addLog("         Anti-Streak: \(checkIns.currentAntiStreak(joinedAt: joinedAt))")
                }
            }
        } catch {
            addLog("❌ ERROR reading groups: \(error.localizedDescription)")
        }
        
        // 6. Test getUserGroups query
        addLog("\n🔍 Testing getUserGroups query...")
        do {
            let membershipQuery = db.collectionGroup("members")
                .whereField("userId", isEqualTo: currentUser.id)
            
            let snapshot = try await membershipQuery.getDocuments()
            addLog("✅ Found \(snapshot.documents.count) memberships for current user")
            
            for doc in snapshot.documents {
                addLog("   Path: \(doc.reference.path)")
                let pathComponents = doc.reference.path.components(separatedBy: "/")
                if let groupsIndex = pathComponents.firstIndex(of: "groups"),
                   groupsIndex + 1 < pathComponents.count {
                    let groupId = pathComponents[groupsIndex + 1]
                    addLog("   Group ID: \(groupId)")
                }
            }
        } catch {
            addLog("❌ ERROR in getUserGroups query: \(error.localizedDescription)")
        }
        
        addLog("\n✅ Diagnostics complete!")
        isRunning = false
    }
}

#Preview {
    DiagnosticView()
        .environmentObject(AuthService())
}
