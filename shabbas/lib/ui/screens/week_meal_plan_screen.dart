import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';

import '../../data/date_formatting.dart';
import '../../data/grocery_list_generator.dart';
import '../../data/meal_image_picker.dart';
import '../../data/meal_photo_repository.dart';
import '../../data/meal_photo_store.dart';
import '../../data/meal_plan_generator.dart';
import '../../data/meal_plan_pdf_exporter.dart';
import '../../data/meal_plan_repository.dart';
import '../../data/program_calendar.dart';
import '../../models/day_meal_plan.dart';
import '../../models/user_profile.dart';
import '../widgets/day_meal_card.dart';
import '../widgets/extras_card.dart';
import '../widgets/shabbas_app_bar_logo.dart';
import '../widgets/week_navigator_bar.dart';
import 'cycle_tracker_screen.dart';
import 'grocery_list_screen.dart';
import 'medicine_screen.dart';
import 'profile_setup_screen.dart';
import 'progress_screen.dart';
import 'water_intake_screen.dart';

class WeekMealPlanScreen extends StatefulWidget {
  final DateTime today;
  final UserProfile profile;
  final MealPlanGenerator generator;
  final GroceryListGenerator groceryListGenerator;
  final MealImagePicker imagePicker;
  final MealPlanPdfExporter pdfExporter;
  final MealPhotoRepository photoRepository;

  WeekMealPlanScreen({
    super.key,
    required this.today,
    required this.profile,
    MealPlanGenerator? generator,
    this.groceryListGenerator = const GroceryListGenerator(),
    this.imagePicker = const MealImagePicker(),
    this.pdfExporter = const MealPlanPdfExporter(),
    this.photoRepository = const MealPhotoRepository(),
  }) : generator = generator ?? MealPlanGenerator();

  @override
  State<WeekMealPlanScreen> createState() => _WeekMealPlanScreenState();
}

class _WeekMealPlanScreenState extends State<WeekMealPlanScreen> {
  final _photoStore = MealPhotoStore();
  final Map<int, List<DayMealPlan>> _weeksCache = {};

  late UserProfile _profile;
  late int _weekIndex;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _weekIndex = ProgramCalendar.weekIndexForDate(widget.today);
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final data = await widget.photoRepository.load();
    if (!mounted) return;
    setState(() => _photoStore.loadAll(data));
  }

  /// Each program week is shuffled once per session and cached, so
  /// navigating away and back shows the same meals (and keeps photos
  /// meaningful) without re-rolling every rebuild.
  List<DayMealPlan> get _days {
    return _weeksCache.putIfAbsent(
      _weekIndex,
      () => widget.generator.generateWeek(ProgramCalendar.mondayForWeek(_weekIndex)),
    );
  }

  void _shuffle() {
    setState(() {
      _weeksCache[_weekIndex] =
          widget.generator.generateWeek(ProgramCalendar.mondayForWeek(_weekIndex));
      _photoStore.clearWeek(_weekIndex);
    });
    widget.photoRepository.save(_photoStore.all);
  }

  void _openGroceryList() {
    final items = widget.groceryListGenerator.fromWeek(_days);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GroceryListScreen(items: items)),
    );
  }

  void _openProgress() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProgressScreen(profile: _profile, today: widget.today),
      ),
    );
  }

  void _openWaterIntake() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WaterIntakeScreen(profile: _profile, today: widget.today),
      ),
    );
  }

  void _openMedicine() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MedicineScreen()),
    );
  }

  void _openCycleTracker() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CycleTrackerScreen(today: widget.today)),
    );
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute(builder: (_) => ProfileSetupScreen(existingProfile: _profile)),
    );
    if (updated != null) {
      setState(() => _profile = updated);
    }
  }

  Map<String, String> _photosForDay(int dayIndex) {
    final result = <String, String>{};
    for (final entry in _days[dayIndex].entries) {
      final path = _photoStore.pathFor(_weekIndex, dayIndex, entry.key);
      if (path != null) result[entry.key] = path;
    }
    return result;
  }

  /// Translates the store's global "week|day|label" keys into the
  /// "day|label" keys the PDF exporter expects, scoped to one week.
  Map<String, String> _exportKeysForWeek(int weekIndex) {
    final result = <String, String>{};
    for (final entry in _photoStore.all.entries) {
      final parts = entry.key.split('|');
      if (parts.length == 3 && parts[0] == weekIndex.toString()) {
        result['${parts[1]}|${parts[2]}'] = entry.value;
      }
    }
    return result;
  }

  Future<void> _pickImageFor(int dayIndex, String mealLabel) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final path = await widget.imagePicker.pick(source);
    if (path == null) return;

    setState(() => _photoStore.set(_weekIndex, dayIndex, mealLabel, path));
    widget.photoRepository.save(_photoStore.all);
  }

  Future<void> _exportPdf() async {
    final bytes = await widget.pdfExporter.build(
      week: _days,
      photoPathsByKey: _exportKeysForWeek(_weekIndex),
    );
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'meal_plan_${formatDate(_days.first.date)}.pdf',
    );
  }

  Future<void> _exportDay(int dayIndex) async {
    final day = _days[dayIndex];
    final bytes = await widget.pdfExporter.buildDay(
      day: day,
      dayIndex: dayIndex,
      weekStart: _days.first.date,
      weekEnd: _days.last.date,
      photoPathsByKey: _exportKeysForWeek(_weekIndex),
    );
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'meal_plan_${formatDate(day.date)}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    const repository = MealPlanRepository();
    final days = _days;

    return Scaffold(
      appBar: AppBar(
        title: const ShabbasAppBarLogo(),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            icon: const Icon(Icons.person_outline),
            onPressed: _openEditProfile,
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exportPdf,
          ),
          IconButton(
            tooltip: 'Water intake',
            icon: const Icon(Icons.water_drop_outlined),
            onPressed: _openWaterIntake,
          ),
          IconButton(
            tooltip: 'Weight & body progress',
            icon: const Icon(Icons.monitor_weight_outlined),
            onPressed: _openProgress,
          ),
          IconButton(
            tooltip: 'Grocery list',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: _openGroceryList,
          ),
          IconButton(
            tooltip: 'Medicine reminders',
            icon: const Icon(Icons.medication_outlined),
            onPressed: _openMedicine,
          ),
          IconButton(
            tooltip: 'Cycle tracker',
            icon: SvgPicture.asset(
              'assets/brand/feature-icons/icon-cycle.svg',
              width: 24,
              height: 24,
            ),
            onPressed: _openCycleTracker,
          ),
          IconButton(
            tooltip: 'Shuffle meal combinations',
            icon: const Icon(Icons.shuffle),
            onPressed: _shuffle,
          ),
        ],
      ),
      body: Column(
        children: [
          WeekNavigatorBar(
            weekIndex: _weekIndex,
            totalWeeks: ProgramCalendar.totalWeeks,
            dateRangeLabel: '${formatDate(days.first.date)} - ${formatDate(days.last.date)}',
            onWeekChanged: (i) => setState(() => _weekIndex = i),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: ListView.builder(
                key: ValueKey(_weekIndex),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: days.length + 1,
                itemBuilder: (context, index) {
                  if (index == days.length) {
                    return ExtrasCard(
                      snackingOptions: repository.snackingOptions,
                      sweetCravingOptions: repository.sweetCravingOptions,
                    );
                  }
                  return DayMealCard(
                    plan: days[index],
                    photosByLabel: _photosForDay(index),
                    onPickImage: (label) => _pickImageFor(index, label),
                    onExportDay: () => _exportDay(index),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
