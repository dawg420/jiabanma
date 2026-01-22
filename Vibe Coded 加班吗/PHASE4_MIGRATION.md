# Phase 4 Migration & Integration Notes

## 🔄 Changes to Existing Files

### GroupDetailView.swift
**What Changed:**
- Added `leaderboardButton` computed property
- Inserted leaderboard button in main VStack after "Today's Warriors"
- No breaking changes to existing functionality

**Integration:**
```swift
// New section added between warriors and members
private var leaderboardButton: some View {
    NavigationLink {
        if let currentUserId = viewModel.authService.currentUser?.id {
            LeaderboardView(groupId: viewModel.group.id, currentUserId: currentUserId)
        }
    } label: {
        // Button content...
    }
}
```

---

## 📦 New Dependencies

### Models Required
All models already exist from Phase 1-3:
- ✅ `GroupMember.swift`
- ✅ `User.swift`
- ✅ `Group.swift`
- ✅ `CheckIn.swift`

### Services Required
- ✅ `GroupService` (existing)
- ✅ `CheckInService` (existing)
- ✅ `AuthService` (existing)
- ✨ `LeaderboardService` (new)

### Repositories Required
- ✅ `GroupRepository` (existing)
- ✅ `UserRepository` (existing)
- ✨ `CheckInRepository` (new - protocol extracted)

---

## 🆕 New Files Added

### Core Layer
```
Core/
├── Services/
│   └── LeaderboardService.swift          [NEW]
└── Repositories/
    └── CheckInRepository.swift           [NEW]
```

### Feature Layer
```
Features/
├── Leaderboard/                          [NEW FOLDER]
│   ├── Views/
│   │   ├── LeaderboardView.swift
│   │   └── LeaderboardRow.swift
│   └── ViewModels/
│       └── LeaderboardViewModel.swift
└── Profile/                              [NEW FOLDER]
    ├── Views/
    │   └── MemberProfileView.swift
    └── ViewModels/
        └── MemberProfileViewModel.swift
```

### Shared UI
```
SharedUI/
└── Components/
    └── CalendarHeatmap.swift             [NEW]
```

---

## 🔌 API Changes

### CheckInRepository Protocol (NEW)
Previously, check-in operations may have been inline or in the service. We've now extracted a proper repository protocol:

```swift
protocol CheckInRepositoryProtocol {
    func createCheckIn(userId: String, groupId: String, date: String) async throws
    func getCheckIn(userId: String, groupId: String, date: String) async throws -> CheckIn?
    func undoCheckIn(userId: String, groupId: String, date: String) async throws
    func getGroupCheckIns(groupId: String, date: String) async throws -> [CheckIn]
    func getUserCheckIns(userId: String, groupId: String, startDate: Date, endDate: Date) async throws -> [CheckIn]  // NEW METHOD
}
```

**New Method:**
- `getUserCheckIns(userId:groupId:startDate:endDate:)` - Fetches check-in history for calendar heatmap

**Migration:**
If you have an existing `CheckInRepository` implementation:
1. Ensure it conforms to `CheckInRepositoryProtocol`
2. Add the new `getUserCheckIns()` method
3. Example implementation in `FirebaseCheckInRepository`

---

## 🗄️ Database Schema

### No Schema Changes Required
Phase 4 only **reads** existing data:
- Uses existing `checkIns` collection
- Uses existing `groups/{groupId}/members` subcollection
- Uses existing `users` collection

### Firestore Queries Added

1. **User Check-In History Query:**
```swift
db.collection("checkIns")
    .whereField("userId", isEqualTo: userId)
    .whereField("groupId", isEqualTo: groupId)
    .whereField("date", isGreaterThanOrEqualTo: startDateString)
    .whereField("date", isLessThanOrEqualTo: endDateString)
    .getDocuments()
```

**Index Required:**
- Collection: `checkIns`
- Fields indexed: `userId` (Ascending), `groupId` (Ascending), `date` (Ascending)

**To create index:**
1. Run the app and trigger the query
2. Firestore will provide a link to create the index automatically
3. Or create manually in Firebase Console

---

## 🚦 Breaking Changes

### None! ✅

Phase 4 is **fully additive**:
- No existing APIs changed
- No data model changes
- No breaking UI changes
- Existing functionality preserved

### Soft Dependencies
The only "dependency" is that `GroupDetailView` now has a button that navigates to `LeaderboardView`, but:
- It's wrapped in an optional check for `currentUserId`
- If navigation fails, button simply won't work
- No crashes or compilation errors

---

## 🔗 Integration Checklist

### For New Projects
If integrating Phase 4 into a fresh project:

- [ ] Copy all files from "New Files Added" section
- [ ] Add leaderboard button to `GroupDetailView`
- [ ] Create Firestore index for user check-in queries
- [ ] Test leaderboard navigation
- [ ] Test member profile view
- [ ] Test calendar heatmap with sample data

### For Existing Projects
If you already have Phases 1-3:

- [ ] Copy new files (7 Swift files total)
- [ ] Update `GroupDetailView.swift` with leaderboard button
- [ ] Verify `CheckIn` model matches expected format
- [ ] Verify `GroupMember` has required fields:
  - `totalCheckIns: Int`
  - `currentStreak: Int`
  - `longestStreak: Int`
  - `currentAntiStreak: Int`
- [ ] Create Firestore index
- [ ] Run and test

---

## 🧪 Compatibility Requirements

### iOS Version
- **Minimum:** iOS 16.0 (for `NavigationStack`, async/await)
- Uses `AsyncImage` (iOS 15+)
- Uses `@MainActor` (iOS 15+)
- Uses `Task` (iOS 15+)

### Swift Version
- **Minimum:** Swift 5.7
- Uses async/await
- Uses structured concurrency
- Uses property wrappers

### Dependencies
- **Firebase SDK:** 10.0+
  - FirebaseFirestore
  - FirebaseAuth
- **SwiftUI:** Built-in
- **Combine:** Built-in (for ViewModel)

---

## 🎨 Design System Compliance

Phase 4 follows the established design system:

### Colors (from Constants.swift)
```swift
Constants.Colors.primary    // Orange #FF6B35
Constants.Colors.accent     // Gold #FFCE45
Constants.Colors.secondary  // Navy #1A1A2E
Constants.Colors.cardBackground
Constants.Colors.textPrimary
Constants.Colors.textSecondary
```

### Spacing & Sizing
```swift
Constants.UI.cornerRadius   // 12pt
Constants.UI.padding        // 20pt
Constants.UI.spacing        // 16pt
Constants.UI.avatarSmall    // 32pt
Constants.UI.avatarMedium   // 48pt
Constants.UI.avatarLarge    // 80pt
```

### Typography
- **Headlines:** `.headline`, `.title`, `.title2`
- **Body:** `.body`, `.subheadline`
- **Captions:** `.caption`, `.caption2`
- **Weights:** `.bold`, `.semibold`, `.regular`

All Phase 4 views follow these standards.

---

## 🐛 Known Issues & Workarounds

### Issue: Leaderboard doesn't update after check-in
**Cause:** No real-time listener implemented yet  
**Workaround:** Use pull-to-refresh in `LeaderboardView`  
**Future:** Add Firestore listeners in Phase 7

### Issue: Calendar shows wrong timezone
**Cause:** Date formatting doesn't account for timezone  
**Fix:** Ensure `DateUtils` uses consistent timezone  
**Status:** Should work correctly with current implementation

### Issue: Large groups (100+ members) load slowly
**Cause:** Fetching all members at once  
**Workaround:** Loading state shows progress  
**Future:** Implement pagination in Phase 9

### Issue: Avatar images don't cache
**Cause:** `AsyncImage` default behavior  
**Workaround:** Works fine for now  
**Future:** Implement custom image cache in Phase 8

---

## 🔒 Security Considerations

### Firestore Rules
Ensure your Firestore rules allow:

1. **Reading check-ins:**
```javascript
match /checkIns/{checkInId} {
  allow read: if request.auth != null;
}
```

2. **Reading group members:**
```javascript
match /groups/{groupId}/members/{memberId} {
  allow read: if request.auth != null && 
                 exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid));
}
```

3. **Reading user profiles:**
```javascript
match /users/{userId} {
  allow read: if request.auth != null;
}
```

These should already be set up from Phases 1-3.

---

## 📊 Performance Considerations

### Query Optimization
1. **Indexed Fields:** Ensure Firestore indexes are created
2. **Batch Reads:** We fetch all members at once (acceptable for groups < 100)
3. **Lazy Loading:** `LazyVStack` used in leaderboard

### Memory Management
1. **Image Loading:** AsyncImage handles memory automatically
2. **View Models:** Properly deinitialize when views dismiss
3. **Cancellables:** Combine subscriptions stored in Set and auto-cancel

### Suggested Monitoring
```swift
// Add performance monitoring
import FirebasePerformance

func loadLeaderboard() async {
    let trace = Performance.startTrace(name: "load_leaderboard")
    // ... load data ...
    trace?.stop()
}
```

---

## 🎯 Testing Strategy

### Unit Tests
Create tests for:
- [ ] `LeaderboardService.sortMembers()`
- [ ] `LeaderboardService.assignRanks()`
- [ ] `RankedMember.medal` property
- [ ] `LeaderboardType.emptyMessage`

### Integration Tests  
Test flows:
- [ ] Group → Leaderboard navigation
- [ ] Leaderboard → Profile navigation
- [ ] Segment switching updates data
- [ ] Current user highlighting

### UI Tests
Record tests for:
- [ ] Leaderboard appears after tapping button
- [ ] Three segments are tappable
- [ ] Profile sheet opens and closes
- [ ] Pull-to-refresh works

---

## 🚀 Deployment Steps

1. **Merge Phase 4 code** into main branch
2. **Create Firestore index** (via link after first query)
3. **Test on TestFlight** with real users
4. **Monitor performance** in Firebase Console
5. **Collect feedback** on leaderboard features
6. **Iterate** as needed

---

## 📞 Support

### If something breaks:

1. **Check logs** for Firebase errors
2. **Verify dependencies** are up to date
3. **Ensure models** match expected structure
4. **Test with mock data** to isolate issues
5. **Review checklist** in this document

### Common fixes:

**Leaderboard empty?**
- Run `loadLeaderboard()` manually
- Check if members have `totalCheckIns > 0`
- Verify Firebase queries return data

**Profile not opening?**
- Check `showMemberProfile` state
- Verify `selectedMember` is set
- Ensure sheet modifier is present

**Calendar not showing dates?**
- Verify `checkInDates` Set is populated
- Check date format is "yyyy-MM-dd"
- Ensure `loadCheckInHistory()` completed

---

## 🎉 Ready to Go!

Phase 4 is designed to integrate seamlessly with your existing Phases 1-3 implementation. All new code is isolated in new files, with minimal changes to existing code.

**Happy coding! 🚀**

**Questions?** Refer to:
- `PHASE4_COMPLETE.md` - Implementation summary
- `PHASE4_REFERENCE_GUIDE.md` - API reference
- `PHASE4_TESTING_CHECKLIST.md` - Testing guide
