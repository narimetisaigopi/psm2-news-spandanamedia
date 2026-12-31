# Admin Dashboard Guide

## Overview
The Admin Dashboard provides a comprehensive interface for managing all app content through Firebase Cloud Firestore. The dashboard is organized into 6 main sections using tabs for easy navigation.

## Firebase Cloud Firestore Structure

All data is stored in the `news` collection with the following documents:

### 1. **appSwitches** Document
Controls visibility of various UI elements:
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
  "time": false,
  "topLeft": false
}
```

### 2. **appData** Document
Main application content:
```json
{
  "ePaperUrl": "http://uvmandhranews.com",
  "first_text": "కోసం అల్లర్ కేసు",
  "second_text": "PENPOWER 24 నవ",
  "third_text": "",
  "youtubeUrl": "https://www.youtube.com/...",
  "logo_height": 150,
  "logo_width": 500
}
```

### 3. **images** Document
Image URLs for different positions:
```json
{
  "center": "https://firebasestorage.googleapis.com/...",
  "topLeft": "",
  "topRight": "",
  "bottomLeft": "",
  "bottomRight": ""
}
```

### 4. **ads** Document
Advertisement URLs:
```json
{
  "topAdUrl": "",
  "centerAdUrl": "",
  "bottomAdUrl": "",
  "flipAd1Url": "",
  "flipAd2Url": ""
}
```

### 5. **ticker** Document
Breaking news ticker text:
```json
{
  "text": "Heavy rain in Hyderabad | Traffic alert | Schools closed today"
}
```

### 6. **video** Document
YouTube video ID:
```json
{
  "videoId": "dQw4w9WgXcQ"
}
```

## Dashboard Features

### Tab 1: Switches
- Toggle visibility of UI elements on/off
- Controls: First Text, Logo, Second Text, Slider, Third Text, Time, etc.
- All switches are boolean values
- Click "Update Switches" to save changes

### Tab 2: App Data
- Manage main application content
- Fields:
  - **ePaper URL**: Link to e-paper website
  - **First Text**: Primary text content (supports Telugu/Unicode)
  - **Second Text**: Secondary text content
  - **Third Text**: Additional text content
  - **YouTube URL**: Full YouTube video URL
  - **Logo Height/Width**: Logo dimensions in pixels
- Click "Update App Data" to save changes

### Tab 3: Images
- Manage image URLs for different positions
- Fields:
  - Center Image URL
  - Top Left Image URL
  - Top Right Image URL
  - Bottom Left Image URL
  - Bottom Right Image URL
- Use Firebase Storage URLs or external CDN URLs
- Click "Update Images" to save changes

### Tab 4: Ads
- Manage advertisement URLs
- Fields:
  - Top Ad URL
  - Center Ad URL
  - Bottom Ad URL
  - Flip Ad 1 URL
  - Flip Ad 2 URL
- Click "Update Ads" to save changes

### Tab 5: Ticker
- Manage breaking news ticker text
- Supports multiple news items separated by "|"
- Example: "Heavy rain | Traffic alert | Schools closed"
- Click "Update Ticker" to save changes

### Tab 6: Video
- Manage YouTube video
- Enter only the video ID (not full URL)
- Example: For `https://www.youtube.com/watch?v=dQw4w9WgXcQ`, enter `dQw4w9WgXcQ`
- Click "Update Video" to save changes

## How to Use

### Running the Admin App
```bash
# Debug mode
flutter run --flavor admin -t lib/main_admin.dart

# Release APK
flutter build apk --flavor admin -t lib/main_admin.dart --release
```

### Updating Content
1. Open the Admin app
2. Navigate to the appropriate tab
3. Fill in or modify the fields
4. Click the "Update" button for that section
5. Wait for the success message
6. Changes are immediately reflected in Cloud Firestore

### Best Practices
- Always test changes in a development environment first
- Keep backup of important content before major updates
- Use Firebase Storage for hosting images (better performance)
- Validate URLs before saving
- Keep ticker text concise for better readability
- Use appropriate image dimensions for optimal performance

## Error Handling
- All update operations include try-catch blocks
- Error messages are displayed via SnackBar
- Check Firebase Console if issues persist
- Ensure proper Firebase authentication and permissions

## Security Considerations
- Implement proper authentication for admin access
- Use Firebase Security Rules to restrict write access
- Consider adding admin user verification
- Log all admin actions for audit purposes

## Future Enhancements
Consider adding:
- Image upload functionality
- Preview before saving
- Delete/Reset options
- Activity logs
- Bulk operations
- Content scheduling
- Multi-language support
- Rich text editor for content
