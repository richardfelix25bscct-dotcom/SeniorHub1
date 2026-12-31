import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _preferredNameController;
  late final TextEditingController _bloodTypeController;
  late final TextEditingController _allergiesController;
  late final TextEditingController _conditionsController;
  late final TextEditingController _physicianController;

  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _fullNameController = TextEditingController(text: p.fullName);
    _preferredNameController = TextEditingController(text: p.preferredName);
    _bloodTypeController = TextEditingController(text: p.bloodType);
    _allergiesController = TextEditingController(text: p.allergies);
    _conditionsController = TextEditingController(text: p.conditions);
    _physicianController = TextEditingController(text: p.primaryPhysician);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _preferredNameController.dispose();
    _bloodTypeController.dispose();
    _allergiesController.dispose();
    _conditionsController.dispose();
    _physicianController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    final p = widget.controller.profile;
    await widget.controller.updateProfile(
      p.copyWith(
        fullName: _fullNameController.text.trim(),
        preferredName: _preferredNameController.text.trim(),
        bloodType: _bloodTypeController.text.trim(),
        allergies: _allergiesController.text.trim(),
        conditions: _conditionsController.text.trim(),
        primaryPhysician: _physicianController.text.trim(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile & Medical ID saved.')),
    );
  }

  Future<void> _configurePin() async {
    final pinController = TextEditingController();
    String? errorText;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(widget.controller.profile.hasCaregiverPin ? 'Change Caregiver PIN' : 'Set Caregiver PIN'),
          content: TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'New 4-digit PIN',
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final err = Validators.pinCode(pinController.text);
                if (err != null) {
                  setState(() => errorText = err);
                  return;
                }
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Save PIN'),
            ),
          ],
        ),
      ),
    );
    final pinValue = pinController.text.trim();
    pinController.dispose();
    if (saved == true) {
      await widget.controller.setCaregiverPin(pinValue);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Caregiver PIN enabled and locked.')),
      );
    }
  }

  Future<void> _removePin() async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    await widget.controller.clearCaregiverPin();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Caregiver PIN removed.')),
    );
  }

  Future<void> _resetDemo() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset demo data?',
      message: 'This restores the original sample medications, appointments, contacts, and check-ins.',
      confirmLabel: 'Reset Data',
      destructive: true,
    );
    if (confirmed) {
      await widget.controller.resetDemoData();
      if (!mounted) return;
      final p = widget.controller.profile;
      _fullNameController.text = p.fullName;
      _preferredNameController.text = p.preferredName;
      _bloodTypeController.text = p.bloodType;
      _allergiesController.text = p.allergies;
      _conditionsController.text = p.conditions;
      _physicianController.text = p.primaryPhysician;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample data restored.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final profile = controller.profile;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings & Accessibility')),
          body: ListView(
            padding: const EdgeInsets.all(AppConstants.screenPaddingH),
            children: [
              const SectionHeader(title: 'Display & Text Size'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'system', label: Text('System')),
                          ButtonSegment(value: 'light', label: Text('Light')),
                          ButtonSegment(value: 'dark', label: Text('Dark')),
                        ],
                        selected: {profile.themeMode},
                        onSelectionChanged: (v) => controller.setThemeMode(v.first),
                      ),
                      const SizedBox(height: 18),
                      Text('Text Size', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      SegmentedButton<double>(
                        segments: AppConstants.textScaleOptions
                            .map(
                              (scale) => ButtonSegment<double>(
                                value: scale,
                                label: Text(AppConstants.textScaleLabel(scale)),
                              ),
                            )
                            .toList(),
                        selected: {profile.textScale},
                        onSelectionChanged: (v) => controller.setTextScale(v.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Profile & Medical ID'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _fullNameController,
                        decoration: const InputDecoration(labelText: 'Full name'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _preferredNameController,
                        decoration: const InputDecoration(labelText: 'Preferred greeting name'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _bloodTypeController,
                        decoration: const InputDecoration(labelText: 'Blood type'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _allergiesController,
                        decoration: const InputDecoration(labelText: 'Allergies'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _conditionsController,
                        decoration: const InputDecoration(labelText: 'Medical conditions'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _physicianController,
                        decoration: const InputDecoration(labelText: 'Primary physician'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveProfile,
                          icon: const Icon(Icons.save),
                          label: const Text('Save Profile & Medical ID'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Caregiver Mode PIN'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.hasCaregiverPin
                            ? (controller.isCaregiverUnlocked
                                ? 'PIN is set (currently unlocked for edits).'
                                : 'PIN is set and locked to prevent accidental edits.')
                            : 'Optional 4-digit PIN to guard medication, appointment, and contact edits.',
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: _configurePin,
                            icon: const Icon(Icons.lock_outline),
                            label: Text(profile.hasCaregiverPin ? 'Change PIN' : 'Set PIN'),
                          ),
                          if (profile.hasCaregiverPin && controller.isCaregiverUnlocked)
                            OutlinedButton.icon(
                              onPressed: controller.lockCaregiverMode,
                              icon: const Icon(Icons.lock),
                              label: const Text('Lock Now'),
                            ),
                          if (profile.hasCaregiverPin)
                            TextButton(
                              onPressed: _removePin,
                              child: const Text('Remove PIN'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Data'),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _resetDemo,
                icon: const Icon(Icons.restore),
                label: const Text('Restore Sample Demo Data'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
