# Muscle App - Documentation

## Overview
Muscle App is a Flutter-based mobile application designed to help users track and manage their muscle group workouts. The app provides muscle group selection, exercise tracking, and Firebase integration for data persistence.

## Project Structure

### Core Files (`lib/`)
- **main.dart** - Application entry point and main UI
- **user.dart** - User authentication and profile management
- **legs.dart** - Leg muscle group exercises
- **pull.dart** - Pull exercises (back, biceps)
- **push.dart** - Push exercises (chest, shoulders, triceps)
- **firebase_options.dart** - Firebase configuration

### Assets (`assets/`)
Muscle group images:
- biceps.png
- calves.png
- chest.png
- hamstrings.png
- lats.png
- quads.png
- shoulders.png
- traps.png
- triceps.png

### Platform-Specific Code
- **android/** - Android app configuration and native code
- **ios/** - iOS app configuration and native code
- **web/** - Web app configuration
- **windows/** - Windows desktop app
- **linux/** - Linux desktop app
- **macos/** - macOS desktop app

## Features
- User authentication via Firebase
- Muscle group selection and tracking
- Exercise logging for different muscle groups
- Cross-platform support (iOS, Android, Web, Desktop)
- Image-based muscle group selection

## Dependencies
See `pubspec.yaml` for complete dependency list. Key dependencies include:
- Flutter SDK
- Firebase (Auth, Firestore, Storage)
- Image Picker
- Flutter Plugin Android Lifecycle

## Setup Instructions

1. **Install Flutter** - Ensure Flutter SDK is installed and configured
2. **Install Dependencies** - Run `flutter pub get`
3. **Configure Firebase** - Update Firebase configuration files
4. **Run the App** - Execute `flutter run`

## Build & Release

### Android
- Debug: `flutter run`
- Release: `flutter build apk --release`
- Release APK available in `release apk/release/`

### iOS
- Debug: `flutter run`
- Release: `flutter build ios --release`

### Web
- `flutter build web`

## Firebase Integration
The app uses Firebase for:
- User authentication
- Firestore database for data storage
- Cloud Storage for image uploads

## Testing
Unit tests available in `test/widget_test.dart`