# Shabbas

Shabbas is a personal 9-week health companion: a guided diet plan with daily
meal photos and PDF export, weight & body measurement tracking, water intake
logging, medicine reminders, and a menstrual cycle tracker — all stored on
the device, no account or server required.

## Features

### One-time profile setup
On first launch, Shabbas collects a one-time profile: name, starting weight,
height (ft/in), target weight, and water bottle capacity (L). A live BMI
preview appears as you fill it in. The profile can be revisited anytime via
the **Edit profile** icon in the main app bar.

### 9-week program
Every tracking screen (meal plan, progress, water intake) is organized
around a fixed 9-week program starting **Monday, 30 Nov 2026**. A
`‹ Week X of 9 ›` bar lets you move between weeks, and each screen opens on
the week containing today's date by default.

### Weekly meal plan
- Each day shows a full daily plan (Early Morning through At Night) built
  from document-defined meal combinations, respecting the original
  day-count ratios (e.g. a breakfast option used 3 days/week stays used
  3 days/week even after shuffling).
- **Shuffle** re-rolls the current week's combinations while keeping those
  ratios intact.
- **Food photos**: tap any meal to take a photo or choose one from the
  gallery; it's attached to that exact meal slot.
- **PDF export**: export the whole visible week, or just a single day (the
  day's export button appears once that day has at least one photo
  attached), including the week range, weekday, date, each meal's text, and
  its photo.

### Grocery list
Generates a deduplicated shopping list from the current week's meal
combinations. Tick an item once you already have it at home and it
disappears from the list — once everything is ticked, it shows
**"Shopping Done!"**.

### Weight & body progress
- A read-only BMI card computed from your profile height and the most
  recently logged weight.
- A target-weight progress bar animating toward your one-time target.
- A weekly log (one entry per program week) for weight plus five body
  measurements in inches (waist, chest, hips, arms, thighs), with a
  green/red status icon showing whether that week moved toward or away
  from your target.

### Water intake
Log bottles drunk per day, measured in **litres only**, using the bottle
size set in your profile. Each day shows total litres for that day, and the
week shows a running litre total.

### Medicine reminders
Add a medicine with an optional photo and a daily alarm time; a local
notification fires at that time every day until the reminder is edited or
deleted.

### Cycle tracker
Log period start/end dates and a daily flow note for each day in range.
Cycles are listed chronologically with the gap between consecutive periods
shown between entries.

## Data & privacy
Everything is stored locally on the device (`shared_preferences` for
structured data, the app's own documents directory for photos) — there is
no account, sign-in, or network sync. Uninstalling the app removes all data.

## Tech stack
- Flutter / Dart, Material 3, custom Shabbas brand theme (Baloo2 / Mukta
  fonts, SVG brand assets)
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
- `lib/theme` — the shared Shabbas color palette and `ThemeData`

## Running the app
```
flutter pub get
flutter run
```

## Running the tests
```
flutter test
```
