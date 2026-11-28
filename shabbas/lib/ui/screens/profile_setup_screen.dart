import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/bmi_calculator.dart';
import '../../data/profile_repository.dart';
import '../../models/user_profile.dart';
import 'week_meal_plan_screen.dart';

/// Shown once on first launch to collect the one-time profile details
/// that power BMI, target-weight progress and water intake elsewhere
/// in the app. Reused in "edit" mode (pops with the updated profile)
/// when opened from the main screen's profile action.
class ProfileSetupScreen extends StatefulWidget {
  final UserProfile? existingProfile;

  const ProfileSetupScreen({super.key, this.existingProfile});

  bool get isEditing => existingProfile != null;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const _bmiCalculator = BmiCalculator();
  static const _profileRepository = ProfileRepository();

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _weight = TextEditingController();
  final _heightFeet = TextEditingController();
  final _heightInches = TextEditingController();
  final _target = TextEditingController();
  final _bottleCapacity = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProfile;
    if (existing != null) {
      _name.text = existing.name;
      _weight.text = _trimZero(existing.startWeightKg);
      _heightFeet.text = existing.heightFeet.toString();
      _heightInches.text = existing.heightInches.toString();
      _target.text = _trimZero(existing.targetWeightKg);
      _bottleCapacity.text = _trimZero(existing.bottleCapacityLitre);
    }
  }

  String _trimZero(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _heightFeet.dispose();
    _heightInches.dispose();
    _target.dispose();
    _bottleCapacity.dispose();
    super.dispose();
  }

  double get _bmi {
    final weight = double.tryParse(_weight.text);
    if (weight == null) return 0;
    return _bmiCalculator.calculate(
      weightKg: weight,
      heightFeet: int.tryParse(_heightFeet.text) ?? 0,
      heightInches: int.tryParse(_heightInches.text) ?? 0,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final profile = UserProfile(
      name: _name.text.trim(),
      startWeightKg: double.parse(_weight.text),
      heightFeet: int.parse(_heightFeet.text),
      heightInches: int.tryParse(_heightInches.text) ?? 0,
      targetWeightKg: double.parse(_target.text),
      bottleCapacityLitre: double.parse(_bottleCapacity.text),
    );
    await _profileRepository.save(profile);

    if (!mounted) return;

    if (widget.isEditing) {
      Navigator.of(context).pop(profile);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => WeekMealPlanScreen(today: DateTime.now(), profile: profile),
        ),
      );
    }
  }

  String? _requiredNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    if (double.tryParse(value) == null) return 'Enter a number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bmi = _bmi;
    final category = _bmiCalculator.category(bmi);

    return Scaffold(
      appBar: widget.isEditing
          ? AppBar(title: const Text('Edit Profile'))
          : null,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              if (!widget.isEditing) ...[
                Center(
                  child: SvgPicture.asset(
                    'assets/brand/logo/shabbas-tagline-pill.svg',
                    height: 40,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Let's set up your plan",
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'A few one-time details to personalize your 9-week journey.',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Name'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Weight (kg)'),
                        validator: _requiredNumber,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _heightFeet,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Height (ft)'),
                              validator: _requiredNumber,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _heightInches,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Height (in)'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: bmi > 0
                            ? Padding(
                                key: const ValueKey('bmi'),
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  children: [
                                    Icon(Icons.monitor_weight_outlined,
                                        size: 18, color: Theme.of(context).colorScheme.secondary),
                                    const SizedBox(width: 6),
                                    Text('BMI ${bmi.toStringAsFixed(1)} · $category',
                                        style: textTheme.labelLarge),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(key: ValueKey('no-bmi')),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _target,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Target weight (kg)'),
                        validator: _requiredNumber,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _bottleCapacity,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Water bottle capacity (L)',
                        ),
                        validator: _requiredNumber,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: Text(widget.isEditing ? 'Save changes' : 'Start my 9-week plan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
