# 📦 Import Reference Guide

## Common Import Statements by File Type

### SwiftUI Views
```swift
import SwiftUI
```

### Models (with Firestore)
```swift
import Foundation
import FirebaseFirestore // Only if using Timestamp
```

### Services with Firebase
```swift
import Foundation
import FirebaseAuth
import FirebaseFirestore
```

### ViewModels
```swift
import Foundation
import Combine // If using publishers
```

### Utilities
```swift
import Foundation
import SwiftUI // For View extensions
```

---

## Firebase Imports by Feature

### Authentication
```swift
import FirebaseAuth
```

### Firestore Database
```swift
import FirebaseFirestore
```

### Cloud Storage
```swift
import FirebaseStorage
```

### Cloud Messaging (Push Notifications)
```swift
import FirebaseMessaging
```

### Analytics
```swift
import FirebaseAnalytics
```

---

## When to Import What

### View Files (.swift in Views/)
```swift
import SwiftUI
// That's it! Access Constants, models via project
```

### ViewModel Files
```swift
import Foundation
import Combine // If using @Published
// Import services you depend on (but prefer protocols)
```

### Model Files
```swift
import Foundation
// Only import FirebaseFirestore if you use Timestamp
```

### Service Files
```swift
import Foundation
import FirebaseAuth // For AuthService
import FirebaseFirestore // For database services
```

### Repository Files
```swift
import Foundation
import FirebaseFirestore
```

### Utility Files
```swift
import Foundation
// Add SwiftUI for View extensions
// Add UIKit for UIApplication if needed
```

---

## Phase 1 Files - Import Summary

| File | Imports |
|------|---------|
| `Vibe_Coded____App.swift` | SwiftUI |
| `AppDelegate.swift` | UIKit, FirebaseCore, FirebaseAuth |
| `RootView.swift` | SwiftUI |
| `Constants.swift` | SwiftUI |
| `DateUtils.swift` | Foundation |
| `String+Extensions.swift` | Foundation |
| `View+Extensions.swift` | SwiftUI |
| `User.swift` | Foundation |
| `Group.swift` | Foundation |
| `GroupMember.swift` | Foundation |
| `CheckIn.swift` | Foundation |
| `Title.swift` | Foundation |
| `UserRepository.swift` | Foundation, FirebaseFirestore |
| `AuthService.swift` | Foundation, FirebaseAuth |
| `AuthViewModel.swift` | Foundation |
| `SplashView.swift` | SwiftUI |
| `LoginView.swift` | SwiftUI |
| `VerifyOTPView.swift` | SwiftUI |
| `HomeView.swift` | SwiftUI |
| `MainTabView.swift` | SwiftUI |

---

## Common Patterns

### Basic SwiftUI View
```swift
import SwiftUI

struct MyView: View {
    var body: some View {
        Text("Hello")
    }
}
```

### View with ViewModel
```swift
import SwiftUI

struct MyView: View {
    @StateObject private var viewModel = MyViewModel()
    
    var body: some View {
        // UI here
    }
}
```

### View with Environment Object
```swift
import SwiftUI

struct MyView: View {
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        // UI here
    }
}
```

### ViewModel
```swift
import Foundation
import Combine

@MainActor
class MyViewModel: ObservableObject {
    @Published var data: String = ""
    
    func fetchData() async {
        // Async work
    }
}
```

### Service with Firebase
```swift
import Foundation
import FirebaseFirestore

protocol MyServiceProtocol {
    func doSomething() async throws
}

class MyService: MyServiceProtocol {
    private let db = Firestore.firestore()
    
    func doSomething() async throws {
        // Implementation
    }
}
```

### Model
```swift
import Foundation

struct MyModel: Identifiable, Codable {
    let id: String
    var name: String
}
```

---

## Framework Documentation

### SwiftUI
- Views, modifiers, navigation, state management
- [Apple Documentation](https://developer.apple.com/documentation/swiftui)

### FirebaseAuth
- Phone authentication, user management
- [Firebase Documentation](https://firebase.google.com/docs/auth/ios/phone-auth)

### FirebaseFirestore
- NoSQL database, real-time updates
- [Firebase Documentation](https://firebase.google.com/docs/firestore)

### Combine
- Reactive programming with @Published
- [Apple Documentation](https://developer.apple.com/documentation/combine)

---

## Pro Tips

### 1. Avoid Circular Imports
```swift
// ❌ Bad
// FileA imports FileB
// FileB imports FileA

// ✅ Good - Use protocols
// FileA imports Protocol
// FileB conforms to Protocol
```

### 2. Import Only What You Need
```swift
// ❌ Bad
import UIKit // If you only need Date

// ✅ Good
import Foundation
```

### 3. Organize Imports
```swift
// System frameworks first
import Foundation
import SwiftUI

// Third-party frameworks
import FirebaseAuth
import FirebaseFirestore

// Your modules (if any)
// import MyModule
```

### 4. Use @testable for Tests
```swift
// In your test file
@testable import Vibe_Coded____
import Testing
```

---

## Xcode Auto-Import

Xcode can auto-import for you:
1. Type the class/struct name
2. If it shows a fix-it (💡)
3. Click it or press **Cmd + Shift + Enter**
4. Select "Add import"

---

## Common Errors & Fixes

### "No such module 'Firebase...'"
**Fix**: Add Firebase SDK via Swift Package Manager

### "Cannot find 'Firestore' in scope"
**Fix**: `import FirebaseFirestore`

### "Cannot find type 'X' in scope"
**Fix**: Make sure file is added to target

### "Circular dependency"
**Fix**: Use protocols to break the cycle

---

## Quick Reference Table

| What You're Doing | Import This |
|-------------------|-------------|
| Building UI | SwiftUI |
| Working with dates | Foundation |
| Authentication | FirebaseAuth |
| Database operations | FirebaseFirestore |
| File storage | FirebaseStorage |
| Push notifications | FirebaseMessaging |
| Reactive programming | Combine |
| UI extensions | SwiftUI + UIKit |
| Models | Foundation |
| View extensions | SwiftUI |

---

*Keep this handy when creating new files!* 📚
