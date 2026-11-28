import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/meal_image_picker.dart';
import '../../data/medicine_alarm_scheduler.dart';
import '../../data/medicine_repository.dart';
import '../../models/medicine_reminder.dart';
import '../../theme/shabbas_colors.dart';

const _medicineIconAsset = 'assets/brand/feature-icons/icon-medicine.svg';

/// Lets the user tap the medicine icon to add a reminder (name, optional
/// photo, daily alarm time); the alarm notification fires at that time
/// every day via [MedicineAlarmScheduler].
class MedicineScreen extends StatefulWidget {
  final MedicineRepository repository;
  final MealImagePicker imagePicker;

  const MedicineScreen({
    super.key,
    this.repository = const MedicineRepository(),
    this.imagePicker = const MealImagePicker(),
  });

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  List<MedicineReminder> _reminders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    MedicineAlarmScheduler.init();
    _load();
  }

  Future<void> _load() async {
    final data = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _reminders = data;
      _loading = false;
    });
  }

  Future<void> _openForm({MedicineReminder? existing}) async {
    final result = await showModalBottomSheet<MedicineReminder>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MedicineFormSheet(existing: existing, imagePicker: widget.imagePicker),
    );
    if (result == null) return;

    setState(() {
      final index = _reminders.indexWhere((r) => r.id == result.id);
      if (index >= 0) {
        _reminders = List.of(_reminders)..[index] = result;
      } else {
        _reminders = [..._reminders, result];
      }
    });
    await widget.repository.save(_reminders);
    await MedicineAlarmScheduler.schedule(result);
  }

  Future<void> _delete(MedicineReminder reminder) async {
    setState(() => _reminders = _reminders.where((r) => r.id != reminder.id).toList());
    await widget.repository.save(_reminders);
    await MedicineAlarmScheduler.cancel(reminder.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(_medicineIconAsset, width: 40, height: 40),
            const SizedBox(width: 12),
            const Text('Medicine'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _AddMedicineTile(onTap: () => _openForm()),
                const SizedBox(height: 20),
                if (_reminders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No medicine reminders yet. Tap the icon above to add one.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  for (final reminder in _reminders)
                    _MedicineReminderCard(
                      key: ValueKey(reminder.id),
                      reminder: reminder,
                      onTap: () => _openForm(existing: reminder),
                      onDelete: () => _delete(reminder),
                    ),
              ],
            ),
    );
  }
}

class _AddMedicineTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddMedicineTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShabbasColors.butter,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              SvgPicture.asset(_medicineIconAsset, width: 64, height: 64),
              const SizedBox(height: 10),
              Text('Tap to add a medicine reminder', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineReminderCard extends StatelessWidget {
  final MedicineReminder reminder;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MedicineReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: reminder.photoPath != null
              ? Image.file(File(reminder.photoPath!), width: 48, height: 48, fit: BoxFit.cover)
              : Container(
                  width: 48,
                  height: 48,
                  color: ShabbasColors.butter,
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(_medicineIconAsset, width: 32, height: 32),
                ),
        ),
        title: Text(reminder.name),
        subtitle: Text('Daily at ${reminder.time.format(context)}'),
        trailing: IconButton(
          tooltip: 'Delete reminder',
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _MedicineFormSheet extends StatefulWidget {
  final MedicineReminder? existing;
  final MealImagePicker imagePicker;

  const _MedicineFormSheet({required this.existing, required this.imagePicker});

  @override
  State<_MedicineFormSheet> createState() => _MedicineFormSheetState();
}

class _MedicineFormSheetState extends State<_MedicineFormSheet> {
  final _name = TextEditingController();
  String? _photoPath;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _name.text = existing.name;
      _photoPath = existing.photoPath;
      _time = existing.time;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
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
    setState(() => _photoPath = path);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    setState(() => _time = picked);
  }

  void _save() {
    final name = _name.text.trim();
    final time = _time;
    if (name.isEmpty || time == null) return;

    Navigator.of(context).pop(
      MedicineReminder(
        id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
        name: name,
        time: time,
        photoPath: _photoPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _name.text.trim().isNotEmpty && _time != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Add medicine reminder' : 'Edit medicine reminder',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: ClipOval(
                  child: _photoPath != null
                      ? Image.file(File(_photoPath!), width: 96, height: 96, fit: BoxFit.cover)
                      : Container(
                          width: 96,
                          height: 96,
                          color: ShabbasColors.butter,
                          padding: const EdgeInsets.all(20),
                          child: SvgPicture.asset(_medicineIconAsset, width: 56, height: 56),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('Tap to add a photo (optional)', style: Theme.of(context).textTheme.bodySmall),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Medicine name'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm),
              title: const Text('Alarm time'),
              subtitle: Text(
                _time == null ? 'Not set · repeats daily' : '${_time!.format(context)} · repeats daily',
              ),
              onTap: _pickTime,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: canSave ? _save : null,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
