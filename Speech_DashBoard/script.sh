#
//  script.sh
//  Speech_DashBoard
//
//  Created by Mohammed Ayaan on 2/3/26.
//

#!/bin/bash

# Define the root directory
ROOT="."

echo "🚀 Generating project structure for $ROOT..."

# Create the directory structure
mkdir -p "$ROOT/Models"
mkdir -p "$ROOT/ViewModels"
mkdir -p "$ROOT/Views"
mkdir -p "$ROOT/Services"
mkdir -p "$ROOT/Utils"

# Create the files
# Root level
touch "$ROOT/TopSpeechStreakApp.swift"

# Models
touch "$ROOT/Models/StreakData.swift"
touch "$ROOT/Models/MilestoneDefinitions.swift"

# ViewModels
touch "$ROOT/ViewModels/StreakViewModel.swift"

# Views
touch "$ROOT/Views/ContentView.swift"
touch "$ROOT/Views/DashboardView.swift"
touch "$ROOT/Views/CalendarView.swift"
touch "$ROOT/Views/BadgesView.swift"
touch "$ROOT/Views/SettingsView.swift"
touch "$ROOT/Views/PracticeSessionView.swift"
touch "$ROOT/Views/CelebrationOverlay.swift"
touch "$ROOT/Views/BadgeEarnedOverlay.swift"

# Services
touch "$ROOT/Services/PersistenceService.swift"
touch "$ROOT/Services/NotificationService.swift"

# Utils
touch "$ROOT/Utils/DateUtils.swift"
touch "$ROOT/Utils/Theme.swift"

echo "✅ Done! Your file tree is ready."
ls -R "$ROOT"
