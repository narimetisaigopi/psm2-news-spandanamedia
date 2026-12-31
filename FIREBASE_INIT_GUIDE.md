# Firebase Initialization Script Documentation

## Overview
The Firebase initialization script provides a quick way to populate your Firebase Cloud Firestore with default data for the PSM News app. This is essential for the first-time setup or when resetting the app to default values.

## Files Created
- **`lib/firebase_init_data.dart`** - Core initialization script with all functions
- **Admin Dashboard Integration** - Menu options added to admin panel

## Features

### 1. Initialize Default Data
Sets up Firebase with minimal default values:
- **App Switches**: Basic visibility settings (logo, first text, time enabled)
- **App Data**: Default Telugu text "ప్రజా సమాచారం" and placeholder URLs
- **Images**: Empty (to be filled by admin)
- **Ads**: Empty (to be filled by admin)
- **Ticker**: Default welcome message
- **Video**: Sample YouTube video ID

**Use Case:** First-time app setup or complete reset

### 2. Initialize Sample Data
Populates Firebase with realistic sample content:
- **App Switches**: Multiple elements enabled for testing
- **App Data**: Telugu news content with realistic text
- **Ticker**: Sample breaking news with multiple items
- **Video**: News channel live stream
- **Images & Ads**: Empty for admin to populate

**Use Case:** Testing the app with realistic content before going live

### 3. Check Data Status
Verifies which Firebase documents exist:
- Shows ✅ for existing documents
- Shows ❌ for missing documents
- Helps identify incomplete setup

**Use Case:** Troubleshooting or verifying setup completion

### 4. Clear All Data (Caution!)
Deletes all data from Firebase:
- Removes all documents from `news` collection
- Use with caution - data cannot be recovered
- Useful for complete reset

**Use Case:** Complete reset before new setup

## How to Use

### Method 1: Via Admin Panel (Recommended)

1. **Open Admin App**
   ```bash
   flutter run --flavor admin -t lib/main_admin.dart
   ```

2. **Access Initialization Menu**
   - Tap the **⋮** (three dots) menu in the top right
   - Choose from:
     - **Initialize Default Data** - Basic setup
     - **Initialize Sample Data** - With Telugu content
     - **Check Data Status** - Verify setup
     - **Reload All Data** - Refresh from Firebase

3. **Confirm Action**
   - Review the confirmation dialog
   - Tap "Initialize" to proceed
   - Wait for success message

### Method 2: Programmatically

Add this code to any part of your app:

```dart
import 'package:flutter_application_1/firebase_init_data.dart';

// Initialize with default data
await FirebaseInitData.initializeAllData();

// Or initialize with sample data
await FirebaseInitData.initializeSampleData();

// Check if data exists
bool exists = await FirebaseInitData.checkDataExists();

// Get detailed status
Map<String, bool> status = await FirebaseInitData.getDataStatus();

// Clear all data (use carefully!)
await FirebaseInitData.clearAllData();
```

### Method 3: Run as Script

Create a standalone Dart script:

```dart
// scripts/init_firebase.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/firebase_init_data.dart';

void main() async {
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Run initialization
  await FirebaseInitData.initializeAllData();
  
  print('✅ Done!');
}
```

Then run:
```bash
dart scripts/init_firebase.dart
```

## Default Data Structure

### App Switches Document
```json
{
  "bottomLeft": false,
  "bottomRight": false,
  "first_text": true,
  "firsttextlogo": true,
  "logo": true,
  "second_text": true,
  "secondtextlogo": true,
  "slider": false,
  "third_text": false,
  "thirdtextlogo": false,
  "time": true,
  "topLeft": false
}
```

### App Data Document
```json
{
  "ePaperUrl": "http://uvmandhranews.com",
  "first_text": "ప్రజా సమాచారం",
  "second_text": "PSM News 24",
  "third_text": "",
  "youtubeUrl": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
  "logo_height": 150,
  "logo_width": 500
}
```

### Ticker Document
```json
{
  "text": "Welcome to PSM News | Breaking News Updates | Stay Tuned for Latest Updates"
}
```

### Video Document
```json
{
  "videoId": "dQw4w9WgXcQ"
}
```

### Images Document
```json
{
  "center": "",
  "topLeft": "",
  "topRight": "",
  "bottomLeft": "",
  "bottomRight": ""
}
```

### Ads Document
```json
{
  "topAdUrl": "",
  "centerAdUrl": "",
  "bottomAdUrl": "",
  "flipAd1Url": "",
  "flipAd2Url": ""
}
```

## Sample Data Content

When using `initializeSampleData()`, you get:

- **First Text**: "రాజ్య్యదీకారం సౌద్ధ వార్తా పత్రిక"
- **Second Text**: "PENPOWER 24 న్యూస్"
- **Third Text**: "లేటెస్ట్ అప్డేట్స్"
- **Ticker**: "Heavy rain in Hyderabad | Traffic alert on ORR | Schools closed today | COVID cases rising | Stay safe and healthy"
- **Video**: Live news stream (YouTube ID: II_m28Bm-iM)
- All visibility switches enabled for testing

## Advanced Usage

### Update Single Field
```dart
await FirebaseInitData.updateField(
  documentName: 'ticker',
  fieldName: 'text',
  value: 'New breaking news!',
);
```

### Batch Update Multiple Fields
```dart
await FirebaseInitData.batchUpdate(
  documentName: 'appData',
  data: {
    'first_text': 'New header text',
    'second_text': 'New content',
    'logo_height': 200,
  },
);
```

### Check Specific Document
```dart
final status = await FirebaseInitData.getDataStatus();
if (status['ticker'] == true) {
  print('Ticker data exists');
} else {
  print('Ticker data missing - initialize it!');
}
```

## Error Handling

All functions include try-catch blocks with helpful error messages:

```dart
try {
  await FirebaseInitData.initializeAllData();
  print('✅ Success');
} catch (e) {
  print('❌ Error: $e');
  // Handle error appropriately
}
```

## Best Practices

1. **First Time Setup**
   - Run `initializeAllData()` or `initializeSampleData()`
   - Use admin panel to customize content
   - Upload images to Firebase Storage and add URLs

2. **Before Testing**
   - Use `initializeSampleData()` for realistic content
   - Verify all switches are configured correctly
   - Test both user and admin apps

3. **Production Deployment**
   - Initialize with default data
   - Populate all content via admin panel
   - Add real images and advertisement URLs
   - Test thoroughly before launch

4. **Regular Maintenance**
   - Use "Check Data Status" to verify integrity
   - Use "Reload All Data" to refresh admin panel
   - Keep backup of important content

## Firebase Security Rules

Ensure your Firestore rules allow read/write:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /news/{document=**} {
      allow read: if true;
      allow write: if request.auth != null; // Or your auth logic
    }
  }
}
```

## Troubleshooting

### Data Not Appearing
1. Check internet connection
2. Verify Firebase initialization in `main.dart`
3. Check Firestore rules allow read access
4. Run "Check Data Status" to see what's missing

### Permission Denied
1. Update Firestore security rules
2. Ensure Firebase project is correctly configured
3. Check `google-services.json` is up to date

### Data Not Loading in App
1. Run "Reload All Data" in admin panel
2. Restart both user and admin apps
3. Clear app cache and rebuild
4. Verify Firebase connection in console

## Important Notes

⚠️ **Warning**: The `clearAllData()` function permanently deletes all data. Use with caution!

✅ **Tip**: Always run "Check Data Status" before initializing to see what exists

🔄 **Note**: After initialization, reload the admin panel to see the new data

📝 **Reminder**: Images and Ads URLs must be added manually via admin panel

## Next Steps

After initialization:

1. **Upload Images**
   - Upload to Firebase Storage
   - Copy URLs to admin panel Images tab

2. **Add Advertisements**
   - Upload ad images to Firebase Storage
   - Add URLs via admin panel Ads tab

3. **Customize Content**
   - Update text content in Telugu or English
   - Configure visibility switches
   - Set up breaking news ticker

4. **Test Everything**
   - Run user app to verify display
   - Toggle switches to test visibility
   - Update content and check real-time sync

## Support

For issues or questions:
- Check Firebase Console for errors
- Review app logs for detailed messages
- Verify all dependencies are installed
- Ensure Flutter and Firebase SDKs are up to date
