# 🚀 Incremental Development Plan for 加班吗 (Jiābān Ma)

## **Overview**
This plan follows SOLID principles, MVVM architecture, and builds features incrementally so you can test as you go. Each phase delivers working functionality.

---

## **Phase 1: Foundation & Setup** 
**Duration:** 3-4 days  
**Goal:** Set up project structure, Firebase, and authentication

### **Step 1.1: Project Structure Setup**
Create the folder structure according to the spec:

```
JiabanMa/
├── App/
│   ├── Vibe_Coded____App.swift (already exists)
│   └── AppDelegate.swift (new)
├── Core/
│   ├── Models/
│   ├── Services/
│   ├── Repositories/
│   └── Utilities/
│       ├── Constants.swift
│       ├── DateUtils.swift
│       └── Extensions/
├── Features/
│   ├── Auth/
│   │   ├── Views/
│   │   └── ViewModels/
│   ├── Home/
│   │   ├── Views/
│   │   └── ViewModels/
│   ├── Groups/
│   │   ├── Views/
│   │   └── ViewModels/
│   ├── Profile/
│   │   ├── Views/
│   │   └── ViewModels/
│   └── Leaderboard/
│       ├── Views/
│       └── ViewModels/
├── SharedUI/
│   ├── Components/
│   └── Modifiers/
└── Resources/
```

**Deliverables:**
- ✅ Folder structure created
- ✅ Constants.swift with colors, strings
- ✅ DateUtils.swift with date formatting helpers

---

### **Step 1.2: Firebase Setup**
**What to do:**
1. Add Firebase to project via Swift Package Manager:
   - `firebase-ios-sdk` (FirebaseAuth, FirebaseFirestore, FirebaseMessaging, FirebaseStorage)
2. Create Firebase project in console
3. Download `GoogleService-Info.plist` → Add to Resources/
4. Create `AppDelegate.swift` to configure Firebase
5. Update `Vibe_Coded____App.swift` to use AppDelegate

**Deliverables:**
- ✅ Firebase integrated
- ✅ AppDelegate configured
- ✅ Test Firebase connection works

---

### **Step 1.3: Core Models**
**What to do:**
Create data models in `Core/Models/`:

1. **User.swift**
2. **Group.swift**
3. **GroupMember.swift**
4. **CheckIn.swift**
5. **Title.swift**

Use the models defined in Section 4.2 of features.md.

**Deliverables:**
- ✅ All 5 core models created with `Codable` and `Identifiable`
- ✅ Enums for `MemberRole` and `TitleType`

---

### **Step 1.4: Authentication Service**
**What to do:**
Create authentication layer:

1. **Core/Repositories/UserRepository.swift** - Firestore operations
2. **Core/Services/AuthService.swift** - Business logic
3. Protocol-based design for testability

**Key Features:**
- Phone authentication with Firebase Auth
- User profile creation in Firestore
- Session management

**Deliverables:**
- ✅ `AuthServiceProtocol` and `AuthService`
- ✅ `UserRepositoryProtocol` and `FirebaseUserRepository`
- ✅ Dependency injection pattern established

---

### **Step 1.5: Authentication UI**
**What to do:**
Create auth screens in `Features/Auth/`:

1. **Views/SplashView.swift** - Launch screen
2. **Views/LoginView.swift** - Phone number input
3. **Views/VerifyOTPView.swift** - OTP verification
4. **ViewModels/AuthViewModel.swift** - State management

**UI Features:**
- Phone number formatter
- OTP input fields (6 digits)
- Loading states
- Error handling

**Deliverables:**
- ✅ Working authentication flow
- ✅ Navigation from splash → login → verify → main app
- ✅ Proper error messages

---

## **Phase 2: Group Management**
**Duration:** 4-5 days  
**Goal:** Users can create and join groups

### **Step 2.1: Group Services & Repositories**
**What to do:**

1. **Core/Repositories/GroupRepository.swift**
   - CRUD operations for groups
   - Member management
   - Invite code generation

2. **Core/Services/GroupService.swift**
   - Create group logic
   - Join group via invite code
   - Leave group
   - Fetch user's groups

**Deliverables:**
- ✅ `GroupRepositoryProtocol` and implementation
- ✅ `GroupServiceProtocol` and implementation
- ✅ 6-character invite code generator (alphanumeric, no ambiguous chars)

---

### **Step 2.2: Group List UI (Home Tab)**
**What to do:**
Create main home screen in `Features/Home/`:

1. **Views/HomeView.swift**
   - List of user's groups
   - Quick stats per group
   - Navigation to group detail
   - FloatingActionButton to create/join group

2. **ViewModels/HomeViewModel.swift**
   - Fetch user's groups
   - Real-time listeners for updates

**Deliverables:**
- ✅ Home tab with group cards
- ✅ Empty state ("No groups yet")
- ✅ Pull-to-refresh

---

### **Step 2.3: Create & Join Group UI**
**What to do:**
Create group management screens in `Features/Groups/`:

1. **Views/CreateGroupView.swift**
   - Name input (required)
   - Description input (optional)
   - Check-in time configuration
   - Create button

2. **Views/JoinGroupView.swift**
   - 6-digit code input
   - Join button
   - Share link option

3. **ViewModels/GroupManagementViewModel.swift**

**Deliverables:**
- ✅ Create group flow working
- ✅ Join group via code working
- ✅ Invite code displayed after creation
- ✅ Share sheet for invite links

---

### **Step 2.4: Group Detail View**
**What to do:**
Create the core group screen in `Features/Groups/`:

1. **Views/GroupDetailView.swift**
   - Group name and info
   - Member count
   - Navigation to leaderboard
   - Settings button (admin only)

2. **Views/GroupSettingsView.swift**
   - Edit group name/description
   - Leave group
   - Invite code display
   - Delete group (admin)

**Deliverables:**
- ✅ Group detail screen
- ✅ Settings modal
- ✅ Role-based UI (admin vs member)

---

## **Phase 3: Core Feature - Check-In System**
**Duration:** 4-5 days  
**Goal:** Users can perform daily 加班 check-ins

### **Step 3.1: Check-In Service**
**What to do:**

1. **Core/Repositories/CheckInRepository.swift**
   - Create check-in document
   - Fetch check-ins by date/group
   - Undo check-in (within 30 min)

2. **Core/Services/CheckInService.swift**
   - Validate check-in time window (18:00-03:00)
   - Update member stats (totalCheckIns)
   - Handle undo logic

**Deliverables:**
- ✅ `CheckInRepositoryProtocol` and implementation
- ✅ `CheckInServiceProtocol` and implementation
- ✅ Time validation logic

---

### **Step 3.2: The 加班 Button**
**What to do:**
Add the main check-in button to `GroupDetailView`:

1. **SharedUI/Components/JiabanButton.swift**
   - Large circular button (120pt)
   - Pulsing animation
   - Disabled state (already checked in)
   - Success animation with confetti

2. Update **GroupDetailView.swift**
   - Integrate button
   - Show today's status
   - Undo option (if within 30 min)

**Deliverables:**
- ✅ Beautiful animated check-in button
- ✅ Confetti animation on tap
- ✅ Haptic feedback
- ✅ Toast notification "加班打卡成功！"

---

### **Step 3.3: Today's Warriors List**
**What to do:**
Show who checked in today:

1. **Views/TodaysWarriorsView.swift**
   - List of members who checked in today
   - Show check-in time
   - Empty state

2. Update **GroupDetailView.swift**
   - Show mini "Today's Warriors" section
   - Tap to see full list

**Deliverables:**
- ✅ Real-time updated list
- ✅ Avatar + name + time
- ✅ Empty state: "还没有人加班"

---

## **Phase 4: Leaderboards & Statistics**
**Duration:** 3-4 days  
**Goal:** Display rankings and stats

### **Step 4.1: Leaderboard Service**
**What to do:**

1. Create **Core/Services/LeaderboardService.swift**
   - Fetch members sorted by total check-ins
   - Fetch members sorted by current streak
   - Fetch anti-streak rankings

**Deliverables:**
- ✅ `LeaderboardServiceProtocol` and implementation
- ✅ Sorting and ranking logic

---

### **Step 4.2: Leaderboard UI**
**What to do:**
Create leaderboard screens in `Features/Leaderboard/`:

1. **Views/LeaderboardView.swift**
   - Segmented control: Total | Streak | Anti-Streak
   - Ranked list with medals (🥇🥈🥉)
   - Current user highlighted

2. **SharedUI/Components/LeaderboardRow.swift**
   - Rank badge
   - User info (avatar, name, title)
   - Score (number of days)

3. **ViewModels/LeaderboardViewModel.swift**

**Deliverables:**
- ✅ Three leaderboard types working
- ✅ Real-time updates
- ✅ Tap row to view member profile

---

### **Step 4.3: Member Profile View**
**What to do:**
Create profile viewing in `Features/Profile/`:

1. **Views/MemberProfileView.swift**
   - Avatar and name
   - Current title badge
   - Stats grid (total, streak, longest streak)
   - Calendar heatmap

2. **SharedUI/Components/CalendarHeatmap.swift**
   - Visual calendar showing check-in history
   - Color intensity based on check-ins

**Deliverables:**
- ✅ Viewable member profiles
- ✅ Calendar heatmap component
- ✅ Statistics display

---

## **Phase 5: Title & Badge System**
**Duration:** 2-3 days  
**Goal:** Implement the gamification layer

### **Step 5.1: Title Service**
**What to do:**

1. **Core/Services/TitleService.swift**
   - Implement title calculation logic (Section 7.4)
   - Streak titles (3, 5, 7, 10, 15, 30 days)
   - Anti-streak titles
   - Milestone badges

2. **Core/Models/Title.swift**
   - Define all titles from Section 7.1 & 7.2

**Deliverables:**
- ✅ `TitleServiceProtocol` and implementation
- ✅ All titles defined with emoji + descriptions
- ✅ Title priority logic working

---

### **Step 5.2: Title Badge UI**
**What to do:**

1. **SharedUI/Components/TitleBadge.swift**
   - Pill-shaped badge
   - Emoji + title name
   - Animated appearance

2. Update **LeaderboardRow**, **MemberProfileView**, etc.
   - Display current title

**Deliverables:**
- ✅ Title badges displayed throughout app
- ✅ Animation when title changes

---

### **Step 5.3: Firebase Cloud Function - Streak Updates**
**What to do:**
Deploy the daily streak update function:

1. Set up Firebase Functions project
2. Implement `updateDailyStreaks` from Section 5.2
3. Schedule to run at 4:00 AM daily
4. Test with manual trigger

**Deliverables:**
- ✅ Cloud function deployed
- ✅ Streaks auto-update daily
- ✅ Testing completed

---

## **Phase 6: My Profile & Settings**
**Duration:** 2-3 days  
**Goal:** User can manage their own profile

### **Step 6.1: Profile UI**
**What to do:**
Create own profile screen in `Features/Profile/`:

1. **Views/MyProfileView.swift**
   - Editable avatar (photo picker)
   - Editable display name
   - Bio (optional)
   - All-time statistics
   - Settings button

2. **Views/SettingsView.swift**
   - Logout
   - Delete account
   - Notifications toggle
   - App version

3. **ViewModels/ProfileViewModel.swift**

**Deliverables:**
- ✅ Profile editing working
- ✅ Avatar upload to Firebase Storage
- ✅ Settings functional
- ✅ Logout clears session

---

## **Phase 7: Push Notifications**
**Duration:** 2-3 days  
**Goal:** Send relevant notifications

### **Step 7.1: Notification Service**
**What to do:**

1. **Core/Services/NotificationService.swift**
   - Register for push notifications
   - Save FCM token to Firestore
   - Schedule local notifications

2. Enable push notifications in Xcode capabilities
3. Test with Apple Push Notification service

**Deliverables:**
- ✅ Push notification permissions
- ✅ FCM tokens stored

---

### **Step 7.2: Cloud Functions - Notifications**
**What to do:**
Implement notification triggers:

1. **onCheckIn** function (Section 5.2)
   - Notify group members when someone checks in
   - "XX 正在加班！💼"

2. **Evening reminder** function
   - Send at 20:00 if haven't checked in
   - "还没打卡哦！"

**Deliverables:**
- ✅ Real-time check-in notifications
- ✅ Evening reminder working

---

## **Phase 8: Fun Features & Polish**
**Duration:** 3-4 days  
**Goal:** Add personality and delight

### **Step 8.1: 毒鸡汤 (Poison Chicken Soup)**
**What to do:**

1. Create **Utilities/PoisonChickenSoup.swift**
   - Array of 50+ sarcastic quotes (Section 8.2)
   - Random selection logic
   - Daily rotation

2. Show quote:
   - After check-in success
   - On home screen
   - In weekly report

**Deliverables:**
- ✅ Quote system working
- ✅ Chinese quotes display properly

---

### **Step 8.2: Weekly Report**
**What to do:**

1. **Features/Home/Views/WeeklyReportView.swift**
   - Generate report from Section 8.3
   - Shareable as image
   - Stats: days worked, rank, current title

2. Use `ImageRenderer` to convert view to image
3. `ShareLink` to share

**Deliverables:**
- ✅ Weekly report generated
- ✅ Share to WeChat/social media

---

### **Step 8.3: Additional Animations**
**What to do:**

1. Confetti on check-in ✅ (already done)
2. Shake animation when new title earned
3. Pulsing animation for 加班 button
4. Loading skeletons
5. Pull-to-refresh animations

**Deliverables:**
- ✅ App feels smooth and delightful
- ✅ Dark mode fully supported

---

### **Step 8.4: Shake to Send 加油**
**What to do:**

1. Use `CoreMotion` to detect shake
2. Send anonymous "加油！" push notification to random member
3. Haptic feedback

**Deliverables:**
- ✅ Shake detection working
- ✅ Anonymous encouragement sent

---

## **Phase 9: Testing & Bug Fixes**
**Duration:** 4-5 days  
**Goal:** Ensure quality and stability

### **Step 9.1: Unit Tests**
**What to do:**
Write tests using Swift Testing framework:

1. Test `DateUtils`
2. Test `TitleService` logic
3. Test `CheckInService` validation
4. Mock repositories for isolated testing

**Deliverables:**
- ✅ 70%+ code coverage
- ✅ All business logic tested

---

### **Step 9.2: UI Tests**
**What to do:**
Test critical flows:

1. Authentication flow
2. Create group → check in → view leaderboard
3. Join group via invite code
4. Profile editing

**Deliverables:**
- ✅ UI tests for happy paths
- ✅ Screenshot tests for key screens

---

### **Step 9.3: Beta Testing**
**What to do:**

1. Deploy to TestFlight
2. Invite 10-20 beta testers
3. Collect feedback
4. Fix critical bugs
5. Performance optimization
   - Lazy loading
   - Image caching
   - Pagination for large groups

**Deliverables:**
- ✅ Beta version on TestFlight
- ✅ Crash-free rate > 99%
- ✅ Performance optimized

---

## **Phase 10: Launch Preparation**
**Duration:** 2-3 days  
**Goal:** App Store submission

### **Step 10.1: Final Polish**
**What to do:**

1. App icon design
2. Screenshots for App Store
3. Privacy policy & terms of service
4. App Store description (Chinese + English)
5. Keywords optimization

**Deliverables:**
- ✅ App Store listing complete
- ✅ Metadata localized

---

### **Step 10.2: Firestore Security Rules**
**What to do:**

1. Deploy security rules from Section 5.1
2. Test with Firebase Emulator
3. Ensure no data leaks

**Deliverables:**
- ✅ Security rules deployed
- ✅ Tested thoroughly

---

### **Step 10.3: Submit to App Store**
**What to do:**

1. Archive build
2. Upload to App Store Connect
3. Submit for review
4. Prepare for rejection scenarios

**Deliverables:**
- ✅ App submitted
- ✅ Review notes prepared

---

## **📊 Summary Timeline**

| Phase | Duration | Key Deliverables |
|-------|----------|------------------|
| Phase 1: Foundation | 3-4 days | Auth, Models, Firebase setup |
| Phase 2: Groups | 4-5 days | Create/join groups, group UI |
| Phase 3: Check-In | 4-5 days | 加班 button, today's warriors |
| Phase 4: Leaderboards | 3-4 days | Rankings, member profiles, heatmap |
| Phase 5: Titles | 2-3 days | Title system, badges, cloud function |
| Phase 6: Profile | 2-3 days | Profile editing, settings |
| Phase 7: Notifications | 2-3 days | Push notifications, reminders |
| Phase 8: Fun Features | 3-4 days | 毒鸡汤, reports, animations |
| Phase 9: Testing | 4-5 days | Unit tests, UI tests, beta |
| Phase 10: Launch | 2-3 days | App Store submission |
| **TOTAL** | **30-39 days** | **MVP to App Store** |

---

## **🎯 Recommended Development Order**

For maximum efficiency, I recommend working in this order:

**Week 1:** Phase 1 + Phase 2  
**Week 2:** Phase 3 + Phase 4  
**Week 3:** Phase 5 + Phase 6  
**Week 4:** Phase 7 + Phase 8  
**Week 5:** Phase 9 + Phase 10  

---

## **🛠️ Quick Start - Next Steps**

Ready to start building! Here's what comes first:

1. **Set up the folder structure** with all directories
2. **Create Constants.swift** with colors and strings
3. **Create DateUtils.swift** with helper functions
4. **Create all core models** (User, Group, etc.)
5. **Set up Firebase configuration code**

Let's build 加班吗! 💼🚀
