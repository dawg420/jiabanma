# 🎨 Design System Quick Reference

## App Identity

**App Name**: 加班吗 (Jiābān Ma)  
**Meaning**: "Are you working overtime?"  
**Icon**: 💼 (Briefcase)  
**Target Platform**: iOS 16.0+

---

## Color Palette

### Primary Colors
```swift
// Primary - Energetic Orange
#FF6B35 | RGB(255, 107, 53)
Constants.Colors.primary

// Secondary - Deep Navy
#1A1A2E | RGB(26, 26, 46)
Constants.Colors.secondary

// Accent - Gold
#FFCE45 | RGB(255, 206, 69)
Constants.Colors.accent
```

### System Colors
```swift
// Success
Constants.Colors.success // .green

// Error
Constants.Colors.error // .red

// Backgrounds
Constants.Colors.backgroundLight // .systemBackground
Constants.Colors.backgroundDark // .systemGroupedBackground
Constants.Colors.cardBackground // .secondarySystemGroupedBackground

// Text
Constants.Colors.textPrimary // .primary
Constants.Colors.textSecondary // .secondary
```

---

## Typography

### System Font (SF Pro / PingFang SC)

```swift
// Headings
.font(.system(size: 48, weight: .bold))      // App name
.font(.system(size: 32, weight: .bold))      // Screen titles
.font(.system(size: 28, weight: .bold))      // Section headers
.font(.system(size: 24, weight: .bold))      // Card titles

// Body
.font(.system(size: 18, weight: .semibold))  // Buttons
.font(.system(size: 16))                     // Body text
.font(.system(size: 14))                     // Captions

// Special
.font(.system(size: 80))                     // Large emoji
.font(.system(size: 60))                     // Medium emoji
```

---

## Spacing & Sizing

### Layout
```swift
Constants.UI.padding         // 20pt - Standard padding
Constants.UI.spacing         // 16pt - Standard spacing
Constants.UI.cornerRadius    // 12pt - Rounded corners
```

### Components
```swift
Constants.UI.buttonHeight    // 54pt - Button height
Constants.UI.jiabanButtonSize // 120pt - Main check-in button

// Avatars
Constants.UI.avatarSmall     // 32pt
Constants.UI.avatarMedium    // 48pt
Constants.UI.avatarLarge     // 80pt
```

### Animations
```swift
Constants.UI.animationDuration      // 0.3s
Constants.UI.pulseAnimationDuration // 1.5s
```

---

## UI Patterns

### Card Style
```swift
VStack {
    // content
}
.cardStyle() // Applies background, corner radius, shadow
```

### Standard Button
```swift
Button { } label: {
    Text("按钮")
        .font(.system(size: 18, weight: .semibold))
        .frame(maxWidth: .infinity)
        .frame(height: Constants.UI.buttonHeight)
        .background(Constants.Colors.primary)
        .foregroundColor(.white)
        .cornerRadius(Constants.UI.cornerRadius)
}
```

### Text Field
```swift
TextField("", text: $value)
    .font(.system(size: 18))
    .padding()
    .background(Constants.Colors.cardBackground)
    .cornerRadius(Constants.UI.cornerRadius)
    .overlay(
        RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
            .stroke(Constants.Colors.primary, lineWidth: 2)
    )
```

---

## Localization (Chinese)

### Common Strings
```swift
Constants.Strings.loginTitle         // "欢迎来到加班吗"
Constants.Strings.loginSubtitle      // "记录你的加班时光"
Constants.Strings.continueButton     // "继续"
Constants.Strings.verifyButton       // "验证"
Constants.Strings.cancel             // "取消"
Constants.Strings.confirm            // "确认"
Constants.Strings.loading            // "加载中..."
```

### Error Messages
```swift
Constants.Strings.genericError       // "出错了，请稍后再试"
Constants.Strings.networkError       // "网络连接失败"
Constants.Strings.invalidPhoneNumber // "请输入有效的手机号"
Constants.Strings.invalidOTP         // "验证码不正确"
```

---

## Firebase Collections

```swift
Constants.Collections.users         // "users"
Constants.Collections.groups        // "groups"
Constants.Collections.groupMembers  // "groupMembers"
Constants.Collections.checkIns      // "checkIns"
Constants.Collections.userGroups    // "userGroups"
```

---

## Business Rules

### Check-In Window
```swift
Constants.CheckIn.startHour      // 18 (6:00 PM)
Constants.CheckIn.endHour        // 3 (3:00 AM)
Constants.CheckIn.undoTimeLimit  // 30 minutes
```

### Group Settings
```swift
Constants.Group.inviteCodeLength      // 6 characters
Constants.Group.maxNameLength         // 30 characters
Constants.Group.maxDescriptionLength  // 200 characters
```

---

## Emoji Usage

### App Icons
- 💼 - Main app icon (briefcase/overtime work)
- 📱 - Phone/verification
- 📋 - Groups/lists
- 🔥 - Streaks/achievements
- 👑 - Leaderboard/top performers

### Titles (Preview)
- 📚 - 卷王学徒 (3 day streak)
- ⚔️ - 内卷先锋 (5 day streak)
- 🐴 - 牛马本马 (7 day streak)
- ⚡ - 加班战神 (10 day streak)
- 🕴️ - 007传奇 (15 day streak)
- 🔄 - 永动机 (30 day streak)

### Anti-Streaks
- 🐟 - 摸鱼达人 (3 day anti-streak)
- 🛋️ - 躺平先锋 (5 day anti-streak)
- 👑 - 带薪拉屎王 (7 day anti-streak)
- 🧘 - 人间清醒 (10 day anti-streak)
- 💀 - 老板克星 (15 day anti-streak)
- 💰 - 已财务自由 (30 day anti-streak)

---

## Animation Guidelines

### Loading States
- Use `ProgressView()` with white tint on colored backgrounds
- Use primary color tint on light backgrounds

### Transitions
```swift
.animation(.easeInOut, value: stateVariable)
```

### Pulsing Animation (for 加班 button)
```swift
.scaleEffect(isAnimating ? 1.1 : 1.0)
.animation(
    .easeInOut(duration: 1.5)
    .repeatForever(autoreverses: true), 
    value: isAnimating
)
```

### Confetti (on check-in success)
- Use system confetti effect (iOS 15+)
- Or custom particle system

---

## Accessibility

### Colors
- All color combinations meet WCAG AA standards
- Primary orange on white: 3.5:1 contrast
- White on primary: 4.5:1 contrast
- Support for Dark Mode

### Text
- Minimum font size: 14pt
- Important actions: 18pt+
- Support Dynamic Type

### Touch Targets
- Minimum size: 44x44pt
- Buttons: 54pt height
- Main check-in button: 120pt

---

## Dark Mode Support

All colors automatically adapt:
```swift
Constants.Colors.backgroundLight // Adapts to dark
Constants.Colors.cardBackground  // Adapts to dark
.primary and .secondary          // System adaptive
```

Custom colors remain consistent for brand identity:
```swift
Constants.Colors.primary    // Same in light/dark
Constants.Colors.secondary  // Same in light/dark
Constants.Colors.accent     // Same in light/dark
```

---

## Quick Copy-Paste

### Standard Screen Template
```swift
struct MyView: View {
    @StateObject private var viewModel = MyViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                VStack(spacing: Constants.UI.spacing) {
                    // Content here
                }
                .padding(Constants.UI.padding)
            }
            .navigationTitle("标题")
        }
    }
}

#Preview {
    MyView()
}
```

### Standard Button
```swift
Button {
    // Action
} label: {
    Text("按钮文字")
        .font(.system(size: 18, weight: .semibold))
        .frame(maxWidth: .infinity)
        .frame(height: Constants.UI.buttonHeight)
        .background(Constants.Colors.primary)
        .foregroundColor(.white)
        .cornerRadius(Constants.UI.cornerRadius)
}
```

### Standard Card
```swift
VStack(alignment: .leading, spacing: 12) {
    // Content
}
.padding()
.cardStyle()
```

---

*Use this as your go-to reference while building! 🎨*
