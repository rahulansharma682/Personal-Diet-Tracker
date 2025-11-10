# Diet Tracker

A personal diet tracking mobile application for Android that allows you to track meals, manage custom recipes with ingredient-based nutrition calculation, and view weekly statistics and trends.

## Features

- **Ingredient Management**: Pre-loaded with 24 common ingredients. Add, edit, and delete custom ingredients with detailed nutritional information.
- **Custom Recipe Creation**: Create recipes by combining multiple ingredients with automatic nutrition calculation.
- **Meal Logging**: Track your meals throughout the day (breakfast, lunch, dinner, snacks).
- **Daily Statistics**: View your daily nutrition totals with an intuitive interface.
- **Weekly Analytics**: See weekly averages and calorie trends with charts.
- **Offline-First**: All data stored locally using SQLite - no internet required.

## Tech Stack

- **Framework**: Flutter
- **Database**: SQLite (via sqflite)
- **Charts**: fl_chart
- **State Management**: setState (simple approach for personal use)

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio
- Android SDK

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd diet_tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building APK

To build a release APK:

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

## Project Structure

```
lib/
├── models/              # Data models
│   ├── ingredient.dart
│   ├── recipe.dart
│   └── meal_log.dart
├── screens/            # UI screens
│   ├── home_screen.dart
│   ├── ingredients_screen.dart
│   ├── recipes_screen.dart
│   ├── stats_screen.dart
│   └── add_meal_screen.dart
├── services/           # Business logic
│   ├── database_service.dart
│   └── seed_data.dart
└── main.dart          # App entry point
```

## Usage

### Adding Ingredients

1. Navigate to "Ingredients" tab
2. Tap "Add Ingredient"
3. Enter nutritional information per serving size
4. Save

### Creating Recipes

1. Navigate to "Recipes" tab
2. Tap "Create Recipe"
3. Name your recipe and set servings
4. Add ingredients with quantities
5. Nutrition is automatically calculated

### Logging Meals

1. On the "Home" tab, tap "Log Meal"
2. Select meal type (breakfast, lunch, dinner, snack)
3. Choose from recipes or individual ingredients
4. Enter quantity and confirm

### Viewing Statistics

1. Navigate to "Stats" tab
2. View weekly averages and daily breakdown
3. See calorie trends on the chart
4. Navigate between weeks

## Pre-loaded Ingredients

The app comes with 24 common ingredients including:
- Proteins: Chicken breast, eggs, salmon, Greek yogurt, tofu
- Carbs: Rice, bread, oats, pasta, sweet potato
- Vegetables: Broccoli, spinach, tomato, carrot
- Fruits: Banana, apple, blueberries
- Fats & Nuts: Almonds, peanut butter, olive oil, avocado
- Dairy: Milk, cheddar cheese

## License

Personal use only

## Author

Personal project for diet tracking
