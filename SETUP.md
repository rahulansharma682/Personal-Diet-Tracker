# Setup Guide - Diet Tracker App

## Quick Start

### 1. Verify Flutter Installation

Open a terminal and run:
```bash
flutter doctor
```

Make sure you have:
- ✓ Flutter SDK
- ✓ Android toolchain
- ✓ Android Studio

### 2. Navigate to Project

```bash
cd /mnt/c/Users/chrah/Downloads/TC/diet_tracker
```

### 3. Install Dependencies

```bash
flutter pub get
```

This will download all required packages:
- sqflite (SQLite database)
- provider (state management)
- intl (date formatting)
- fl_chart (charts for statistics)

### 4. Connect Your Android Device

**Option A: Physical Device**
1. Enable Developer Options on your Android phone
2. Enable USB Debugging
3. Connect phone via USB
4. Verify connection: `flutter devices`

**Option B: Android Emulator**
1. Open Android Studio
2. Go to Tools > Device Manager
3. Create or start an Android Virtual Device (AVD)
4. Verify: `flutter devices`

### 5. Run the App

```bash
flutter run
```

The app will build and install on your device/emulator.

### 6. Build APK (Optional)

To create an installable APK file:

```bash
flutter build apk --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

You can copy this APK to your phone and install it directly.

## Troubleshooting

### "No devices found"
- Make sure your phone is connected and USB debugging is enabled
- Or start an Android emulator from Android Studio

### "flutter: command not found"
- Add Flutter to your PATH
- On Windows (WSL): `/mnt/c/flutter/bin/flutter`

### Build errors
```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

### Android license issues
```bash
flutter doctor --android-licenses
```

## What to Expect

When you first open the app:

1. **Home Screen**: Empty initially - tap "Log Meal" to add your first meal
2. **Ingredients Tab**: 24 pre-loaded ingredients (chicken, rice, eggs, etc.)
3. **Recipes Tab**: Empty - create your first recipe using the ingredients
4. **Stats Tab**: Shows weekly view (will be empty until you log meals)

## Testing the App

Try this workflow:
1. Go to **Recipes** → Create a recipe (e.g., "Chicken Rice Bowl")
   - Add Chicken Breast (150g)
   - Add Brown Rice (100g)
   - Add Broccoli (50g)
   - Set servings to 1
   - Save

2. Go to **Home** → Log Meal
   - Select "Lunch"
   - Choose your recipe
   - Enter 1 serving
   - Confirm

3. Go to **Stats**
   - See your daily and weekly nutrition summary
   - View the calorie trend chart

## Next Steps

- Add your own custom ingredients
- Create your favorite recipes
- Start tracking your daily meals
- Monitor your weekly nutrition trends

Enjoy tracking your diet!
