import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/appointment.dart';
import '../providers/senior_hub_controller.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final SeniorHubController controller;
  final Appointment? existing;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _providerController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  late DateTime _selectedDateTime;

  @override
  void initState() {
    super.initState();
    final appt = widget.existing;
    _titleController = TextEditingController(text: appt?.title ?? '');
    _providerController = TextEditingController(text: appt?.providerName ?? '');
    _locationController = TextEditingController(text: appt?.location ?? '');
    _notesController = TextEditingController(text: appt?.notes ?? '');
    final now = DateTime.now();
    _selectedDateTime = appt?.scheduledAt ?? DateTime(now.year, now.month, now.day + 1, 10, 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _providerController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (date == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (time == null) return;
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    if (existing != null) {
      await widget.controller.saveAppointment(
        existing.copyWith(
          title: _titleController.text.trim(),
          providerName: _providerController.text.trim(),
          location: _locationController.text.trim(),
          scheduledAt: _selectedDateTime,
          notes: _notesController.text.trim(),
        ),
      );
    } else {
      await widget.controller.createAppointment(
        title: _titleController.text,
        providerName: _providerController.text,
        location: _locationController.text,
        scheduledAt: _selectedDateTime,
        notes: _notesController.text,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Appointment' : 'Add Appointment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Appointment title',
                hintText: 'e.g., Heart Check-up',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => Validators.requiredText(v, label: 'Title'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _providerController,
              decoration: const InputDecoration(
                labelText: 'Doctor or person',
                hintText: 'e.g., Dr. Anita Sharma',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.requiredText(v, label: 'Doctor or person'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location (optional)',
                hintText: 'Clinic name or address',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(DateFormatters.shortDate(_selectedDateTime)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(DateFormatters.formatTime(_selectedDateTime)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Preparation notes (optional)',
                hintText: 'e.g., Bring blood pressure diary',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Save Changes' : 'Save Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
