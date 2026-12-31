# News Screen - Firebase Integration Guide

## Overview
The News Screen (User App) now reads all data from Firebase Cloud Firestore that is managed through the Admin Dashboard. The screen automatically updates in real-time whenever admin makes changes.

## Firebase Data Integration

### 1. **App Switches** (`news/appSwitches`)
Controls which UI elements are visible:
- `first_text` → Show/hide first text in header
- `logo` → Show/hide logo
- `second_text` → Show/hide main content text/banner
- `slider` → Show/hide YouTube video player
- `third_text` → Show/hide third text overlay
- `time` → Show/hide time/date display
- `topLeft` → Show/hide top left image
- `bottomLeft` → Show/hide bottom left image
- `bottomRight` → Show/hide bottom right image

**Usage:** Admin toggles these switches to control what appears on screen.

### 2. **App Data** (`news/appData`)
Contains the actual content to display:
- `first_text` → Text displayed in top header (supports Telugu/Unicode)
- `second_text` → Main content text displayed in center
- `third_text` → Additional text overlay at bottom
- `youtubeUrl` → YouTube video URL for embedded player
- `logo_height` → Logo height in pixels
- `logo_width` → Logo width in pixels
- `ePaperUrl` → E-paper URL (reserved for future use)

**Example Values:**
```json
{
  "first_text": "కోసం అల్లర్ కేసు",
  "second_text": "PENPOWER 24 నవ",
  "third_text": "",
  "youtubeUrl": "https://www.youtube.com/watch?v=abc123",
  "logo_height": 150,
  "logo_width": 500
}
```

### 3. **Images** (`news/images`)
Firebase Storage URLs for positioned images:
- `center` → Main center image/banner
- `topLeft` → Image at top left corner
- `topRight` → Image at top right corner (reserved)
- `bottomLeft` → Image at bottom left
- `bottomRight` → Image at bottom right

**Usage:** Upload images to Firebase Storage and paste URLs in admin panel.

### 4. **Advertisements** (`news/ads`)
Ad banner URLs for monetization:
- `topAdUrl` → Top advertisement banner
- `centerAdUrl` → Center ad position
- `bottomAdUrl` → Bottom ad banner
- `flipAd1Url` → First rotating ad
- `flipAd2Url` → Second rotating ad (alternates with flipAd1 every 3 seconds)

**Flip Animation:** Ads 1 and 2 automatically alternate every 3 seconds with smooth transition.

### 5. **Ticker** (`news/ticker`)
Breaking news ticker at bottom:
- `text` → Scrolling news text (use | to separate multiple items)

**Example:**
```json
{
  "text": "Heavy rain in Hyderabad | Traffic alert | Schools closed today"
}
```

### 6. **Video** (`news/video`)
YouTube video integration:
- `videoId` → YouTube video ID (not full URL)

**Example:**
```json
{
  "videoId": "dQw4w9WgXcQ"
}
```

## Screen Layout

```
┌─────────────────────────────────────────────────┐
│ Top Header (Blue Bar)                           │
│ • First Text | Time/Date Display                │
├─────────────────────────────────────────────────┤
│                                                 │
│  [Top Left    [Center Banner/Text]  [Top Ad]   │
│   Image]                                        │
│                                                 │
│  [Flip Ads]   [Main Content Area]  [Center Ad] │
│   (rotating)                                    │
│                                                 │
│  [Bottom Left]                    [Bottom Right]│
│                [Bottom Ad]                      │
│                [Third Text]                     │
├─────────────────────────────────────────────────┤
│ UPDATES | Breaking News Ticker (Scrolling...)  │
└─────────────────────────────────────────────────┘
```

## Real-time Updates

All data uses **StreamBuilder** which means:
- ✅ Changes in admin panel appear **instantly** on user screen
- ✅ No need to restart the app
- ✅ Multiple devices update simultaneously
- ✅ Smooth animations and transitions

## Features Implemented

### 1. Dynamic Content Display
- Text content updates from Firebase
- Image loading with error handling
- YouTube video embedding
- Conditional rendering based on switches

### 2. Advertisement System
- Multiple ad positions
- Rotating flip ads with animation
- Auto-refresh from Firebase
- Error handling for broken image URLs

### 3. Breaking News Ticker
- Auto-scrolling marquee
- Firebase real-time updates
- Supports long text with smooth scrolling
- Customizable speed and spacing

### 4. Time/Date Display
- 12-hour format with AM/PM
- Alternates between time and date every 3 seconds
- Formatted display: "HH:MM AM/PM" and "Day DD Mon YYYY"

### 5. YouTube Integration
- Embedded YouTube player
- Auto-play and loop
- Muted by default (for autoplay compliance)
- Controlled by slider switch

## How It Works

1. **Admin Updates Content**
   - Admin opens Admin Dashboard
   - Updates text, images, ads, or switches
   - Clicks "Update" button

2. **Firebase Syncs Data**
   - Data saved to Cloud Firestore
   - All listening clients notified

3. **User Screen Updates**
   - StreamBuilder receives new data
   - UI rebuilds with new content
   - Changes appear instantly

## Running the User App

```bash
# Debug mode
flutter run --flavor user -t lib/main_user.dart

# Release APK
flutter build apk --flavor user -t lib/main_user.dart --release

# Release App Bundle
flutter build appbundle --flavor user -t lib/main_user.dart --release
```

## Orientation

The News Screen is **locked to landscape mode**:
- Automatically switches to landscape on open
- Restores portrait mode on exit
- Optimized for TV/monitor display

## Performance Optimizations

- **Image Caching:** Network images are automatically cached
- **Error Handling:** Graceful fallback for failed image loads
- **Efficient Updates:** Only changed widgets rebuild
- **Memory Management:** Proper disposal of controllers and timers

## Troubleshooting

### Images Not Loading
- Check Firebase Storage permissions (public read access)
- Verify image URLs are valid
- Check internet connection

### Ticker Not Updating
- Verify ticker text is not empty
- Check Firebase rules allow read access
- Restart app if needed

### YouTube Not Playing
- Ensure video ID is correct (not full URL)
- Check video is not age-restricted or private
- Verify youtube_player_flutter package is installed

### Switches Not Working
- Verify appSwitches document exists in Firestore
- Check boolean values are true/false (not strings)
- Ensure Firebase rules allow read access

## Best Practices

1. **Image Sizes:** Optimize images before upload (recommended max 1920x1080)
2. **Text Length:** Keep ticker text concise for better readability
3. **Update Frequency:** Avoid updating too frequently (causes flickering)
4. **Testing:** Test all switches and content before deploying
5. **Backup:** Keep backup of working configuration

## Future Enhancements

Potential features to add:
- [ ] Image carousel for center content
- [ ] Multiple ticker channels
- [ ] Weather widget
- [ ] RSS feed integration
- [ ] Video playlist
- [ ] Custom fonts and themes
- [ ] Analytics tracking
- [ ] Offline mode with cached content
