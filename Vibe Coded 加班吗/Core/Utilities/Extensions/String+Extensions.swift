//
//  String+Extensions.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation

/// Phone number validation rules for different countries
struct PhoneValidationRule {
    let length: Int
    let validPrefixes: [String]
    let formatPattern: [Int] // Array of segment lengths for formatting
    
    /// Validate phone number against this rule
    func isValid(_ phoneNumber: String) -> Bool {
        let cleaned = phoneNumber.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
        
        guard cleaned.count == length else { return false }
        guard cleaned.allSatisfy({ $0.isNumber }) else { return false }
        
        return validPrefixes.contains { cleaned.hasPrefix($0) }
    }
    
    /// Format phone number according to pattern
    func format(_ phoneNumber: String) -> String {
        let cleaned = phoneNumber.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
        
        guard cleaned.count == length else { return phoneNumber }
        
        var result = ""
        var currentIndex = cleaned.startIndex
        
        for (index, segmentLength) in formatPattern.enumerated() {
            let endIndex = cleaned.index(currentIndex, offsetBy: segmentLength, limitedBy: cleaned.endIndex) ?? cleaned.endIndex
            result += String(cleaned[currentIndex..<endIndex])
            
            // Add space between segments (except last one)
            if index < formatPattern.count - 1 && endIndex < cleaned.endIndex {
                result += " "
            }
            
            currentIndex = endIndex
        }
        
        return result
    }
}

/// Country phone validation rules mapped by country code
struct CountryPhoneRules {
    static let rules: [String: PhoneValidationRule] = [
        "+86": PhoneValidationRule(
            length: 11,
            validPrefixes: ["1"], // Chinese mobile numbers start with 1
            formatPattern: [3, 4, 4] // 138 1234 5678
        ),
        "+1": PhoneValidationRule(
            length: 10,
            validPrefixes: ["2", "3", "4", "5", "6", "7", "8", "9"], // US/Canada area codes
            formatPattern: [3, 3, 4] // 555 123 4567
        ),
        "+44": PhoneValidationRule(
            length: 10,
            validPrefixes: ["7"], // UK mobile numbers start with 7
            formatPattern: [4, 3, 3] // 7700 900 123
        ),
        "+81": PhoneValidationRule(
            length: 10,
            validPrefixes: ["0"], // Japanese mobile numbers start with 0
            formatPattern: [3, 4, 3] // 090 1234 567
        ),
        "+82": PhoneValidationRule(
            length: 10,
            validPrefixes: ["1"], // Korean mobile numbers start with 1
            formatPattern: [3, 4, 3] // 010 1234 5678
        ),
        "+65": PhoneValidationRule(
            length: 8,
            validPrefixes: ["8", "9"], // Singapore mobile numbers start with 8 or 9
            formatPattern: [4, 4] // 9123 4567
        ),
        "+852": PhoneValidationRule(
            length: 8,
            validPrefixes: ["5", "6", "7", "9"], // Hong Kong mobile numbers
            formatPattern: [4, 4] // 9123 4567
        ),
        "+853": PhoneValidationRule(
            length: 8,
            validPrefixes: ["6"], // Macau mobile numbers start with 6
            formatPattern: [4, 4] // 6123 4567
        ),
        "+886": PhoneValidationRule(
            length: 9,
            validPrefixes: ["9"], // Taiwan mobile numbers start with 9
            formatPattern: [3, 3, 3] // 912 345 678
        )
    ]
    
    /// Get validation rule for country code
    static func rule(for countryCode: String) -> PhoneValidationRule? {
        return rules[countryCode]
    }
    
    /// Get max length for country code
    static func maxLength(for countryCode: String) -> Int {
        return rules[countryCode]?.length ?? 15 // Default to 15 if not found
    }
}

extension String {
    
    /// Check if string is a valid phone number for the given country code
    func isValidPhoneNumber(for countryCode: String) -> Bool {
        guard let rule = CountryPhoneRules.rule(for: countryCode) else {
            // Fallback validation for unknown country codes
            let cleaned = self.replacingOccurrences(of: " ", with: "")
                .replacingOccurrences(of: "-", with: "")
            return cleaned.count >= 7 && cleaned.count <= 15 && cleaned.allSatisfy { $0.isNumber }
        }
        
        return rule.isValid(self)
    }
    
    /// Check if string is a valid phone number (legacy - assumes China +86)
    var isValidPhoneNumber: Bool {
        return isValidPhoneNumber(for: "+86")
    }
    
    /// Format phone number for display based on country code
    func formattedPhoneNumber(for countryCode: String) -> String {
        guard let rule = CountryPhoneRules.rule(for: countryCode) else {
            return self // Return unformatted if rule not found
        }
        
        return rule.format(self)
    }
    
    /// Format phone number for display (legacy - assumes China +86)
    var formattedPhoneNumber: String {
        return formattedPhoneNumber(for: "+86")
    }
    
    /// Get cleaned phone number (digits only)
    var cleanedPhoneNumber: String {
        return self.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
    }
    
    /// Trim whitespace and newlines
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Check if string is empty or only whitespace
    var isBlank: Bool {
        return self.trimmed.isEmpty
    }
}
