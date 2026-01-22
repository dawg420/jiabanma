# 🔧 Troubleshooting Group Issues

## Problems
1. ❌ Created groups don't appear on home page
2. ❌ Cannot join groups with invite code

---

## Quick Diagnostic Steps

### Step 1: Check Console Logs
Run your app and look for these messages in Xcode console:

**When creating a group:**
```
✅ Group created: [name] with invite code: [code]
```

**When loading home screen:**
```
🔍 Loading groups for user: [userId]
📊 [GroupRepository] Found X membership documents
✅ [GroupRepository] Returning X groups
✅ Loaded X groups
```

### Step 2: Add Diagnostic View (Temporary)
I've created a `DiagnosticView.swift` for you. Add it temporarily to your app to run deep diagnostics.

To use it, add this to your main tab view or create a button somewhere:
```swift
Button("Run Diagnostics") {
    // Show diagnostic view
}
.sheet(isPresented: $showDiagnostics) {
    DiagnosticView()
        .environmentObject(authService)
}
```

---

## Most Likely Issues & Fixes

### 🔥 Issue #1: Firebase Security Rules

**Problem:** Firestore security rules are blocking your reads.

**Check:**
1. Open Firebase Console
2. Go to Firestore Database
3. Click "Rules" tab
4. Check what rules you have

**Fix:**
Replace your rules with this (for development):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Groups collection
    match /groups/{groupId} {
      // Anyone authenticated can read/write groups (adjust for production!)
      allow read, write: if request.auth != null;
      
      // Members subcollection
      match /members/{memberId} {
        allow read, write: if request.auth != null;
      }
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

**⚠️ IMPORTANT:** These are permissive rules for development. For production, you'll need stricter rules.

**After updating rules:**
1. Click "Publish" in Firebase Console
2. Wait 30 seconds
3. Restart your app
4. Try again

---

### 🔥 Issue #2: Missing Firebase Index

**Problem:** Collection group queries require an index in Firestore.

**Symptoms:**
- Error message in console about "requires an index"
- Firebase may show a link to create the index

**Fix:**
1. Look in Xcode console for an error like:
   ```
   The query requires an index. You can create it here: https://...
   ```
2. Click that link (or copy and open in browser)
3. Firebase will open with a pre-filled index creation form
4. Click "Create Index"
5. Wait 1-2 minutes for index to build
6. Try again

**Manual Index Creation:**
1. Firebase Console → Firestore Database → Indexes tab
2. Click "Create Index"
3. Collection ID: `members`
4. Fields to index:
   - `userId` (Ascending)
5. Query scope: **Collection group**
6. Click "Create"

---

### 🔥 Issue #3: User ID Mismatch

**Problem:** The userId stored in Firebase doesn't match the current user's ID.

**Check:**
1. Open Firebase Console → Firestore Database
2. Navigate to: `groups → [any group] → members`
3. Look at the **document ID** of your member document
4. It should match your user ID exactly

**Debug:**
Add this to your code temporarily:
```swift
print("Current User ID: \(authService.currentUser?.id ?? "nil")")
```

Compare this with what you see in Firebase Console.

**If they don't match:**
- Your AuthService might be returning a different ID format
- Check if you're using Firebase Auth UID vs custom user ID

---

### 🔥 Issue #4: Data Not Saving to Firebase

**Check Firebase Console:**
1. Open Firestore Database
2. Look for `groups` collection
3. Check if your group exists

**If no groups appear:**
- Check console for errors when creating
- Verify Firebase is initialized properly
- Check if you configured Firebase correctly in Phase 1

**If groups appear but members don't:**
- Open a group document
- Check for `members` subcollection
- Verify member documents exist

---

### 🔥 Issue #5: Invite Code Case Issues

**Problem:** Invite codes not matching due to case differences.

**The code already handles this** by:
1. Generating codes in UPPERCASE
2. Uppercasing input before searching
3. Displaying codes in uppercase

**But check:**
- Look at Firebase Console
- Find your group
- Check the `inviteCode` field
- Is it uppercase? (e.g., "ABC123")

**If it's lowercase or mixed case:**
There might be an issue with code generation. Check the console logs when creating a group.

---

## Step-by-Step Debugging Process

### Part 1: Verify Group Creation

1. **Create a test group**
2. **Check Xcode console immediately:**
   ```
   ✅ Group created: Test Group with invite code: ABC123
   ```
3. **Open Firebase Console → Firestore Database**
4. **Navigate to `groups` collection**
5. **Find your group** (should be there immediately)
6. **Check these fields:**
   - `name`: "Test Group" ✅
   - `inviteCode`: "ABC123" ✅
   - `memberCount`: 1 ✅
   - `createdBy`: [your user ID] ✅
7. **Click into the group document**
8. **Check for `members` subcollection** ✅
9. **Open members, find YOUR user ID as document ID**
10. **Verify member fields:**
    - `userId`: matches your ID ✅
    - `role`: "admin" ✅
    - `groupId`: matches group ID ✅

**If any ❌ appears above:**
- Note which field is wrong
- Check console logs for errors
- Look for exceptions during save

### Part 2: Verify Group Fetching

1. **On home screen, pull to refresh**
2. **Check Xcode console:**
   ```
   🔍 Loading groups for user: [your-user-id]
   📊 [GroupRepository] Found 1 membership documents
      - Member doc path: groups/[groupId]/members/[userId] → Group ID: [groupId]
   📋 [GroupRepository] Extracted group IDs: [groupId]
      Fetching group: [groupId]
      ✅ Got group: Test Group
   ✅ [GroupRepository] Returning 1 groups
   ✅ Loaded 1 groups
      - Test Group (ID: [groupId])
   ```

3. **If you see "Found 0 membership documents":**
   - Security rules are blocking the collectionGroup query
   - OR member document wasn't created
   - Go back to Part 1, Step 8-10

4. **If you see "Group not found: [groupId]":**
   - Security rules are blocking group reads
   - OR group document has wrong structure
   - Check Firebase rules

### Part 3: Verify Invite Code Join

1. **Login with DIFFERENT account** (test account)
2. **Note the test user ID:**
   ```swift
   print("Test User ID: \(authService.currentUser?.id ?? "nil")")
   ```
3. **Copy invite code from first account** (e.g., "ABC123")
4. **Tap Join Group**
5. **Enter invite code**
6. **Check console:**
   ```
   🔍 [GroupRepository] Looking up invite code: ABC123
   📊 [GroupRepository] Found 1 groups with code ABC123
   ✅ [GroupRepository] Found group: Test Group (ID: [groupId])
   ✅ User [test-user-id] joined group: Test Group
   ```

7. **If "Found 0 groups with code":**
   - Invite code in Firebase might be wrong format
   - Check Firebase Console for the actual invite code value
   - Try entering exactly what you see in Firebase

8. **After successful join, pull to refresh on test account**
9. **Should see the group appear**

---

## Common Error Messages & Solutions

### "The query requires an index"
**Solution:** Follow "Issue #2: Missing Firebase Index" above

### "Missing or insufficient permissions"
**Solution:** Follow "Issue #1: Firebase Security Rules" above

### "邀请码无效" (Invalid invite code)
**Solutions:**
1. Double-check the invite code in Firebase Console
2. Try entering it in all caps
3. Check console logs when joining to see what's being searched
4. Verify the group actually exists in Firebase

### "你已经是该群组成员" (Already a member)
**This is actually good!** It means:
- The invite code WAS found
- You're already in the group
- Pull to refresh to see it

### "加载群组失败" (Failed to load groups)
**Solutions:**
1. Check console for detailed error
2. Verify Firebase security rules
3. Check if Firebase is initialized
4. Verify internet connection

---

## Nuclear Option: Complete Reset

If nothing works, try this:

1. **Delete all data:**
   - Firebase Console → Firestore Database
   - Delete entire `groups` collection
   
2. **Restart app**

3. **Create fresh group**

4. **Check console logs carefully**

5. **Verify in Firebase Console**

6. **If still fails:** Security rules or Firebase init issue

---

## What Should Work

Once fixed, you should see:

✅ Create group → Invite code shown → Group appears in list  
✅ Pull to refresh → Groups update  
✅ Other user enters invite code → Joins successfully  
✅ Both users see the group  
✅ Both users see each other in members list  

---

## Get More Help

If you're still stuck:

1. **Run DiagnosticView** and send me the output
2. **Screenshot your Firebase security rules**
3. **Screenshot one group document in Firebase Console**
4. **Send console logs** from:
   - Creating a group
   - Loading home screen
   - Trying to join

With that info, I can tell you exactly what's wrong! 🎯

---

## Most Common Solution

**90% of the time, it's the security rules!**

Try this quick fix:
1. Firebase Console → Firestore Database → Rules
2. Temporarily set to:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /{document=**} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```
3. Publish
4. Wait 30 seconds
5. Try again

This makes everything readable/writable by authenticated users. Not secure for production, but great for testing!
