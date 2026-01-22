# Phase 1 Implementation Guide - 加班吗 (Jiābān Ma)

## ✅ What's Been Implemented

### 1. Project Structure
All folders and files created according to the specification:

```
✅ Core/
   ✅ Models/ (User, Group, GroupMember, CheckIn, Title)
   ✅ Services/ (AuthService)
   ✅ Repositories/ (UserRepository)
   ✅ Utilities/ (Constants, DateUtils, Extensions)

✅ Features/
   ✅ Auth/ (LoginView, VerifyOTPView, SplashView, AuthViewModel)
   ✅ Home/ (HomeView, MainTabView - placeholder)

✅ App/
   ✅ AppDelegate (Firebase configuration)
   ✅ RootView (Auth state routing)
```

### 2. Core Models (Step 1.3) ✅
- `User.swift` - User profile model
- `Group.swift` - Group model
- `GroupMember.swift` - Member stats in group
- `CheckIn.swift` - Check-in record
- `Title.swift` - Gamification titles

### 3. Utilities (Step 1.1) ✅
- `Constants.swift` - All app constants (colors, strings, UI values)
- `DateUtils.swift` - Date formatting and validation helpers
- `String+Extensions.swift` - Phone number validation and formatting
- `View+Extensions.swift` - SwiftUI view helpers

### 4. Authentication Layer (Step 1.4) ✅
- `UserRepository.swift` - Firestore user operations
- `AuthService.swift` - Phone authentication business logic
- Protocol-based design for testability

### 5. Authentication UI (Step 1.5) ✅
- `SplashView.swift` - Beautiful animated launch screen
- `LoginView.swift` - Phone number input with validation
- `VerifyOTPView.swift` - OTP verification with 6-box UI
- `AuthViewModel.swift` - State management for auth flow
- `RootView.swift` - Root navigation based on auth state

### 6. App Configuration (Step 1.2) ✅
- `AppDelegate.swift` - Firebase initialization
- Updated `Vibe_Coded____App.swift` to use AppDelegate and AuthService

---

## 🔧 What You Need to Do

### Step 1: Add Firebase SDK via Swift Package Manager

1. Open your project in Xcode
2. Go to **File → Add Package Dependencies...**
3. Enter the Firebase SDK URL:
   ```
   https://github.com/firebase/firebase-ios-sdk.git
   ```
4. Select **Version**: `10.0.0` or later
5. Add these products to your target:
   - ✅ FirebaseAuth
   - ✅ FirebaseFirestore
   - ✅ FirebaseMessaging
   - ✅ FirebaseStorage

### Step 2: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **Add Project**
3. Project name: `jiabanma` (or your preferred name)
4. Enable Google Analytics (optional)
5. Click **Create Project**

### Step 3: Add iOS App to Firebase

1. In Firebase Console, click **Add app** → **iOS**
2. Bundle ID: **Use your Xcode bundle identifier**
   - Find it in Xcode: Select your target → General → Bundle Identifier
3. App nickname: `加班吗` (optional)
4. App Store ID: (leave empty for now)
5. Click **Register app**

### Step 4: Download GoogleService-Info.plist

1. Download the `GoogleService-Info.plist` file
2. In Xcode, right-click on the project navigator
3. Select **Add Files to "Vibe Coded 加班吗"...**
4. Select `GoogleService-Info.plist`
5. **Important**: Make sure "Copy items if needed" is checked
6. Add to target: Your main app target

### Step 5: Enable Firebase Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get Started**
3. Go to **Sign-in method** tab
4. Enable **Phone** authentication:
   - Click on **Phone**
   - Toggle **Enable**
   - Click **Save**

### Step 6: Configure Phone Authentication for Testing

For development and testing without actual SMS:

1. In Firebase Console → Authentication → Sign-in method
2. Scroll down to **Phone numbers for testing**
3. Add test phone numbers (optional):
   - Phone: `+8613800138000`
   - Code: `123456`
   
This allows testing without SMS charges during development.

### Step 7: Set Up Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click **Create database**
3. Start in **Test mode** (we'll add security rules later)
4. Choose location: `asia-southeast1` (Singapore) or closest to China
5. Click **Enable**

### Step 8: Configure App Capabilities (For Phase 7 - Push Notifications)

Not needed for Phase 1, but good to set up now:

1. In Xcode, select your target
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **Push Notifications**
5. Add **Background Modes** → Check **Remote notifications**

---

## 🧪 Testing the Implementation

Once Firebase is set up, you can test:

### Test 1: App Launch
- Run the app
- Should see the animated splash screen
- Should navigate to LoginView (since no user is authenticated)

### Test 2: Phone Authentication
1. Enter a valid phone number (11 digits starting with 1)
2. Tap **继续** (Continue)
3. You should see the OTP verification screen
4. Enter the SMS code (or test code if using test numbers)
5. Tap **验证** (Verify)
6. Should navigate to HomeView upon successful authentication

### Test 3: Sign Out
1. In HomeView, tap **退出登录** (Sign Out)
2. Should navigate back to LoginView

### Test 4: Persistence
1. Authenticate successfully
2. Force quit the app
3. Relaunch
4. Should automatically navigate to HomeView (user remains signed in)

---

## 📝 Common Issues & Solutions

### Issue 1: "No such module 'Firebase...'"
**Solution**: Make sure you added Firebase packages via SPM and selected your target.

### Issue 2: "GoogleService-Info.plist not found"
**Solution**: 
- Make sure the file is in your project root
- Check that it's added to your target (check Target Membership in File Inspector)

### Issue 3: Phone verification not working
**Solution**:
- Make sure Phone authentication is enabled in Firebase Console
- Check that you have the correct bundle identifier in Firebase
- For testing, use test phone numbers configured in Firebase Console

### Issue 4: Firestore permission denied
**Solution**:
- Make sure Firestore is in **Test mode** for now
- Security rules will be added in Phase 10

### Issue 5: "Firebase app not configured"
**Solution**:
- Make sure `AppDelegate.swift` is properly connected
- Check that `@UIApplicationDelegateAdaptor` is in the main App file
- Verify `GoogleService-Info.plist` is in the project

---

## 🎯 What's Next?

After completing Phase 1, you should have:
- ✅ Working phone authentication flow
- ✅ User profiles stored in Firestore
- ✅ Beautiful UI with proper navigation
- ✅ All core models and utilities ready

**Next up: Phase 2 - Group Management**
- Create groups
- Join groups with invite codes
- Group list UI
- Group detail screens

---

## 🔍 Code Quality Checklist

- ✅ SOLID principles applied
- ✅ Protocol-based repositories for testability
- ✅ MVVM architecture with clear separation
- ✅ SwiftUI best practices
- ✅ Async/await for concurrency
- ✅ Error handling throughout
- ✅ Constants centralized
- ✅ Extensions for reusability
- ✅ Preview providers for all views

---

## 💡 Development Tips

1. **Firebase Local Emulator** (Optional but recommended):
   - Allows testing without using production Firebase
   - Free and faster for development
   - Install: `npm install -g firebase-tools`

2. **Test Phone Numbers**:
   - Always use test phone numbers in development to avoid SMS charges
   - Configure in Firebase Console → Authentication → Phone numbers for testing

3. **Debugging**:
   - Check Xcode console for Firebase connection messages
   - Look for "✅ Firebase configured successfully" on launch
   - Auth errors will be logged with "❌" prefix

4. **Code Organization**:
   - All new files follow the established structure
   - Use protocols for dependencies
   - Keep ViewModels separate from Views

---

## 📞 Support

If you run into issues:
1. Check the Firebase Console for errors
2. Review Xcode console logs
3. Verify all steps in this guide were completed
4. Check that bundle IDs match between Xcode and Firebase

---

**Happy coding! 加班打卡开始了！💼**
