# Phase 4 Quick Reference Guide

## 🎯 Overview

Phase 4 adds comprehensive leaderboards and member statistics to 加班吗. Users can now:
- View rankings in three different categories
- See their own rank compared to others
- View detailed member profiles with check-in history
- Visualize check-in patterns with a calendar heatmap

---

## 📊 Leaderboard Types

### 1. 总加班 (Total Check-Ins)
**What it shows:** All-time total number of check-ins  
**Who ranks highest:** The ultimate overtime warriors  
**Use case:** See who's most dedicated overall

```swift
// Service usage
let leaderboard = try await leaderboardService.getLeaderboard(
    groupId: "group123",
    type: .total
)
```

### 2. 连续加班 (Current Streak)
**What it shows:** Current consecutive check-in streak  
**Who ranks highest:** Currently on fire 🔥  
**Use case:** Friendly competition for consistency  
**Note:** Tiebreaker uses total check-ins

```swift
let streakLeaderboard = try await leaderboardService.getLeaderboard(
    groupId: "group123", 
    type: .streak
)
```

### 3. 摸鱼天数 (Anti-Streak)
**What it shows:** Days since last check-in  
**Who ranks highest:** The biggest slackers (playful!)  
**Use case:** Lighthearted "shame board"  
**Note:** Everyone appears, even with 0 anti-streak

```swift
let antiStreakLeaderboard = try await leaderboardService.getLeaderboard(
    groupId: "group123",
    type: .antiStreak  
)
```

---

## 🏆 Ranking System

### Medal Display
- **🥇 1st Place:** Gold medal
- **🥈 2nd Place:** Silver medal  
- **🥉 3rd Place:** Bronze medal
- **4th+:** Number badge with gray circle

### Tie Handling
When members have equal scores:
- They receive the **same rank number**
- Tiebreakers (for sorting):
  - Total/Streak: Higher total check-ins wins
  - Anti-Streak: Lower total check-ins wins (more shameful!)

### Current User Highlighting
Your own row in the leaderboard:
- **Orange border** around the entire row
- **Orange background** tint (10% opacity)
- **Orange text** for name and score
- **Rank card** appears at top if you're not in top 3

---

## 🎨 UI Components

### LeaderboardRow
Displays a single ranked member with:
- Rank badge (medal or number)
- Avatar (with async loading)
- Display name
- Score (check-ins/streak/anti-streak)
- Tap to view profile

```swift
LeaderboardRow(
    rankedMember: rankedMember,
    isCurrentUser: viewModel.isCurrentUser(rankedMember.member),
    onTap: {
        selectedMember = rankedMember.member
        showMemberProfile = true
    }
)
```

### CalendarHeatmap
GitHub-style visualization showing check-in history:
- **12 weeks** of data (configurable)
- **Color intensity:** More check-ins = darker orange
- **Today marker:** Orange border
- **Future dates:** Very dim gray
- **Legend:** Shows intensity scale

```swift
CalendarHeatmap(
    checkInDates: Set(["2026-01-15", "2026-01-16", "2026-01-23"]),
    weeksToShow: 12
)
```

---

## 🔌 API Reference

### LeaderboardService

```swift
protocol LeaderboardServiceProtocol {
    // Get full leaderboard with rankings
    func getLeaderboard(groupId: String, type: LeaderboardType) async throws -> [RankedMember]
    
    // Get specific user's rank
    func getMemberRank(groupId: String, userId: String, type: LeaderboardType) async throws -> Int?
}
```

### CheckInRepository

```swift
protocol CheckInRepositoryProtocol {
    // Fetch user's check-in history for date range
    func getUserCheckIns(
        userId: String, 
        groupId: String,
        startDate: Date,
        endDate: Date
    ) async throws -> [CheckIn]
}
```

### LeaderboardViewModel

```swift
@MainActor
class LeaderboardViewModel: ObservableObject {
    @Published var leaderboard: [RankedMember]
    @Published var selectedType: LeaderboardType
    @Published var isLoading: Bool
    @Published var currentUserRank: Int?
    
    func loadLeaderboard() async
    func refresh() async
    func changeLeaderboardType(_ type: LeaderboardType)
}
```

### MemberProfileViewModel

```swift
@MainActor
class MemberProfileViewModel: ObservableObject {
    @Published var member: GroupMember
    @Published var checkInDates: Set<String>
    @Published var isLoading: Bool
    
    func loadCheckInHistory() async
    var stats: [(title: String, value: String)]
}
```

---

## 🛠️ Implementation Examples

### 1. Display Leaderboard in SwiftUI

```swift
struct MyGroupView: View {
    let groupId: String
    let currentUserId: String
    
    var body: some View {
        NavigationLink("View Leaderboard") {
            LeaderboardView(
                groupId: groupId,
                currentUserId: currentUserId
            )
        }
    }
}
```

### 2. Show Member Profile

```swift
struct SomeView: View {
    @State private var showProfile = false
    let member: GroupMember
    
    var body: some View {
        Button("View Profile") {
            showProfile = true
        }
        .sheet(isPresented: $showProfile) {
            MemberProfileView(member: member)
        }
    }
}
```

### 3. Custom Leaderboard Logic

```swift
class MyViewModel {
    let service = LeaderboardService()
    
    func getTopThree(groupId: String) async throws -> [RankedMember] {
        let all = try await service.getLeaderboard(
            groupId: groupId,
            type: .total
        )
        return Array(all.prefix(3))
    }
}
```

### 4. Check User's Rank

```swift
func displayUserRank(groupId: String, userId: String) async {
    let service = LeaderboardService()
    
    if let rank = try? await service.getMemberRank(
        groupId: groupId,
        userId: userId, 
        type: .streak
    ) {
        print("Your streak rank: #\(rank)")
    }
}
```

---

## 🎯 User Flows

### Flow 1: View Leaderboard
1. User is in **GroupDetailView**
2. Taps **"排行榜"** button
3. Sees **LeaderboardView** with default "总加班" tab
4. Can switch between three tabs
5. Can pull-to-refresh
6. Can tap any member to see profile

### Flow 2: View Member Profile  
1. User is in **LeaderboardView**
2. Taps any **LeaderboardRow**
3. **MemberProfileView** opens as sheet
4. Sees avatar, name, stats, and calendar
5. Taps **"关闭"** to dismiss

### Flow 3: Find Your Rank
1. User opens **LeaderboardView**
2. If rank > 3, sees **rank card** at top
3. Scrolls down to find highlighted row (orange border)
4. Sees their stats compared to others

---

## 🎨 Customization Options

### Colors
All colors follow `Constants.Colors`:
- **Primary:** Orange (`#FF6B35`)
- **Accent:** Gold (`#FFCE45`)
- **Secondary:** Navy (`#1A1A2E`)

To customize, edit `Constants.swift`:
```swift
enum Colors {
    static let primary = Color(red: 1.0, green: 0.42, blue: 0.21)
    static let accent = Color(red: 1.0, green: 0.81, blue: 0.27)
}
```

### Calendar Weeks
Default is 12 weeks. To change:
```swift
CalendarHeatmap(
    checkInDates: dates,
    weeksToShow: 16  // Show 4 months instead
)
```

### Empty State Messages
Edit in `LeaderboardType`:
```swift
var emptyMessage: String {
    switch self {
    case .total:
        return "还没有人加班过"  // Customize this
    // ...
    }
}
```

---

## 🐛 Troubleshooting

### Issue: Leaderboard is empty
**Check:**
- [ ] Group has members with check-ins
- [ ] Firebase queries are working
- [ ] User has proper permissions

### Issue: Current user not highlighted
**Check:**
- [ ] `currentUserId` is passed correctly
- [ ] User is actually in the group
- [ ] `isCurrentUser()` logic is correct

### Issue: Calendar not showing
**Check:**
- [ ] `checkInDates` Set is populated
- [ ] Dates are in "yyyy-MM-dd" format
- [ ] `loadCheckInHistory()` completed successfully

### Issue: Avatars not loading
**Check:**
- [ ] Avatar URLs are valid
- [ ] Network permissions are set
- [ ] Default avatar fallback is working

### Issue: Rankings seem wrong
**Check:**
- [ ] Sorting logic in `sortMembers()`
- [ ] Tiebreaker rules are applied
- [ ] Member stats are up-to-date

---

## 📱 Testing in Xcode

### Preview Data
```swift
// Create test members
let testMember = GroupMember(
    id: "test1",
    userId: "user1",
    groupId: "group1", 
    totalCheckIns: 42,
    currentStreak: 7,
    longestStreak: 15,
    user: User(
        id: "user1",
        displayName: "Test User",
        phoneNumber: "+86 138 0000 0000"
    )
)

// Create ranked member
let rankedMember = RankedMember(
    id: "test1",
    member: testMember,
    rank: 1,
    score: 42
)

// Preview
#Preview {
    LeaderboardRow(
        rankedMember: rankedMember,
        isCurrentUser: true,
        onTap: {}
    )
}
```

### Mock Service
```swift
class MockLeaderboardService: LeaderboardServiceProtocol {
    func getLeaderboard(groupId: String, type: LeaderboardType) async throws -> [RankedMember] {
        // Return mock data
        return mockRankedMembers
    }
    
    func getMemberRank(groupId: String, userId: String, type: LeaderboardType) async throws -> Int? {
        return 5
    }
}
```

---

## 🚀 Performance Tips

### For Large Groups (50+ members)
1. Use `LazyVStack` in `LeaderboardView` ✅ (already implemented)
2. Cache avatar images with URLCache
3. Paginate if > 100 members (future improvement)
4. Consider indexing Firestore queries

### For Calendar Heatmap
1. Limit date range to 90 days ✅ (already implemented)
2. Use `Set<String>` for O(1) lookup ✅ (already implemented)
3. Lazy load calendar view if needed

### For Real-Time Updates
1. Use Firestore listeners for live updates (future)
2. Debounce refresh calls
3. Cache leaderboard data locally

---

## 📚 Related Files

- **Core Services:** `LeaderboardService.swift`
- **Core Repositories:** `CheckInRepository.swift`
- **Views:** `LeaderboardView.swift`, `MemberProfileView.swift`
- **Components:** `LeaderboardRow.swift`, `CalendarHeatmap.swift`
- **ViewModels:** `LeaderboardViewModel.swift`, `MemberProfileViewModel.swift`
- **Models:** `GroupMember.swift`, `CheckIn.swift`

---

## 🎉 Next Steps

**Phase 5 Preview:**
- Title badges will appear in `LeaderboardRow`
- Title badges will appear in `MemberProfileView`
- Achievement animations when earning new titles
- Title-specific leaderboards

**See you in Phase 5! 🏆**
