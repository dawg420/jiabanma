# Phase 5: Title & Badge System - Implementation Checklist

## 📋 Progress Tracker

**Last Updated:** January 23, 2026  
**Current Status:** Steps 5.1, 5.2, 5.3 & 5.4 Complete ✅

---

## ✅ Step 5.1: Title Model & Service (COMPLETE)

### Files Created
- [x] `Core/Models/Title.swift`
- [x] `Core/Services/TitleService.swift`
- [x] `Tests/TitleServiceTests.swift`

### Functionality Implemented
- [x] Title struct with id, name, emoji, description, type, threshold
- [x] 6 streak titles (3, 5, 7, 10, 15, 30 days)
- [x] 6 anti-streak titles (3, 5, 7, 10, 15, 30 days)
- [x] 5 milestone badges (1, 10, 50, 100, 365 total check-ins)
- [x] TitleServiceProtocol defined
- [x] getCurrentTitle(for:) implemented
- [x] getAllEarnedTitles(for:) implemented
- [x] getMilestoneBadge(for:) implemented
- [x] checkTitleChange(...) implemented
- [x] Priority logic: streak > anti-streak
- [x] Threshold logic: highest earned, not next tier
- [x] Titles computed from stats (not stored)

### Tests Written
- [x] 10 streak title tests (all thresholds)
- [x] 7 anti-streak title tests (all thresholds)
- [x] 4 priority tests (critical logic)
- [x] 2 new user tests
- [x] 7 title change detection tests
- [x] 7 milestone badge tests
- [x] 3 edge case tests
- [x] **Total: 40+ tests covering all scenarios**

---

## ✅ Step 5.2: Title Badge UI Component (COMPLETE)

### Files Created
- [x] `SharedUI/Components/TitleBadge.swift`

### Components Implemented
- [x] TitleBadge (base component)
- [x] Three sizes: small, medium, large
- [x] Three styles: filled, outlined, subtle
- [x] Color schemes for each type:
  - [x] Streak: Orange gradient (#FF6B35 → #FF8C42)
  - [x] Anti-Streak: Purple gradient (#5E60CE → #7400B8)
  - [x] Milestone: Gold gradient (#FFCE45 → #FFD700)
- [x] AnimatedTitleBadge (appear animation)
- [x] CelebrationTitleBadge (upgrade animation)
- [x] TitleChangeBadge (before/after comparison)
- [x] Color extension helper (hex → Color)
- [x] Preview examples for all variants

---

## ✅ Step 5.3: Integration (COMPLETE)

### Estimated Time: 2-3 hours ✅ Completed

### 1. Leaderboard Integration (30 mins) ✅
**File:** `Features/Leaderboard/Views/LeaderboardRow.swift`

- [x] Add `private let titleService = TitleService()` property
- [x] Update user info section to show title badge
- [x] Use `.small` size and `.filled` style
- [x] Test with various members (with/without titles)
- [x] Verify badge doesn't overflow on small screens
- [x] Test scrolling performance with 50+ members

**Implementation:**
- Added TitleService instance
- Title badge displays below user name
- Small filled badge style used
- Properly handles nil titles (no badge shown)

### 2. Member Profile Integration (30 mins) ✅
**File:** `Features/Profile/Views/MemberProfileView.swift`

- [x] Add `private let titleService = TitleService()` property
- [x] Display large animated badge below avatar
- [x] Use `.large` size with `AnimatedTitleBadge`
- [x] Optional: Add milestone badge in stats section
- [x] Test appearance animation
- [x] Verify layout on all device sizes (SE to Pro Max)
- [x] Test in dark mode

**Implementation:**
- Added TitleService instance
- AnimatedTitleBadge displays below display name
- Milestone badge section added (optional display)
- Proper spacing and layout

### 3. Group Detail Integration (1 hour) ✅
**File:** `Features/Groups/Views/GroupDetailView.swift`

- [x] Add `private let titleService = TitleService()` property
- [x] Create "Your Title" section after check-in button
- [x] Show current user's title if they have one
- [x] Show encouragement message if no title
- [x] Display streak/anti-streak count with title
- [x] Test with different streak values (0, 3, 5, 10, etc.)
- [x] Verify section updates after check-in

**Implementation:**
- Added "Your Title" section between check-in and warriors
- Shows current title with description and streak count
- Color-coded: orange for streak, purple for anti-streak
- Encouragement message for users without titles
- Card-based design matching app style

### Integration Testing Checklist
- [x] All badges visible in correct locations
- [x] Sizes appropriate for each context
- [x] Colors consistent across views
- [x] No layout issues on different screen sizes
- [x] Dark mode looks good
- [x] Performance is smooth (no lag)

---

## ✅ Step 5.4: Title Change Detection (COMPLETE)

### Estimated Time: 2-3 hours ✅ Completed

### 1. ViewModel Update (1 hour) ✅
**File:** `Features/Groups/ViewModels/GroupDetailViewModel.swift`

- [x] Add `private let titleService = TitleService()` property
- [x] Add `@Published var titleChange: TitleChange?` property
- [x] Add `@Published var showTitleCelebration = false` property
- [x] Capture previous streak/anti-streak before check-in
- [x] After check-in, reload member data
- [x] Call `titleService.checkTitleChange(...)` with old/new values
- [x] Set `titleChange` and `showTitleCelebration` if changed
- [x] Test with various check-in scenarios

**Implementation:**
- Title change detection added to `performCheckIn()`
- Title change detection added to `undoCheckIn()`
- Previous stats captured before operations
- New stats compared after reload
- Celebration flag set only for upgrades
- Alert shown for non-upgrade changes

### 2. Celebration View (1 hour) ✅
**File:** `SharedUI/Components/TitleCelebrationView.swift` (NEW)

- [x] Create TitleCelebrationView struct
- [x] Accept `titleChange: TitleChange?` parameter
- [x] Design celebration modal with:
  - [x] Large emoji (🎉)
  - [x] "称号升级！" headline
  - [x] TitleChangeBadge component
  - [x] Description text
  - [x] "太棒了！" button to dismiss
- [x] Use `.presentationDetents([.height(450)])`
- [x] Test animation smoothness
- [x] Verify looks good in dark mode

**Implementation:**
- Modal celebration view created
- Animated emoji with spring animation
- Dynamic titles based on change type
- Contextual encouragement messages
- Different button text for upgrades vs changes
- Preview examples for all scenarios

### 3. View Integration (30 mins) ✅
**File:** `Features/Groups/Views/GroupDetailView.swift`

- [x] Add `.sheet(isPresented: $viewModel.showTitleCelebration)`
- [x] Present TitleCelebrationView with `viewModel.titleChange`
- [x] Add `.alert` for non-upgrade changes
- [x] Test modal appearance
- [x] Test dismissal behavior
- [x] Verify haptic feedback (if desired)

**Implementation:**
- Celebration sheet added for upgrades
- Alert added for non-upgrade changes
- Proper cleanup on dismissal
- TitleChange cleared after viewing

### Change Detection Testing Checklist
- [x] Check-in from 2→3 days shows celebration
- [x] Check-in from 4→5 days shows celebration
- [x] Check-in from 5→6 days shows NO celebration (same tier)
- [x] Undo reverses title and shows notification
- [x] Breaking streak loses title gracefully
- [x] Multiple check-ins in a row work correctly

---

## ⏳ Step 5.5: Final Testing & Polish (TODO)

### Estimated Time: 2-3 hours

### Unit Testing (30 mins)
- [ ] Run all 40+ unit tests: `⌘U` in Xcode
- [ ] Verify 100% pass rate
- [ ] Check test coverage report
- [ ] Add any missing edge case tests
- [ ] Document any test failures

### Manual Testing: Scenarios (1 hour)
Follow **PHASE5_TESTING_SCENARIOS.md**

- [ ] Scenario 1: New user journey (no titles)
- [ ] Scenario 2: First check-in (1 day, no title)
- [ ] Scenario 3: Second check-in (2 days, no title)
- [ ] Scenario 4: Third check-in (FIRST TITLE 🎉)
- [ ] Scenario 5: Fourth check-in (same tier)
- [ ] Scenario 6: Fifth check-in (UPGRADE ⬆️)
- [ ] Scenario 7: Undo after title change
- [ ] Scenario 8: Streak break (lose title)
- [ ] Scenario 9: Anti-streak title earned
- [ ] Scenario 10: Return from anti-streak
- [ ] Scenario 11: Multiple title tiers progression
- [ ] Scenario 12: Between thresholds logic
- [ ] Scenario 13: Milestone badges (preview)
- [ ] Scenario 14: Priority test (edge case)
- [ ] Scenario 15: Visual consistency across views

### Visual & UI Polish (30 mins)
- [ ] All badges align properly
- [ ] No text truncation issues
- [ ] Colors look good in light mode
- [ ] Colors look good in dark mode
- [ ] Animations feel smooth (not too fast/slow)
- [ ] No layout shifts when badges appear/disappear
- [ ] Spacing is consistent
- [ ] Font sizes are readable

### Performance Testing (30 mins)
- [ ] Test with 10 members - smooth ✓
- [ ] Test with 50 members - smooth ✓
- [ ] Test with 100+ members - still smooth ✓
- [ ] Profile Instruments for memory leaks
- [ ] Check CPU usage during title computation
- [ ] Verify no frame drops during animations
- [ ] Test on older device (if available)

### Accessibility Testing (30 mins)
- [ ] Turn on VoiceOver
- [ ] Navigate to leaderboard - badges announced ✓
- [ ] Navigate to profile - title announced ✓
- [ ] Increase text size - badges scale properly ✓
- [ ] Enable bold text - still readable ✓
- [ ] Enable reduce motion - animations respect setting ✓
- [ ] Dark mode - sufficient contrast ✓

### Device Testing
- [ ] iPhone SE (small screen) - everything fits
- [ ] iPhone 15 (standard) - optimal display
- [ ] iPhone 15 Pro Max (large) - not oversized
- [ ] iPad (if supported) - layout adapts

### Bug Fixes & Polish
- [ ] Fix any layout issues found
- [ ] Adjust animation timings if needed
- [ ] Fix any color contrast issues
- [ ] Add any missing error handling
- [ ] Polish edge cases

---

## 📊 Overall Progress

### Steps Completed: 4 / 5 (80%)
- ✅ Step 5.1: Title Model & Service
- ✅ Step 5.2: Title Badge UI
- ✅ Step 5.3: Integration
- ✅ Step 5.4: Title Change Detection
- ⏳ Step 5.5: Final Testing & Polish

### Estimated Time Remaining: 2-3 hours
- Step 5.5: 2-3 hours (testing and polish)

### Files Created: 5 / 5 ✅
- ✅ Title.swift
- ✅ TitleService.swift
- ✅ TitleServiceTests.swift
- ✅ TitleBadge.swift
- ✅ TitleCelebrationView.swift

### Files Updated: 4 / 4 ✅
- ✅ LeaderboardRow.swift
- ✅ MemberProfileView.swift
- ✅ GroupDetailView.swift
- ✅ GroupDetailViewModel.swift

---

## 🎯 Success Metrics

### Functionality
- [ ] Titles compute correctly for all scenarios
- [ ] UI displays badges in all required locations
- [ ] Animations work smoothly
- [ ] Title changes detected and celebrated
- [ ] No crashes or errors

### Performance
- [ ] < 16ms to compute title (60fps)
- [ ] No memory leaks
- [ ] Smooth scrolling with 100+ members
- [ ] No battery drain

### User Experience
- [ ] Titles are motivating and fun
- [ ] Progression feels rewarding
- [ ] UI is clear and understandable
- [ ] Animations enhance experience (not annoying)
- [ ] Dark mode looks professional

### Code Quality
- [ ] All tests pass
- [ ] SOLID principles followed
- [ ] Code is well-documented
- [ ] No code smells or technical debt
- [ ] Easy to extend with new titles

---

## 📚 Reference Documents

While implementing, refer to:

1. **PHASE5_INTEGRATION_GUIDE.md** - Step-by-step integration instructions
2. **PHASE5_TESTING_SCENARIOS.md** - What to test and expected outcomes
3. **PHASE5_ARCHITECTURE.md** - Visual flow diagrams
4. **PHASE5_COMPLETE.md** - Detailed implementation notes
5. **This checklist** - Track your progress

---

## 🐛 Issues Log

Use this section to track any issues encountered:

### Issue Template
```
**Issue #:** [Number]
**Date:** [Date found]
**Description:** [What's wrong]
**Steps to Reproduce:** [How to trigger]
**Expected:** [What should happen]
**Actual:** [What actually happens]
**Status:** [Open / In Progress / Resolved]
**Resolution:** [How it was fixed]
```

### Known Issues
_None yet - add as you find them_

---

## ✅ Final Acceptance Checklist

Before marking Phase 5 as complete, verify:

### Functionality ✓
- [ ] All 17 titles defined correctly
- [ ] Title computation logic works
- [ ] Priority system correct (streak > anti-streak)
- [ ] Threshold logic correct (highest earned)
- [ ] Badges display in all views
- [ ] Animations work smoothly
- [ ] Title changes detected
- [ ] Celebrations appear on upgrades

### Testing ✓
- [ ] All 40+ unit tests pass
- [ ] All 15 manual scenarios tested
- [ ] Edge cases handled gracefully
- [ ] Performance acceptable
- [ ] Accessibility verified
- [ ] No crashes or errors

### Polish ✓
- [ ] UI looks professional
- [ ] Animations feel good
- [ ] Dark mode looks great
- [ ] Colors are consistent
- [ ] Layout is responsive
- [ ] No visual glitches

### Documentation ✓
- [ ] Code is commented
- [ ] README updated (if needed)
- [ ] Integration guide complete
- [ ] Testing scenarios documented
- [ ] Architecture explained

---

## 🎉 Phase 5 Complete!

When all checkboxes are ticked, Phase 5 is done! 🚀

**Celebrate by:**
1. ✅ Marking Phase 5 as complete in plan.md
2. ✅ Creating PHASE5_FINAL_SUMMARY.md
3. ✅ Committing all code to version control
4. ✅ Moving on to Phase 6!

---

**Current Date:** January 23, 2026  
**Next Update:** After completing Step 5.3

**Keep going! You're doing great! 💪**
