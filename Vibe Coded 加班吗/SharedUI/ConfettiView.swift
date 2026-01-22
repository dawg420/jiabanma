//
//  ConfettiView.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 22/1/26.
//

import SwiftUI

/// Confetti animation view for celebrating check-in success
struct ConfettiView: View {
    
    let isActive: Bool
    
    @State private var confettiParticles: [ConfettiParticle] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confettiParticles) { particle in
                    ConfettiShape(color: particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .rotationEffect(.degrees(particle.rotation))
                        .opacity(particle.opacity)
                }
            }
            .ignoresSafeArea()
            .onAppear {
                // Trigger confetti on appear if already active
                if isActive {
                    createConfetti(width: geometry.size.width, height: geometry.size.height)
                }
            }
            .onChange(of: isActive) { oldValue, newValue in
                if newValue {
                    createConfetti(width: geometry.size.width, height: geometry.size.height)
                }
            }
        }
    }
    
    private func createConfetti(width: CGFloat, height: CGFloat) {
        confettiParticles.removeAll()
        
        // Create 50 confetti particles
        for i in 0..<50 {
            let particle = ConfettiParticle(
                id: i,
                screenWidth: width,
                screenHeight: height
            )
            confettiParticles.append(particle)
            
            // Animate particle
            animateParticle(index: i)
        }
        
        // Remove all particles after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            confettiParticles.removeAll()
        }
    }
    
    private func animateParticle(index: Int) {
        let duration = Double.random(in: 1.5...2.5)
        let delay = Double.random(in: 0...0.3)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard index < confettiParticles.count else { return }
            
            withAnimation(.easeOut(duration: duration)) {
                confettiParticles[index].position.y += CGFloat.random(in: 500...700)
                confettiParticles[index].position.x += CGFloat.random(in: -100...100)
                confettiParticles[index].rotation += Double.random(in: 360...720)
                confettiParticles[index].opacity = 0
            }
        }
    }
}

/// Individual confetti particle data
struct ConfettiParticle: Identifiable {
    let id: Int
    var position: CGPoint
    var size: CGFloat
    var color: Color
    var rotation: Double
    var opacity: Double
    
    init(id: Int, screenWidth: CGFloat, screenHeight: CGFloat) {
        self.id = id
        self.position = CGPoint(
            x: CGFloat.random(in: 0...screenWidth),
            y: -50
        )
        self.size = CGFloat.random(in: 8...16)
        self.color = [
            Constants.Colors.primary,
            Constants.Colors.accent,
            Color.red,
            Color.blue,
            Color.green,
            Color.purple,
            Color.pink
        ].randomElement() ?? Constants.Colors.primary
        self.rotation = Double.random(in: 0...360)
        self.opacity = 1.0
    }
}

/// Confetti shape (circle or rectangle)
struct ConfettiShape: View {
    let color: Color
    let isCircle = Bool.random()
    
    var body: some View {
        if isCircle {
            Circle()
                .fill(color)
        } else {
            Rectangle()
                .fill(color)
        }
    }
}

// MARK: - Preview

#Preview {
    struct ConfettiPreview: View {
        @State private var showConfetti = false
        
        var body: some View {
            ZStack {
                Constants.Colors.backgroundLight
                    .ignoresSafeArea()
                
                Button("Show Confetti") {
                    showConfetti = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        showConfetti = false
                    }
                }
                
                ConfettiView(isActive: showConfetti)
            }
        }
    }
    
    return ConfettiPreview()
}
