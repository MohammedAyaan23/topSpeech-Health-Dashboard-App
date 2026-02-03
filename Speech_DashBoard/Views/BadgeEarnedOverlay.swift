import SwiftUI

/// A lightweight overlay that pops up when a new badge is earned.
struct BadgeEarnedOverlay: View {
    let badge: Badge
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0.6
    
    var body: some View {
        ZStack {
            // Semi-transparent backdrop
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            // Card
            VStack(spacing: 20) {
                // Badge icon
                let color = Color(hex: badge.color)
                ZStack {
                    Circle()
                        .fill(color.opacity(0.18))
                        .frame(width: 90, height: 90)
                        .shadow(color: color.opacity(0.3), radius: 14, x: 0, y: 4)
                    
                    Image(systemName: badge.icon)
                        .font(.system(size: 38))
                        .foregroundColor(color)
                }
                
                Text("New Badge Unlocked!")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
                    .textCase(.uppercase)
                    .tracking(1.5)
                
                Text(badge.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text(badge.description)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                
                Button("Awesome!") { onDismiss() }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 10)
                    .background(color)
                    .cornerRadius(22)
                    .shadow(color: color.opacity(0.35), radius: 6, x: 0, y: 3)
            }
            .padding(36)
            .background(Theme.cardBg)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 8)
            .padding(.horizontal, 40)
            .scaleEffect(scale)
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    scale = 1.0
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    BadgeEarnedOverlay(
        badge: Badge(id: "first_practice", title: "First Practice", description: "Complete your very first practice session",
                     icon: "play.circle.fill", color: "#4CAF50", isEarned: true),
        onDismiss: {}
    )
}
