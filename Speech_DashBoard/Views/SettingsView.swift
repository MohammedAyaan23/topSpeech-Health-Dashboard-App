import SwiftUI

struct SettingsView: View {
    @ObservedObject var vm: StreakViewModel
    
    /// Derived time as a Date so we can bind it to a DatePicker.
    @State private var notificationTime: Date = {
        var comps = DateComponents()
        comps.hour   = 9
        comps.minute = 0
        return DateUtils.calendar.date(from: comps) ?? Date()
    }()
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    // Notification card
                    notificationCard
                    
                    // App info card
                    appInfoCard
                    
                    // Reset card
                    resetCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                // Sync the time picker with persisted values
                var comps = DateComponents()
                comps.hour   = vm.notificationHour
                comps.minute = vm.notificationMinute
                if let date = DateUtils.calendar.date(from: comps) {
                    notificationTime = date
                }
            }
        }
    }
    
    // MARK: - Notification Card
    private var notificationCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Theme.primary.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.primary)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Reminders")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                    Text("Stay on track with a daily push notification")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .padding(.bottom, 16)
            
            Divider()
            
            // Toggle
            HStack {
                Text("Enable Reminders")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textPrimary)
                Spacer()
                Toggle("", isOn: Binding(
                    get: { vm.notificationsEnabled },
                    set: { _ in vm.toggleNotifications() }
                ))
                .tint(Theme.primary)
            }
            .padding(.vertical, 12)
            
            // Time picker – only visible when enabled
            if vm.notificationsEnabled {
                Divider()
                HStack {
                    Text("Reminder Time")
                        .font(.system(size: 15))
                        .foregroundColor(Theme.textPrimary)
                    Spacer()
                    DatePicker(
                        "",
                        selection: $notificationTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.compact)
                    .onChange(of: notificationTime) { _, newValue in
                        let h = DateUtils.calendar.component(.hour,   from: newValue)
                        let m = DateUtils.calendar.component(.minute, from: newValue)
                        vm.updateNotificationTime(hour: h, minute: m)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    // MARK: - App Info Card
    private var appInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            infoRow(label: "App Name",   value: "TopSpeech Streak Tracker")
            Divider()
            infoRow(label: "Version",    value: "1.0.0")
            Divider()
            infoRow(label: "Built with", value: "Swift · SwiftUI · MVVM")
            Divider()
            infoRow(label: "Storage",    value: "Local (UserDefaults)")
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
    
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Theme.textPrimary)
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Reset Card
    private var resetCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("⚠️  Danger Zone")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.danger)
            
            Text("Resetting will permanently delete all streaks, badges, and practice history.")
                .font(.system(size: 13))
                .foregroundColor(Theme.textSecondary)
            
            Button {
                vm.resetAllData()
            } label: {
                Text("Reset All Data")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.danger)
                    .cornerRadius(12)
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(Theme.cardBg)
        .cornerRadius(16)
        .shadow(color: Theme.cardShadow, radius: 6, x: 0, y: 2)
    }
}

#Preview {
    SettingsView(vm: StreakViewModel())
}
