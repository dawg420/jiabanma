# ⚡ Phase 4 Quick Start Guide

## 🚀 Get Started in 5 Minutes

### 1. Add the Files (Copy these 7 files to your project)

```
Core/
├── Services/
│   └── LeaderboardService.swift
└── Repositories/
    └── CheckInRepository.swift

Features/
├── Leaderboard/
│   ├── Views/
│   │   ├── LeaderboardView.swift
│   │   └── LeaderboardRow.swift
│   └── ViewModels/
│       └── LeaderboardViewModel.swift
└── Profile/
    ├── Views/
    │   └── MemberProfileView.swift
    └── ViewModels/
        └── MemberProfileViewModel.swift

SharedUI/
└── Components/
    └── CalendarHeatmap.swift
```

### 2. Update GroupDetailView.swift

Add this after the "Today's Warriors" section:

```swift
// Leaderboard button
leaderboardButton
```

Then add this computed property at the end:

```swift
private var leaderboardButton: some View {
    NavigationLink {
        if let currentUserId = viewModel.authService.currentUser?.id {
            LeaderboardView(groupId: viewModel.group.id, currentUserId: currentUserId)
        }
    } label: {
        HStack {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 20))
                .foregroundColor(Constants.Colors.accent)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("排行榜")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("查看成员排名")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(Constants.Colors.cardBackground)
        .cornerRadius(Constants.UI.cornerRadius)
        .padding(.horizontal, Constants.UI.padding)
    }
}
```

### 3. Create Firestore Index

Run the app and tap "排行榜". Firestore will show an error with a link to create the index automatically. Click it!

Or create manually:
- Collection: `checkIns`
- Fields: `userId` (Asc), `groupId` (Asc), `date` (Asc)

### 4. Test It!

1. Open a group
2. Tap "排行榜"
3. See the leaderboard
4. Tap a member
5. View their profile and calendar

**Done! 🎉**

---

## 🎯 Usage Examples

### Display Leaderboard
```swift
LeaderboardView(
    groupId: "your-group-id",
    currentUserId: "current-user-id"
)
```

### Show Member Profile
```swift
MemberProfileView(member: yourGroupMember)
```

### Get Rankings Programmatically
```swift
let service = LeaderboardService()
let leaderboard = try await service.getLeaderboard(
    groupId: "group-id",
    type: .total
)
```

---

## 🎨 Three Leaderboard Types

### 1. Total (总加班)
Shows all-time check-in counts
```swift
.getLeaderboard(groupId: id, type: .total)
```

### 2. Streak (连续加班)
Shows current consecutive streaks
```swift
.getLeaderboard(groupId: id, type: .streak)
```

### 3. Anti-Streak (摸鱼天数)
Shows days without check-in (fun!)
```swift
.getLeaderboard(groupId: id, type: .antiStreak)
```

---

## 🐛 Quick Troubleshooting

**Leaderboard is empty?**
- Make sure members have check-ins with `totalCheckIns > 0`
- Verify Firebase permissions allow reading check-ins

**Profile won't open?**
- Check that `GroupMember` has a `user` property populated
- Verify sheet presentation is working

**Calendar not showing dates?**
- Ensure check-in dates are in format "yyyy-MM-dd"
- Verify `getUserCheckIns()` is returning data

**Images not loading?**
- Check avatar URLs are valid
- Verify network permissions in Info.plist

---

## 📖 More Information

- **Full Guide:** `PHASE4_REFERENCE_GUIDE.md`
- **Testing:** `PHASE4_TESTING_CHECKLIST.md`
- **Integration:** `PHASE4_MIGRATION.md`
- **Summary:** `PHASE4_SUMMARY.md`

---

## 💪 You're Ready!

Phase 4 is now live in your app. Users can compete on leaderboards and view detailed statistics!

**Next:** Phase 5 - Add title badges and achievements! 🏆
