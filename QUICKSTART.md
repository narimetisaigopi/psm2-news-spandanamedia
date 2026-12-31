# 🚀 Quick Start: Initialize Firebase Data

## First Time Setup (3 Simple Steps)

### Step 1: Open Admin App
```bash
flutter run --flavor admin -t lib/main_admin.dart
```

### Step 2: Initialize Data
1. Tap the **⋮** menu (top right)
2. Select **"Initialize Sample Data"**
3. Confirm when prompted
4. Wait for success message ✅

### Step 3: Customize Content
Go to each tab and update:
- **Switches**: Toggle what to show
- **App Data**: Add your text content
- **Images**: Upload images and add URLs
- **Ads**: Add advertisement URLs
- **Ticker**: Update breaking news
- **Video**: Add YouTube video ID

## Menu Options Explained

### 📦 Initialize Default Data
- Creates empty/minimal data structure
- Best for: Starting fresh
- Data: Basic defaults only

### 🎨 Initialize Sample Data  
- Creates realistic sample content
- Best for: Testing before launch
- Data: Telugu text, sample news

### ℹ️ Check Data Status
- Shows which documents exist
- Best for: Verifying setup
- Output: ✅ Exists / ❌ Missing

### 🔄 Reload All Data
- Refreshes admin panel from Firebase
- Best for: Seeing latest changes
- Use after: External updates

## What Gets Created

| Document | Description | Sample Value |
|----------|-------------|--------------|
| **appSwitches** | Visibility controls | logo: true, time: true |
| **appData** | Content & URLs | Telugu text, dimensions |
| **images** | Image URLs | Empty - add via Storage |
| **ads** | Advertisement URLs | Empty - add via panel |
| **ticker** | Breaking news text | Sample news items |
| **video** | YouTube video ID | Sample video |

## Usage Flow

```
Install App → Open Admin → Initialize Data → Customize → Test User App
```

## Firebase Collection Structure

```
news/
  ├── appSwitches    (12 boolean fields)
  ├── appData        (7 fields: text + config)
  ├── images         (5 image URLs)
  ├── ads           (5 ad URLs)
  ├── ticker        (1 text field)
  └── video         (1 videoId field)
```

## Common Tasks

### Add New Breaking News
1. Go to **Ticker** tab
2. Update text (use | to separate items)
3. Click **"Update Ticker"**

### Add Images
1. Upload to Firebase Storage
2. Copy image URL
3. Go to **Images** tab
4. Paste URL in appropriate field
5. Click **"Update Images"**

### Toggle Visibility
1. Go to **Switches** tab
2. Toggle switch on/off
3. Click **"Update Switches"**

### Change YouTube Video
1. Get YouTube video ID (after `watch?v=`)
2. Go to **Video** tab
3. Enter video ID (not full URL)
4. Click **"Update Video"**

## Tips

✅ **Do:**
- Initialize before first use
- Test with sample data first
- Use descriptive ticker text
- Keep logo dimensions reasonable (150x500)
- Upload optimized images

❌ **Don't:**
- Skip initialization
- Use full YouTube URLs (only ID)
- Leave switches all enabled (too cluttered)
- Use huge image files
- Clear data in production

## Keyboard Shortcuts

While admin app is running:
- `r` - Hot reload
- `R` - Hot restart
- `q` - Quit app

## Troubleshooting

### "Data not showing in user app"
→ Run "Initialize Sample Data" then check user app

### "Images not loading"
→ Check URLs are public Firebase Storage links

### "Ticker not scrolling"
→ Verify text is not empty, reload app

### "Switches not working"
→ Run "Check Data Status" to verify document exists

## Support Commands

```bash
# Rebuild app if needed
flutter clean && flutter pub get

# Check for errors
flutter analyze

# Run user app to test
flutter run --flavor user -t lib/main_user.dart
```

## Quick Reference URLs

- Firebase Console: https://console.firebase.google.com
- GitHub Repo: https://github.com/narimetisaigopi/psm2-news
- Storage Rules: Set to public read for images

---

**Need help?** Check `FIREBASE_INIT_GUIDE.md` for detailed documentation.
