# Phase 4 Testing Checklist

## 🧪 Manual Testing Guide

### Leaderboard Service Testing

#### Total Check-Ins Leaderboard
- [ ] Members are sorted by totalCheckIns (highest first)
- [ ] Members with 0 check-ins are filtered out
- [ ] Top 3 get medals: 🥇 🥈 🥉
- [ ] Ranks 4+ show as "#4", "#5", etc.
- [ ] Tied scores get the same rank number
- [ ] Empty state shows when no members have checked in

#### Current Streak Leaderboard  
- [ ] Members are sorted by currentStreak (highest first)
- [ ] Tiebreaker uses totalCheckIns
- [ ] Members with 0 streak are filtered out
- [ ] Top 3 get medals
- [ ] Empty state shows appropriate message

#### Anti-Streak Leaderboard
- [ ] Members are sorted by currentAntiStreak (highest first)
- [ ] Shows "slackers" at the top
- [ ] All members appear (even with 0 anti-streak)
- [ ] Tiebreaker uses fewest totalCheckIns
- [ ] Top 3 "slackers" get medals (playful shame!)

### Leaderboard View Testing

#### Segmented Control
- [ ] Three segments: "总加班", "连续加班", "摸鱼天数"
- [ ] Switching segments loads correct leaderboard
- [ ] Loading state shows during data fetch
- [ ] Previous data clears when switching

#### Current User Features
- [ ] Current user's row has orange border
- [ ] Current user's row has orange background tint
- [ ] Current user's name is in orange color
- [ ] Current user rank card appears when rank > 3
- [ ] Rank card shows correct rank number

#### List Display
- [ ] Pull-to-refresh works
- [ ] Scrolling is smooth
- [ ] All members are displayed
- [ ] Avatars load correctly
- [ ] Default avatars show for users without images
- [ ] Display names are truncated if too long

#### Empty States
- [ ] "总加班" empty: "还没有人加班过"
- [ ] "连续加班" empty: "还没有连续加班记录"  
- [ ] "摸鱼天数" empty: "大家都在努力加班！"
- [ ] Empty state icons match the type
- [ ] Empty state subtitles are helpful

#### Error Handling
- [ ] Network errors show error message
- [ ] Error view has "重试" button
- [ ] Retry button reloads data
- [ ] Previous data persists if refresh fails

### Leaderboard Row Testing

#### Visual Elements
- [ ] Rank badge shows correctly
- [ ] Medal emojis are large and clear (top 3)
- [ ] Number badges have gray circle background (4+)
- [ ] Avatar is circular with proper border
- [ ] Display name is readable
- [ ] Score is bold and prominent
- [ ] "天" (days) suffix is shown

#### Current User Highlighting
- [ ] Orange border around entire row
- [ ] Orange background tint (0.1 opacity)
- [ ] Orange text color for name and score
- [ ] Avatar border is orange

#### Tap Behavior
- [ ] Tapping row opens member profile
- [ ] Profile opens as sheet (modal)
- [ ] Profile shows correct member data
- [ ] Multiple taps don't cause issues

### Member Profile View Testing

#### Header Section
- [ ] Avatar displays correctly
- [ ] Avatar has gradient border (primary → accent)
- [ ] Avatar shadow is visible
- [ ] Default avatar shows first letter of name
- [ ] Display name is bold and centered
- [ ] Bio shows if available
- [ ] Bio is center-aligned and readable

#### Statistics Grid
- [ ] 2x2 grid layout
- [ ] Four stat cards:
  - [ ] 总加班 (totalCheckIns)
  - [ ] 当前连续 (currentStreak)
  - [ ] 最长连续 (longestStreak)
  - [ ] 当前摸鱼 (currentAntiStreak)
- [ ] Numbers are large and bold
- [ ] Numbers are in orange color
- [ ] Labels are gray and smaller
- [ ] Cards have rounded corners

#### Calendar Heatmap
- [ ] Shows when check-in data exists
- [ ] Hides when no check-ins (or loading)
- [ ] Header shows "打卡日历" and day count
- [ ] Day-of-week labels: 日一二三四五六
- [ ] Weeks are organized properly (Sunday first)
- [ ] Check-in dates are orange
- [ ] Non-check-in dates are light gray
- [ ] Future dates are very dim
- [ ] Today has orange border
- [ ] Legend shows intensity scale
- [ ] Grid spacing is consistent

#### Data Loading
- [ ] Loading spinner shows while fetching
- [ ] Error message displays if load fails
- [ ] Check-in dates are accurate
- [ ] Calendar updates on data change
- [ ] Last 90 days of data are fetched

#### Navigation
- [ ] Close button dismisses sheet
- [ ] Sheet dismissal is smooth
- [ ] Returns to leaderboard properly
- [ ] Can open multiple profiles in sequence

### Integration Testing

#### From GroupDetailView
- [ ] "排行榜" button is visible
- [ ] Button has chart icon and accent color
- [ ] Tapping navigates to LeaderboardView
- [ ] Navigation title shows "排行榜"
- [ ] Back button returns to group
- [ ] Group context is preserved

#### Full Flow
1. [ ] Open group → tap "排行榜"
2. [ ] See default "总加班" leaderboard
3. [ ] Switch to "连续加班" segment
4. [ ] Switch to "摸鱼天数" segment
5. [ ] Tap a member row
6. [ ] View profile with stats
7. [ ] See calendar heatmap
8. [ ] Close profile sheet
9. [ ] Navigate back to group
10. [ ] Everything still works

### Performance Testing

#### Large Groups
- [ ] Test with 50+ members
- [ ] Scrolling is smooth
- [ ] Ranking is fast
- [ ] Memory usage is reasonable
- [ ] No lag when switching segments

#### Slow Network
- [ ] Loading states show appropriately
- [ ] Timeouts are handled gracefully
- [ ] Error messages are clear
- [ ] Retry works after network recovers

#### Edge Cases
- [ ] New group (no check-ins)
- [ ] Group with 1 member
- [ ] All members have same score
- [ ] User with 0 check-ins viewing profile
- [ ] Very long display names
- [ ] Missing avatar URLs
- [ ] Special characters in names

### Dark Mode Testing
- [ ] Leaderboard is readable in dark mode
- [ ] Colors adjust appropriately
- [ ] Orange highlights are visible
- [ ] Cards have proper contrast
- [ ] Calendar is readable
- [ ] No harsh white backgrounds

### Accessibility Testing
- [ ] VoiceOver reads rank numbers
- [ ] VoiceOver reads member names
- [ ] VoiceOver reads scores
- [ ] Dynamic type scaling works
- [ ] Button labels are descriptive
- [ ] Images have accessibility labels

## 🐛 Known Issues to Check

### Potential Issues
- [ ] Check if rank ties work correctly
- [ ] Verify current user is always found
- [ ] Test with users who left group
- [ ] Test with deleted users
- [ ] Verify date parsing is timezone-safe
- [ ] Check calendar with different locales
- [ ] Verify memory leaks in profile view
- [ ] Check if avatars are cached properly

## ✅ Sign-Off

Once all items above are checked and working:

**Tester Name:** _________________  
**Date:** _________________  
**Phase 4 Status:** [ ] APPROVED / [ ] NEEDS FIXES

**Notes:**
_______________________________________
_______________________________________
_______________________________________
