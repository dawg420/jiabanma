# ✅ Phase 1 Setup Checklist

## Before You Run the App

Follow these steps in order to get your app running:

---

## 1️⃣ Install Firebase SDK

- [ ] Open Xcode project
- [ ] Go to **File → Add Package Dependencies**
- [ ] Add URL: `https://github.com/firebase/firebase-ios-sdk.git`
- [ ] Select version **10.0.0** or later
- [ ] Add these products to your target:
  - [ ] FirebaseAuth
  - [ ] FirebaseFirestore
  - [ ] FirebaseMessaging
  - [ ] FirebaseStorage

**Verify**: Check that packages appear in Project Navigator under "Package Dependencies"

---

## 2️⃣ Create Firebase Project

- [ ] Go to [Firebase Console](https://console.firebase.google.com/)
- [ ] Click **Add Project**
- [ ] Name: `jiabanma` (or your choice)
- [ ] Enable/Skip Google Analytics
- [ ] Click **Create Project**

**Verify**: You should see the Firebase project dashboard

---

## 3️⃣ Add iOS App to Firebase

- [ ] In Firebase Console, click the **iOS** icon
- [ ] Get your bundle ID from Xcode:
  - [ ] Select target → General → Bundle Identifier
  - [ ] Copy the identifier
- [ ] Enter bundle ID in Firebase (e.g., `com.yourname.jiabanma`)
- [ ] App nickname: `加班吗` (optional)
- [ ] Click **Register app**

**Verify**: iOS app appears in Firebase project settings

---

## 4️⃣ Download & Add GoogleService-Info.plist

- [ ] Download `GoogleService-Info.plist` from Firebase Console
- [ ] In Xcode, right-click project navigator
- [ ] Select **Add Files to "Vibe Coded 加班吗"...**
- [ ] Select the downloaded file
- [ ] ✅ Check "Copy items if needed"
- [ ] ✅ Add to your main app target
- [ ] Click **Add**

**Verify**: 
- [ ] File appears in project navigator
- [ ] File Inspector shows target membership is checked

---

## 5️⃣ Enable Firebase Authentication

- [ ] In Firebase Console → **Authentication**
- [ ] Click **Get Started**
- [ ] Go to **Sign-in method** tab
- [ ] Find **Phone** in the list
- [ ] Click on **Phone**
- [ ] Toggle **Enable**
- [ ] Click **Save**

**Verify**: Phone shows as "Enabled" in sign-in methods

---

## 6️⃣ Add Test Phone Numbers (Optional but Recommended)

For development without SMS charges:

- [ ] In Firebase Console → Authentication → Sign-in method
- [ ] Scroll to **Phone numbers for testing**
- [ ] Click **Add phone number**
- [ ] Phone: `+8613800138000`
- [ ] Code: `123456`
- [ ] Click **Add**

**Verify**: Test number appears in the list

---

## 7️⃣ Set Up Firestore Database

- [ ] In Firebase Console → **Firestore Database**
- [ ] Click **Create database**
- [ ] Select **Start in test mode**
- [ ] Choose location: `asia-southeast1` (or closest)
- [ ] Click **Enable**

**Verify**: You should see an empty Firestore database with collections panel

---

## 8️⃣ Build the Project

- [ ] In Xcode, select your target device (iPhone simulator)
- [ ] Press **Cmd + B** to build
- [ ] Wait for build to complete

**Verify**: Build succeeds with no errors

---

## 9️⃣ Run the App

- [ ] Press **Cmd + R** to run
- [ ] Wait for app to launch in simulator

**Expected behavior**:
1. ✅ Splash screen appears with 💼 icon
2. ✅ Animates briefly
3. ✅ Navigates to Login screen

---

## 🔟 Test Authentication Flow

### Test with Real SMS:
- [ ] Enter your real phone number (11 digits)
- [ ] Tap **继续** (Continue)
- [ ] Wait for SMS (may take 30 seconds)
- [ ] Enter the 6-digit code
- [ ] Tap **验证** (Verify)

### Test with Test Number:
- [ ] Enter `13800138000`
- [ ] Tap **继续**
- [ ] Should navigate to OTP screen
- [ ] Enter `123456`
- [ ] Tap **验证**

**Expected result**:
- [ ] Should navigate to Home screen
- [ ] Shows "欢迎回来！" (Welcome back!)
- [ ] Shows your username
- [ ] Shows "还没有群组" (No groups yet)

---

## 1️⃣1️⃣ Verify Firestore Data

- [ ] Go to Firebase Console → Firestore Database
- [ ] You should see a `users` collection
- [ ] Click on it
- [ ] You should see your user document

**User document should contain**:
- [ ] `displayName`
- [ ] `phoneNumber`
- [ ] `createdAt`
- [ ] `updatedAt`

---

## 1️⃣2️⃣ Test Sign Out

- [ ] In Home screen, tap **退出登录** (Sign Out)
- [ ] Should navigate back to Login screen

---

## 1️⃣3️⃣ Test Persistence

- [ ] Sign in again
- [ ] Press **Cmd + Shift + H** (simulate home button)
- [ ] Stop the app in Xcode
- [ ] Run the app again (**Cmd + R**)

**Expected behavior**:
- [ ] Should show splash briefly
- [ ] Should navigate directly to Home screen (skip login)
- [ ] User should still be signed in

---

## 🎉 Phase 1 Complete!

If all checkboxes are checked, you've successfully completed Phase 1!

---

## 🐛 Troubleshooting

### Problem: Build Fails with "No such module 'Firebase...'"
**Solution**:
- [ ] Check Swift Package Manager packages are added
- [ ] Clean build folder (Cmd + Shift + K)
- [ ] Rebuild (Cmd + B)

### Problem: "GoogleService-Info.plist not found"
**Solution**:
- [ ] Make sure file is in project root
- [ ] Check Target Membership in File Inspector
- [ ] Re-add the file if needed

### Problem: SMS Not Received
**Solution**:
- [ ] Use test phone numbers instead
- [ ] Check Firebase Console for auth attempts
- [ ] Verify Phone auth is enabled
- [ ] Check Firebase quota (free tier has limits)

### Problem: "Permission Denied" in Firestore
**Solution**:
- [ ] Make sure Firestore is in **Test mode**
- [ ] Rules should allow read/write for testing

### Problem: App Crashes on Launch
**Solution**:
- [ ] Check Xcode console for error messages
- [ ] Verify Firebase is configured (look for "✅ Firebase configured")
- [ ] Make sure GoogleService-Info.plist matches your bundle ID

---

## 📝 Console Output to Look For

When app launches successfully, you should see:
```
✅ Firebase configured successfully
```

When SMS is sent:
```
✅ Verification code sent successfully
```

When sign in succeeds:
```
✅ User signed in successfully: 用户XXXXXX
```

---

## 🎯 What to Test

- [ ] App launch (splash screen)
- [ ] Login screen appears
- [ ] Phone validation (try invalid numbers)
- [ ] SMS sending
- [ ] OTP verification (try wrong code)
- [ ] Successful authentication
- [ ] Home screen with user data
- [ ] Sign out
- [ ] Sign in again
- [ ] App persistence (restart)

---

## 📚 Reference Documents

- **PHASE1_SETUP.md** - Detailed Firebase setup guide
- **PHASE1_SUMMARY.md** - Complete implementation overview
- **DESIGN_SYSTEM.md** - Colors, fonts, UI patterns
- **features.md** - Full technical specification
- **plan.md** - Complete development roadmap

---

## 🚀 Next Steps

Once everything works:

1. ✅ Commit your changes to Git
2. ✅ Review the code you've built
3. ✅ Read through PHASE1_SUMMARY.md
4. ✅ Get ready for Phase 2: Group Management!

---

**Happy coding! 开始加班打卡之旅！💼🔥**
