import SwiftUI

/// Full-screen overlay that plays a confetti animation when a milestone is hit.
struct CelebrationOverlay: View {
    let milestone: Milestone
    let onDismiss: () -> Void
    
    private static let particleCount = 60

    @State private var particles: [ConfettiParticle] = (0..<particleCount).map { _ in
        ConfettiParticle(
            id: UUID(),
            x: Double.random(in: 0...1),
            delay: Double.random(in: 0...0.6),
            color: ConfettiParticle.randomColor(),
            rotation: Double.random(in: 0...360),
            size: CGFloat.random(in: 6...14)
        )
    }
    
    var body: some View {
        ZStack {
            // Blurred background
            Color.black.opacity(0.45)
                .ignoresSafeArea()
            
            // Confetti particles
            ForEach(particles) { p in
                confettiView(p)
            }
            
            // Modal card
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: milestone.celebrationColor), Color(hex: milestone.celebrationColor).opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 110, height: 110)
                        .shadow(color: Color(hex: milestone.celebrationColor).opacity(0.5), radius: 20, x: 0, y: 8)
                    
                    Image(systemName: milestone.icon)
                        .font(.system(size: 48))
                        .foregroundColor(.white)
                }
                
                Text("🎉 Milestone Reached!")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
                
                Text(milestone.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("\(milestone.id)-day streak achieved!")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textSecondary)
                
                Button("Continue") {
                    onDismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 40)
                .padding(.vertical, 12)
                .background(Color(hex: milestone.celebrationColor))
                .cornerRadius(24)
                .shadow(color: Color(hex: milestone.celebrationColor).opacity(0.4), radius: 8, x: 0, y: 3)
            }
            .padding(36)
            .background(Theme.cardBg)
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 32)
            .zIndex(1)
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Particle rendering
    private func confettiView(_ p: ConfettiParticle) -> some View {
        GeometryReader { geo in
            Circle()
                .fill(p.color)
                .frame(width: p.size, height: p.size)
                .position(x: geo.size.width * p.x, y: -20)
                .rotationEffect(.degrees(p.rotation))
                .modifier(ConfettiFall(delay: p.delay, height: geo.size.height + 40))
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

// MARK: - Confetti data
struct ConfettiParticle: Identifiable {
    let id: UUID
    let x: Double       // 0…1 horizontal position
    let delay: Double   // seconds before fall starts
    let color: Color
    let rotation: Double
    let size: CGFloat
    
    static func randomColor() -> Color {
        let colors: [Color] = [
            Color(hex: "#FF6B6B"),
            Color(hex: "#4ECDC4"),
            Color(hex: "#FFD93D"),
            Color(hex: "#6C5CE7"),
            Color(hex: "#FF9FF3"),
            Color(hex: "#54A0FF"),
            Color(hex: "#5F27CD"),
            Color(hex: "#F368E0")
        ]
        return colors.randomElement()!
    }
}

// MARK: - Falling animation modifier
struct ConfettiFall: ViewModifier {
    let delay: Double
    let height: CGFloat
    
    @State private var fallen = false
    
    func body(content: Content) -> some View {
        content
            .offset(y: fallen ? height : 0)
            .opacity(fallen ? 0 : 1)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(.easeIn(duration: 1.2)) {
                        fallen = true
                    }
                }
            }
    }
}

#Preview {
    CelebrationOverlay(
        milestone: Milestone(id: 7, title: "One Week Wonder", icon: "star.fill", celebrationColor: "#FF9800", isAchieved: true),
        onDismiss: {}
    )
}
