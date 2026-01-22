//
//  AuthViewModel.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import Foundation
import Combine

/// ViewModel for authentication flow
@MainActor
class AuthViewModel: ObservableObject {
    
    @Published var phoneNumber: String = ""
    @Published var otpCode: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var verificationID: String?
    @Published var showOTPView: Bool = false
    @Published var countryCode: String = "+86" // Track country code for validation
    
    private let authService: AuthServiceProtocol
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    // MARK: - Computed Properties
    
    var isPhoneNumberValid: Bool {
        phoneNumber.isValidPhoneNumber(for: countryCode)
    }
    
    var isOTPValid: Bool {
        otpCode.count == 6 && otpCode.allSatisfy { $0.isNumber }
    }
    
    var canSendCode: Bool {
        isPhoneNumberValid && !isLoading
    }
    
    var canVerifyCode: Bool {
        isOTPValid && !isLoading
    }
    
    var maxPhoneLength: Int {
        CountryPhoneRules.maxLength(for: countryCode)
    }
    
    // MARK: - Actions
    
    /// Send verification code to phone number
    func sendVerificationCode(withCountryCode countryCode: String = "+86") async {
        guard canSendCode else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Format phone number with country code
            let fullPhoneNumber = phoneNumber.hasPrefix("+") ? phoneNumber : "\(countryCode)\(phoneNumber)"
            let verificationID = try await authService.sendVerificationCode(phoneNumber: fullPhoneNumber)
            self.verificationID = verificationID
            self.showOTPView = true
            print("✅ Verification code sent successfully")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error sending verification code: \(error)")
        }
        
        isLoading = false
    }
    
    /// Verify OTP code and sign in
    func verifyCode() async {
        guard canVerifyCode, let verificationID = verificationID else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.verifyCode(verificationID: verificationID, code: otpCode)
            print("✅ User signed in successfully: \(user.displayName)")
            // Auth state will automatically update, triggering UI change
        } catch {
            errorMessage = Constants.Strings.invalidOTP
            print("❌ Error verifying code: \(error)")
        }
        
        isLoading = false
    }
    
    /// Clear error message
    func clearError() {
        errorMessage = nil
    }
    
    /// Reset to phone input
    func resetToPhoneInput() {
        showOTPView = false
        otpCode = ""
        verificationID = nil
        errorMessage = nil
    }
}
