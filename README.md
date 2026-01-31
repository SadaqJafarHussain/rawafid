# Rawafid - روافد

<p align="center">
  <img src="assets/images/rwafid.png" alt="Rawafid Logo" width="150"/>
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.FreeTime.rawafid">
    <img src="https://img.shields.io/badge/Google%20Play-Download-green?style=for-the-badge&logo=google-play" alt="Google Play"/>
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.5.4+-blue?style=flat-square&logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.5+-blue?style=flat-square&logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=flat-square" alt="Platform"/>
  <img src="https://img.shields.io/badge/Version-1.0.9-orange?style=flat-square" alt="Version"/>
</p>

---

## Overview

**Rawafid** is a comprehensive mobile application for the Rawafid organization, providing users with access to news, research publications, educational resources, and study center information. The app features real-time push notifications to keep users updated on the latest content and activities.

## Features

- **News & Activities** - Stay updated with the latest news, activities, and announcements
- **Research Publications** - Browse and read research papers and academic publications
- **Books & Articles** - Access a library of books and articles
- **Study Center** - Explore study programs and educational opportunities
- **Course Registration** - Apply for courses directly through the app
- **Push Notifications** - Receive real-time notifications for new content
- **Search** - Powerful search functionality across all content
- **Offline Support** - Cached content for offline viewing

## Screenshots

<p align="center">
  <i>Screenshots coming soon</i>
</p>

## Tech Stack

- **Framework:** Flutter 3.5.4+
- **State Management:** Provider
- **Backend Communication:** HTTP REST API
- **Push Notifications:** Firebase Cloud Messaging (FCM)
- **Local Notifications:** flutter_local_notifications
- **UI Components:** Material Design, Custom Widgets
- **Media:** Video Player, WebView, Carousel Slider

## Getting Started

### Prerequisites

- Flutter SDK 3.5.4 or higher
- Dart SDK 3.5 or higher
- Android Studio / VS Code
- Firebase account (for push notifications)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/rawafid.git
   cd rawafid
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (Required for push notifications)

   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Add Android and iOS apps to your Firebase project
   - Download configuration files:
     - `google-services.json` for Android
     - `GoogleService-Info.plist` for iOS
   - Copy template files and add your credentials:

   ```bash
   # Android Firebase config
   cp android/app/google-services.json.example android/app/google-services.json
   # Edit with your Firebase credentials

   # Dart Firebase options
   cp lib/firebase_options.dart.example lib/firebase_options.dart
   # Edit with your Firebase credentials
   ```

4. **Configure Android Signing** (For release builds)

   ```bash
   cp android/key.properties.example android/key.properties
   # Edit with your keystore credentials
   ```

   Generate a keystore if you don't have one:
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

5. **Run the app**
   ```bash
   # Debug mode
   flutter run

   # Release mode
   flutter run --release
   ```

### Building for Production

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle (for Play Store):**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration (not tracked)
├── constants/
│   └── app_theme.dart        # App theming and colors
├── providers/
│   ├── app_provider.dart     # Main API and data provider
│   └── notification_provider.dart  # Notification state management
├── screens/                  # All app screens
│   ├── main_screen.dart
│   ├── my_home_page.dart
│   ├── news_and_activities_screen.dart
│   ├── articles_screen.dart
│   ├── book_detail_screen.dart
│   ├── study_center.dart
│   ├── search_screen.dart
│   └── ...
├── services/
│   └── notification_service.dart  # FCM integration
└── widgets/                  # Reusable UI components
    ├── custom_card.dart
    ├── shimmer_loading.dart
    └── ...
```

## Configuration Files

| File | Purpose | Tracked |
|------|---------|---------|
| `pubspec.yaml` | Dependencies and assets | Yes |
| `android/key.properties` | Android signing credentials | No |
| `android/app/google-services.json` | Firebase Android config | No |
| `lib/firebase_options.dart` | Firebase Dart config | No |
| `ios/Runner/GoogleService-Info.plist` | Firebase iOS config | No |

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| provider | ^6.1.2 | State management |
| http | ^1.2.2 | API communication |
| firebase_core | ^4.3.0 | Firebase initialization |
| firebase_messaging | ^16.1.0 | Push notifications |
| flutter_local_notifications | ^18.0.1 | Local notifications |
| webview_flutter | ^4.0.0 | Web content display |
| video_player | ^2.9.2 | Video playback |
| carousel_slider | ^5.0.0 | Image carousels |
| shared_preferences | ^2.2.2 | Local storage |
| shimmer | ^3.0.0 | Loading animations |

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Security

- Never commit API keys, passwords, or sensitive credentials
- Use `.example` template files for configuration
- Keep `key.properties` and Firebase config files private
- Review `.gitignore` before committing

## License

This project is proprietary software. All rights reserved.

## Contact

For questions or support, please contact through the [Rawafid website](https://rawafed.org).

---

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.FreeTime.rawafid">
    <img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" alt="Get it on Google Play" width="200"/>
  </a>
</p>
