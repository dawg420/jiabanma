# Phase 5: Title System Architecture

## System Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         User Actions                             │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      CheckInService                              │
│  • performCheckIn()                                              │
│  • Updates GroupMember stats                                     │
│  • storedStreak increments                                       │
│  • lastCheckInDate updated                                       │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                        GroupMember                               │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │ Stored Properties:                                        │  │
│  │  • storedStreak: Int                                      │  │
│  │  • lastCheckInDate: String?                               │  │
│  │  • totalCheckIns: Int                                     │  │
│  │  • longestStreak: Int                                     │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                   │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │ Computed Properties:                                      │  │
│  │  • currentStreak: Int                                     │  │
│  │    → Returns storedStreak if lastCheckIn is today/        │  │
│  │       yesterday, else 0                                   │  │
│  │                                                            │  │
│  │  • currentAntiStreak: Int                                 │  │
│  │    → Returns days since lastCheckInDate                   │  │
│  └───────────────────────────────────────────────────────────┘  │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       TitleService                               │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │ getCurrentTitle(for member: GroupMember) -> Title?        │  │
│  │                                                            │  │
│  │  Step 1: Check if member.currentStreak >= 3               │  │
│  │          └─> YES: Return highest streak title             │  │
│  │          └─> NO: Go to Step 2                             │  │
│  │                                                            │  │
│  │  Step 2: Check if member.currentAntiStreak >= 3           │  │
│  │          └─> YES: Return highest anti-streak title        │  │
│  │          └─> NO: Return nil                               │  │
│  │                                                            │  │
│  │  Logic: Get highest earned title within type              │  │
│  │         filter { $0.threshold <= score }.last             │  │
│  └───────────────────────────────────────────────────────────┘  │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                          Title                                   │
│  • id: "streak_5"                                                │
│  • name: "内卷先锋"                                              │
│  • emoji: "⚔️"                                                   │
│  • type: .streak                                                 │
│  • threshold: 5                                                  │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      TitleBadge (SwiftUI)                        │
│  ┌──────────────────────────────────────┐                       │
│  │  ⚔️ 内卷先锋                         │                       │
│  └──────────────────────────────────────┘                       │
│  • Gradient background (orange/purple/gold)                      │
│  • Three sizes: small, medium, large                             │
│  • Three styles: filled, outlined, subtle                        │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow: Check-In to Title Display

```
┌──────────────────────────────────────────────────────────────────┐
│ 1. User taps 加班 button                                         │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 2. CheckInService.performCheckIn()                               │
│    • Create CheckIn document                                     │
│    • member.totalCheckIns += 1                                   │
│    • member.storedStreak = calculateNewStreak()                  │
│    • member.lastCheckInDate = today                              │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 3. Save to Firestore                                             │
│    groupMembers/{groupId}/members/{userId}                       │
│    {                                                              │
│      totalCheckIns: 5,                                           │
│      currentStreak: 5,  // This is storedStreak                  │
│      lastCheckInDate: "2026-01-23"                               │
│    }                                                              │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 4. ViewModel reloads member                                      │
│    let member = await groupRepository.getMember(...)             │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 5. GroupMember computed property evaluates                       │
│    var currentStreak: Int {                                      │
│      if lastCheckInDate is today/yesterday:                      │
│        return storedStreak  // 5                                 │
│      else:                                                        │
│        return 0                                                   │
│    }                                                              │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 6. TitleService computes title                                   │
│    member.currentStreak = 5                                      │
│    5 >= 3? YES                                                    │
│    Get all streak titles where threshold <= 5                    │
│    → [卷王学徒(3), 内卷先锋(5)]                                  │
│    Return highest: 内卷先锋 ⚔️                                   │
└────────────┬─────────────────────────────────────────────────────┘
             │
             ▼
┌──────────────────────────────────────────────────────────────────┐
│ 7. UI displays badge                                             │
│    TitleBadge(title: title, size: .medium, style: .filled)       │
│    → Shows: ⚔️ 内卷先锋 with orange gradient                     │
└──────────────────────────────────────────────────────────────────┘
```

---

## Title Priority Decision Tree

```
                    ┌─────────────────────┐
                    │  GroupMember Stats  │
                    └──────────┬──────────┘
                               │
                               ▼
                    ┌─────────────────────┐
                    │ currentStreak >= 3? │
                    └──────────┬──────────┘
                               │
                ┌──────────────┴──────────────┐
                │                             │
               YES                           NO
                │                             │
                ▼                             ▼
    ┌───────────────────────┐    ┌───────────────────────┐
    │  Return Streak Title  │    │currentAntiStreak >= 3?│
    │                       │    └──────────┬────────────┘
    │  Filter by threshold  │               │
    │  Get highest earned   │    ┌──────────┴──────────┐
    │                       │    │                     │
    │  Example:             │   YES                   NO
    │  5 days = ⚔️内卷先锋 │    │                     │
    └───────────────────────┘    ▼                     ▼
                        ┌──────────────────┐  ┌────────────┐
                        │Return Anti-Streak│  │ Return nil │
                        │      Title       │  │  (No Title)│
                        │                  │  └────────────┘
                        │  Example:        │
                        │  5 days = 🛋️躺平│
                        │         先锋     │
                        └──────────────────┘

Priority: Streak ALWAYS beats Anti-Streak
(Even if anti-streak number is higher)
```

---

## Title Thresholds Visualization

### Streak Titles (Orange 🟠)
```
Days:  0    1    2    3    4    5    6    7    8    9   10  ...  15  ...  30
       │    │    │    │    │    │    │    │    │    │    │       │       │
Title: └─────────┴────┬────────┴────┴────┬────────┴─────┬───────┬───────┴──
                      │                  │              │       │
                   📚 卷王学徒          ⚔️ 内卷先锋   🐴 牛马  ⚡ 加班  🕴️ 007  🔄 永动机
                   (3 days)           (5 days)      本马    战神    传奇
                                                  (7 days)(10)   (15)    (30)

Key:
• Below 3 days: No title
• At threshold: Earn that title
• Between thresholds: Keep lower title
• Above 30 days: Stay at 永动机 (highest)
```

### Anti-Streak Titles (Purple 🟣)
```
Days:  0    1    2    3    4    5    6    7    8    9   10  ...  15  ...  30
       │    │    │    │    │    │    │    │    │    │    │       │       │
Title: └─────────┴────┬────────┴────┴────┬────────┴─────┬───────┬───────┴──
                      │                  │              │       │
                   🐟 摸鱼达人          🛋️ 躺平先锋   👑 带薪  🧘 人间  💀 老板  💰 已财务
                   (3 days)           (5 days)      拉屎王  清醒    克星    自由
                                                  (7 days)(10)   (15)    (30)
```

---

## Title Change Flow

### Scenario: User Goes from 4 → 5 Day Streak

```
BEFORE CHECK-IN:
┌────────────────────────────────┐
│ GroupMember                    │
│  storedStreak: 4               │
│  lastCheckInDate: "2026-01-22" │
│  → currentStreak: 4            │
│                                │
│ TitleService:                  │
│  4 >= 3? YES                   │
│  Titles <= 4: [3]              │
│  → 📚 卷王学徒                 │
└────────────────────────────────┘

       ⬇️ User checks in ⬇️

AFTER CHECK-IN:
┌────────────────────────────────┐
│ GroupMember (updated)          │
│  storedStreak: 5               │
│  lastCheckInDate: "2026-01-23" │
│  → currentStreak: 5            │
│                                │
│ TitleService:                  │
│  5 >= 3? YES                   │
│  Titles <= 5: [3, 5]           │
│  → ⚔️ 内卷先锋 (NEW!)          │
└────────────────────────────────┘

       ⬇️ Title Change Detection ⬇️

┌────────────────────────────────┐
│ TitleChange                    │
│  previousTitle: 📚 卷王学徒    │
│  newTitle: ⚔️ 内卷先锋         │
│  isUpgrade: true ✅            │
└────────────────────────────────┘

       ⬇️ UI Response ⬇️

┌────────────────────────────────┐
│ Celebration Modal              │
│                                │
│       🎉                       │
│    称号升级！                  │
│                                │
│  📚 卷王学徒 → ⚔️ 内卷先锋     │
│                                │
│  [太棒了！]                    │
└────────────────────────────────┘
```

---

## Component Hierarchy

```
GroupDetailView
├── CheckInButton
│   └── (Tap) → performCheckIn()
│
├── YourTitleSection
│   └── if let title = titleService.getCurrentTitle(for: currentMember)
│       └── TitleBadge(title: title, size: .medium, style: .filled)
│
└── TodaysWarriorsSection
    └── ForEach(warriors)
        └── WarriorRow
            └── TitleBadge(title: title, size: .small, style: .filled)


LeaderboardView
└── ForEach(rankedMembers)
    └── LeaderboardRow
        ├── Rank Badge
        ├── Avatar
        ├── User Name
        ├── TitleBadge(title: title, size: .small, style: .filled)  ← NEW
        └── Score


MemberProfileView (Sheet)
├── Header
│   ├── Large Avatar
│   ├── Name
│   └── AnimatedTitleBadge(title: title, size: .large)  ← NEW
│
├── Stats Grid
│   └── [Total, Current Streak, Longest, Anti-Streak]
│
├── Milestone Badge (Optional)
│   └── TitleBadge(title: milestone, size: .medium, style: .filled)
│
└── Calendar Heatmap
    └── [90 days of check-in visualization]
```

---

## State Management Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    ViewModel Layer                           │
│  @Published var currentMember: GroupMember?                  │
│  @Published var titleChange: TitleChange?                    │
│  @Published var showTitleCelebration: Bool = false           │
└────────────┬────────────────────────────────────────────────┘
             │
             │ Updates trigger view re-renders
             │
             ▼
┌─────────────────────────────────────────────────────────────┐
│                     View Layer                               │
│  • Observes @Published properties                            │
│  • Calls titleService.getCurrentTitle() on each render       │
│  • Renders TitleBadge if title exists                        │
│  • Shows celebration modal if showTitleCelebration = true    │
└─────────────────────────────────────────────────────────────┘

Key: Title computation happens in VIEW, not stored in ViewModel
Benefit: Always fresh, no stale data, automatic updates
```

---

## File Organization

```
JiabanMa/
├── Core/
│   ├── Models/
│   │   ├── GroupMember.swift  ✏️ (existing - uses computed properties)
│   │   └── Title.swift  ✨ NEW
│   │
│   └── Services/
│       └── TitleService.swift  ✨ NEW
│
├── SharedUI/
│   └── Components/
│       ├── TitleBadge.swift  ✨ NEW
│       └── TitleCelebrationView.swift  ⏳ TODO (Step 5.4)
│
├── Features/
│   ├── Leaderboard/
│   │   └── Views/
│   │       └── LeaderboardRow.swift  ⏳ UPDATE (Step 5.3)
│   │
│   ├── Profile/
│   │   └── Views/
│   │       └── MemberProfileView.swift  ⏳ UPDATE (Step 5.3)
│   │
│   └── Groups/
│       ├── Views/
│       │   └── GroupDetailView.swift  ⏳ UPDATE (Step 5.3)
│       └── ViewModels/
│           └── GroupDetailViewModel.swift  ⏳ UPDATE (Step 5.4)
│
└── Tests/
    └── TitleServiceTests.swift  ✨ NEW
```

---

## Integration Points Summary

```
┌─────────────────────────────────────────────────────────────┐
│                  WHERE TITLES APPEAR                         │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. Leaderboard Rows                                         │
│     └─> Small badge after user name                         │
│     └─> All members with titles show badge                  │
│                                                              │
│  2. Member Profile                                           │
│     └─> Large badge below avatar                            │
│     └─> Animated appearance                                 │
│     └─> Optional milestone badge in stats                   │
│                                                              │
│  3. Group Detail - "Your Title" Section                      │
│     └─> Medium badge with description                       │
│     └─> Shows current streak count                          │
│     └─> Encouragement if no title                           │
│                                                              │
│  4. After Check-In                                           │
│     └─> Celebration modal (if upgraded)                     │
│     └─> Alert notification (if changed)                     │
│     └─> No notification (if same tier)                      │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## Testing Matrix

```
┌───────────────┬─────────┬─────────┬─────────┬─────────┐
│   Streak      │ Title   │  Color  │  Emoji  │ Tested? │
├───────────────┼─────────┼─────────┼─────────┼─────────┤
│  0-2 days     │  None   │   N/A   │   N/A   │   ✅    │
│  3-4 days     │ 卷王学徒│ Orange  │   📚    │   ✅    │
│  5-6 days     │ 内卷先锋│ Orange  │   ⚔️    │   ✅    │
│  7-9 days     │ 牛马本马│ Orange  │   🐴    │   ✅    │
│ 10-14 days    │ 加班战神│ Orange  │   ⚡    │   ✅    │
│ 15-29 days    │ 007传奇 │ Orange  │   🕴️    │   ✅    │
│  30+ days     │  永动机 │ Orange  │   🔄    │   ✅    │
└───────────────┴─────────┴─────────┴─────────┴─────────┘

┌───────────────┬─────────┬─────────┬─────────┬─────────┐
│ Anti-Streak   │ Title   │  Color  │  Emoji  │ Tested? │
├───────────────┼─────────┼─────────┼─────────┼─────────┤
│  0-2 days     │  None   │   N/A   │   N/A   │   ✅    │
│  3-4 days     │ 摸鱼达人│ Purple  │   🐟    │   ✅    │
│  5-6 days     │ 躺平先锋│ Purple  │   🛋️    │   ✅    │
│  7-9 days     │ 拉屎王  │ Purple  │   👑    │   ✅    │
│ 10-14 days    │ 人间清醒│ Purple  │   🧘    │   ✅    │
│ 15-29 days    │ 老板克星│ Purple  │   💀    │   ✅    │
│  30+ days     │ 财务自由│ Purple  │   💰    │   ✅    │
└───────────────┴─────────┴─────────┴─────────┴─────────┘

┌───────────────┬─────────┬─────────┬─────────┬─────────┐
│ Edge Cases    │Expected │ Result  │  Emoji  │ Tested? │
├───────────────┼─────────┼─────────┼─────────┼─────────┤
│ Both >= 3     │ Streak  │ Streak  │   📚/⚔️ │   ✅    │
│ Exact at 3    │ Title   │ 卷王学徒│   📚    │   ✅    │
│ Between tiers │ Lower   │ Correct │  Varies │   ✅    │
│ Negative val  │ None    │  None   │   N/A   │   ✅    │
│ Zero values   │ None    │  None   │   N/A   │   ✅    │
│ Very high     │ Max     │ 永动机  │   🔄    │   ✅    │
└───────────────┴─────────┴─────────┴─────────┴─────────┘
```

---

## Summary: Key Architectural Principles

### 1. Computed, Not Stored ✅
```
Database stores: storedStreak, lastCheckInDate
Code computes:   currentStreak, currentAntiStreak, title
Benefit:         Always accurate, no sync issues
```

### 2. Single Responsibility ✅
```
Title.swift:        Data structure
TitleService.swift: Business logic
TitleBadge.swift:   UI presentation
Tests:              Verification
```

### 3. Dependency Inversion ✅
```
Views depend on:      TitleServiceProtocol (abstraction)
Not on:               Concrete TitleService class
Benefit:              Easy to test, easy to swap implementations
```

### 4. Open/Closed ✅
```
Adding new title:     Just add to Title.streakTitles array
No code changes in:   TitleService, Views, ViewModels
Benefit:              Extensible without modification
```

### 5. Interface Segregation ✅
```
getCurrentTitle():    For display
getAllEarnedTitles(): For testing/achievements
checkTitleChange():   For notifications
Benefit:              Use only what you need
```

---

**This architecture diagram provides a complete visual overview of how the title system works from data to UI! 🎨📊**
