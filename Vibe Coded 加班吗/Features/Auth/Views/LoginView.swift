//
//  LoginView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI
import Combine

/// Login view with phone number input
struct LoginView: View {
    
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        LoginViewContent(authService: authService)
    }
}

/// Internal content view that receives AuthService as a parameter
private struct LoginViewContent: View {
    
    @StateObject private var viewModel: AuthViewModel
    
    init(authService: AuthService) {
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: authService))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Header
                    VStack(spacing: 12) {
                        Text("💼")
                            .font(.system(size: 80))
                        
                        Text(Constants.Strings.loginTitle)
                            .font(.system(size: 32, weight: .bold))
                        
                        Text(Constants.Strings.loginSubtitle)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 40)
                    
                    // Phone number input
                    VStack(spacing: 16) {
                        PhoneNumberTextField(
                            phoneNumber: $viewModel.phoneNumber,
                            countryCode: $viewModel.countryCode,
                            maxLength: viewModel.maxPhoneLength,
                            isValid: viewModel.isPhoneNumberValid
                        )
                        
                        // Continue button
                        Button {
                            Task {
                                // Add country code to phone number before sending
                                await viewModel.sendVerificationCode(withCountryCode: viewModel.countryCode)
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text(Constants.Strings.continueButton)
                                        .font(.system(size: 18, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: Constants.UI.buttonHeight)
                            .background(viewModel.canSendCode ? Constants.Colors.primary : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(Constants.UI.cornerRadius)
                        }
                        .disabled(!viewModel.canSendCode)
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
                .onTapGesture {
                    // Dismiss keyboard when tapping outside
                    hideKeyboard()
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        hideKeyboard()
                    }
                }
            }
            .navigationDestination(isPresented: $viewModel.showOTPView) {
                VerifyOTPView(viewModel: viewModel)
            }
        }
    }
}

/// Phone number text field component
struct PhoneNumberTextField: View {
    
    @Binding var phoneNumber: String
    @Binding var countryCode: String
    let maxLength: Int
    let isValid: Bool
    @FocusState private var isFocused: Bool
    @State private var showCountryPicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                // Country code button
                Button {
                    showCountryPicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(countryCode)
                            .font(.system(size: 18))
                            .foregroundColor(.primary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 16)
                    .padding(.trailing, 8)
                }
                
                Divider()
                    .frame(height: 24)
                    .padding(.horizontal, 8)
                
                // Phone number input
                TextField("", text: $phoneNumber)
                    .placeholder(when: phoneNumber.isEmpty) {
                        Text(Constants.Strings.phoneNumberPlaceholder)
                            .foregroundColor(.gray)
                    }
                    .font(.system(size: 18))
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .onChange(of: phoneNumber) { oldValue, newValue in
                        // Limit to max length for selected country
                        if newValue.count > maxLength {
                            phoneNumber = String(newValue.prefix(maxLength))
                        }
                    }
                    .padding(.leading, 4)
                
                // Clear button
                if !phoneNumber.isEmpty {
                    Button {
                        phoneNumber = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                    .padding(.trailing, 12)
                }
            }
            .frame(height: 56)
            .background(Constants.Colors.cardBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.UI.cornerRadius)
                    .stroke(isFocused ? Constants.Colors.primary : Color.clear, lineWidth: 2)
            )
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryCodePickerView(selectedCode: $countryCode)
        }
        .onChange(of: countryCode) { oldValue, newValue in
            // Clear phone number when country changes to avoid validation issues
            phoneNumber = ""
        }
    }
}

/// Country code picker view
struct CountryCodePickerView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCode: String
    
    let countryCodes = [
        ("🇨🇳", "中国", "+86"),
        ("🇺🇸", "美国", "+1"),
        ("🇬🇧", "英国", "+44"),
        ("🇯🇵", "日本", "+81"),
        ("🇰🇷", "韩国", "+82"),
        ("🇸🇬", "新加坡", "+65"),
        ("🇭🇰", "香港", "+852"),
        ("🇲🇴", "澳门", "+853"),
        ("🇹🇼", "台湾", "+886")
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(countryCodes, id: \.2) { flag, name, code in
                    Button {
                        selectedCode = code
                        dismiss()
                    } label: {
                        HStack {
                            Text(flag)
                                .font(.system(size: 32))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primary)
                                Text(code)
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if selectedCode == code {
                                Image(systemName: "checkmark")
                                    .foregroundColor(Constants.Colors.primary)
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("选择国家/地区")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

// Helper extension for placeholder
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService())
}
