# 📱 Country-Specific Phone Validation System

## Overview

This app now features a **map-based, country-specific phone validation system** with zero if-statements in the validation logic. The system automatically adjusts validation rules, length limits, and formatting based on the selected country code.

---

## 🗺️ Architecture

### Core Components

#### 1. **PhoneValidationRule** (`String+Extensions.swift`)
A struct that encapsulates all validation logic for a specific country:

```swift
struct PhoneValidationRule {
    let length: Int                    // Expected number of digits
    let validPrefixes: [String]        // Valid starting digits
    let formatPattern: [Int]           // How to format the number
    
    func isValid(_ phoneNumber: String) -> Bool
    func format(_ phoneNumber: String) -> String
}
```

#### 2. **CountryPhoneRules** (`String+Extensions.swift`)
A static map that stores all country-specific rules:

```swift
static let rules: [String: PhoneValidationRule] = [
    "+86": PhoneValidationRule(...),
    "+1": PhoneValidationRule(...),
    // ... more countries
]
```

**Key Feature**: Zero if-statements! All logic is driven by the map lookup.

#### 3. **String Extensions** (`String+Extensions.swift`)
Convenient methods on String for validation and formatting:

```swift
extension String {
    func isValidPhoneNumber(for countryCode: String) -> Bool
    func formattedPhoneNumber(for countryCode: String) -> String
    var cleanedPhoneNumber: String
}
```

---

## 📋 Supported Countries

| Country | Code | Length | Valid Prefixes | Format Pattern |
|---------|------|--------|----------------|----------------|
| 🇨🇳 中国 | +86 | 11 | 1 | 138 1234 5678 |
| 🇺🇸 美国 | +1 | 10 | 2-9 | 555 123 4567 |
| 🇬🇧 英国 | +44 | 10 | 7 | 7700 900 123 |
| 🇯🇵 日本 | +81 | 10 | 0 | 090 1234 567 |
| 🇰🇷 韩国 | +82 | 10 | 1 | 010 1234 5678 |
| 🇸🇬 新加坡 | +65 | 8 | 8, 9 | 9123 4567 |
| 🇭🇰 香港 | +852 | 8 | 5, 6, 7, 9 | 9123 4567 |
| 🇲🇴 澳门 | +853 | 8 | 6 | 6123 4567 |
| 🇹🇼 台湾 | +886 | 9 | 9 | 912 345 678 |

---

## 🔄 How It Works

### 1. User Selects Country Code

When the user taps the country code button in `LoginView`:

```swift
Button {
    showCountryPicker = true
} label: {
    HStack(spacing: 4) {
        Text(countryCode)  // e.g., "+86"
        Image(systemName: "chevron.down")
    }
}
```

This shows `CountryCodePickerView` with all available countries.

### 2. Country Code Updates ViewModel

The selected country code is bound to `viewModel.countryCode`:

```swift
PhoneNumberTextField(
    phoneNumber: $viewModel.phoneNumber,
    countryCode: $viewModel.countryCode,
    maxLength: viewModel.maxPhoneLength,  // Dynamic!
    isValid: viewModel.isPhoneNumberValid
)
```

### 3. ViewModel Updates Validation Rules

In `AuthViewModel`:

```swift
var isPhoneNumberValid: Bool {
    phoneNumber.isValidPhoneNumber(for: countryCode)
}

var maxPhoneLength: Int {
    CountryPhoneRules.maxLength(for: countryCode)
}
```

### 4. Map Lookup (No If-Statements!)

The validation happens via map lookup in `CountryPhoneRules`:

```swift
static func rule(for countryCode: String) -> PhoneValidationRule? {
    return rules[countryCode]  // Simple dictionary lookup
}
```

Then in `PhoneValidationRule.isValid()`:

```swift
func isValid(_ phoneNumber: String) -> Bool {
    let cleaned = phoneNumber.cleanedPhoneNumber
    
    guard cleaned.count == length else { return false }
    guard cleaned.allSatisfy({ $0.isNumber }) else { return false }
    
    // No if-statements! Uses contains with closure
    return validPrefixes.contains { cleaned.hasPrefix($0) }
}
```

### 5. TextField Length Updates Automatically

When country code changes, the max length updates:

```swift
.onChange(of: phoneNumber) { oldValue, newValue in
    // Limit to max length for selected country
    if newValue.count > maxLength {
        phoneNumber = String(newValue.prefix(maxLength))
    }
}
```

---

## 🎯 Benefits of This Approach

### 1. **Zero If-Statements** ✨
All logic is map-driven:
- Country lookup: `rules[countryCode]`
- Validation: `validPrefixes.contains { cleaned.hasPrefix($0) }`
- Length check: `guard cleaned.count == length`

### 2. **Easy to Extend** 🚀
Adding a new country is trivial:

```swift
"+33": PhoneValidationRule(
    length: 9,
    validPrefixes: ["6", "7"],
    formatPattern: [1, 2, 2, 2, 2]  // 6 12 34 56 78
)
```

### 3. **Type-Safe** 🛡️
- All rules defined in one place
- Compiler catches errors at build time
- No magic strings scattered in code

### 4. **Testable** 🧪
Each component is independently testable:

```swift
func testChinesePhoneValidation() {
    let rule = CountryPhoneRules.rule(for: "+86")!
    #expect(rule.isValid("13812345678"))
    #expect(!rule.isValid("12345678"))  // Wrong length
}
```

### 5. **Automatic UI Updates** 🔄
- Max length changes when country changes
- Validation updates in real-time
- Button enables/disables automatically

---

## 📱 User Experience Flow

### Example: Switching from China to Singapore

1. **Start State**: User on login screen, country = 🇨🇳 +86
   - Max length: 11 digits
   - Valid prefixes: "1"
   - Format: 138 1234 5678

2. **User taps country code** → Country picker appears

3. **User selects** 🇸🇬 Singapore (+65)

4. **Automatic Updates**:
   - Phone number clears (prevents validation errors)
   - Max length → 8 digits
   - Valid prefixes → ["8", "9"]
   - Format pattern → 9123 4567

5. **User types** "91234567"
   - TextField accepts exactly 8 digits
   - Validation: Starts with "9" ✓, Length 8 ✓
   - Continue button lights up 🟠

6. **User taps Continue**
   - Phone sent as "+6591234567"

---

## 🔧 Implementation Details

### AuthViewModel Integration

```swift
@MainActor
class AuthViewModel: ObservableObject {
    @Published var phoneNumber: String = ""
    @Published var countryCode: String = "+86"
    
    var isPhoneNumberValid: Bool {
        phoneNumber.isValidPhoneNumber(for: countryCode)
    }
    
    var maxPhoneLength: Int {
        CountryPhoneRules.maxLength(for: countryCode)
    }
    
    func sendVerificationCode(withCountryCode code: String) async {
        let fullNumber = "\(code)\(phoneNumber)"
        // Send to Firebase...
    }
}
```

### LoginView Integration

```swift
PhoneNumberTextField(
    phoneNumber: $viewModel.phoneNumber,
    countryCode: $viewModel.countryCode,
    maxLength: viewModel.maxPhoneLength,  // ← Dynamic based on country
    isValid: viewModel.isPhoneNumberValid  // ← Country-specific validation
)
```

### TextField with Auto-Clear

```swift
.onChange(of: countryCode) { oldValue, newValue in
    // Clear phone number when country changes
    phoneNumber = ""
}
```

This prevents the user from seeing validation errors when switching countries.

---

## 🧪 Testing Examples

### Unit Tests (Swift Testing Framework)

```swift
import Testing

@Suite("Phone Validation Tests")
struct PhoneValidationTests {
    
    @Test("China phone validation")
    func testChinaValidation() async throws {
        #expect("13812345678".isValidPhoneNumber(for: "+86"))
        #expect(!"12345678".isValidPhoneNumber(for: "+86"))
        #expect(!"23812345678".isValidPhoneNumber(for: "+86"))  // Wrong prefix
    }
    
    @Test("Singapore phone validation")
    func testSingaporeValidation() async throws {
        #expect("91234567".isValidPhoneNumber(for: "+65"))
        #expect("81234567".isValidPhoneNumber(for: "+65"))
        #expect(!"71234567".isValidPhoneNumber(for: "+65"))  // Invalid prefix
    }
    
    @Test("US phone validation")
    func testUSValidation() async throws {
        #expect("5551234567".isValidPhoneNumber(for: "+1"))
        #expect(!"1234567890".isValidPhoneNumber(for: "+1"))  // Invalid prefix (starts with 1)
    }
    
    @Test("Phone formatting")
    func testFormatting() async throws {
        #expect("13812345678".formattedPhoneNumber(for: "+86") == "138 1234 5678")
        #expect("91234567".formattedPhoneNumber(for: "+65") == "9123 4567")
        #expect("5551234567".formattedPhoneNumber(for: "+1") == "555 123 4567")
    }
    
    @Test("Max length map lookup")
    func testMaxLength() async throws {
        #expect(CountryPhoneRules.maxLength(for: "+86") == 11)
        #expect(CountryPhoneRules.maxLength(for: "+65") == 8)
        #expect(CountryPhoneRules.maxLength(for: "+1") == 10)
    }
}
```

---

## 🌟 Advanced Features

### Fallback Validation

For unknown country codes, there's a fallback:

```swift
func isValidPhoneNumber(for countryCode: String) -> Bool {
    guard let rule = CountryPhoneRules.rule(for: countryCode) else {
        // Fallback: 7-15 digits, all numeric
        let cleaned = self.cleanedPhoneNumber
        return cleaned.count >= 7 && 
               cleaned.count <= 15 && 
               cleaned.allSatisfy { $0.isNumber }
    }
    
    return rule.isValid(self)
}
```

### Number Cleaning

Handles various formats:

```swift
var cleanedPhoneNumber: String {
    return self.replacingOccurrences(of: " ", with: "")
        .replacingOccurrences(of: "-", with: "")
        .replacingOccurrences(of: "(", with: "")
        .replacingOccurrences(of: ")", with: "")
}
```

Input: `"(555) 123-4567"` → Output: `"5551234567"`

---

## 📊 Code Statistics

- **Total Lines**: ~200 (for entire phone validation system)
- **If-Statements in Validation Logic**: 0 ✨
- **Countries Supported**: 9
- **Extensibility**: Add new country in ~5 lines
- **Test Coverage**: Ready for 100%

---

## 🔮 Future Enhancements

### Easy Additions

1. **More Countries**:
```swift
"+33": PhoneValidationRule(
    length: 9,
    validPrefixes: ["6", "7"],
    formatPattern: [1, 2, 2, 2, 2]
)
```

2. **Visual Formatting**:
```swift
TextField("", text: $phoneNumber)
    .onChange(of: phoneNumber) { _, newValue in
        phoneNumber = newValue.formattedPhoneNumber(for: countryCode)
    }
```

3. **Country Auto-Detection**:
```swift
func detectCountry(from phoneNumber: String) -> String? {
    return CountryPhoneRules.rules.first { code, rule in
        phoneNumber.hasPrefix(code)
    }?.key
}
```

---

## 💡 Key Takeaways

✅ **Map-based approach** = No if-statements
✅ **Single source of truth** = `CountryPhoneRules.rules`
✅ **Reactive UI** = Auto-updates based on country selection
✅ **Type-safe** = Compiler-checked validation
✅ **Extensible** = Add countries without touching validation logic
✅ **Testable** = Each component independently testable

---

*"代码应该像地图一样清晰" - Code should be as clear as a map!* 🗺️
