import SwiftUI

/// A simulated speech-therapy practice session.
/// The user taps through three short exercises and then the session is marked complete.
struct PracticeSessionView: View {
    @ObservedObject var vm: StreakViewModel
    @Environment(\.dismiss) private var dismiss
    
    // The three mock exercises
    private static let exercises: [MockExercise] = [
        MockExercise(
            step: 1,
            title: "Breathing",
            instruction: "Take a deep breath in through your nose for 4 seconds, then exhale slowly through your mouth for 6 seconds.",
            icon: "lungs.fill",
            color: "#4A90D9"
        ),
        MockExercise(
            step: 2,
            title: "Articulation",
            instruction: "Repeat the following phrase clearly:\n\n\"She sells sea shells by the sea shore.\"",
            icon: "waveform.path",
            color: "#FF9F45"
        ),
        MockExercise(
            step: 3,
            title: "Sentence Flow",
            instruction: "Say this sentence smoothly with natural intonation:\n\n\"The quick brown fox jumps over the lazy dog.\"",
            icon: "bubble.left.and.bubble.right.fill",
            color: "#9C27B0"
        )
    ]
    
    @State private var currentStep: Int = 0   // 0-based index into exercises
    @State private var completed:   Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar at top
                progressBar
                
                if completed {
                    completionView
                } else {
                    exerciseView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Practice Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 15))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
    
    // MARK: - Progress bar
    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Theme.divider)
                    .frame(height: 4)
                Rectangle()
                    .fill(Theme.primary)
                    .frame(width: geo.size.width * progressFraction, height: 4)
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
        .frame(height: 4)
    }
    
    private var progressFraction: Double {
        Double(currentStep) / Double(PracticeSessionView.exercises.count)
    }
    
    // MARK: - Exercise card
    private var exerciseView: some View {
        let ex = PracticeSessionView.exercises[currentStep]
        
        return VStack(spacing: 32) {
            Spacer()
            
            // Step indicator
            HStack(spacing: 6) {
                ForEach(0..<PracticeSessionView.exercises.count, id: \.self) { i in
                    Capsule()
                        .fill(i <= currentStep ? Theme.primary : Theme.divider)
                        .frame(width: i == currentStep ? 24 : 8, height: 8)
                        .animation(.easeInOut(duration: 0.25), value: currentStep)
                }
            }
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color(hex: ex.color).opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: ex.icon)
                    .font(.system(size: 42))
                    .foregroundColor(Color(hex: ex.color))
            }
            
            // Title
            Text("Exercise \(ex.step): \(ex.title)")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            
            // Instruction
            Text(ex.instruction)
                .font(.system(size: 16))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Spacer()
            
            // CTA
            Button {
                if currentStep < PracticeSessionView.exercises.count - 1 {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        currentStep += 1
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        completed = true
                    }
                }
            } label: {
                let isLast = currentStep == PracticeSessionView.exercises.count - 1
                Text(isLast ? "Finish Session" : "Next Exercise →")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: isLast ? [Theme.success, Color(hex: "#43A047")] : [Theme.primary, Theme.primaryDark],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(18)
                    .shadow(color: (isLast ? Theme.success : Theme.primary).opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Completion
    private var completionView: some View {
        VStack(spacing: 28) {
            Spacer()
            
            // Animated checkmark
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Theme.success, Color(hex: "#43A047")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 130, height: 130)
                    .shadow(color: Theme.success.opacity(0.4), radius: 18, x: 0, y: 6)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Text("Practice Complete! 🎉")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            
            Text("Great job! You've completed today's session.\nKeep up the streak!")
                .font(.system(size: 16))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Spacer()
            
            Button {
                vm.markTodayPracticed()
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Theme.primary, Theme.primaryDark],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(18)
                    .shadow(color: Theme.primary.opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Data model for exercises
private struct MockExercise {
    let step:        Int
    let title:       String
    let instruction: String
    let icon:        String
    let color:       String   // hex
}

#Preview {
    PracticeSessionView(vm: StreakViewModel())
}
