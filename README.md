# Meal Storage — Flutter Starter Project

An offline-first Android app starter for tracking shared meal-storage inventory,
daily lunch/dinner consumption, meal selection, reports, and manual backups.

## Build from an Android phone using GitHub

1. Create a new **public or private** GitHub repository named `meal-storage`.
2. Download and extract this ZIP on your phone.
3. Upload the **contents** of the extracted `meal_storage_flutter` folder to the
   repository root (not the parent folder).
4. Open the repository's **Actions** tab and run **Build Meal Storage APK**.
5. Download the APK from the completed workflow's Artifacts section.

## Local development

Requires Flutter 3.24+ and Android SDK.

```bash
flutter pub get
flutter analyze
flutter run
flutter build apk --release
```

## Current starter functionality

- SQLite local database; records survive app restarts.
- Inventory item add/edit/delete with quantities in pieces.
- Lunch and dinner consumption records.
- Stock is deducted when a consumption record is saved.
- Editing/deleting a consumption record reverses the old deduction before
  applying the updated quantity.
- Dashboard stock total and low-stock red warning (<20 pieces).
- Daily average consumption setting and estimated depletion / Bazar dates.
- Creamy White and Black + Green Neon themes.
- Basic random meal selector (selection does not deduct stock).
- JSON backup export and restore using a selected backup file.
- Basic PDF report export/print.
- Stock movement history table.

## Important notes

This is a functional starter foundation, not a fully polished release.
The smart reminder notification scheduling and advanced analytics/calendar
views are represented in the project structure and should be completed and
tested on a real Android device before production use. Always keep a backup
before testing restore or destructive actions.

The app uses Android local storage only. It does not sync automatically
between devices. Use Backup & Restore to move data to another phone.
