# Phase 4 Architecture Diagram

## 📊 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌───────────────────┐      ┌──────────────────────┐            │
│  │ GroupDetailView   │─────▶│  LeaderboardView     │            │
│  │                   │      │                      │            │
│  │ [排行榜 Button]   │      │  ┌────────────────┐ │            │
│  └───────────────────┘      │  │ Segmented      │ │            │
│                              │  │ Picker         │ │            │
│                              │  │ [总/连/摸鱼]  │ │            │
│                              │  └────────────────┘ │            │
│                              │                      │            │
│                              │  ┌────────────────┐ │            │
│                              │  │ Current User   │ │            │
│                              │  │ Rank Card      │ │            │
│                              │  └────────────────┘ │            │
│                              │                      │            │
│                              │  ┌────────────────┐ │            │
│                              │  │ LeaderboardRow │─┼───┐        │
│                              │  │ LeaderboardRow │ │   │        │
│                              │  │ LeaderboardRow │ │   │        │
│                              │  │      ...       │ │   │        │
│                              │  └────────────────┘ │   │        │
│                              └──────────────────────┘   │        │
│                                                         │        │
│                                                         ▼        │
│                              ┌──────────────────────────────┐   │
│                              │  MemberProfileView (Sheet)   │   │
│                              │                              │   │
│                              │  ┌────────────────────────┐  │   │
│                              │  │ Avatar & Name          │  │   │
│                              │  └────────────────────────┘  │   │
│                              │                              │   │
│                              │  ┌──────────┬──────────┐     │   │
│                              │  │ Total    │ Streak   │     │   │
│                              │  ├──────────┼──────────┤     │   │
│                              │  │ Longest  │ Anti     │     │   │
│                              │  └──────────┴──────────┘     │   │
│                              │                              │   │
│                              │  ┌────────────────────────┐  │   │
│                              │  │ CalendarHeatmap        │  │   │
│                              │  │  [90 days of history]  │  │   │
│                              │  └────────────────────────┘  │   │
│                              └──────────────────────────────┘   │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                         VIEW MODEL LAYER                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │          LeaderboardViewModel (@MainActor)              │    │
│  │                                                          │    │
│  │  @Published var leaderboard: [RankedMember]             │    │
│  │  @Published var selectedType: LeaderboardType           │    │
│  │  @Published var isLoading: Bool                         │    │
│  │  @Published var currentUserRank: Int?                   │    │
│  │                                                          │    │
│  │  func loadLeaderboard() async                           │    │
│  │  func changeLeaderboardType(_ type: LeaderboardType)    │    │
│  └──────────────────────┬───────────────────────────────────┘    │
│                         │                                        │
│                         │ Uses                                   │
│                         ▼                                        │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │        MemberProfileViewModel (@MainActor)              │    │
│  │                                                          │    │
│  │  @Published var member: GroupMember                     │    │
│  │  @Published var checkInDates: Set<String>              │    │
│  │  @Published var isLoading: Bool                         │    │
│  │                                                          │    │
│  │  func loadCheckInHistory() async                        │    │
│  └──────────────────────┬───────────────────────────────────┘    │
│                         │                                        │
└─────────────────────────┼────────────────────────────────────────┘
                          │
┌─────────────────────────┼────────────────────────────────────────┐
│                         │        SERVICE LAYER                    │
├─────────────────────────┼────────────────────────────────────────┤
│                         ▼                                        │
│  ┌───────────────────────────────────────────────────────┐      │
│  │           LeaderboardService                          │      │
│  │                                                        │      │
│  │  func getLeaderboard(groupId, type)                   │      │
│  │       -> [RankedMember]                               │      │
│  │                                                        │      │
│  │  • sortMembers(_ members, by type)                    │      │
│  │  • assignRanks(to members, type)                      │      │
│  │  • getScore(for member, type)                         │      │
│  │                                                        │      │
│  │  Sorting Logic:                                        │      │
│  │  ├─ Total: totalCheckIns DESC                         │      │
│  │  ├─ Streak: currentStreak DESC, totalCheckIns DESC   │      │
│  │  └─ Anti: currentAntiStreak DESC, totalCheckIns ASC  │      │
│  └────────────────────┬──────────────────────────────────┘      │
│                       │                                          │
│                       │ Uses                                     │
│                       ▼                                          │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                       REPOSITORY LAYER                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────────────┐       ┌─────────────────────────┐     │
│  │  GroupRepository     │       │  CheckInRepository      │     │
│  │                      │       │                         │     │
│  │  getGroupMembers()   │       │  getUserCheckIns()      │     │
│  │  getMember()         │       │  getGroupCheckIns()     │     │
│  │  updateMember()      │       │  getCheckIn()           │     │
│  └──────────┬───────────┘       └───────────┬─────────────┘     │
│             │                               │                   │
│             │                               │                   │
└─────────────┼───────────────────────────────┼───────────────────┘
              │                               │
┌─────────────┼───────────────────────────────┼───────────────────┐
│             │         DATA LAYER            │                   │
├─────────────┼───────────────────────────────┼───────────────────┤
│             ▼                               ▼                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                   Firebase Firestore                     │   │
│  │                                                           │   │
│  │  Collection: groups                                       │   │
│  │  ├─ {groupId}                                            │   │
│  │  │   └─ members (subcollection)                          │   │
│  │  │       ├─ {userId}                                     │   │
│  │  │       │   ├─ totalCheckIns: Int                       │   │
│  │  │       │   ├─ currentStreak: Int                       │   │
│  │  │       │   ├─ longestStreak: Int                       │   │
│  │  │       │   └─ currentAntiStreak: Int                   │   │
│  │                                                           │   │
│  │  Collection: checkIns                                     │   │
│  │  ├─ {userId}_{groupId}_{date}                            │   │
│  │  │   ├─ userId: String                                   │   │
│  │  │   ├─ groupId: String                                  │   │
│  │  │   ├─ date: String (yyyy-MM-dd)                        │   │
│  │  │   ├─ checkedInAt: Timestamp                           │   │
│  │  │   └─ undoneAt: Timestamp? (null)                      │   │
│  │                                                           │   │
│  │  Collection: users                                        │   │
│  │  ├─ {userId}                                             │   │
│  │  │   ├─ displayName: String                              │   │
│  │  │   ├─ avatarURL: String?                               │   │
│  │  │   └─ bio: String?                                     │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow Diagrams

### Loading Leaderboard Flow

```
User Action
    │
    ├─ Tap "排行榜" button
    │
    ▼
LeaderboardView.task
    │
    ├─ viewModel.loadLeaderboard()
    │
    ▼
LeaderboardViewModel
    │
    ├─ Set isLoading = true
    │
    ▼
LeaderboardService.getLeaderboard()
    │
    ├─ groupRepository.getGroupMembers(groupId)
    │
    ▼
FirebaseGroupRepository
    │
    ├─ Query: groups/{groupId}/members
    │   with user data joined
    │
    ▼
Firebase Firestore
    │
    ├─ Returns: [GroupMember]
    │
    ▼
LeaderboardService
    │
    ├─ sortMembers(members, by: type)
    ├─ assignRanks(to: sortedMembers)
    │
    ▼
LeaderboardViewModel
    │
    ├─ Update @Published leaderboard
    ├─ Set isLoading = false
    │
    ▼
LeaderboardView
    │
    └─ UI updates with ranked list
```

### View Profile Flow

```
User Action
    │
    ├─ Tap LeaderboardRow
    │
    ▼
LeaderboardView
    │
    ├─ Set selectedMember = member
    ├─ Set showMemberProfile = true
    │
    ▼
MemberProfileView appears (sheet)
    │
    ├─ viewModel.loadCheckInHistory()
    │
    ▼
MemberProfileViewModel
    │
    ├─ Set isLoading = true
    │
    ▼
CheckInRepository.getUserCheckIns()
    │
    ├─ Parameters:
    │   ├─ userId: member.userId
    │   ├─ groupId: member.groupId
    │   ├─ startDate: 90 days ago
    │   └─ endDate: today
    │
    ▼
FirebaseCheckInRepository
    │
    ├─ Query: checkIns
    │   WHERE userId = {userId}
    │   AND groupId = {groupId}
    │   AND date >= {startDate}
    │   AND date <= {endDate}
    │
    ▼
Firebase Firestore
    │
    ├─ Returns: [CheckIn]
    │
    ▼
MemberProfileViewModel
    │
    ├─ Filter active check-ins
    ├─ Extract dates to Set<String>
    ├─ Update @Published checkInDates
    ├─ Set isLoading = false
    │
    ▼
MemberProfileView
    │
    ├─ Display stats grid
    └─ Display CalendarHeatmap
```

### Switch Leaderboard Type Flow

```
User Action
    │
    ├─ Tap segment (总加班 / 连续加班 / 摸鱼天数)
    │
    ▼
LeaderboardView
    │
    ├─ Set viewModel.selectedType
    │
    ▼
LeaderboardViewModel.$selectedType (Combine)
    │
    ├─ .dropFirst()
    ├─ .sink { newType in ... }
    │
    ▼
Automatic reload triggered
    │
    ├─ Task { await loadLeaderboard() }
    │
    ▼
[Same flow as "Loading Leaderboard"]
```

---

## 🎯 Component Relationships

```
SharedUI Components
    │
    ├─ CalendarHeatmap
    │   └─ Used by: MemberProfileView
    │
    └─ LeaderboardRow
        └─ Used by: LeaderboardView

Models
    │
    ├─ GroupMember
    │   ├─ Used by: All views
    │   └─ Contains: User (joined)
    │
    ├─ RankedMember
    │   ├─ Created by: LeaderboardService
    │   └─ Used by: LeaderboardRow
    │
    ├─ CheckIn
    │   └─ Used by: CheckInRepository, MemberProfileViewModel
    │
    └─ LeaderboardType (Enum)
        ├─ .total
        ├─ .streak
        └─ .antiStreak

Enums & Types
    │
    └─ LeaderboardType
        ├─ title: String
        └─ emptyMessage: String
```

---

## 🔐 Security & Permissions

```
Firebase Security Rules Required:

┌─────────────────────────────────────┐
│ checkIns Collection                 │
├─────────────────────────────────────┤
│ allow read: if authenticated        │
│         and member of group         │
└─────────────────────────────────────┘
        │
        ▼
┌─────────────────────────────────────┐
│ groups/{groupId}/members            │
├─────────────────────────────────────┤
│ allow read: if authenticated        │
│         and member of group         │
└─────────────────────────────────────┘
        │
        ▼
┌─────────────────────────────────────┐
│ users/{userId}                      │
├─────────────────────────────────────┤
│ allow read: if authenticated        │
└─────────────────────────────────────┘

Firestore Indexes Required:

┌─────────────────────────────────────┐
│ Collection: checkIns                │
├─────────────────────────────────────┤
│ Fields:                             │
│  • userId (Ascending)               │
│  • groupId (Ascending)              │
│  • date (Ascending)                 │
│                                     │
│ Query Scope: Collection             │
└─────────────────────────────────────┘
```

---

## 📊 State Management

```
LeaderboardViewModel State:
┌─────────────────────────────────────┐
│ @Published var leaderboard          │ ◄─── Service response
│ @Published var selectedType         │ ◄─── User interaction
│ @Published var isLoading            │ ◄─── Async operation state
│ @Published var errorMessage         │ ◄─── Error handling
│ @Published var currentUserRank      │ ◄─── Computed from leaderboard
└─────────────────────────────────────┘
        │
        │ Observed by
        ▼
LeaderboardView (SwiftUI)
        │
        │ Triggers
        ▼
┌─────────────────────────────────────┐
│ UI Updates (automatic)              │
│  • List content                     │
│  • Loading spinner                  │
│  • Error messages                   │
│  • Current user highlighting        │
└─────────────────────────────────────┘

MemberProfileViewModel State:
┌─────────────────────────────────────┐
│ @Published var member               │ ◄─── Initialized
│ @Published var checkInDates         │ ◄─── Repository response
│ @Published var isLoading            │ ◄─── Async operation state
│ @Published var errorMessage         │ ◄─── Error handling
│                                     │
│ var stats: [(title, value)]        │ ◄─── Computed property
└─────────────────────────────────────┘
        │
        │ Observed by
        ▼
MemberProfileView (SwiftUI)
        │
        │ Triggers
        ▼
┌─────────────────────────────────────┐
│ UI Updates (automatic)              │
│  • Stats grid                       │
│  • Calendar heatmap                 │
│  • Loading spinner                  │
│  • Error messages                   │
└─────────────────────────────────────┘
```

---

## 🎨 UI Component Tree

```
GroupDetailView
    └── leaderboardButton (NavigationLink)
            │
            ▼
        LeaderboardView
            ├── Picker (segmented control)
            │   ├── "总加班" (.total)
            │   ├── "连续加班" (.streak)
            │   └── "摸鱼天数" (.antiStreak)
            │
            ├── currentUserRankCard (conditional)
            │   └── HStack
            │       ├── Image (person.fill)
            │       ├── Text ("你的排名: #N")
            │       └── Image (arrow.down)
            │
            └── ScrollView
                └── LazyVStack
                    └── ForEach(leaderboard)
                        └── LeaderboardRow
                            ├── rankBadge
                            │   ├── Medal emoji (top 3)
                            │   └── Number badge (4+)
                            │
                            ├── avatar
                            │   ├── AsyncImage
                            │   └── Circle border
                            │
                            ├── VStack (user info)
                            │   ├── Text (name)
                            │   └── Text (stats)
                            │
                            └── VStack (score)
                                ├── Text (number)
                                └── Text ("天")

MemberProfileView (sheet)
    └── NavigationStack
        └── ScrollView
            └── VStack
                ├── headerSection
                │   ├── avatar (80pt)
                │   ├── Text (displayName)
                │   └── Text (bio)
                │
                ├── statsGrid
                │   └── LazyVGrid (2 columns)
                │       ├── statCard (总加班)
                │       ├── statCard (当前连续)
                │       ├── statCard (最长连续)
                │       └── statCard (当前摸鱼)
                │
                └── CalendarHeatmap
                    ├── HStack (header)
                    │   ├── Text ("打卡日历")
                    │   └── Text ("N 天")
                    │
                    ├── HStack (day headers)
                    │   └── Text × 7 (日一二...)
                    │
                    ├── LazyVGrid (7 columns)
                    │   └── ForEach(dateRange)
                    │       └── RoundedRectangle
                    │           └── Color (intensity)
                    │
                    └── legend
                        ├── Text ("更少")
                        ├── HStack (5 boxes)
                        └── Text ("更多")
```

---

This architecture follows **MVVM** principles with:
- ✅ Clear separation of concerns
- ✅ Unidirectional data flow
- ✅ Protocol-oriented design
- ✅ Testable components
- ✅ SwiftUI reactive updates
