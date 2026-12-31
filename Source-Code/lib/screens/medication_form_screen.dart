import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/medication.dart';
import '../providers/senior_hub_controller.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';

class MedicationFormScreen extends StatefulWidget {
  const MedicationFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final SeniorHubController controller;
  final Medication? existing;

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _instructionsController;
  late final TextEditingController _quantityController;
  late String _frequency;
  late List<String> _times;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final med = widget.existing;
    _nameController = TextEditingController(text: med?.name ?? '');
    _dosageController = TextEditingController(text: med?.dosage ?? '');
    _instructionsController = TextEditingController(text: med?.instructions ?? '');
    _quantityController = TextEditingController(text: (med?.remainingQuantity ?? 30).toString());
    _frequency = med?.frequency ?? 'Daily';
    _times = List<String>.from(med?.scheduledTimes ?? ['08:00']);
    _isActive = med?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (!_times.contains(formatted)) {
      setState(() {
        _times = [..._times, formatted]..sort();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one scheduled time.')),
      );
      return;
    }
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final existing = widget.existing;
    if (existing != null) {
      await widget.controller.saveMedication(
        existing.copyWith(
          name: _nameController.text.trim(),
          dosage: _dosageController.text.trim(),
          instructions: _instructionsController.text.trim(),
          frequency: _frequency,
          scheduledTimes: _times,
          remainingQuantity: quantity,
          isActive: _isActive,
        ),
      );
    } else {
      await widget.controller.createMedication(
        name: _nameController.text,
        dosage: _dosageController.text,
        instructions: _instructionsController.text,
        frequency: _frequency,
        scheduledTimes: _times,
        remainingQuantity: quantity,
        isActive: _isActive,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Medication' : 'Add Medication')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medication name',
                hintText: 'e.g., Lisinopril',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.requiredText(v, label: 'Medication name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage',
                hintText: 'e.g., 10 mg tablet',
              ),
              validator: (v) => Validators.requiredText(v, label: 'Dosage'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _instructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Instructions (optional)',
                hintText: 'e.g., Take with water after breakfast',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Remaining pills / doses',
              ),
              validator: (v) => Validators.optionalPositiveInt(v, label: 'Remaining quantity'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: const InputDecoration(labelText: 'Frequency'),
              items: const [
                DropdownMenuItem(value: 'Daily', child: Text('Daily')),
                DropdownMenuItem(value: 'As Needed', child: Text('As Needed')),
                DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _frequency = value);
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text('Scheduled Times', style: Theme.of(context).textTheme.titleMedium),
                ),
                TextButton.icon(
                  onPressed: _addTime,
                  icon: const Icon(Icons.add_alarm),
                  label: const Text('Add time'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _times
                  .map(
                    (t) => InputChip(
                      label: Text(DateFormatters.timeFrom24h(t)),
                      onDeleted: _times.length > 1
                          ? () => setState(() => _times = _times.where((x) => x != t).toList())
                          : null,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active medication'),
              subtitle: const Text('Turn off to pause this medication from Today'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Save Changes' : 'Save Medication'),
            ),
          ],
        ),
      ),
    );
  }
}
