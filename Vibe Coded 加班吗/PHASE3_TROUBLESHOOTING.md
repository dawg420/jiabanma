# 🔧 Phase 3 Troubleshooting Guide

## Common Issues and Solutions

---

## 🐛 Issue 1: Button Not Pulsing

### Symptoms
- Button appears but doesn't have pulsing animation
- No animated ring around button

### Possible Causes

#### Cause A: State not triggering animation
```swift
// Check in GroupDetailViewModel
var canCheckIn: Bool {
    return checkInService.canCheckIn().canCheckIn
}

var isCheckedInToday: Bool {
    return todayCheckIn?.isActive ?? false
}
```

**Solution:**
- Ensure `canCheckIn` returns `true`
- Ensure `isCheckedInToday` returns `false`
- Test by changing device time to 8:00 PM

#### Cause B: Animation not starting
```swift
// In JiabanButton.swift
.onAppear {
    if !isCheckedIn && canCheckIn {
        startPulsing()
    }
}
```

**Solution:**
- Add print statement to verify condition
- Check that `startPulsing()` is called
- Verify animation isn't disabled in Settings → Reduce Motion

---

## 🐛 Issue 2: "Outside Time Window" Error

### Symptoms
- Button shows "未到时间"
- Cannot check in even during valid hours

### Debug Steps

1. **Check current time:**
```swift
print("Current hour: \(Calendar.current.component(.hour, from: Date()))")
```

2. **Check timezone:**
```swift
print("Timezone: \(TimeZone.current.identifier)")
```

3. **Verify DateUtils logic:**
```swift
let isValid = DateUtils.isWithinCheckInWindow()
print("Can check in: \(isValid)")
```

### Common Issues

#### Issue: Wrong Timezone
```swift
// ❌ Wrong: Uses device timezone
let formatter = DateFormatter()
formatter.dateFormat = "yyyy-MM-dd"

// ✅ Correct: Forces Shanghai timezone
let formatter = DateFormatter()
formatter.dateFormat = "yyyy-MM-dd"
formatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
```

**Solution:**
- Verify `DateUtils` uses `Asia/Shanghai` timezone
- Check Constants.CheckIn values

#### Issue: Midnight Logic Not Working
```swift
// Test at 2:30 AM
let date = createDate(hour: 2, minute: 30)
let dateString = DateUtils.checkInDateString(for: date)
print("Date string: \(dateString)") // Should be yesterday
```

**Solution:**
- Verify `hour < 3` condition
- Test with specific times: 2:59 AM (valid), 3:00 AM (invalid)

---

## 🐛 Issue 3: Confetti Not Appearing

### Symptoms
- Check-in succeeds
- No confetti animation

### Debug Steps

1. **Check showConfetti state:**
```swift
// In GroupDetailViewModel
func performCheckIn() async {
    // ...
    showConfetti = true // Add print here
    print("✅ showConfetti set to true")
}
```

2. **Verify ConfettiView is in ZStack:**
```swift
ZStack {
    // Main content
    
    if viewModel.showConfetti {
        ConfettiView(isActive: viewModel.showConfetti)
    }
}
```

3. **Check onChange trigger:**
```swift
// In ConfettiView
.onChange(of: isActive) { newValue in
    print("Confetti active: \(newValue)")
    if newValue {
        createConfetti()
    }
}
```

### Solutions

#### Solution A: State not updating
```swift
// Ensure @Published is used
@Published var showConfetti: Bool = false

// Ensure on @MainActor
@MainActor
class GroupDetailViewModel: ObservableObject {
    // ...
}
```

#### Solution B: Auto-reset too fast
```swift
// Give confetti time to animate
DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
    self.showConfetti = false
}
```

#### Solution C: Overlapping z-index issues
```swift
// Make sure it's the topmost view
ZStack {
    // ... other views
    
    if viewModel.showConfetti {
        ConfettiView(isActive: viewModel.showConfetti)
            .zIndex(999) // Ensure on top
    }
}
```

---

## 🐛 Issue 4: "Already Checked In" When Not Checked In

### Symptoms
- User hasn't checked in today
- Gets error "今天已经打过卡了"

### Debug Steps

1. **Check existing check-in:**
```swift
let checkIn = try await checkInService.getTodayCheckIn(
    userId: userId,
    groupId: groupId
)
print("Today's check-in: \(String(describing: checkIn))")
print("Is active: \(checkIn?.isActive ?? false)")
```

2. **Check date calculation:**
```swift
let dateString = DateUtils.checkInDateString()
print("Check-in date string: \(dateString)")
```

3. **Query Firestore directly:**
```swift
let documentId = "\(userId)_\(groupId)_\(dateString)"
print("Looking for document: \(documentId)")
```

### Common Issues

#### Issue: Undone check-in still counted
```swift
// ❌ Wrong: Returns undone check-ins
let checkIn = try await getCheckIn(...)

// ✅ Correct: Check isActive
if let checkIn = try await getCheckIn(...), checkIn.isActive {
    throw CheckInError.alreadyCheckedIn
}
```

#### Issue: Wrong date string
```swift
// Check midnight logic
let now = Date()
let hour = Calendar.current.component(.hour, from: now)
print("Current hour: \(hour)")

// If hour is 2 (2:00 AM), should use yesterday
if hour < 3 {
    print("Using yesterday's date")
}
```

**Solution:**
- Verify `undoneAt` is checked
- Verify date calculation for midnight hours
- Clear test data from previous days

---

## 🐛 Issue 5: Stats Not Updating

### Symptoms
- Check-in succeeds
- `totalCheckIns` doesn't increment

### Debug Steps

1. **Check update call:**
```swift
try await groupRepository.updateMember(
    groupId: groupId,
    userId: userId,
    data: [
        "totalCheckIns": FieldValue.increment(Int64(1)),
        "lastCheckInAt": Date()
    ]
)
print("✅ Member stats updated")
```

2. **Verify Firebase imports:**
```swift
import FirebaseFirestore

// Check FieldValue is available
let increment = FieldValue.increment(Int64(1))
```

3. **Check Firestore console:**
- Go to Firebase Console → Firestore
- Navigate to groups/{groupId}/members/{userId}
- Check `totalCheckIns` value

### Common Issues

#### Issue: Using Int instead of Int64
```swift
// ❌ Wrong: May cause type mismatch
"totalCheckIns": FieldValue.increment(1)

// ✅ Correct: Use Int64
"totalCheckIns": FieldValue.increment(Int64(1))
```

#### Issue: Security rules blocking update
```javascript
// Check Firestore rules allow member updates
match /groups/{groupId}/members/{userId} {
  allow update: if request.auth.uid == userId;
}
```

#### Issue: Wrong field name
```swift
// Verify field name matches model
struct GroupMember {
    var totalCheckIns: Int // Must match Firestore field
}
```

**Solution:**
- Use Int64 for increments
- Verify security rules
- Check Firestore field names
- Add error logging

---

## 🐛 Issue 6: Undo Button Not Appearing

### Symptoms
- Check-in succeeds
- No undo button shows

### Debug Steps

1. **Check canUndoCheckIn:**
```swift
var canUndoCheckIn: Bool {
    guard let checkIn = todayCheckIn else { 
        print("No check-in found")
        return false 
    }
    let canUndo = checkInService.canUndo(checkIn: checkIn)
    print("Can undo: \(canUndo)")
    return canUndo
}
```

2. **Check time calculation:**
```swift
let minutes = DateUtils.minutesBetween(
    checkIn.checkedInAt,
    and: Date()
)
print("Minutes since check-in: \(minutes)")
```

3. **Verify check-in loaded:**
```swift
print("Today check-in: \(String(describing: todayCheckIn))")
```

### Solutions

#### Solution A: Check-in not loaded
```swift
// Make sure loadCheckInStatus is called
.task {
    await viewModel.loadMembers()
    await viewModel.loadCheckInStatus() // Add this
}
```

#### Solution B: Time calculation wrong
```swift
static func minutesBetween(_ date1: Date, and date2: Date) -> Int {
    let difference = abs(date1.timeIntervalSince(date2))
    return Int(difference / 60)
}
```

#### Solution C: UI condition wrong
```swift
// In GroupDetailView
if viewModel.canUndoCheckIn {
    Button { /* ... */ } label: {
        Text("撤销打卡")
    }
}
```

---

## 🐛 Issue 7: Today's Warriors List Empty

### Symptoms
- You checked in
- Warriors list shows "还没有人加班"

### Debug Steps

1. **Check query:**
```swift
let warriors = try await checkInService.getTodayWarriors(groupId: groupId)
print("Warriors count: \(warriors.count)")
```

2. **Check date string:**
```swift
let dateString = DateUtils.checkInDateString()
print("Querying for date: \(dateString)")
```

3. **Check Firestore:**
- Go to Firebase Console → Firestore → checkIns
- Look for documents with today's date
- Verify `undoneAt` is null

### Common Issues

#### Issue: Date mismatch
```swift
// Check both check-in and query use same date logic
// In CheckInService.performCheckIn():
let dateString = DateUtils.checkInDateString()

// In CheckInService.getTodayWarriors():
let dateString = DateUtils.checkInDateString() // Must match!
```

#### Issue: Filter removing active check-ins
```swift
// Verify filter logic
return try snapshot.documents.compactMap { document in
    try parseCheckIn(documentId: document.documentID, data: document.data())
}
.filter { $0.isActive } // Check this returns true
```

#### Issue: Member data not loading
```swift
for checkIn in checkIns {
    if let member = try? await groupRepository.getMember(
        groupId: groupId,
        userId: checkIn.userId
    ) {
        warriors.append((member: member, checkIn: checkIn))
    } else {
        print("⚠️ Could not load member: \(checkIn.userId)")
    }
}
```

**Solution:**
- Ensure date strings match
- Verify `isActive` returns true
- Check member documents exist
- Add error logging

---

## 🐛 Issue 8: Haptic Feedback Not Working

### Symptoms
- Button taps don't produce vibration

### Possible Causes

1. **Device limitations:**
   - Simulator doesn't support haptics
   - Some older devices don't have Taptic Engine

2. **System settings:**
   - Settings → Sounds & Haptics → System Haptics is OFF

3. **Code issue:**
```swift
// In JiabanButton
private func handleTap() {
    let impact = UIImpactFeedbackGenerator(style: .heavy)
    impact.impactOccurred()
    
    // Rest of tap handling...
}
```

### Solutions

#### Test on Real Device
- Haptics only work on physical devices
- Simulator will never show haptics

#### Prepare Generator (Optional)
```swift
private let impactGenerator = UIImpactFeedbackGenerator(style: .heavy)

func onAppear() {
    impactGenerator.prepare() // Pre-warm
}

func handleTap() {
    impactGenerator.impactOccurred()
}
```

---

## 🐛 Issue 9: Firestore Permission Denied

### Symptoms
- Console shows: "FirebaseError: Missing or insufficient permissions"
- Check-in fails silently

### Debug Steps

1. **Check authentication:**
```swift
print("User authenticated: \(Auth.auth().currentUser != nil)")
print("User ID: \(Auth.auth().currentUser?.uid ?? "none")")
```

2. **Check security rules:**
- Go to Firebase Console → Firestore → Rules
- Verify rules are published

3. **Test specific operation:**
```swift
do {
    try await checkInRepository.createCheckIn(...)
} catch {
    print("❌ Error: \(error)")
    print("❌ Localized: \(error.localizedDescription)")
}
```

### Common Issues

#### Issue: Security rules not deployed
```javascript
// Verify you have rules for checkIns collection
match /checkIns/{checkInId} {
  allow read, create, update: if /* conditions */;
}
```

#### Issue: Document ID format wrong
```javascript
// Document ID must match pattern: {userId}_{groupId}_{date}
function getCheckInUserId() {
  return checkInId.split('_')[0];
}
```

#### Issue: Member not in group
```javascript
// Rule checks membership exists
&& exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid))
```

**Solution:**
- Deploy security rules (see FIRESTORE_SECURITY_RULES.md)
- Verify document ID format
- Ensure user is group member
- Check Firebase Console logs

---

## 🐛 Issue 10: Memory Leak from Confetti

### Symptoms
- App slows down over time
- Memory usage increases
- Multiple check-ins cause lag

### Debug Steps

1. **Check particle cleanup:**
```swift
// In ConfettiView
DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
    confettiParticles.removeAll()
    print("✅ Confetti cleaned up")
}
```

2. **Profile with Instruments:**
- Xcode → Product → Profile
- Choose "Allocations" template
- Perform multiple check-ins
- Watch memory graph

### Solutions

#### Ensure Cleanup
```swift
private func createConfetti() {
    confettiParticles.removeAll() // Clear old particles first
    
    // Create new particles
    for i in 0..<50 {
        confettiParticles.append(...)
    }
    
    // Schedule cleanup
    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
        self.confettiParticles.removeAll()
    }
}
```

#### Reset showConfetti Flag
```swift
// In GroupDetailView
if viewModel.showConfetti {
    ConfettiView(isActive: viewModel.showConfetti)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                viewModel.showConfetti = false // Reset state
            }
        }
}
```

---

## 📱 Testing Checklist

Use this checklist to verify Phase 3 works correctly:

### Time Validation Tests
- [ ] Check in at 18:00 (6:00 PM) - should work
- [ ] Check in at 17:59 (5:59 PM) - should fail
- [ ] Check in at 23:30 (11:30 PM) - should work
- [ ] Check in at 02:30 (2:30 AM) - should work (yesterday)
- [ ] Check in at 03:00 (3:00 AM) - should fail

### Check-In Flow Tests
- [ ] Button pulses when can check in
- [ ] Tap shows haptic feedback
- [ ] Confetti appears on success
- [ ] Success toast shows
- [ ] Button turns green
- [ ] Check-in time displays
- [ ] Undo button appears
- [ ] Stats increment (+1)

### Undo Flow Tests
- [ ] Undo within 1 minute - works
- [ ] Undo at 29 minutes - works
- [ ] Undo at 31 minutes - fails
- [ ] Stats decrement (-1)
- [ ] Can check in again after undo
- [ ] Cannot undo twice

### Warriors List Tests
- [ ] Count shows in mini card
- [ ] Full list opens
- [ ] Your check-in appears
- [ ] Sorted by time (earliest first)
- [ ] Top 3 have medals
- [ ] Pull to refresh works
- [ ] Empty state shows when no one checked in

### Edge Cases
- [ ] Multiple users checking in simultaneously
- [ ] Slow network connection
- [ ] Airplane mode (should fail gracefully)
- [ ] Check in, close app, reopen (state persists)
- [ ] Check in from two devices (second fails)

---

## 🆘 Getting Help

### Enable Debug Logging

```swift
// In CheckInService
func performCheckIn(userId: String, groupId: String) async throws -> CheckIn {
    print("🔍 Starting check-in for user: \(userId) in group: \(groupId)")
    
    let validation = canCheckIn()
    print("🔍 Time validation: \(validation)")
    
    let dateString = DateUtils.checkInDateString()
    print("🔍 Date string: \(dateString)")
    
    // ... rest of implementation
}
```

### Check Firebase Console

1. **Firestore Data:**
   - Firebase Console → Firestore → Data
   - Check `checkIns` collection
   - Verify document structure

2. **Security Rules:**
   - Firebase Console → Firestore → Rules
   - Check rules are published
   - View rules history

3. **Usage:**
   - Firebase Console → Firestore → Usage
   - Check for spike in reads/writes
   - Look for errors

### Common Log Messages

✅ **Success:**
```
✅ CheckIn created: user1_group1_2026-01-22
✅ Check-in successful for user user1 in group group1
✅ Loaded 5 warriors
```

❌ **Errors:**
```
❌ Error loading check-in status: ...
❌ Check-in failed: ...
❌ Error loading warriors: ...
```

---

## 🎯 Quick Fixes Summary

| Issue | Quick Fix |
|-------|-----------|
| Button not pulsing | Change time to 8 PM |
| No confetti | Check `showConfetti` @Published |
| No undo button | Verify `loadCheckInStatus()` called |
| Stats not updating | Use `Int64` for increment |
| Warriors list empty | Check date string matches |
| Permission denied | Deploy security rules |
| Haptics not working | Test on real device |
| Memory leak | Ensure particle cleanup |

---

*"When in doubt, add print statements! 🐛" - Debugging is a superpower!*
