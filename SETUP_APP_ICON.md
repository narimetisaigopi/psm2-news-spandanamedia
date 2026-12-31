# App Icon Setup Instructions

## Step 1: Save the Logo Image
Save the provided PSM News logo image as:
```
assets/images/app_logo.png
```

The image should be at least **1024x1024 pixels** for best quality.

## Step 2: Install Dependencies
Run this command in the terminal:
```bash
cd /Users/snarimeti/Downloads/psm-news
flutter pub get
```

## Step 3: Generate App Icons
Run this command to generate icons for both Android and iOS:
```bash
dart run flutter_launcher_icons
```

## Step 4: Verify Installation
After running the commands, the app icons will be automatically updated in:
- **Android**: `android/app/src/main/res/mipmap-*/` folders
- **iOS**: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

## Step 5: Rebuild the App
Clean and rebuild your app:
```bash
flutter clean
flutter pub get
flutter run
```

## Configuration Details
The icon configuration in `pubspec.yaml`:
- ✅ Android icons enabled
- ✅ iOS icons enabled
- ✅ Adaptive icons with cyan background (#00E5CC)
- ✅ Icons will be generated for both user and admin apps

## Important Notes
- The same icon will be used for both the user app and admin app
- The cyan background color (#00E5CC) matches the image background
- For Android 8.0+, adaptive icons will be used
- For iOS, alpha channel will be removed automatically
