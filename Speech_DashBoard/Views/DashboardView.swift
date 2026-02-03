import SwiftUI

struct DashboardView: View {
    @ObservedObject var vm: StreakViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Streak hero
                    streakHero
                    
                    // Stats row
                    statsRow
                    
                    // Weekly heatmap
                    weeklyHeatmap
                    
                    // Streak freeze card
                    freezeCard
                    
                    // CTA – practice today
                    practiceButton
                    
                    // Quick stats
                    quickStatsCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .navigationTitle("TopSpeech")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack {
            Spacer()
            Text(greetingText())
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
    }
    
    private func greetingText() -> String {
        let hour = DateUtils.calendar.component(.hour, from: Date())
        if hour < 12       { return "Good morning 🌅" }
        else if hour < 17  { return "Good afternoon ☀️" }
        else               { return "Good evening 🌙" }
    }
    
    // MARK: - Streak Hero
    private var streakHero: some View {
        VStack(spacing: 8) {
            // Fire icon stack
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Theme.streakFire, Theme.accentWarm],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: Theme.streakFire.opacity(0.4), radius: 16, x: 0, y: 6)
                
                VStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                    Text("\(vm.currentStreak)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            Text("Day Streak")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(title: "Longest", value: "\(vm.longestStreak)", icon: "trophy.fill", color: Theme.streakGold)
            statCard(title: "Total Days", value: "\(vm.totalDays)", icon: "checkmark.circle.fill", color: Theme.success)
            statCard(title: "Avg Streak", value: String(format: "%.1f", vm.averageStreakLength), icon: "chart.line.uptrend.xyaxis", color: Theme.primary)
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Weekly Heatmap
    private var weeklyHeatmap: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            let weekDates = DateUtils.currentWeekDates()   // Mon … Sun
            let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            
            HStack(spacing: 8) {
                ForEach(0..<7) { i in
                    let date  = weekDates[i]
                    let key   = DateUtils.dayKey(for: date)
                    let done  = vm.practiceDays[key, default: false]
                    let isToday = DateUtils.isToday(date)
                    
                    VStack(spacing: 6) {
                        Text(dayLabels[i])
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(isToday ? Theme.primary : Theme.textSecondary)
                        
                        Circle()
                            .fill(done ? Theme.success : Theme.divider)
                            .frame(width: 36, height: 36)
                            .overlay {
                                if done {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .overlay {
                                if isToday && !done {
                                    Circle()
                                        .stroke(Theme.primary, lineWidth: 2.5)
                                }
                            }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Freeze Card
    private var freezeCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Theme.freezeBlue.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: "snowflake")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.freezeBlue)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Streak Freezes")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                Text("Earn 1 freeze every 7 days · max 2")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            // Badge count
            ZStack {
                Circle()
                    .fill(Theme.freezeBlue)
                    .frame(width: 34, height: 34)
                Text("\(vm.availableFreezes)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Use button
            Button {
                vm.useFreeze()
            } label: {
                Text("Use")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(vm.availableFreezes > 0 ? .white : Theme.textSecondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(vm.availableFreezes > 0 ? Theme.freezeBlue : Theme.divider)
                    .cornerRadius(20)
            }
            .disabled(vm.availableFreezes == 0)
        }
        .padding(16)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Practice CTA
    private var practiceButton: some View {
        Button {
            if !vm.practicedToday {
                vm.showPracticeModal = true
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: vm.practicedToday ? "checkmark.circle.fill" : "play.circle.fill")
                    .font(.system(size: 22))
                Text(vm.practicedToday ? "Practice Complete!" : "Start Today's Practice")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: vm.practicedToday
                        ? [Theme.success, Color(hex: "#43A047")]
                        : [Theme.primary, Theme.primaryDark],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(18)
            .shadow(
                color: (vm.practicedToday ? Theme.success : Theme.primary).opacity(0.35),
                radius: 10, x: 0, y: 4
            )
        }
        .disabled(vm.practicedToday)
    }
    
    // MARK: - Quick Stats Card
    private var quickStatsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Insights")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            
            insightRow(icon: "calendar.badge.checkmark",
                       label: "Best practice day",
                       value: vm.bestPracticeDay,
                       color: Theme.primary)
            
            Divider().padding(.horizontal, -4)
            
            insightRow(icon: "chart.line.uptrend.xyaxis",
                       label: "Average streak length",
                       value: String(format: "%.1f days", vm.averageStreakLength),
                       color: Theme.accentWarm)
            
            Divider().padding(.horizontal, -4)
            
            insightRow(icon: "trophy.fill",
                       label: "Longest streak",
                       value: "\(vm.longestStreak) days",
                       color: Theme.streakGold)
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    private func insightRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 28)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
        }
    }
}

#Preview {
    DashboardView(vm: StreakViewModel())
}
