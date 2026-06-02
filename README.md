# VitalityHub

VitalityHub is a premium, offline-first iOS health and wellness dashboard built purely with UIKit. Designed to showcase modern iOS architecture, custom Core Animations, local data persistence, and interactive widgets. It serves as a comprehensive portfolio piece demonstrating senior-level iOS engineering standards.

## ✨ Features

- **Holistic Dashboard**: Beautiful, responsive grid layout powered by `UICollectionViewCompositionalLayout`.
- **Custom Habits & Day-Wise Goals**: Robust scheduling system allowing users to define custom habits, emojis, and recurring schedules (daily or specific days) backed by dynamic Core Data schemas.
- **Medicine Manager**: Complete medication tracking with future-event validation, active sync across tabs, and lock-out editing for taken doses.
- **Advanced Hydration Tracking**: Tracks up to 3000ml a day via animated drop visuals, accompanied by smart interval-based local notifications to keep users hydrated.
- **Fluid UI/UX**: Custom `UIViewControllerAnimatedTransitioning` for tab bar switching, micro-animations for interactions, and dynamic trend indicators comparing today's progress to yesterday's.
- **Offline First**: All user data (Water, Sleep, Mood, Habits, Medicine) is securely and persistently stored locally using programmatic **Core Data**.
- **WidgetKit Integration**: Glanceable home screen widgets bringing your health metrics straight to your iOS SpringBoard.

## 🛠 Tech Stack

- **UI Framework**: UIKit (with programmatic UI setup, no Storyboards)
- **Database**: Core Data (Programmatically defined `NSManagedObjectModel`)
- **Extensions**: WidgetKit, UserNotifications
- **Project Generation**: [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- **Dependency Management**: Swift Package Manager (SPM)
- **Minimum Target**: iOS 16.0+

## 🚀 Getting Started

This project uses **XcodeGen** to generate the `.xcodeproj` file, avoiding Git merge conflicts with project files and keeping the repository clean.

### Prerequisites
- macOS with Xcode 14+ installed.
- [Homebrew](https://brew.sh/)
- XcodeGen

### Installation

1. Install XcodeGen if you haven't already:
   ```bash
   brew install xcodegen
   ```
2. Clone the repository:
   ```bash
   git clone https://github.com/hemangjsolanki/VitalityHub.git
   cd VitalityHub
   ```
3. Generate the Xcode project:
   ```bash
   xcodegen generate
   ```
4. Open the generated project in Xcode:
   ```bash
   open VitalityHub.xcodeproj
   ```
5. Select a Simulator and hit `Cmd + R` to build and run!

## 🏗 Architecture Highlights

- **Programmatic Core Data**: Instead of relying on XML-based `.xcdatamodeld` files which are prone to merge conflicts, the Core Data schema is generated entirely in Swift using `NSManagedObjectModel`.
- **Compositional Layout**: Modern UI layout paradigms are used to create the dynamic and responsive dashboard grid.
- **Micro-Animations**: Every interaction feels native and fluid thanks to localized Core Animation layers.

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
