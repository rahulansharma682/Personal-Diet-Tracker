# How to Install the Diet Tracker APK

## APK Location
Your debug APK is located at:
```
C:\Users\chrah\Downloads\TC\diet_tracker\build\app\outputs\flutter-apk\app-debug.apk
```

## Installation Methods

### Method 1: Install via USB Cable (Recommended)

#### Prerequisites:
1. Enable Developer Options on your Android device:
   - Go to **Settings → About Phone**
   - Tap **Build Number** 7 times until you see "You are now a developer!"

2. Enable USB Debugging:
   - Go to **Settings → Developer Options**
   - Toggle **USB Debugging** ON

#### Steps:
1. Connect your Android device to your PC via USB cable
2. On your device, allow USB debugging when prompted
3. Open Command Prompt (Windows) and navigate to your project:
   ```cmd
   cd C:\Users\chrah\Downloads\TC\diet_tracker
   ```
4. Install the APK directly using Flutter:
   ```cmd
   flutter install
   ```
   OR use ADB directly:
   ```cmd
   adb install build\app\outputs\flutter-apk\app-debug.apk
   ```

5. The app will be installed and you can find it in your app drawer as "Diet Tracker"

---

### Method 2: Install Manually (No Cable)

#### Prerequisites:
Enable installation from unknown sources:
- **Android 8.0+**: Go to **Settings → Apps → Special Access → Install Unknown Apps** → Select your file manager/browser → Allow
- **Android 7.1 and below**: Go to **Settings → Security** → Enable **Unknown Sources**

#### Steps:

**Option A: Using Cloud Storage (Google Drive, Dropbox, etc.)**
1. Upload `app-debug.apk` to your cloud storage from your PC
2. On your Android device, open the cloud storage app
3. Download the APK file
4. Tap the downloaded APK file to install
5. Confirm installation when prompted

**Option B: Using Email**
1. Email the APK file to yourself as an attachment
2. Open the email on your Android device
3. Download the APK attachment
4. Tap the downloaded file to install
5. Confirm installation when prompted

**Option C: Using File Transfer**
1. Connect your phone to PC via USB
2. Select "File Transfer" mode on your device
3. Copy `app-debug.apk` to your phone's `Downloads` folder
4. On your device, open the File Manager app
5. Navigate to `Downloads` folder
6. Tap on `app-debug.apk`
7. Confirm installation when prompted

---

### Method 3: Install via ADB (Advanced)

If you have Android Debug Bridge (ADB) installed:

1. Open Command Prompt
2. Check if your device is connected:
   ```cmd
   adb devices
   ```
3. Install the APK:
   ```cmd
   adb install C:\Users\chrah\Downloads\TC\diet_tracker\build\app\outputs\flutter-apk\app-debug.apk
   ```

---

## Running the App

After installation:
1. Open your app drawer
2. Look for **Diet Tracker** (with the default Flutter icon)
3. Tap to launch the app

---

## Testing the App

### First Launch:
- The app should open to the Home screen showing today's date
- The database will be initialized with 24 pre-loaded ingredients
- Bottom navigation should show: Home, Ingredients, Recipes, Stats

### Quick Test Flow:
1. **Check Ingredients**: Tap "Ingredients" tab → You should see 24 ingredients (Chicken Breast, Rice, Eggs, etc.)
2. **Create a Recipe**: Tap "Recipes" tab → "+ Create Recipe" → Add ingredients → Save
3. **Log a Meal**: Tap "Home" tab → "Log Meal" → Select a recipe → Confirm
4. **View Stats**: Tap "Stats" tab → See your weekly summary and chart

---

## Troubleshooting

### "App not installed" error:
- Make sure you've enabled installation from unknown sources
- Try uninstalling any previous version first
- Check if you have enough storage space (app needs ~50MB)

### "Parse error" or "There was a problem parsing the package":
- The APK file may be corrupted during transfer
- Re-download or re-transfer the file
- Make sure your Android version is compatible (API 21+ / Android 5.0+)

### App crashes on launch:
- Check if your device is running Android 5.0 (Lollipop) or higher
- Clear app data: Settings → Apps → Diet Tracker → Storage → Clear Data
- Reinstall the app

### USB debugging not working:
- Try a different USB cable (some cables are charge-only)
- Revoke USB debugging authorizations and try again:
  Settings → Developer Options → Revoke USB Debugging Authorizations

---

## Building a Release APK (For Better Performance)

The current APK is a **debug build**, which is larger and slower. For daily use, build a release APK:

```cmd
cd C:\Users\chrah\Downloads\TC\diet_tracker
flutter build apk --release
```

The release APK will be at:
```
build\app\outputs\flutter-apk\app-release.apk
```

Release builds are smaller, faster, and optimized for production use.

---

## Uninstalling the App

**Via Device:**
- Go to **Settings → Apps → Diet Tracker → Uninstall**

**Via ADB:**
```cmd
adb uninstall com.diettracker.app
```

---

## Notes

- This is a **debug build** - it's larger and includes debugging symbols
- The default app icon is Flutter's logo (you can customize this later)
- All data is stored locally on your device in SQLite database
- No internet connection required to use the app
- Data persists even after closing the app

---

## Next Steps

After successfully installing and testing:
1. Consider customizing the app icon
2. Build a release version for better performance
3. Add your own ingredients and recipes
4. Start tracking your daily meals!

---

**Support**: If you encounter issues, check the Flutter documentation at https://docs.flutter.dev/deployment/android
