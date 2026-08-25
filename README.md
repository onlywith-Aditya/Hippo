# 💊 Hippo - Medication Tracker

[![Flutter](https://img.shields.io/badge/Flutter-3.16.0-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.2.0-blue.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)](https://flutter.dev)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

> 🏥 A modern, intuitive medication management and adherence tracking application built with Flutter.

---

## ✨ Features

### 🏠 Dashboard
- 📊 Today's medication schedule with status tracking
- ⏰ Time-blocked organization (Morning, Afternoon, Evening, Night)
- 📈 Adherence progress bars for each medication
- 🎯 Quick access to add new medications
- 📅 Date and greeting based on time of day

### ➕ Add Medicine
- 📝 Comprehensive form with validation
- 💊 Medicine name, dosage, and unit selection
- 🔄 Flexible frequency options (Daily, Alternate, Weekly, Custom)
- ⏱️ Timing preferences (Before/After food, Empty stomach)
- 🔔 Reminder with time picker
- 📋 Notes and optional fields

### 📅 Schedule View
- 📆 Weekly and monthly calendar views
- ⏰ Timeline-based medication display
- 🔍 Search and filter medications
- 📊 Adherence statistics and trends

### 📋 Medicine Details
- 📖 Complete medication information
- ⏱️ Next dose countdown timer
- ✅ Mark as taken with haptic feedback
- 📜 Complete adherence history

### 👤 Profile
- 👤 User profile with avatar and personal info
- 📊 Health statistics dashboard
- 🔔 Notification preferences
- 🌙 Dark mode toggle
- 📁 Export data (PDF, CSV, JSON)
- 🔐 Logout and account management

---

## 🚀 Technology Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.16+ |
| **Language** | Dart 3.2+ |
| **State Management** | Provider |
| **Local Database** | Hive |
| **Notifications** | flutter_local_notifications |
| **Charts** | fl_chart |
| **PDF Generation** | pdf + printing |
| **Image Picker** | image_picker |
| **Storage** | path_provider + file_picker |
| **Authentication** | biometric_storage + local_auth |

---

## 📁 Project Structure

---

## 📁 Project Structure
lib/
├── main.dart # App entry point
├── screens/
│ ├── dashboard_screen.dart # Home screen with schedule
│ ├── add_medicine_screen.dart # Add/Edit medicine form
│ ├── schedule_screen.dart # Calendar and timeline view
│ ├── medicine_details_screen.dart # Detailed medication view
│ └── profile_screen.dart # User profile and settings
├── models/
│ ├── medicine_model.dart # Medicine data model
│ ├── user_model.dart # User profile model
│ └── adherence_model.dart # Adherence tracking model
├── providers/
│ ├── medicine_provider.dart # Medicine state management
│ ├── user_provider.dart # User state management
│ └── theme_provider.dart # Theme state management
├── services/
│ ├── notification_service.dart # Local notifications
│ ├── storage_service.dart # Hive storage operations
│ └── report_service.dart # PDF/CSV report generation
├── widgets/
│ ├── status_chip.dart # TAKEN/PENDING/MISSED chips
│ ├── medicine_card.dart # Reusable medication card
│ └── adherence_chart.dart # Adherence visualization
├── utils/
│ ├── constants.dart # App constants and colors
│ ├── helpers.dart # Helper functions
│ └── validators.dart # Form validation
└── config/
├── app_config.dart # App configuration
└── theme_config.dart # Theme configuration


---

## 🛠️ Installation

### Prerequisites

- Flutter SDK (>=3.0.0)
- Android Studio / VS Code with Flutter extensions
- Android Emulator or Physical Device (Android 5.0+ / iOS 12+)
- Git

### Step-by-Step Setup

```bash
# 1. Clone the repository
git clone https://github.com/onlywith-Aditya/Hippo.git

# 2. Navigate to project directory
cd Hippo

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run

# Or run on specific device
flutter run -d emulator-id
