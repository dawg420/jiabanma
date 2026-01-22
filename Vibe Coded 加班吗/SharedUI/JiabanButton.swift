//
//  JiabanButton.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// The main check-in button with animations
struct JiabanButton: View {
    
    let isCheckedIn: Bool
    let canCheckIn: Bool
    let onTap: () -> Void
    
    @State private var isPulsing = false
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Button(action: handleTap) {
            ZStack {
                // Pulsing ring (only when not checked in)
                if !isCheckedIn && canCheckIn {
                    Circle()
                        .stroke(Constants.Colors.primary.opacity(0.3), lineWidth: 4)
                        .frame(width: Constants.UI.jiabanButtonSize + 20, height: Constants.UI.jiabanButtonSize + 20)
                        .scaleEffect(isPulsing ? 1.2 : 1.0)
                        .opacity(isPulsing ? 0 : 1)
                }
                
                // Main button circle
                Circle()
                    .fill(buttonGradient)
                    .frame(width: Constants.UI.jiabanButtonSize, height: Constants.UI.jiabanButtonSize)
                    .shadow(color: shadowColor, radius: 20, x: 0, y: 10)
                
                // Icon and text
                VStack(spacing: 8) {
                    Text(buttonEmoji)
                        .font(.system(size: 50))
                    
                    Text(buttonText)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .scaleEffect(scale)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!canCheckIn || isCheckedIn)
        .onAppear {
            if !isCheckedIn && canCheckIn {
                startPulsing()
            }
        }
        .onChange(of: isCheckedIn) { oldValue, newValue in
            if !newValue && canCheckIn {
                startPulsing()
            } else {
                isPulsing = false
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var buttonGradient: LinearGradient {
        if isCheckedIn {
            // Green gradient for checked in
            return LinearGradient(
                colors: [Color.green.opacity(0.7), Color.green.opacity(0.5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else if !canCheckIn {
            // Gray gradient for disabled
            return LinearGradient(
                colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            // Primary orange gradient for active
            return LinearGradient(
                colors: [Constants.Colors.primary, Constants.Colors.accent],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var buttonEmoji: String {
        if isCheckedIn {
            return "✅"
        } else {
            return "💼"
        }
    }
    
    private var buttonText: String {
        if isCheckedIn {
            return "已打卡"
        } else if !canCheckIn {
            return "未到时间"
        } else {
            return "加班打卡"
        }
    }
    
    private var shadowColor: Color {
        if isCheckedIn {
            return Color.green.opacity(0.4)
        } else if !canCheckIn {
            return Color.clear
        } else {
            return Constants.Colors.primary.opacity(0.4)
        }
    }
    
    // MARK: - Actions
    
    private func handleTap() {
        // Haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.impactOccurred()
        
        // Scale animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            scale = 0.9
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
            }
        }
        
        onTap()
    }
    
    private func startPulsing() {
        withAnimation(
            .easeInOut(duration: Constants.UI.pulseAnimationDuration)
            .repeatForever(autoreverses: false)
        ) {
            isPulsing = true
        }
    }
}

/// Custom button style for scale effect
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 40) {
        // Active state
        JiabanButton(isCheckedIn: false, canCheckIn: true) {
            print("Check in tapped")
        }
        
        // Checked in state
        JiabanButton(isCheckedIn: true, canCheckIn: true) {
            print("Already checked in")
        }
        
        // Disabled state
        JiabanButton(isCheckedIn: false, canCheckIn: false) {
            print("Cannot check in")
        }
    }
    .padding()
    .background(Constants.Colors.backgroundLight)
}
