# Flutter Flavors Guide

This project has been configured with two flavors:

## Flavors

1. **User** (com.spandanamedia.telugu) - Main news app for end users
2. **Admin** (com.spandanamedia.telugu.admin) - Admin dashboard for managing news

## Running the App

### Android

**User Flavor:**
```bash
flutter run --flavor user -t lib/main_user.dart
```

**Admin Flavor:**
```bash
flutter run --flavor admin -t lib/main_admin.dart
```

### iOS

**User Flavor:**
```bash
flutter run --flavor user -t lib/main_user.dart
```

**Admin Flavor:**
```bash
flutter run --flavor admin -t lib/main_admin.dart
```

## Building the App

### Android

**User APK:**
```bash
flutter build apk --flavor user -t lib/main_user.dart
```

**Admin APK:**
```bash
flutter build apk --flavor admin -t lib/main_admin.dart
```

**User App Bundle:**
```bash
flutter build appbundle --flavor user -t lib/main_user.dart
```

**Admin App Bundle:**
```bash
flutter build appbundle --flavor admin -t lib/main_admin.dart
```

### iOS

**User:**
```bash
flutter build ios --flavor user -t lib/main_user.dart
```

**Admin:**
```bash
flutter build ios --flavor admin -t lib/main_admin.dart
```

## Configuration

### Android
- Flavors are configured in `android/app/build.gradle.kts`
- Each flavor has its own application ID suffix
- App names are configured via manifestPlaceholders

### iOS
- Flavor configuration files are in `ios/Flutter/`
- Each flavor has its own xcconfig files for Debug and Release
- Bundle identifiers and app names are set in the xcconfig files

## Entry Points

- **User App**: `lib/main_user.dart` → Opens to NewsScreen
- **Admin App**: `lib/main_admin.dart` → Opens to AdminDashboard
