# 📊 Phase 3 Visual Flow Diagrams

## 1. Check-In Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     USER OPENS GROUP                             │
└──────────────────────┬──────────────────────────────────────────┘
                       │
                       ▼
         ┌─────────────────────────┐
         │   Load Group Details    │
         │   Load Check-In Status  │
         │   Load Members          │
         └──────────┬──────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  Is within time      │───NO──► Show "未到时间"
         │  window (18:00-03:00)?│          (Gray button)
         └──────────┬───────────┘
                    │ YES
                    ▼
         ┌──────────────────────┐
         │  Already checked     │───YES──► Show "已打卡"
         │  in today?           │          (Green button)
         └──────────┬───────────┘
                    │ NO
                    ▼
         ┌──────────────────────┐
         │  Show pulsing        │
         │  加班打卡 button      │◄──────┐
         │  (Orange gradient)   │       │
         └──────────┬───────────┘       │
                    │                   │
              USER TAPS BUTTON          │
                    │                   │
                    ▼                   │
         ┌──────────────────────┐       │
         │  Haptic Feedback     │       │
         │  Scale Animation     │       │
         └──────────┬───────────┘       │
                    │                   │
                    ▼                   │
         ┌──────────────────────┐       │
         │  Validate Time       │───FAIL──► Show Error
         │  Check Duplicate     │       │
         └──────────┬───────────┘       │
                    │ PASS              │
                    ▼                   │
         ┌──────────────────────┐       │
         │  Create Check-In     │       │
         │  Update Stats (+1)   │       │
         └──────────┬───────────┘       │
                    │                   │
                    ▼                   │
         ┌──────────────────────┐       │
         │  🎉 CONFETTI! 🎉    │       │
         │  Success Toast       │       │
         │  Button → Green      │       │
         │  Show Undo Button    │       │
         └──────────┬───────────┘       │
                    │                   │
         ┌──────────▼───────────┐       │
         │  User can:           │       │
         │  • View warriors     │       │
         │  • Undo (< 30 min)   │       │
         │  • Continue browsing │       │
         └──────────────────────┘       │
                                        │
         ┌──────────────────────┐       │
         │  UNDO PATH           │       │
         │  (if within 30 min)  │       │
         └──────────┬───────────┘       │
                    │                   │
              USER TAPS UNDO            │
                    │                   │
                    ▼                   │
         ┌──────────────────────┐       │
         │  Mark as Undone      │       │
         │  Update Stats (-1)   │       │
         └──────────┬───────────┘       │
                    │                   │
                    ▼                   │
         ┌──────────────────────┐       │
         │  Success Message     │       │
         │  Button → Pulsing    │───────┘
         └──────────────────────┘
```

---

## 2. Time Validation Logic

```
Current Time Check
─────────────────
         │
         ▼
┌────────────────┐
│  Get current   │
│  hour (0-23)   │
└────────┬───────┘
         │
         ▼
    ┌────────┐
    │ Hour?  │
    └───┬────┘
        │
    ┌───┴──────────────────────────┐
    │                              │
    ▼                              ▼
┌─────────┐                   ┌──────────┐
│ 0-2     │                   │ 18-23    │
│ (00:00- │                   │ (18:00-  │
│  02:59) │                   │  23:59)  │
└────┬────┘                   └────┬─────┘
     │                             │
     │ ✅ VALID                    │ ✅ VALID
     │ (counts for                 │
     │  yesterday)                 │
     │                             │
     └──────────┬──────────────────┘
                │
                ▼
         ┌──────────────┐
         │   Hour = 3   │
         │   (03:00)    │
         └──────┬───────┘
                │
                │ ❌ INVALID
                │
                ▼
         ┌──────────────┐
         │  Hours 4-17  │
         │  (04:00-     │
         │   17:59)     │
         └──────┬───────┘
                │
                │ ❌ INVALID
                │
                ▼
         ┌──────────────┐
         │ Show error:  │
         │ "打卡时间为  │
         │  18:00-03:00"│
         └──────────────┘
```

---

## 3. Date Calculation for Check-In

```
Check-In Date Determination
───────────────────────────

Input: Current Date/Time
Output: Check-In Date String (YYYY-MM-DD)

         ┌────────────────┐
         │  Current Time  │
         │  2026-01-23    │
         │  02:30 AM      │
         └────────┬───────┘
                  │
                  ▼
         ┌────────────────┐
         │ Hour < 3?      │
         │ (Before 03:00) │
         └────────┬───────┘
                  │
        ┌─────────┴─────────┐
        │ YES               │ NO
        ▼                   ▼
┌───────────────┐    ┌──────────────┐
│ Use YESTERDAY │    │ Use TODAY    │
│ 2026-01-22    │    │ 2026-01-23   │
└───────┬───────┘    └──────┬───────┘
        │                   │
        └─────────┬─────────┘
                  │
                  ▼
         ┌────────────────┐
         │ Document ID:   │
         │ user123_group  │
         │ 456_2026-01-22 │
         └────────────────┘

Example Timeline:
─────────────────
Jan 22, 18:00  ──► Date: 2026-01-22 ✅
Jan 22, 23:59  ──► Date: 2026-01-22 ✅
Jan 23, 00:00  ──► Date: 2026-01-22 ✅ (previous day!)
Jan 23, 02:59  ──► Date: 2026-01-22 ✅ (previous day!)
Jan 23, 03:00  ──► ❌ Outside window
Jan 23, 17:59  ──► ❌ Outside window
Jan 23, 18:00  ──► Date: 2026-01-23 ✅
```

---

## 4. Confetti Animation Flow

```
Confetti Lifecycle
──────────────────

showConfetti = true
        │
        ▼
┌───────────────┐
│ ConfettiView  │
│ .onChange()   │
└───────┬───────┘
        │
        ▼
┌───────────────────────┐
│ Create 50 particles   │
│ Random:               │
│ • Position (top)      │
│ • Size (8-16pt)       │
│ • Color (7 colors)    │
│ • Shape (◯ or ▢)     │
└───────┬───────────────┘
        │
        ▼
┌───────────────────────┐
│ For each particle:    │
│ Animate with delay    │
│ (0-0.3s stagger)      │
└───────┬───────────────┘
        │
    ┌───┴───┐
    │       │
    ▼       ▼
┌────────┐ ┌────────┐
│Particle│ │Particle│  ... (50 total)
│   1    │ │   2    │
└───┬────┘ └───┬────┘
    │          │
    │ Animate  │ Animate
    │ 1.5-2.5s │ 1.5-2.5s
    │          │
    ▼          ▼
Fall ↓ 500-700pt
Drift ← → -100 to +100pt
Rotate 🔄 360-720°
Fade 👻 opacity → 0

        │
        ▼
After 3.0 seconds
        │
        ▼
┌───────────────┐
│ Remove all    │
│ particles     │
│ (cleanup)     │
└───────┬───────┘
        │
        ▼
showConfetti = false
```

---

## 5. Undo Time Window

```
Undo Eligibility Timeline
─────────────────────────

Checked in at 20:15:00
         │
         ▼
    ┌────────┐
    │ Time 0 │
    │ 20:15  │
    └────┬───┘
         │
         │ ✅ Can undo (0 min elapsed)
         │
    ┌────▼───┐
    │ 20:20  │  5 minutes
    └────┬───┘
         │
         │ ✅ Can undo
         │
    ┌────▼───┐
    │ 20:30  │  15 minutes
    └────┬───┘
         │
         │ ✅ Can undo
         │
    ┌────▼───┐
    │ 20:44  │  29 minutes
    └────┬───┘
         │
         │ ✅ Can undo (last chance!)
         │
    ┌────▼───┐
    │ 20:45  │  30 minutes EXACTLY
    └────┬───┘
         │
         │ ❌ Cannot undo (time expired)
         │
    ┌────▼───┐
    │ 20:46  │  31 minutes
    └────┬───┘
         │
         │ ❌ Cannot undo
         │
         ▼
    ┌────────┐
    │ Later  │
    └────────┘

Undo Button Display:
────────────────────
┌──────────────────────────────┐
│                              │
│  [✅ 已打卡]                │
│   20:15                      │
│                              │
│  [↩️ 撤销打卡]   ◄───────── Shows if
│                              │ elapsed < 30 min
└──────────────────────────────┘

After 30 minutes:
┌──────────────────────────────┐
│                              │
│  [✅ 已打卡]                │
│   20:15                      │
│                              │
│  (no undo button)            │
│                              │
└──────────────────────────────┘
```

---

## 6. Today's Warriors Flow

```
Warriors List Flow
──────────────────

User taps "今日加班战士 (5人打卡) >"
         │
         ▼
┌────────────────────────┐
│  Open full sheet       │
│  TodaysWarriorsView    │
└───────────┬────────────┘
            │
            ▼
┌────────────────────────┐
│  Load warriors:        │
│  1. Get check-ins      │
│     for today's date   │
│  2. Get member info    │
│     for each check-in  │
│  3. Sort by time       │
└───────────┬────────────┘
            │
            ▼
┌────────────────────────┐
│  Display list:         │
│                        │
│  🥇 1  Alice  18:23    │
│  🥈 2  Bob    18:45    │
│  🥉 3  Carol  19:02    │
│   4   Dave   19:15    │
│   5   Eve    20:08    │
└────────────────────────┘
            │
     ┌──────┴──────┐
     │             │
     ▼             ▼
Pull to       Tap member
Refresh       (Phase 4:
              show profile)
     │
     ▼
Reload list


Ranking Logic:
──────────────
Sort by: checkedInAt (ascending)
         │
         ▼
    ┌─────────────────┐
    │ Earliest gets   │
    │ rank #1 🥇     │
    └────────┬────────┘
             │
             ▼
    ┌─────────────────┐
    │ 2nd gets 🥈    │
    │ 3rd gets 🥉    │
    │ Rest get number │
    └─────────────────┘

Empty State:
────────────
┌────────────────────────┐
│                        │
│        😴              │
│                        │
│   还没有人加班          │
│                        │
│  成为第一个打卡的勇士吧！│
│                        │
└────────────────────────┘
```

---

## 7. Button State Machine

```
Button State Transitions
────────────────────────

         ┌─────────────────────┐
         │   INITIAL LOAD      │
         └──────────┬──────────┘
                    │
         ┌──────────▼──────────┐
         │ Load check-in status│
         │ Check time window   │
         └──────────┬──────────┘
                    │
        ┌───────────┼───────────┐
        │           │           │
        ▼           ▼           ▼
┌───────────┐ ┌─────────┐ ┌──────────┐
│  ACTIVE   │ │ CHECKED │ │ DISABLED │
│  (Pulsing)│ │ (Green) │ │  (Gray)  │
└─────┬─────┘ └────┬────┘ └─────┬────┘
      │            │            │
      │ TAP        │ UNDO       │ Wait
      ▼            ▼            ▼
┌───────────┐ ┌─────────┐ ┌──────────┐
│  LOADING  │ │ LOADING │ │ DISABLED │
│  (spin)   │ │ (spin)  │ │ (static) │
└─────┬─────┘ └────┬────┘ └─────┬────┘
      │            │            │
      │ SUCCESS    │ SUCCESS    │ Time = 18:00
      ▼            ▼            ▼
┌───────────┐ ┌─────────┐ ┌──────────┐
│ CHECKED   │ │ ACTIVE  │ │  ACTIVE  │
│ + CONFETTI│ │ (reset) │ │ (enable) │
└───────────┘ └─────────┘ └──────────┘

Visual States:
──────────────

ACTIVE:
┌─────────────┐
│ ╱ ╲ ← ring │  Orange → Gold gradient
│ │💼│       │  Pulsing animation
│ ╲_╱        │  Shadow glow
└─────────────┘  Tappable ✅

CHECKED:
┌─────────────┐
│ ┌───┐      │  Green gradient
│ │✅ │      │  No animation
│ └───┘      │  Shadow glow
└─────────────┘  Not tappable ❌

DISABLED:
┌─────────────┐
│ ┌───┐      │  Gray gradient
│ │💼 │      │  No animation
│ └───┘      │  No shadow
└─────────────┘  Not tappable ❌
```

---

## 8. Data Flow Diagram

```
Check-In Data Flow
──────────────────

User Action                      SwiftUI View
    │                                 │
    │ Tap Button                      │
    └──────────────────────► GroupDetailView
                                      │
                                      │ Task
                                      ▼
                            GroupDetailViewModel
                                      │
                                      │ async call
                                      ▼
                              CheckInService
                                      │
                    ┌─────────────────┼─────────────────┐
                    │                 │                 │
          Validate Time      Check Duplicate    Update Stats
                    │                 │                 │
                    ▼                 ▼                 ▼
             DateUtils      CheckInRepository    GroupRepository
                                      │                 │
                                      ▼                 ▼
                              Firestore DB      Firestore DB
                                      │                 │
                                checkIns/         groups/.../
                                {id}/            members/{id}
                                      │                 │
                                      └────────┬────────┘
                                               │
                                               │ Success
                                               ▼
                                     GroupDetailViewModel
                                               │
                                    ┌──────────┼──────────┐
                                    │          │          │
                          Show Confetti   Update UI   Reload
                                    │          │          │
                                    ▼          ▼          ▼
                              ConfettiView   Button   Warriors
                                               │
                                               │ User sees
                                               ▼
                                          Success! 🎉

Read Operations:
────────────────
checkIns/{id}     ──► 1 read  (duplicate check)

Write Operations:
─────────────────
checkIns/{id}     ──► 1 write (create document)
groups/.../       ──► 1 write (increment totalCheckIns)
members/{id}

Total per check-in: 1 read + 2 writes
```

---

## 9. Security Flow

```
Security Rule Evaluation
────────────────────────

Request: Create Check-In
         │
         ▼
┌────────────────┐
│ Is user auth'd?│─NO──► ❌ Denied
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ Does UID match │─NO──► ❌ Denied
│ check-in user? │       "Cannot create
└────────┬───────┘        for others"
         │ YES
         ▼
┌────────────────┐
│ Is user in     │─NO──► ❌ Denied
│ the group?     │       "Not a member"
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ Does doc ID    │─NO──► ❌ Denied
│ match data?    │       "ID mismatch"
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ Is checkedInAt │─NO──► ❌ Denied
│ a timestamp?   │       "Invalid time"
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ undoneAt not   │─NO──► ❌ Denied
│ present?       │       "Can't pre-undo"
└────────┬───────┘
         │ YES
         ▼
    ✅ ALLOWED
    Write succeeds


Request: Update (Undo)
         │
         ▼
┌────────────────┐
│ Is user auth'd?│─NO──► ❌ Denied
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ Owns check-in? │─NO──► ❌ Denied
└────────┬───────┘
         │ YES
         ▼
┌────────────────┐
│ Only changing  │─NO──► ❌ Denied
│ undoneAt?      │       "Can't modify
└────────┬───────┘        other fields"
         │ YES
         ▼
┌────────────────┐
│ undoneAt not   │─NO──► ❌ Denied
│ set before?    │       "Already undone"
└────────┬───────┘
         │ YES
         ▼
    ✅ ALLOWED
    Update succeeds
```

---

These diagrams provide visual understanding of Phase 3's complex flows!
