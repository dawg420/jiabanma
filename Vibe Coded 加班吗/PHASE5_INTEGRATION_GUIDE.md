# Phase 5 Integration Guide

## Quick Start: Adding Titles to Your Views

This guide shows you exactly how to integrate the title system into existing views.

---

## 1. LeaderboardRow Integration

**File:** `Features/Leaderboard/Views/LeaderboardRow.swift`

**Add to the struct:**
```swift
struct LeaderboardRow: View {
    let rankedMember: RankedMember
    let isCurrentUser: Bool
    let onTap: () -> Void
    
    // ADD THIS:
    private let titleService = TitleService()
    
    // ... rest of code
```

**Update the user info section (around line 40):**
```swift
VStack(alignment: .leading, spacing: 4) {
    Text(userName)
        .font(.headline)
        .foregroundStyle(isCurrentUser ? Color(hex: "FF6B35") : .primary)
    
    // ADD THIS:
    if let title = titleService.getCurrentTitle(for: rankedMember.member) {
        TitleBadge(title: title, size: .small, style: .filled)
    }
    
    // Subtitle (member role, etc.)
    Text(subtitle)
        .font(.caption)
        .foregroundStyle(.secondary)
}
```

---

## 2. MemberProfileView Integration

**File:** `Features/Profile/Views/MemberProfileView.swift`

**Add to the struct:**
```swift
struct MemberProfileView: View {
    let member: GroupMember
    @Environment(\.dismiss) private var dismiss
    
    // ADD THIS:
    private let titleService = TitleService()
    
    // ... rest of code
```

**Update the header section (after name):**
```swift
VStack(spacing: 16) {
    // Avatar
    AsyncImage(url: URL(string: member.user?.avatarURL ?? "")) { ... }
    
    // Name
    Text(member.user?.displayName ?? "Unknown")
        .font(.title2)
        .fontWeight(.bold)
    
    // ADD THIS:
    if let title = titleService.getCurrentTitle(for: member) {
        AnimatedTitleBadge(title: title, size: .large, style: .filled)
    }
    
    // Bio
    if let bio = member.user?.bio, !bio.isEmpty {
        Text(bio)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}
```

**Optional: Add milestone badge in stats section:**
```swift
// After the 2x2 stats grid
if let milestone = titleService.getMilestoneBadge(for: member) {
    VStack(spacing: 8) {
        Text("里程碑")
            .font(.caption)
            .foregroundStyle(.secondary)
        
        TitleBadge(title: milestone, size: .medium, style: .filled)
    }
    .padding(.top, 8)
}
```

---

## 3. GroupDetailView Integration

**File:** `Features/Groups/Views/GroupDetailView.swift`

**Find your ViewModel and add:**
```swift
@StateObject private var viewModel: GroupDetailViewModel
private let titleService = TitleService()
```

**Add a "Your Title" section (after Warriors, before Leaderboard button):**
```swift
// Your Current Title Section
VStack(alignment: .leading, spacing: 12) {
    HStack {
        Image(systemName: "star.fill")
            .foregroundStyle(Color(hex: "FFCE45"))
        Text("当前称号")
            .font(.headline)
        Spacer()
    }
    
    if let currentMember = viewModel.currentMember,
       let title = titleService.getCurrentTitle(for: currentMember) {
        HStack {
            TitleBadge(title: title, size: .medium, style: .filled)
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(title.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if title.type == .streak {
                    Text("连续加班 \(currentMember.currentStreak) 天")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else if title.type == .antiStreak {
                    Text("连续摸鱼 \(currentMember.currentAntiStreak) 天")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    } else {
        Text("连续加班3天即可获得首个称号！")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
.padding(.horizontal)
```

---

## 4. Check-In Title Change Detection

**File:** `Features/Groups/ViewModels/GroupDetailViewModel.swift` (or similar)

**Add properties:**
```swift
class GroupDetailViewModel: ObservableObject {
    // Existing properties...
    
    // ADD THESE:
    private let titleService = TitleService()
    @Published var titleChange: TitleChange?
    @Published var showTitleCelebration = false
    
    // ... rest of code
```

**Update performCheckIn method:**
```swift
func performCheckIn() async {
    isLoading = true
    errorMessage = nil
    
    // CAPTURE PREVIOUS STATS:
    let previousStreak = currentMember?.currentStreak ?? 0
    let previousAntiStreak = currentMember?.currentAntiStreak ?? 0
    
    do {
        // Perform check-in
        let checkIn = try await checkInService.performCheckIn(
            userId: userId,
            groupId: groupId
        )
        
        // Reload current member to get updated stats
        await loadCurrentMember()
        
        // CHECK TITLE CHANGE:
        if let member = currentMember {
            let change = titleService.checkTitleChange(
                previousStreak: previousStreak,
                previousAntiStreak: previousAntiStreak,
                newStreak: member.currentStreak,
                newAntiStreak: member.currentAntiStreak
            )
            
            if let change = change, change.hasChanged {
                await MainActor.run {
                    titleChange = change
                    showTitleCelebration = change.isUpgrade
                }
            }
        }
        
        // Reload warriors, etc.
        await loadTodaysWarriors()
        
        await MainActor.run {
            isLoading = false
            showCheckInSuccess = true
        }
        
    } catch {
        await MainActor.run {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
}
```

**Add to the View:**
```swift
struct GroupDetailView: View {
    @StateObject private var viewModel: GroupDetailViewModel
    private let titleService = TitleService()
    
    var body: some View {
        // ... existing view code
        .sheet(isPresented: $viewModel.showTitleCelebration) {
            TitleCelebrationView(titleChange: viewModel.titleChange)
        }
        .alert("称号已更新", isPresented: .constant(viewModel.titleChange != nil && !viewModel.showTitleCelebration)) {
            Button("确定") {
                viewModel.titleChange = nil
            }
        } message: {
            if let change = viewModel.titleChange {
                if let newTitle = change.newTitle {
                    Text("你获得了新称号：\(newTitle.displayName)")
                } else {
                    Text("你失去了称号")
                }
            }
        }
    }
}
```

---

## 5. Title Celebration View (Optional)

Create a new file for the celebration modal:

**File:** `SharedUI/Components/TitleCelebrationView.swift`

```swift
import SwiftUI

struct TitleCelebrationView: View {
    let titleChange: TitleChange?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            // Confetti or celebration emoji
            Text("🎉")
                .font(.system(size: 60))
            
            Text("称号升级！")
                .font(.title)
                .fontWeight(.bold)
            
            if let change = titleChange {
                TitleChangeBadge(
                    previousTitle: change.previousTitle,
                    newTitle: change.newTitle,
                    isUpgrade: change.isUpgrade
                )
            }
            
            if let newTitle = titleChange?.newTitle {
                VStack(spacing: 8) {
                    Text(newTitle.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("继续努力，向下一个称号前进！")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            Button {
                dismiss()
            } label: {
                Text("太棒了！")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "FF6B35"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
        }
        .padding()
        .presentationDetents([.height(400)])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    TitleCelebrationView(
        titleChange: TitleChange(
            previousTitle: Title.streakTitles[0],
            newTitle: Title.streakTitles[1],
            isUpgrade: true
        )
    )
}
```

---

## Testing Checklist

### Visual Testing
- [ ] Leaderboard shows badges for all members with titles
- [ ] Profile view shows large animated badge
- [ ] Group detail shows "Your Title" section
- [ ] Badges are properly sized in each context
- [ ] Colors match design (orange/purple/gold)

### Functional Testing
- [ ] Check-in from 2→3 days shows first title
- [ ] Check-in from 4→5 days shows celebration
- [ ] Undo reverses title correctly
- [ ] New users see "Get your first title" message
- [ ] Users with no qualifying streak show nothing

### Edge Cases
- [ ] User with 0 check-ins → No badge
- [ ] User with exactly 3-day streak → Shows 📚卷王学徒
- [ ] User between thresholds (8 days) → Shows correct tier
- [ ] Multiple users with same title → All show correctly
- [ ] Very long title names → Don't overflow

---

## Common Issues & Solutions

### Issue: "Cannot find 'TitleService' in scope"
**Solution:** Make sure you've added `TitleService.swift` and `Title.swift` to your Xcode target.

### Issue: Badge not showing even though user has 3+ day streak
**Solution:** Check that `currentStreak` is computed correctly. Print it:
```swift
print("Current streak: \(member.currentStreak)")
print("Last check-in: \(member.lastCheckInDate ?? "nil")")
```

### Issue: Colors look wrong
**Solution:** Make sure you're using the `Color(hex:)` extension from TitleBadge.swift.

### Issue: Title change not detected after check-in
**Solution:** Make sure you're capturing previous stats BEFORE the check-in, then comparing after.

---

## Performance Considerations

### Title Computation Cost
- **Cost:** Very low - just filtering and sorting arrays
- **Titles array:** Max 6 items per type
- **Recommendation:** Safe to call `getCurrentTitle()` in view body

### Optimization Tip
If you're showing titles for many members at once (100+ member leaderboard):
```swift
// Instead of creating TitleService per row:
struct LeaderboardView: View {
    private let titleService = TitleService() // ONE instance
    
    var body: some View {
        ForEach(members) { member in
            LeaderboardRow(
                member: member,
                titleService: titleService // Pass it down
            )
        }
    }
}

struct LeaderboardRow: View {
    let member: GroupMember
    let titleService: TitleService // Injected, not created
    
    var body: some View {
        // Use injected titleService
    }
}
```

---

## Next Steps

1. **Add to Leaderboard** (15 mins)
   - Update LeaderboardRow.swift
   - Test with various members

2. **Add to Profile** (15 mins)
   - Update MemberProfileView.swift
   - Test with animated badge

3. **Add to Group Detail** (30 mins)
   - Add "Your Title" section
   - Test with current user

4. **Add Title Change Detection** (1 hour)
   - Update check-in flow
   - Create celebration view
   - Test upgrade/downgrade flows

5. **Polish & Test** (1 hour)
   - Manual testing
   - Fix any layout issues
   - Adjust animations

**Total time: ~3 hours for full integration** 🚀

---

## Questions?

If you encounter any issues:
1. Check that all files are in the Xcode target
2. Verify imports are correct
3. Print debug info for member stats
4. Check PHASE5_COMPLETE.md for edge cases

Happy integrating! 💪
