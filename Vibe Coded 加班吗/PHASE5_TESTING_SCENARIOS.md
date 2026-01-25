# Phase 5: Title System Testing Scenarios

## Visual Testing Guide with Expected Outcomes

This document provides specific test scenarios with expected visual and functional outcomes to verify the title system works correctly.

---

## Test Scenario 1: New User Journey

### Setup
- Create new user
- Join a group
- No check-ins yet

### Expected State
```
totalCheckIns: 0
currentStreak: 0
currentAntiStreak: 0 (or days since joined)
```

### Expected UI
**Leaderboard Row:**
- ✅ Name shows
- ✅ No title badge (space for badge is empty)
- ✅ Score shows "0天"

**Member Profile:**
- ✅ No title badge visible
- ✅ All stats show 0

**Group Detail (if it's you):**
- ✅ "Your Title" section shows: "连续加班3天即可获得首个称号！"

---

## Test Scenario 2: First Check-In (Day 1)

### Action
- User performs first check-in

### Expected State
```
totalCheckIns: 1
currentStreak: 1
currentAntiStreak: 0
```

### Expected UI
**After Check-In:**
- ✅ Confetti animation plays
- ✅ Toast: "加班打卡成功！"
- ✅ Still no title badge (below threshold)

**Leaderboard:**
- ✅ User appears with 1 day
- ✅ No title badge yet

**Profile:**
- ✅ Stats show 1 total, 1 current streak
- ✅ No title badge yet

---

## Test Scenario 3: Second Check-In (Day 2)

### Setup
- User already has 1-day streak
- Checks in next day

### Expected State
```
totalCheckIns: 2
currentStreak: 2
currentAntiStreak: 0
```

### Expected UI
**After Check-In:**
- ✅ Success message
- ✅ No title change notification (still below threshold)

**UI Elements:**
- ✅ Still no title badge

---

## Test Scenario 4: Third Check-In - FIRST TITLE! 🎉

### Setup
- User has 2-day streak
- Checks in third consecutive day

### Expected State
```
totalCheckIns: 3
currentStreak: 3
currentAntiStreak: 0
```

### Expected Title
**📚 卷王学徒** (Roll King Apprentice)

### Expected UI
**After Check-In:**
1. ✅ Confetti animation
2. ✅ Title celebration modal appears
3. ✅ Shows: "称号升级！"
4. ✅ Shows badge with "📚 卷王学徒"
5. ✅ Description: "连续加班3天"

**Leaderboard Row:**
```
┌─────────────────────────────────┐
│ #1  [Avatar]  Alice             │
│               📚 卷王学徒       │
│               3天               │
└─────────────────────────────────┘
```

**Member Profile:**
```
┌─────────────────────────────────┐
│         [Large Avatar]          │
│            Alice                │
│       📚 卷王学徒 (animated)    │
│                                 │
│  ┌────────┐  ┌────────┐        │
│  │   3    │  │   3    │        │
│  │ 总加班  │  │当前连续 │        │
│  └────────┘  └────────┘        │
└─────────────────────────────────┘
```

**Group Detail (Your Title Section):**
```
┌─────────────────────────────────┐
│ ⭐ 当前称号                      │
│                                 │
│ 📚 卷王学徒    连续加班 3 天    │
│ 连续加班3天                     │
└─────────────────────────────────┘
```

---

## Test Scenario 5: Fourth Check-In (Same Title Tier)

### Setup
- User has 3-day streak with "卷王学徒"
- Checks in fourth day

### Expected State
```
totalCheckIns: 4
currentStreak: 4
currentAntiStreak: 0
```

### Expected Title
**📚 卷王学徒** (still - threshold 3)

### Expected UI
**After Check-In:**
- ✅ Success message
- ✅ NO title change notification (same tier)
- ✅ Badge still shows "📚 卷王学徒"

---

## Test Scenario 6: Fifth Check-In - TITLE UPGRADE! ⬆️

### Setup
- User has 4-day streak with "卷王学徒"
- Checks in fifth consecutive day

### Expected State
```
totalCheckIns: 5
currentStreak: 5
currentAntiStreak: 0
```

### Expected Title
**⚔️ 内卷先锋** (Involution Pioneer)

### Expected UI
**After Check-In:**
1. ✅ Confetti animation
2. ✅ Celebration modal with pulsing effect
3. ✅ Shows title change:
   ```
   📚 卷王学徒  →  ⚔️ 内卷先锋
   (green arrow for upgrade)
   ```

**Leaderboard:**
- ✅ Badge now shows "⚔️ 内卷先锋"
- ✅ Orange gradient background
- ✅ Score shows "5天"

**Profile:**
- ✅ Large badge with "⚔️ 内卷先锋"
- ✅ Appears with spring animation
- ✅ Stats show 5 current streak

---

## Test Scenario 7: Undo After Title Change

### Setup
- User just earned "⚔️ 内卷先锋" (5 days)
- User undoes check-in within 30 mins

### Expected State (after undo)
```
totalCheckIns: 4
currentStreak: 4
currentAntiStreak: 0
```

### Expected Title
**📚 卷王学徒** (downgrade back to previous)

### Expected UI
**After Undo:**
1. ✅ Alert: "撤销成功"
2. ✅ Notification: "称号已更新"
3. ✅ Shows change (without celebration):
   ```
   ⚔️ 内卷先锋  →  📚 卷王学徒
   (orange arrow for downgrade)
   ```

**UI Update:**
- ✅ Badge reverts to "📚 卷王学徒"
- ✅ Stats show 4 total, 4 streak
- ✅ "Today's Warriors" list no longer includes user

---

## Test Scenario 8: Streak Break - Lose Title

### Setup
- User has 3-day streak with "卷王学徒"
- User misses a day (cloud function runs at 4 AM)

### Expected State (after cloud function)
```
totalCheckIns: 3 (unchanged)
currentStreak: 0 (broken)
currentAntiStreak: 1 (started counting)
```

### Expected Title
**None** (lost title)

### Expected UI
**Leaderboard:**
- ✅ User still appears
- ✅ No title badge shown
- ✅ Score shows "3天" (total, not streak)

**Profile:**
- ✅ No title badge
- ✅ Current streak shows 0
- ✅ Longest streak shows 3 (historical)

**Group Detail:**
- ✅ "Your Title" section shows encouragement message
- ✅ "连续加班3天即可获得首个称号！"

---

## Test Scenario 9: Anti-Streak Title Earned

### Setup
- User had a streak, then stopped checking in
- 3 days pass without check-in

### Expected State
```
totalCheckIns: (any number)
currentStreak: 0
currentAntiStreak: 3
```

### Expected Title
**🐟 摸鱼达人** (Slacking Master)

### Expected UI
**Leaderboard:**
- ✅ Badge shows "🐟 摸鱼达人"
- ✅ PURPLE gradient (not orange!)
- ✅ Badge style different from streak

**Profile:**
- ✅ Shows "🐟 摸鱼达人" with purple colors
- ✅ Current anti-streak shows 3

**Anti-Streak Leaderboard:**
- ✅ User appears in anti-streak rankings
- ✅ Badge prominently displayed

---

## Test Scenario 10: Return from Anti-Streak

### Setup
- User has 5-day anti-streak ("躺平先锋")
- User checks in, breaking anti-streak
- User continues for 3 days

### Expected State (after 3 check-ins)
```
totalCheckIns: (previous + 3)
currentStreak: 3
currentAntiStreak: 0
```

### Expected Title
**📚 卷王学徒** (back to streak title)

### Expected UI
**After Breaking Anti-Streak:**
- ✅ First check-in: No title shown (streak = 1)
- ✅ Anti-streak title disappears immediately
- ✅ After 3 days: Streak title earned
- ✅ Celebration for "comeback"

**UI Change:**
- ✅ Color changes: Purple → Orange
- ✅ Emoji changes: 🛋️ → 📚
- ✅ Description changes

---

## Test Scenario 11: Multiple Title Tiers

### Progression Testing
Test user earning all streak titles sequentially:

**Day 3:** 📚 卷王学徒 ✅
- Orange gradient
- Threshold: 3 days

**Day 5:** ⚔️ 内卷先锋 ✅
- Orange gradient
- Threshold: 5 days
- Upgrade animation

**Day 7:** 🐴 牛马本马 ✅
- Orange gradient
- Threshold: 7 days
- Upgrade animation

**Day 10:** ⚡ 加班战神 ✅
- Orange gradient
- Threshold: 10 days
- Upgrade animation

**Day 15:** 🕴️ 007传奇 ✅
- Orange gradient
- Threshold: 15 days
- Upgrade animation

**Day 30:** 🔄 永动机 ✅
- Orange gradient
- Threshold: 30 days
- Special mega-celebration

---

## Test Scenario 12: Edge Case - Between Thresholds

### Setup
- User has 8-day streak

### Expected State
```
currentStreak: 8
```

### Expected Title
**🐴 牛马本马** (7-day threshold)

### Expected UI
**Not Expected:** ⚡ 加班战神 (requires 10 days)

**Verification:**
- ✅ Badge shows 7-day title, not 10-day
- ✅ Description says "连续加班7天"
- ✅ Threshold logic: Gets HIGHEST earned, not NEXT tier

---

## Test Scenario 13: Milestone Badges (Phase 6 Preview)

### Setup
- User has 50 total check-ins

### Expected Title (Current Title)
- Depends on current streak/anti-streak
- Example: If streak=5, shows "⚔️ 内卷先锋"

### Expected Milestone Badge
**🥬 老韭菜** (50-total threshold)

### Expected UI
**Profile View (if implemented):**
```
┌─────────────────────────────────┐
│  Current Title:                 │
│  ⚔️ 内卷先锋                    │
│                                 │
│  Milestone Badge:               │
│  🥬 老韭菜                      │
│  累计打卡50天                   │
└─────────────────────────────────┘
```

---

## Test Scenario 14: Priority Test (Edge Case)

### Setup (Hypothetical)
- Somehow user has BOTH:
  - currentStreak: 5
  - currentAntiStreak: 7

### Expected Title
**⚔️ 内卷先锋** (streak wins)

### Verification
- ✅ NOT showing anti-streak title
- ✅ Streak takes priority per spec
- ✅ Orange gradient, not purple

---

## Test Scenario 15: Visual Consistency Across Views

### Verify Badge Appearance

**Small Size (Leaderboard):**
- Height: ~24pt
- Font: Caption2
- Padding: Minimal
- Readable at small size

**Medium Size (Group Detail):**
- Height: ~32pt
- Font: Subheadline
- Padding: Comfortable
- Clear and prominent

**Large Size (Profile):**
- Height: ~44pt
- Font: Headline
- Padding: Generous
- Hero element

**Color Consistency:**
- ✅ All streak titles use same orange gradient
- ✅ All anti-streak titles use same purple gradient
- ✅ Colors match Constants.swift values

---

## Performance Testing

### Test with Large Group (100+ members)

**Leaderboard:**
- [ ] All 100+ badges render without lag
- [ ] Scrolling is smooth
- [ ] No frame drops

**Profile View:**
- [ ] Badge animates smoothly
- [ ] No lag when sheet appears

**Memory:**
- [ ] No memory leaks with repeated title checks
- [ ] TitleService is lightweight

---

## Accessibility Testing

### VoiceOver Testing
- [ ] Badge announces: "Title: [emoji] [name]"
- [ ] Description is read correctly
- [ ] Users can navigate to/from badge

### Dynamic Type
- [ ] Badge scales properly with system font size
- [ ] Text doesn't truncate
- [ ] Emoji scales appropriately

### Dark Mode
- [ ] Badges are visible in dark mode
- [ ] Contrast is sufficient
- [ ] Gradients adapt to dark background

---

## Animation Testing

### Appear Animation
- [ ] Badge scales from 0.5 to 1.0
- [ ] Spring animation feels natural
- [ ] Duration: ~0.5s

### Celebration Animation
- [ ] Badge pulses 3 times
- [ ] Glow effect visible
- [ ] Confetti appears (if integrated)
- [ ] Duration: ~1.8s (0.6s × 3)

### Title Change
- [ ] Smooth transition
- [ ] Arrow icon appropriate (green up / orange right)
- [ ] Both badges visible during transition

---

## Error Handling

### Missing Data
**User with no profile:**
- ✅ Badge still shows (based on stats only)
- ✅ Fallback to "Unknown" for name

**Corrupted stats:**
- ✅ Negative values → No title
- ✅ Nil lastCheckInDate → No title or anti-streak

**Service failure:**
- ✅ UI doesn't crash
- ✅ Badge simply doesn't appear

---

## Platform Testing

### iOS Versions
- [ ] iOS 16: Verify compatibility
- [ ] iOS 17: Test with new features
- [ ] iOS 18: Latest features work

### Device Sizes
- [ ] iPhone SE (small screen) - Badge sizes appropriate
- [ ] iPhone 15 Pro (standard) - Optimal display
- [ ] iPhone 15 Pro Max (large) - Not oversized

### Orientations
- [ ] Portrait: Default layout
- [ ] Landscape (if applicable): Badges adapt

---

## Final Acceptance Criteria

### ✅ All Tests Pass If:

1. **Titles compute correctly:**
   - [ ] Right title for each threshold
   - [ ] Priority logic works (streak > anti-streak)
   - [ ] Edge cases handled

2. **UI displays properly:**
   - [ ] Badges appear in all views
   - [ ] Sizes are appropriate
   - [ ] Colors match spec

3. **Animations work:**
   - [ ] Appear animation smooth
   - [ ] Celebration engaging
   - [ ] No lag or glitches

4. **User experience is clear:**
   - [ ] Users understand title meanings
   - [ ] Progression is motivating
   - [ ] No confusion

5. **Performance is good:**
   - [ ] No lag with 100+ members
   - [ ] Memory stable
   - [ ] Battery impact negligible

---

## Test Coverage Summary

**Total Scenarios:** 15
**Edge Cases:** 4
**Visual Tests:** 3 size variants × 3 style variants = 9
**Animation Tests:** 3 types
**Performance Tests:** Large group testing
**Accessibility Tests:** VoiceOver + Dynamic Type + Dark Mode

---

## Reporting Issues

If any test fails, document:
1. **Scenario:** Which test scenario
2. **Expected:** What should happen
3. **Actual:** What actually happened
4. **Steps to Reproduce:** Exact steps
5. **Screenshots:** Visual evidence
6. **Console Logs:** Any error messages

---

**Testing Complete When:**
- [ ] All 15 scenarios pass
- [ ] No visual glitches
- [ ] No performance issues
- [ ] User experience is smooth
- [ ] Edge cases handled gracefully

🎉 **Ready for Production!**
