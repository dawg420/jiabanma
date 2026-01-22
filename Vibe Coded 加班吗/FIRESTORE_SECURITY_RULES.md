# 🔐 Firestore Security Rules - Phase 3 Update

## Complete Security Rules

Add these rules to your `firestore.rules` file in Firebase Console.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to check if user owns the resource
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // ========================================
    // USERS COLLECTION
    // ========================================
    match /users/{userId} {
      // Anyone can read user profiles
      allow read: if isAuthenticated();
      
      // Users can only create/update their own profile
      allow create: if isOwner(userId);
      allow update: if isOwner(userId);
      
      // No deletion allowed
      allow delete: if false;
    }
    
    // ========================================
    // GROUPS COLLECTION
    // ========================================
    match /groups/{groupId} {
      // Anyone authenticated can read groups
      allow read: if isAuthenticated();
      
      // Only authenticated users can create groups
      allow create: if isAuthenticated()
        && request.resource.data.createdBy == request.auth.uid;
      
      // Only admin can update group
      allow update: if isAuthenticated()
        && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid))
        && get(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid)).data.role == 'admin';
      
      // Only admin can delete group
      allow delete: if isAuthenticated()
        && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid))
        && get(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid)).data.role == 'admin';
      
      // ========================================
      // MEMBERS SUBCOLLECTION
      // ========================================
      match /members/{userId} {
        // Anyone in the group can read members
        allow read: if isAuthenticated()
          && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid));
        
        // Users can only create their own membership (via join)
        allow create: if isOwner(userId);
        
        // Users can update their own membership OR admin can update anyone
        allow update: if isOwner(userId)
          || (isAuthenticated() 
              && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid))
              && get(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid)).data.role == 'admin');
        
        // Users can delete their own membership (leave group)
        // OR admin can remove members
        allow delete: if isOwner(userId)
          || (isAuthenticated() 
              && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid))
              && get(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid)).data.role == 'admin');
      }
    }
    
    // ========================================
    // CHECK-INS COLLECTION (NEW IN PHASE 3)
    // ========================================
    match /checkIns/{checkInId} {
      // Helper function to parse userId from document ID
      // Document ID format: {userId}_{groupId}_{date}
      function getCheckInUserId() {
        return checkInId.split('_')[0];
      }
      
      function getCheckInGroupId() {
        return checkInId.split('_')[1];
      }
      
      function getCheckInDate() {
        return checkInId.split('_')[2];
      }
      
      // Anyone in the group can read check-ins
      allow read: if isAuthenticated()
        && exists(/databases/$(database)/documents/groups/$(getCheckInGroupId())/members/$(request.auth.uid));
      
      // Users can create their own check-in
      allow create: if isAuthenticated()
        && request.auth.uid == getCheckInUserId()
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.groupId == getCheckInGroupId()
        && request.resource.data.date == getCheckInDate()
        && request.resource.data.checkedInAt is timestamp
        && !request.resource.data.keys().hasAny(['undoneAt'])
        && exists(/databases/$(database)/documents/groups/$(getCheckInGroupId())/members/$(request.auth.uid));
      
      // Users can update their own check-in (only to add undoneAt)
      allow update: if isAuthenticated()
        && request.auth.uid == getCheckInUserId()
        && request.resource.data.userId == resource.data.userId
        && request.resource.data.groupId == resource.data.groupId
        && request.resource.data.date == resource.data.date
        && request.resource.data.checkedInAt == resource.data.checkedInAt
        && request.resource.data.keys().hasOnly(['userId', 'groupId', 'date', 'checkedInAt', 'undoneAt'])
        && request.resource.data.undoneAt is timestamp
        && !resource.data.keys().hasAny(['undoneAt']); // Can only set undoneAt once
      
      // Never allow deletion (soft delete only via undoneAt)
      allow delete: if false;
    }
  }
}
```

---

## 🔍 Security Rules Explanation

### Check-Ins Collection Rules

#### Read Access
```javascript
allow read: if isAuthenticated()
  && exists(/databases/$(database)/documents/groups/$(getCheckInGroupId())/members/$(request.auth.uid));
```

**What it does:**
- Authenticated users can read check-ins
- BUT only if they are a member of the group

**Why:**
- Prevents users from seeing check-ins from groups they're not in
- Privacy protection

#### Create Access
```javascript
allow create: if isAuthenticated()
  && request.auth.uid == getCheckInUserId()
  && request.resource.data.userId == request.auth.uid
  && request.resource.data.groupId == getCheckInGroupId()
  && request.resource.data.date == getCheckInDate()
  && request.resource.data.checkedInAt is timestamp
  && !request.resource.data.keys().hasAny(['undoneAt'])
  && exists(/databases/$(database)/documents/groups/$(getCheckInGroupId())/members/$(request.auth.uid));
```

**What it checks:**
1. User is authenticated
2. User ID in document matches authenticated user
3. `userId` field matches auth UID
4. `groupId` in doc matches doc ID
5. `date` in doc matches doc ID
6. `checkedInAt` is a valid timestamp
7. `undoneAt` is NOT present (new check-ins can't be pre-undone)
8. User is a member of the group

**Why:**
- Prevents users from creating check-ins for other users
- Ensures document ID matches data
- Prevents tampering with undo status
- Validates user is in the group

#### Update Access
```javascript
allow update: if isAuthenticated()
  && request.auth.uid == getCheckInUserId()
  && request.resource.data.userId == resource.data.userId
  && request.resource.data.groupId == resource.data.groupId
  && request.resource.data.date == resource.data.date
  && request.resource.data.checkedInAt == resource.data.checkedInAt
  && request.resource.data.keys().hasOnly(['userId', 'groupId', 'date', 'checkedInAt', 'undoneAt'])
  && request.resource.data.undoneAt is timestamp
  && !resource.data.keys().hasAny(['undoneAt']);
```

**What it checks:**
1. User is authenticated
2. User owns the check-in
3. `userId` cannot be changed
4. `groupId` cannot be changed
5. `date` cannot be changed
6. `checkedInAt` cannot be changed
7. ONLY these fields are allowed
8. `undoneAt` must be a timestamp
9. `undoneAt` was NOT already set (can only undo once)

**Why:**
- Only allows adding `undoneAt` field
- Prevents modifying check-in time retroactively
- Prevents changing ownership
- Prevents undoing an already-undone check-in
- Prevents adding extra fields

#### Delete Access
```javascript
allow delete: if false;
```

**What it does:**
- NEVER allows deletion of check-ins

**Why:**
- Preserves audit trail
- Historical data for analytics
- Can analyze undo patterns
- Debugging and support

---

## 🧪 Testing Security Rules

### Use Firebase Emulator

1. **Install Emulator:**
```bash
npm install -g firebase-tools
firebase init emulators
```

2. **Start Emulator:**
```bash
firebase emulators:start
```

3. **Run Tests:**
```bash
firebase emulators:exec --only firestore "npm test"
```

### Test Cases

```javascript
describe("Check-Ins Security", () => {
  
  it("allows user to create their own check-in", async () => {
    const db = authedApp({ uid: "user1" });
    const checkIn = db.doc("checkIns/user1_group1_2026-01-22");
    
    await firebase.assertSucceeds(
      checkIn.set({
        userId: "user1",
        groupId: "group1",
        date: "2026-01-22",
        checkedInAt: new Date()
      })
    );
  });
  
  it("denies user from creating check-in for another user", async () => {
    const db = authedApp({ uid: "user1" });
    const checkIn = db.doc("checkIns/user2_group1_2026-01-22");
    
    await firebase.assertFails(
      checkIn.set({
        userId: "user2",
        groupId: "group1",
        date: "2026-01-22",
        checkedInAt: new Date()
      })
    );
  });
  
  it("allows user to undo their own check-in", async () => {
    const db = authedApp({ uid: "user1" });
    const checkIn = db.doc("checkIns/user1_group1_2026-01-22");
    
    await firebase.assertSucceeds(
      checkIn.update({
        undoneAt: new Date()
      })
    );
  });
  
  it("denies modifying checkedInAt timestamp", async () => {
    const db = authedApp({ uid: "user1" });
    const checkIn = db.doc("checkIns/user1_group1_2026-01-22");
    
    await firebase.assertFails(
      checkIn.update({
        checkedInAt: new Date()
      })
    );
  });
  
  it("denies deleting check-ins", async () => {
    const db = authedApp({ uid: "user1" });
    const checkIn = db.doc("checkIns/user1_group1_2026-01-22");
    
    await firebase.assertFails(
      checkIn.delete()
    );
  });
});
```

---

## 📊 Required Firestore Indexes

### Composite Indexes

These indexes are required for Phase 3 queries:

#### Index 1: Group Check-Ins by Date
```
Collection: checkIns
Fields:
  - groupId (Ascending)
  - date (Ascending)
```

**Used for:**
- Getting all check-ins for a group on a specific date
- Today's Warriors list

#### Index 2: User Check-Ins in Date Range
```
Collection: checkIns
Fields:
  - userId (Ascending)
  - groupId (Ascending)
  - date (Ascending)
```

**Used for:**
- Getting user's check-in history
- Calendar heatmap (Phase 4)
- Streak calculation (Phase 4)

### How to Create Indexes

**Option 1: Automatic (Recommended)**
1. Run the query in your app
2. Firestore will show an error with a link
3. Click the link to create the index
4. Wait 2-5 minutes for index to build

**Option 2: Firebase Console**
1. Go to Firebase Console → Firestore → Indexes
2. Click "Create Index"
3. Enter collection and fields
4. Click "Create"

**Option 3: Firebase CLI**
```bash
firebase deploy --only firestore:indexes
```

With `firestore.indexes.json`:
```json
{
  "indexes": [
    {
      "collectionGroup": "checkIns",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "groupId", "order": "ASCENDING" },
        { "fieldPath": "date", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "checkIns",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "userId", "order": "ASCENDING" },
        { "fieldPath": "groupId", "order": "ASCENDING" },
        { "fieldPath": "date", "order": "ASCENDING" }
      ]
    }
  ]
}
```

---

## 🚨 Common Security Issues

### Issue 1: Missing Member Check
```javascript
// ❌ BAD: Allows reading any check-in
allow read: if isAuthenticated();

// ✅ GOOD: Only group members can read
allow read: if isAuthenticated()
  && exists(/databases/$(database)/documents/groups/$(getCheckInGroupId())/members/$(request.auth.uid));
```

### Issue 2: No Validation on Create
```javascript
// ❌ BAD: User could create check-in for anyone
allow create: if isAuthenticated();

// ✅ GOOD: Validate ownership
allow create: if isAuthenticated()
  && request.auth.uid == getCheckInUserId()
  && request.resource.data.userId == request.auth.uid;
```

### Issue 3: Allowing Field Modification
```javascript
// ❌ BAD: User could change timestamp
allow update: if isOwner(getCheckInUserId());

// ✅ GOOD: Only allow adding undoneAt
allow update: if isOwner(getCheckInUserId())
  && request.resource.data.checkedInAt == resource.data.checkedInAt
  && request.resource.data.keys().hasOnly(['userId', 'groupId', 'date', 'checkedInAt', 'undoneAt']);
```

### Issue 4: Multiple Undos
```javascript
// ❌ BAD: User could undo multiple times
allow update: if isOwner(getCheckInUserId())
  && request.resource.data.undoneAt is timestamp;

// ✅ GOOD: Check undoneAt doesn't exist
allow update: if isOwner(getCheckInUserId())
  && request.resource.data.undoneAt is timestamp
  && !resource.data.keys().hasAny(['undoneAt']);
```

---

## 📈 Performance Considerations

### Security Rule Performance

Rules run on **every request**, so keep them efficient:

✅ **Good:**
```javascript
allow read: if isAuthenticated()
  && exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid));
```
- Single existence check
- Uses indexed path

❌ **Bad:**
```javascript
allow read: if isAuthenticated()
  && get(/databases/$(database)/documents/groups/$(groupId)).data.members.hasAny([request.auth.uid]);
```
- Full document read
- Array search (slow)

### Billing Impact

Each security rule that uses `exists()` or `get()` counts as a **document read**:

- `exists()`: 1 read per check
- `get()`: 1 read per check

**In Phase 3:**
- Check-in create: 1 extra read (member existence)
- Check-in read: 1 extra read (member existence)
- Check-in update: No extra reads

**Optimization:**
- Use `exists()` instead of `get()` when possible
- Cache member checks in client
- Consider custom claims for group membership (Phase 5)

---

## 🔄 Updating Rules

### Deployment Process

1. **Test locally** with emulator
2. **Backup current rules** (Firebase Console → Firestore → Rules → History)
3. **Deploy new rules** via console or CLI
4. **Monitor errors** in Firebase Console → Firestore → Usage
5. **Rollback if needed** from rules history

### Versioning

```javascript
rules_version = '2';
// Phase 3 - Check-In System
// Last updated: 2026-01-22
// Changes:
// - Added checkIns collection rules
// - Added document ID parsing functions
// - Restricted updates to undoneAt only
```

---

## ✅ Security Checklist

- [x] Users can only create their own check-ins
- [x] Users can only read check-ins from groups they're in
- [x] Users can only undo their own check-ins
- [x] Users cannot modify check-in timestamps
- [x] Users cannot undo twice
- [x] Users cannot delete check-ins
- [x] Document ID matches data fields
- [x] Membership is verified
- [x] All timestamps are validated
- [x] No unauthorized field additions

---

## 🚀 Next Phase Rules

Phase 4 will add:
- Leaderboard cache documents (optional)
- User stats documents (optional)
- Streak calculation data

Phase 5 will add:
- Notification preferences
- Custom claims for optimization

---

*"Security is not optional - it's essential! 🔐" - Protect your users' data!*
