import SwiftUI

struct BadgesView: View {
    @ObservedObject var vm: StreakViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Progress banner
                    progressBanner
                    
                    // Earned badges
                    if !earnedBadges.isEmpty {
                        badgeSection(title: "Earned", badges: earnedBadges)
                    }
                    
                    // Locked badges
                    if !lockedBadges.isEmpty {
                        badgeSection(title: "Locked", badges: lockedBadges)
                    }
                    
                    // Milestones section
                    milestonesSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .navigationTitle("Badges & Milestones")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Helpers
    private var earnedBadges: [Badge] { vm.badges.filter { $0.isEarned } }
    private var lockedBadges: [Badge] { vm.badges.filter { !$0.isEarned } }
    
    // MARK: - Progress Banner
    private var progressBanner: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Badge Progress")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(earnedBadges.count) / \(vm.badges.count)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
            }
            
            // Progress bar
            let pct = vm.badges.isEmpty ? 0.0 : Double(earnedBadges.count) / Double(vm.badges.count)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.25))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white)
                        .frame(width: geo.size.width * pct, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Theme.primary, Theme.primaryDark],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Theme.primary.opacity(0.3), radius: 8, x: 0, y: 3)
    }
    
    // MARK: - Badge Section
    private func badgeSection(title: String, badges: [Badge]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                ForEach(badges) { badge in
                    badgeCard(badge)
                }
            }
        }
    }
    
    private func badgeCard(_ badge: Badge) -> some View {
        let color = badge.isEarned ? Color(hex: badge.color) : Theme.textSecondary
        
        return VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(badge.isEarned ? color.opacity(0.15) : Theme.divider)
                    .frame(width: 56, height: 56)
                
                Image(systemName: badge.icon)
                    .font(.system(size: 24))
                    .foregroundColor(badge.isEarned ? color : Theme.textSecondary.opacity(0.4))
                
                // Lock overlay for locked badges
                if !badge.isEarned {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Theme.textSecondary.opacity(0.5))
                                .padding(3)
                                .background(Theme.cardBg)
                                .clipShape(Circle())
                        }
                    }
                    .frame(width: 56, height: 56)
                }
            }
            
            Text(badge.title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(badge.isEarned ? Theme.textPrimary : Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            Text(badge.description)
                .font(.system(size: 9))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .background(Theme.cardBg)
        .cornerRadius(14)
        .shadow(color: Theme.cardShadow, radius: 5, x: 0, y: 2)
        .opacity(badge.isEarned ? 1.0 : 0.7)
    }
    
    // MARK: - Milestones Section
    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Milestones")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            ForEach(vm.milestones) { milestone in
                milestoneRow(milestone)
            }
        }
    }
    
    private func milestoneRow(_ m: Milestone) -> some View {
        let color = m.isAchieved ? Color(hex: m.celebrationColor) : Theme.textSecondary
        
        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(m.isAchieved ? color.opacity(0.15) : Theme.divider)
                    .frame(width: 44, height: 44)
                Image(systemName: m.icon)
                    .font(.system(size: 20))
                    .foregroundColor(m.isAchieved ? color : Theme.textSecondary.opacity(0.45))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(m.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(m.isAchieved ? Theme.textPrimary : Theme.textSecondary)
                Text("\(m.id)-day streak")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            if m.isAchieved {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(color)
            } else {
                // Progress indicator
                let pct = min(1.0, Double(vm.currentStreak) / Double(m.id))
                ZStack {
                    Circle()
                        .stroke(Theme.divider, lineWidth: 3)
                        .frame(width: 28, height: 28)
                    Circle()
                        .trim(from: 0, to: pct)
                        .stroke(Theme.primary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 28, height: 28)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(pct * 100))%")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(Theme.primary)
                }
            }
        }
        .padding(14)
        .background(Theme.cardBg)
        .cornerRadius(14)
        .shadow(color: Theme.cardShadow, radius: 5, x: 0, y: 2)
    }
}

#Preview {
    BadgesView(vm: StreakViewModel())
}
