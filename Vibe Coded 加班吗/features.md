# 加班吗 (Jiābān Ma) - Technical Specification Document

> **Version:** 1.0  
> **Platform:** iOS (iPhone only)  
> **Last Updated:** January 2026

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Core Features](#2-core-features)
3. [Technical Architecture](#3-technical-architecture)
4. [Data Models](#4-data-models)
5. [API Specification](#5-api-specification)
6. [UI/UX Screens](#6-uiux-screens)
7. [Title & Badge System](#7-title--badge-system)
8. [Additional Fun Features](#8-additional-fun-features)
9. [SOLID Principles Application](#9-solid-principles-application)
10. [Security Considerations](#10-security-considerations)
11. [Future Considerations](#11-future-considerations)

---

## 1. Project Overview

### 1.1 App Concept

**加班吗** ("Are you working overtime?") is a social, gamified app that lets users track their overtime work habits within groups. Inspired by the viral Chinese app "死了吗", this parody app adds humor and competition to the mundane reality of 加班 (jiābān - working overtime) culture.

### 1.2 Target Audience

- Chinese-speaking professionals
- Office workers who frequently work overtime
- Friend groups who want to track and compare work habits
- Ages 18-45

### 1.3 Core Value Proposition

- **Accountability:** See who else is grinding with you
- **Gamification:** Earn titles, compete on leaderboards, maintain streaks
- **Community:** Share the misery (or glory) of overtime culture
- **Humor:** Self-deprecating titles and achievements

---

## 2. Core Features

### 2.1 User Authentication

| Feature | Description |
|---------|-------------|
| Sign Up | Phone number + SMS verification (China/international) |
| Login | Phone + OTP or biometric (Face ID/Touch ID) |
| Profile Creation | Display name, avatar, optional bio |

### 2.2 Group Management

| Feature | Description |
|---------|-------------|
| Create Group | Name, optional description, auto-generated invite code |
| Join Group | Via 6-digit invite code or shareable link |
| View Groups | List of all groups user belongs to |
| Leave Group | With confirmation dialog |
| Group Settings | Edit name/description (admin only) |

### 2.3 Daily Check-In (加班 Button)

| Feature | Description |
|---------|-------------|
| One-Tap Check-In | Single prominent button to record 加班 for today |
| Time Window | Check-in available from 18:00 to 03:00 next day (configurable per group) |
| Confirmation | Visual/haptic feedback on successful check-in |
| Undo | Can undo within 30 minutes of check-in |

### 2.4 Leaderboards & Statistics

| View | Description |
|------|-------------|
| Today's Warriors | List of users who 加班 today |
| Cumulative Leaderboard | Total 加班 days all-time |
| Streak Leaderboard | Current consecutive 加班 days |
| Monthly Stats | Calendar view with 加班 days highlighted |

### 2.5 User Profiles

| Element | Description |
|---------|-------------|
| Avatar & Name | User's display picture and name |
| Current Title | Active title based on streak/anti-streak |
| Statistics | Total 加班 days, current streak, longest streak |
| Calendar Heatmap | Visual representation of 加班 history |
| Group Membership | List of shared groups |
| Achievements | Collected badges and milestones |

---

## 3. Technical Architecture

### 3.1 Frontend Stack

| Component | Technology | Justification |
|-----------|------------|---------------|
| **Framework** | SwiftUI | Native iOS, modern declarative syntax, excellent performance |
| **Minimum iOS** | iOS 16.0+ | Access to modern SwiftUI features, NavigationStack |
| **Architecture** | MVVM | Clean separation, testable, SwiftUI-friendly |
| **State Management** | Combine + @Observable (iOS 17+) | Native reactive programming |
| **Networking** | URLSession + async/await | Native, no dependencies needed |
| **Local Storage** | SwiftData | Modern persistence, iCloud sync ready |
| **Image Caching** | NSCache + FileManager | Lightweight, no external dependencies |

### 3.2 Backend Stack

| Component | Technology | Justification |
|-----------|------------|---------------|
| **Platform** | Firebase | Rapid development, real-time sync, generous free tier |
| **Authentication** | Firebase Auth | Phone auth, easy integration |
| **Database** | Cloud Firestore | Real-time listeners, offline support, scalable |
| **Cloud Functions** | Firebase Functions (Node.js) | Serverless, auto-scaling |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | Reliable, free |
| **Analytics** | Firebase Analytics | User behavior insights |
| **Storage** | Firebase Storage | Avatar images |

### 3.3 Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        iOS App (SwiftUI)                         │
├─────────────────────────────────────────────────────────────────┤
│  ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌───────────────┐ │
│  │   Views   │  │ViewModels │  │  Services │  │  Repositories │ │
│  │ (SwiftUI) │◄─┤  (MVVM)   │◄─┤ (Business │◄─┤   (Data       │ │
│  │           │  │           │  │   Logic)  │  │   Access)     │ │
│  └───────────┘  └───────────┘  └───────────┘  └───────┬───────┘ │
└───────────────────────────────────────────────────────┼─────────┘
                                                        │
                    ┌───────────────────────────────────▼─────────┐
                    │              Firebase Backend               │
                    ├─────────────────────────────────────────────┤
                    │  ┌─────────────┐  ┌──────────────────────┐  │
                    │  │  Firestore  │  │   Cloud Functions    │  │
                    │  │  (NoSQL DB) │  │  (Streak calc, etc)  │  │
                    │  └─────────────┘  └──────────────────────┘  │
                    │  ┌─────────────┐  ┌──────────────────────┐  │
                    │  │ Firebase    │  │   Firebase Cloud     │  │
                    │  │   Auth      │  │     Messaging        │  │
                    │  └─────────────┘  └──────────────────────┘  │
                    └─────────────────────────────────────────────┘
```

### 3.4 Project Structure

```
JiabanMa/
├── App/
│   ├── JiabanMaApp.swift           # App entry point
│   └── AppDelegate.swift           # Firebase config, push notifications
├── Core/
│   ├── Models/                     # Data models
│   │   ├── User.swift
│   │   ├── Group.swift
│   │   ├── CheckIn.swift
│   │   └── Title.swift
│   ├── Services/                   # Business logic
│   │   ├── AuthService.swift
│   │   ├── GroupService.swift
│   │   ├── CheckInService.swift
│   │   └── TitleService.swift
│   ├── Repositories/               # Data access layer
│   │   ├── UserRepository.swift
│   │   ├── GroupRepository.swift
│   │   └── CheckInRepository.swift
│   └── Utilities/
│       ├── DateUtils.swift
│       ├── Extensions/
│       └── Constants.swift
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
│   │   ├── JiabanButton.swift
│   │   ├── TitleBadge.swift
│   │   ├── LeaderboardRow.swift
│   │   └── CalendarHeatmap.swift
│   └── Modifiers/
└── Resources/
    ├── Assets.xcassets
    └── Localizable.strings
```

---

## 4. Data Models

### 4.1 Firestore Collections Structure

```
firestore-root/
├── users/
│   └── {userId}/
│       ├── displayName: string
│       ├── phoneNumber: string
│       ├── avatarURL: string?
│       ├── bio: string?
│       ├── createdAt: timestamp
│       ├── updatedAt: timestamp
│       └── fcmToken: string?
│
├── groups/
│   └── {groupId}/
│       ├── name: string
│       ├── description: string?
│       ├── inviteCode: string (unique, 6 chars)
│       ├── createdBy: string (userId)
│       ├── createdAt: timestamp
│       ├── memberCount: number
│       └── checkInStartHour: number (default: 18)
│
├── groupMembers/
│   └── {groupId}/
│       └── members/
│           └── {userId}/
│               ├── joinedAt: timestamp
│               ├── role: string ("admin" | "member")
│               ├── totalCheckIns: number
│               ├── currentStreak: number
│               ├── longestStreak: number
│               ├── currentAntiStreak: number
│               └── lastCheckInDate: string (YYYY-MM-DD)
│
├── checkIns/
│   └── {groupId}/
│       └── daily/
│           └── {date: YYYY-MM-DD}/
│               └── {userId}/
│                   ├── checkedInAt: timestamp
│                   └── undoneAt: timestamp?
│
└── userGroups/
    └── {userId}/
        └── groups/
            └── {groupId}/
                ├── groupName: string
                └── joinedAt: timestamp
```

### 4.2 Swift Models

```swift
// User.swift
struct User: Identifiable, Codable {
    let id: String
    var displayName: String
    var phoneNumber: String
    var avatarURL: String?
    var bio: String?
    var createdAt: Date
    var updatedAt: Date
}

// Group.swift
struct Group: Identifiable, Codable {
    let id: String
    var name: String
    var description: String?
    var inviteCode: String
    var createdBy: String
    var createdAt: Date
    var memberCount: Int
    var checkInStartHour: Int
}

// GroupMember.swift
struct GroupMember: Identifiable, Codable {
    let id: String // Same as userId
    var joinedAt: Date
    var role: MemberRole
    var totalCheckIns: Int
    var currentStreak: Int
    var longestStreak: Int
    var currentAntiStreak: Int
    var lastCheckInDate: String?
    
    // Joined from User collection
    var user: User?
    
    enum MemberRole: String, Codable {
        case admin
        case member
    }
}

// CheckIn.swift
struct CheckIn: Identifiable, Codable {
    var id: String { oderId }
    let userId: String
    let groupId: String
    let date: String // YYYY-MM-DD
    var checkedInAt: Date
    var undoneAt: Date?
    
    var isActive: Bool { undoneAt == nil }
}

// Title.swift
struct Title: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let type: TitleType
    let threshold: Int
    
    enum TitleType {
        case streak      // Consecutive 加班 days
        case antiStreak  // Consecutive non-加班 days
        case milestone   // Total check-ins milestone
    }
}
```

---

## 5. API Specification

### 5.1 Firebase Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can read/write their own profile
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Groups are readable by members
    match /groups/{groupId} {
      allow read: if request.auth != null && 
        exists(/databases/$(database)/documents/groupMembers/$(groupId)/members/$(request.auth.uid));
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        get(/databases/$(database)/documents/groupMembers/$(groupId)/members/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Group members subcollection
    match /groupMembers/{groupId}/members/{userId} {
      allow read: if request.auth != null && 
        exists(/databases/$(database)/documents/groupMembers/$(groupId)/members/$(request.auth.uid));
      allow write: if request.auth.uid == userId || 
        get(/databases/$(database)/documents/groupMembers/$(groupId)/members/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Check-ins
    match /checkIns/{groupId}/daily/{date}/{userId} {
      allow read: if request.auth != null && 
        exists(/databases/$(database)/documents/groupMembers/$(groupId)/members/$(request.auth.uid));
      allow create, update: if request.auth.uid == userId;
    }
    
    // User's groups list
    match /userGroups/{userId}/groups/{groupId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

### 5.2 Cloud Functions

```javascript
// functions/index.js

const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

/**
 * Daily cron job to update streaks (runs at 04:00 daily)
 */
exports.updateDailyStreaks = functions.pubsub
  .schedule('0 4 * * *')
  .timeZone('Asia/Shanghai')
  .onRun(async (context) => {
    const yesterday = getYesterdayDateString();
    const db = admin.firestore();
    
    // Get all groups
    const groups = await db.collection('groups').get();
    
    for (const group of groups.docs) {
      const members = await db.collection(`groupMembers/${group.id}/members`).get();
      
      for (const member of members.docs) {
        const memberData = member.data();
        const checkIn = await db.doc(`checkIns/${group.id}/daily/${yesterday}/${member.id}`).get();
        
        let updates = {};
        
        if (checkIn.exists && !checkIn.data().undoneAt) {
          // User checked in yesterday
          updates.currentStreak = memberData.currentStreak + 1;
          updates.currentAntiStreak = 0;
          updates.longestStreak = Math.max(memberData.longestStreak, updates.currentStreak);
        } else {
          // User did not check in
          updates.currentStreak = 0;
          updates.currentAntiStreak = memberData.currentAntiStreak + 1;
        }
        
        updates.lastCheckInDate = yesterday;
        await member.ref.update(updates);
      }
    }
  });

/**
 * Generate unique invite code for new groups
 */
exports.onGroupCreate = functions.firestore
  .document('groups/{groupId}')
  .onCreate(async (snap, context) => {
    const inviteCode = generateInviteCode();
    await snap.ref.update({ inviteCode });
  });

/**
 * Send push notification when someone in group checks in
 */
exports.onCheckIn = functions.firestore
  .document('checkIns/{groupId}/daily/{date}/{userId}')
  .onCreate(async (snap, context) => {
    const { groupId, userId } = context.params;
    
    // Get user and group info
    const [user, group, members] = await Promise.all([
      admin.firestore().doc(`users/${userId}`).get(),
      admin.firestore().doc(`groups/${groupId}`).get(),
      admin.firestore().collection(`groupMembers/${groupId}/members`).get()
    ]);
    
    const userName = user.data().displayName;
    const groupName = group.data().name;
    
    // Send notification to all other members
    const tokens = [];
    for (const member of members.docs) {
      if (member.id !== userId) {
        const memberUser = await admin.firestore().doc(`users/${member.id}`).get();
        if (memberUser.data().fcmToken) {
          tokens.push(memberUser.data().fcmToken);
        }
      }
    }
    
    if (tokens.length > 0) {
      await admin.messaging().sendMulticast({
        tokens,
        notification: {
          title: `${groupName}`,
          body: `${userName} 正在加班！💼`
        }
      });
    }
  });

// Helper functions
function getYesterdayDateString() {
  const d = new Date();
  d.setDate(d.getDate() - 1);
  return d.toISOString().split('T')[0];
}

function generateInviteCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
}
```

---

## 6. UI/UX Screens

### 6.1 Screen Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Splash    │────▶│    Login    │────▶│   Verify    │
│   Screen    │     │  (Phone #)  │     │    OTP      │
└─────────────┘     └─────────────┘     └──────┬──────┘
                                               │
                    ┌──────────────────────────▼──────┐
                    │           Main Tab Bar          │
                    ├─────────┬─────────┬─────────────┤
                    │  Home   │ Groups  │   Profile   │
                    │  Tab    │  Tab    │    Tab      │
                    └────┬────┴────┬────┴──────┬──────┘
                         │         │           │
              ┌──────────▼───┐ ┌───▼────────┐ ┌▼───────────┐
              │ Group Detail │ │Create/Join │ │  My Stats  │
              │  (加班 btn)  │ │   Group    │ │  Settings  │
              └──────┬───────┘ └────────────┘ └────────────┘
                     │
         ┌───────────┼───────────┐
         │           │           │
    ┌────▼────┐ ┌────▼────┐ ┌────▼────┐
    │ Today's │ │ Leader- │ │ Member  │
    │Warriors │ │  board  │ │ Profile │
    └─────────┘ └─────────┘ └─────────┘
```

### 6.2 Key Screens Description

| Screen | Components | Interactions |
|--------|------------|--------------|
| **Home** | Group list cards, quick stats | Tap group → Group Detail |
| **Group Detail** | Large 加班 button, today's warriors, mini leaderboard | Tap button → Check in, Tap member → Profile |
| **Leaderboard** | Segmented control (Total/Streak), ranked list with titles | Tap row → Profile |
| **Member Profile** | Avatar, name, title badge, stats, calendar heatmap | View only (own profile is editable) |
| **Create Group** | Name input, description (optional), create button | Submit → Generate invite code |
| **Join Group** | Code input (6 chars), join button | Submit → Added to group |
| **My Profile** | Editable name/avatar/bio, all-time stats, settings | Edit fields, logout |

### 6.3 Design Guidelines

| Aspect | Guideline |
|--------|-----------|
| **Primary Color** | #FF6B35 (Energetic Orange - "加班" energy) |
| **Secondary Color** | #1A1A2E (Deep Navy - Late night vibes) |
| **Accent** | #FFCE45 (Gold - Achievement highlights) |
| **Font** | System font (SF Pro) for numbers, PingFang SC for Chinese |
| **加班 Button** | Large (120pt), circular, with pulsing animation |
| **Animations** | Confetti on check-in, shake on streak milestone |
| **Dark Mode** | Full support required |

---

## 7. Title & Badge System

### 7.1 Overtime Streak Titles (加班连续)

| Days | Title (Chinese) | Title (Pinyin) | Emoji | Description |
|------|-----------------|----------------|-------|-------------|
| 3 | 卷王学徒 | Juàn Wáng Xuétú | 📚 | Roll King Apprentice |
| 5 | 内卷先锋 | Nèi Juǎn Xiānfēng | ⚔️ | Involution Pioneer |
| 7 | 牛马本马 | Niú Mǎ Běn Mǎ | 🐴 | The Work Horse Itself |
| 10 | 加班战神 | Jiābān Zhànshén | ⚡ | Overtime God of War |
| 15 | 007传奇 | Líng Líng Qī Chuánqí | 🕴️ | 007 Legend |
| 30 | 永动机 | Yǒng Dòng Jī | 🔄 | Perpetual Motion Machine |

### 7.2 Anti-Streak Titles (摸鱼连续)

| Days | Title (Chinese) | Title (Pinyin) | Emoji | Description |
|------|-----------------|----------------|-------|-------------|
| 3 | 摸鱼达人 | Mō Yú Dárén | 🐟 | Slacking Master |
| 5 | 躺平先锋 | Tǎng Píng Xiānfēng | 🛋️ | Lying Flat Pioneer |
| 7 | 带薪拉屎王 | Dài Xīn Lā Shǐ Wáng | 👑 | Paid Bathroom Break King |
| 10 | 人间清醒 | Rénjiān Qīngxǐng | 🧘 | Worldly Enlightened One |
| 15 | 老板克星 | Lǎobǎn Kèxīng | 💀 | Boss's Nemesis |
| 30 | 已财务自由 | Yǐ Cáiwù Zìyóu | 💰 | Financially Free (Allegedly) |

### 7.3 Milestone Badges

| Milestone | Badge Name | Emoji |
|-----------|------------|-------|
| First check-in | 入坑了 (Fallen In) | 🕳️ |
| 10 total | 小韭菜 (Baby Leek) | 🌱 |
| 50 total | 老韭菜 (Veteran Leek) | 🥬 |
| 100 total | 铁人 (Iron Person) | 🦾 |
| 365 total | 年度牛马 (Annual Work Horse) | 🏆 |

### 7.4 Title Service Logic

```swift
// TitleService.swift
protocol TitleServiceProtocol {
    func getCurrentTitle(for member: GroupMember) -> Title?
    func getAllEarnedTitles(for member: GroupMember) -> [Title]
}

class TitleService: TitleServiceProtocol {
    
    private let streakTitles: [Title] = [
        Title(id: "streak_3", name: "卷王学徒", emoji: "📚", 
              description: "连续加班3天", type: .streak, threshold: 3),
        Title(id: "streak_5", name: "内卷先锋", emoji: "⚔️", 
              description: "连续加班5天", type: .streak, threshold: 5),
        // ... more titles
    ]
    
    private let antiStreakTitles: [Title] = [
        Title(id: "anti_3", name: "摸鱼达人", emoji: "🐟", 
              description: "连续摸鱼3天", type: .antiStreak, threshold: 3),
        Title(id: "anti_5", name: "躺平先锋", emoji: "🛋️", 
              description: "连续摸鱼5天", type: .antiStreak, threshold: 5),
        // ... more titles
    ]
    
    func getCurrentTitle(for member: GroupMember) -> Title? {
        // Priority: Active streak > Active anti-streak
        if member.currentStreak >= 3 {
            return streakTitles
                .filter { $0.threshold <= member.currentStreak }
                .max(by: { $0.threshold < $1.threshold })
        }
        
        if member.currentAntiStreak >= 3 {
            return antiStreakTitles
                .filter { $0.threshold <= member.currentAntiStreak }
                .max(by: { $0.threshold < $1.threshold })
        }
        
        return nil
    }
}
```

---

## 8. Additional Fun Features

### 8.1 Implemented Features

| Feature | Description | Implementation |
|---------|-------------|----------------|
| **加班时刻** | Random sarcastic/motivational quote shown after check-in | Array of 50+ quotes, random selection |
| **今日份毒鸡汤** | Daily inspirational poison chicken soup on home screen | Rotating daily based on date hash |
| **群耻辱榜** | "Wall of Shame" showing longest anti-streaks | Separate leaderboard tab |
| **加班预警** | Push notification at 20:00 if haven't checked in | Scheduled local notification |
| **周报生成** | Auto-generated weekly summary shareable as image | ShareLink with rendered SwiftUI view |
| **震一震** | Shake phone to send anonymous "加油" to random group member | CoreMotion shake detection + push notification |
| **深夜加班勋章** | Special badge for checking in after midnight | Time-based badge, cumulative count |
| **节假日双倍** | Double points during Chinese holidays | Calendar-based multiplier |

### 8.2 Quote Examples (毒鸡汤)

```swift
let poisonChickenSoup: [String] = [
    "你的加班不会辜负你，它只会辜负你的身体",
    "今天加班是为了明天更好的加班",
    "老板的梦想需要你的加班来实现",
    "加班使我快乐，快乐使我加班",
    "别人加班是因为热爱，你加班是因为房贷",
    "努力加班吧，这样你的老板就能换更好的车了",
    "当你觉得累了，说明你正在走上坡路（去公司的路）",
    "你不是在加班，你是在创造老板的价值",
    "世界上最遥远的距离是下班和回家之间的加班",
    "加班到深夜，老板才能安心睡觉"
]
```

### 8.3 Weekly Report Content

```
┌────────────────────────────────┐
│    📊 加班周报 - Week 3        │
│    2026年1月13日-19日          │
├────────────────────────────────┤
│                                │
│  本周加班: 5 天 🔥             │
│  本周排名: #2 / 8人            │
│                                │
│  当前称号: 内卷先锋 ⚔️         │
│  连续加班: 5 天                │
│                                │
│  ████████░░ 62.5%              │
│  (5/8 工作日)                  │
│                                │
│  💬 "努力加班吧，这样你的      │
│     老板就能换更好的车了"      │
│                                │
└────────────────────────────────┘
```

---

## 9. SOLID Principles Application

### 9.1 Single Responsibility Principle (SRP)

Each class has one reason to change:

```swift
// ✅ Good: Separate services for distinct responsibilities
class AuthService { }        // Only handles authentication
class CheckInService { }     // Only handles check-in logic
class TitleService { }       // Only handles title calculation
class NotificationService { } // Only handles notifications

// ❌ Bad: God class that does everything
class UserManager {
    func login() { }
    func checkIn() { }
    func calculateTitle() { }
    func sendNotification() { }
}
```

### 9.2 Open/Closed Principle (OCP)

The title system is extensible without modification:

```swift
// ✅ Good: New titles can be added via configuration
protocol TitleProvider {
    var titles: [Title] { get }
}

class StreakTitleProvider: TitleProvider {
    var titles: [Title] { /* return streak titles */ }
}

class HolidayTitleProvider: TitleProvider {
    var titles: [Title] { /* return special holiday titles */ }
}

class TitleService {
    private var providers: [TitleProvider]
    
    func registerProvider(_ provider: TitleProvider) {
        providers.append(provider)
    }
}
```

### 9.3 Liskov Substitution Principle (LSP)

Repository implementations are interchangeable:

```swift
// ✅ Good: Any repository implementation works
protocol CheckInRepositoryProtocol {
    func getCheckIn(groupId: String, date: String, userId: String) async throws -> CheckIn?
    func createCheckIn(_ checkIn: CheckIn) async throws
}

class FirestoreCheckInRepository: CheckInRepositoryProtocol { }
class MockCheckInRepository: CheckInRepositoryProtocol { } // For testing
class LocalCheckInRepository: CheckInRepositoryProtocol { } // For offline
```

### 9.4 Interface Segregation Principle (ISP)

Clients don't depend on interfaces they don't use:

```swift
// ✅ Good: Separate protocols for different capabilities
protocol Readable {
    func fetch(id: String) async throws -> GroupMember?
}

protocol Writable {
    func save(_ member: GroupMember) async throws
}

protocol Deletable {
    func delete(id: String) async throws
}

// ViewModels only depend on what they need
class LeaderboardViewModel {
    let repository: Readable  // Only needs read access
}

class ProfileEditViewModel {
    let repository: Readable & Writable  // Needs read and write
}
```

### 9.5 Dependency Inversion Principle (DIP)

High-level modules don't depend on low-level modules:

```swift
// ✅ Good: Depend on abstractions
class CheckInViewModel: ObservableObject {
    private let checkInService: CheckInServiceProtocol
    private let titleService: TitleServiceProtocol
    
    // Dependencies injected via initializer
    init(checkInService: CheckInServiceProtocol, 
         titleService: TitleServiceProtocol) {
        self.checkInService = checkInService
        self.titleService = titleService
    }
}

// Dependency injection container
class DependencyContainer {
    static let shared = DependencyContainer()
    
    lazy var checkInService: CheckInServiceProtocol = CheckInService(
        repository: FirestoreCheckInRepository()
    )
    
    lazy var titleService: TitleServiceProtocol = TitleService()
}
```

---

## 10. Security Considerations

### 10.1 Authentication

| Measure | Implementation |
|---------|----------------|
| Phone verification | Firebase Auth with SMS OTP |
| Token refresh | Automatic via Firebase SDK |
| Session timeout | 30-day refresh token validity |
| Biometric | Optional Face ID/Touch ID for quick login |

### 10.2 Data Protection

| Measure | Implementation |
|---------|----------------|
| Transport | HTTPS/TLS for all API calls |
| Firestore rules | User can only access own data + group data they belong to |
| Input validation | Server-side validation in Cloud Functions |
| Rate limiting | Firebase App Check + function-level rate limits |

### 10.3 Privacy

| Measure | Implementation |
|---------|----------------|
| Phone number | Only visible to user themselves |
| Invite codes | Expire after 7 days, single-use option available |
| Data deletion | Full account deletion with cascade to all user data |

---

## 11. Future Considerations

### 11.1 Version 2.0 Features

| Feature | Description |
|---------|-------------|
| **加班直播** | Real-time "who's online working" indicator |
| **团队挑战** | Group vs group competitions |
| **加班原因** | Optional reason/project tag for each check-in |
| **数据导出** | Export personal 加班 history as CSV |
| **Apple Watch** | Quick check-in from watch complication |
| **Widgets** | Home screen widget showing today's status |

### 11.2 Scalability

| Concern | Solution |
|---------|----------|
| Large groups (100+) | Paginated member lists, aggregated stats |
| Many groups per user | Lazy loading, local caching |
| Historical data | Archive check-ins older than 1 year to cold storage |

### 11.3 Monetization (Optional)

| Tier | Price | Features |
|------|-------|----------|
| Free | ¥0 | 3 groups, basic titles |
| Pro | ¥12/month | Unlimited groups, custom titles, detailed analytics |
| Team | ¥68/month | Admin dashboard, export features, priority support |

---

## Appendix A: Development Timeline Estimate

| Phase | Duration | Deliverables |
|-------|----------|--------------|
| **Phase 1: Core** | 2-3 weeks | Auth, Groups, Basic Check-in |
| **Phase 2: Social** | 1-2 weeks | Leaderboards, Profiles, Titles |
| **Phase 3: Polish** | 1-2 weeks | Animations, Notifications, Fun features |
| **Phase 4: Testing** | 1 week | Bug fixes, Performance optimization |
| **Total** | 5-8 weeks | MVP ready for TestFlight |

---

## Appendix B: Dependencies

### iOS Dependencies (Swift Package Manager)

```swift
// Package.swift dependencies
dependencies: [
    .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.0.0"),
]

// Products to include:
// - FirebaseAuth
// - FirebaseFirestore
// - FirebaseMessaging
// - FirebaseAnalytics
// - FirebaseStorage
```

### Backend Dependencies (Node.js)

```json
{
  "dependencies": {
    "firebase-admin": "^12.0.0",
    "firebase-functions": "^4.0.0"
  }
}
```

---

*Document prepared for vibe coding development in Xcode. Good luck, 打工人! 💼*
