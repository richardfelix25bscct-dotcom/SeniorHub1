import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/daily_check_in.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class CheckInFormScreen extends StatefulWidget {
  const CheckInFormScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<CheckInFormScreen> createState() => _CheckInFormScreenState();
}

class _CheckInFormScreenState extends State<CheckInFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late MoodLevel _selectedMood;
  late final TextEditingController _systolicController;
  late final TextEditingController _diastolicController;
  late final TextEditingController _sugarController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.todayCheckIn;
    _selectedMood = existing?.moodLevel ?? MoodLevel.okay;
    _systolicController = TextEditingController(text: existing?.systolicBp?.toString() ?? '');
    _diastolicController = TextEditingController(text: existing?.diastolicBp?.toString() ?? '');
    _sugarController = TextEditingController(text: existing?.bloodSugar?.toString() ?? '');
    _weightController = TextEditingController(text: existing?.weightKg?.toString() ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _sugarController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final systolic = int.tryParse(_systolicController.text.trim());
    final diastolic = int.tryParse(_diastolicController.text.trim());
    final sugar = double.tryParse(_sugarController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    await widget.controller.saveCheckIn(
      moodLevel: _selectedMood,
      systolicBp: systolic,
      diastolicBp: diastolic,
      bloodSugar: sugar,
      weightKg: weight,
      notes: _notesController.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedMood == MoodLevel.needHelp
              ? 'Check-in saved. Please reach out to your primary contact if you need help now.'
              : 'Daily check-in saved.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Check-In')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            Text('How are you feeling today?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.0,
              children: MoodLevel.values.map((mood) {
                final selected = _selectedMood == mood;
                final moodColor = switch (mood) {
                  MoodLevel.great => AppTheme.successGreen,
                  MoodLevel.okay => colors.primary,
                  MoodLevel.low => AppTheme.warningAmber,
                  MoodLevel.needHelp => AppTheme.emergencyRed,
                };
                final icon = switch (mood) {
                  MoodLevel.great => Icons.sentiment_very_satisfied,
                  MoodLevel.okay => Icons.sentiment_satisfied,
                  MoodLevel.low => Icons.sentiment_dissatisfied,
                  MoodLevel.needHelp => Icons.support_agent,
                };
                return Material(
                  color: selected ? moodColor.withValues(alpha: 0.16) : colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: selected ? moodColor : colors.outlineVariant,
                      width: selected ? 2.2 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedMood = mood),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: moodColor, size: 28),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              mood.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: selected ? moodColor : colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Optional Vitals', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _systolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'BP Top (Sys)'),
                    validator: (v) => Validators.optionalPositiveInt(v, label: 'Systolic BP'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _diastolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'BP Bottom (Dia)'),
                    validator: (v) => Validators.optionalPositiveInt(v, label: 'Diastolic BP'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _sugarController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Blood sugar (mg/dL)'),
                    validator: (v) => Validators.optionalPositiveDouble(v, label: 'Blood sugar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    validator: (v) => Validators.optionalPositiveDouble(v, label: 'Weight'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Any symptoms, sleep quality, or activities',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Save Check-In'),
            ),
          ],
        ),
      ),
    );
  }
}
