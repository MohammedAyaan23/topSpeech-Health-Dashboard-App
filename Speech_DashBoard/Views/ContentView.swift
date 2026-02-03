import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = StreakViewModel()
    
    var body: some View {
        TabView {
            DashboardView(vm: viewModel)
                .tabItem {
                    Label("Dashboard", systemImage: "flame")
                }
            
            CalendarView(vm: viewModel)
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
            
            BadgesView(vm: viewModel)
                .tabItem {
                    Label("Badges", systemImage: "medal.fill")
                }
            
            SettingsView(vm: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(Theme.primary)
        // MARK: - Celebration Overlay
        .overlay(alignment: .center) {
            if viewModel.showCelebration, let milestone = viewModel.celebrationMilestone {
                CelebrationOverlay(milestone: milestone) {
                    viewModel.showCelebration = false
                    viewModel.celebrationMilestone = nil
                }
            }
        }
        // MARK: - New-Badge Overlay
        .overlay(alignment: .center) {
            if viewModel.showNewBadge, let badge = viewModel.newlyEarnedBadge {
                BadgeEarnedOverlay(badge: badge) {
                    viewModel.showNewBadge = false
                    viewModel.newlyEarnedBadge = nil
                }
            }
        }
        // MARK: - Practice Modal
        .sheet(isPresented: $viewModel.showPracticeModal) {
            PracticeSessionView(vm: viewModel)
        }
    }
}

#Preview {
    ContentView()
}
