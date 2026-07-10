## ShiftTrack

ShiftTrack is a simple, modern, and offline-first Flutter application designed to help users keep track of their work shifts, working hours, and earnings. Whether you work in retail, hospitality, healthcare, security, or any job with varying schedules, ShiftTrack provides an easy way to record your daily shifts and view your work history.

The project is built with Flutter and Dart, following a clean and scalable architecture inspired by real-world mobile applications. It serves both as a practical tool for everyday use and as a portfolio project demonstrating best practices in Flutter development.

## Features

* 📅 Record daily work shifts
* ⏰ Track start and finish times
* ☕ Add break durations
* ✏️ Edit or delete existing shifts
* 💾 Store all data locally for offline access
* 📊 View weekly and monthly work statistics
* 💰 Estimate earnings based on hourly rate
* 🌙 Light and Dark Mode support
* 📄 Export reports (planned)
* ☁️ Cloud backup and synchronization (planned)

## Project Goals

This project aims to provide a clean, user-friendly solution for tracking work schedules while showcasing professional Flutter development practices, including:

* Clean Architecture
* Repository Pattern
* Reusable Widgets
* State Management with Provider
* Local Data Persistence
* Responsive UI
* Scalable Codebase
* Production-ready Structure

📁 Final structure
flutter_shift_tracker/
├── pubspec.yaml
└── lib/
    ├── main.dart                       # provider + theme + bottom-tab nav
    ├── models/
    │   ├── shift.dart                  # shift model, duration, JSON
    │   └── app_settings.dart           # theme, overtime threshold, reminders
    ├── state/app_state.dart            # central store + all stat calculations
    ├── services/
    │   ├── shift_storage.dart          # local save/load
    │   ├── settings_storage.dart       # settings persistence
    │   ├── pdf_service.dart            # V3 PDF export
    │   ├── notification_service.dart   # V3 daily reminders
    │   └── cloud_backup.dart           # V3 Firebase backup/restore
    └── screens/
        ├── home_screen.dart            # list + search + add/edit/delete
        ├── add_edit_shift_screen.dart  # shift form
        ├── calendar_screen.dart        # V2 calendar with day markers
        ├── stats_screen.dart           # V2 week/month/overtime
        └── settings_screen.dart        # V2 threshold + all V3 toggles


### License

This project is open-source and intended for learning, portfolio development, and personal productivity. Contributions, suggestions, and feedback are always welcome.
