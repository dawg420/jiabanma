//
//  VerifyOTPView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// OTP verification view
struct VerifyOTPView: View {
    
    @ObservedObject var viewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @FocusState private var isFocused: Bool
    @State private var previousLoadingState = false
    
    var body: some View {
        ZStack {
            // Background
            Constants.Colors.backgroundLight
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Header
                VStack(spacing: 12) {
                    Text("📱")
                        .font(.system(size: 60))
                    
                    Text(Constants.Strings.verifyOTPTitle)
                        .font(.system(size: 28, weight: .bold))
                    
                    Text(Constants.Strings.verifyOTPSubtitle)
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    // Phone number display
                    Text(viewModel.phoneNumber.formattedPhoneNumber)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Constants.Colors.primary)
                        .padding(.top, 8)
                }
                .padding(.bottom, 40)
                
                // OTP input
                VStack(spacing: 16) {
                    OTPTextField(otpCode: $viewModel.otpCode)
                        .focused($isFocused)
                    
                    // Verify button
                    Button {
                        Task {
                            await viewModel.verifyCode()
                        }
                    } label: {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(Constants.Strings.verifyButton)
                                    .font(.system(size: 18, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.UI.buttonHeight)
                        .background(viewModel.canVerifyCode ? Constants.Colors.primary : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(Constants.UI.cornerRadius)
                    }
                    .disabled(!viewModel.canVerifyCode)
                    
                    // Resend code button
                    Button {
                        Task {
                            await viewModel.sendVerificationCode()
                        }
                    } label: {
                        Text(Constants.Strings.resendCode)
                            .font(.system(size: 16))
                            .foregroundColor(Constants.Colors.primary)
                    }
                    .disabled(viewModel.isLoading)
                    .padding(.top, 8)
                }
                .padding(.horizontal, Constants.UI.padding)
                
                // Error message
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .padding(.horizontal, Constants.UI.padding)
                }
                
                Spacer()
                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    viewModel.resetToPhoneInput()
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("返回")
                    }
                    .foregroundColor(Constants.Colors.primary)
                }
            }
        }
        .onAppear {
            isFocused = true
        }
        .onChange(of: viewModel.isLoading) { oldValue, newValue in
            // Dismiss keyboard when verification completes successfully
            if previousLoadingState && !newValue && viewModel.errorMessage == nil {
                isFocused = false
            }
            previousLoadingState = newValue
        }
        .onTapGesture {
            // Dismiss keyboard when tapping outside
            isFocused = false
        }
    }
}

/// OTP text field component with 6 boxes
struct OTPTextField: View {
    
    @Binding var otpCode: String
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack {
            // Hidden text field for input
            TextField("", text: $otpCode)
                .keyboardType(.numberPad)
                .focused($isFocused)
                .opacity(0)
                .onChange(of: otpCode) { oldValue, newValue in
                    // Limit to 6 digits
                    if newValue.count > 6 {
                        otpCode = String(newValue.prefix(6))
                    }
                    // Only allow numbers
                    otpCode = otpCode.filter { $0.isNumber }
                }
            
            // Visual OTP boxes
            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    OTPBox(
                        character: characterAt(index: index),
                        isFocused: isFocused && index == otpCode.count
                    )
                }
            }
            .onTapGesture {
                isFocused = true
            }
        }
    }
    
    private func characterAt(index: Int) -> String? {
        guard index < otpCode.count else { return nil }
        let stringIndex = otpCode.index(otpCode.startIndex, offsetBy: index)
        return String(otpCode[stringIndex])
    }
}

/// Individual OTP box
struct OTPBox: View {
    
    let character: String?
    let isFocused: Bool
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isFocused ? Constants.Colors.primary : Color.gray.opacity(0.3),
                    lineWidth: isFocused ? 2 : 1
                )
                .frame(width: 48, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Constants.Colors.cardBackground)
                )
            
            if let character = character {
                Text(character)
                    .font(.system(size: 24, weight: .semibold))
            } else if isFocused {
                // Blinking cursor
                Rectangle()
                    .fill(Constants.Colors.primary)
                    .frame(width: 2, height: 24)
                    .opacity(isFocused ? 1 : 0)
            }
        }
    }
}

#Preview {
    NavigationStack {
        VerifyOTPView(viewModel: AuthViewModel(authService: AuthService()))
    }
}
