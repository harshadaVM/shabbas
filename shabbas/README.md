# Shabbas

A personal 9-week health companion app — diet plan, weight & body tracking,
water intake, medicine reminders, and a menstrual cycle tracker, all stored
on the device with no account or server required.

## Features

- **Profile setup** — one-time setup for name, weight, height, target
  weight, and water bottle capacity, with a live BMI preview. Editable
  anytime.
- **9-week program** — all tracking screens are organized by week, with
  quick navigation and a default view of the current week.
- **Meal plan** — daily meal plans with shuffle, photo attachments per
  meal, and PDF export (full week or single day).
- **Grocery list** — auto-generated, deduplicated shopping list from the
  week's meals; check off items as you get them.
- **Weight & body progress** — BMI card, target-weight progress bar, and a
  weekly log of weight plus body measurements with trend indicators.
- **Water intake** — log daily bottles in litres, with daily and weekly
  totals.
- **Medicine reminders** — daily alarm reminders with optional photo,
  editable or deletable anytime.
- **Cycle tracker** — log period dates and daily flow notes, with gaps
  between cycles shown automatically.

## Data & privacy
Everything is stored locally on the device — there is no account, sign-in,
or network sync. Uninstalling the app removes all data.

## Tech stack
- Flutter / Dart, Material 3
- `image_picker` — camera/gallery photo capture
- `pdf` + `printing` — PDF generation and the share/print/save sheet
- `shared_preferences` + `path_provider` — local persistence
- `flutter_local_notifications` + `timezone` — daily medicine alarms

## Project structure
- `lib/models` — plain data classes (meal plans, profile, weekly entries, …)
- `lib/data` — business logic and persistence: generators, calculators
  (BMI, progress, water), repositories, PDF export — no Flutter UI code
- `lib/ui/screens` and `lib/ui/widgets` — presentation only, composed from
  the data layer above
- `lib/theme` — shared color palette and `ThemeData`

## Running the app
```
flutter pub get
flutter run
```

## Running the tests
```
flutter test
```
