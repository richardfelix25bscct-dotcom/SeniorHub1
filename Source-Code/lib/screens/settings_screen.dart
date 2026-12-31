import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../utils/validators.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/section_header.dart';
import 'auth_screen.dart';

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
      SnackBar(content: Text(widget.controller.strings.profileSavedMsg)),
    );
  }

  Future<void> _configurePin() async {
    final s = widget.controller.strings;
    final pinController = TextEditingController();
    String? errorText;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(widget.controller.profile.hasCaregiverPin ? s.changePin : s.setPin),
          content: TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: s.pinFieldLabel,
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () {
                final err = Validators.pinCode(pinController.text);
                if (err != null) {
                  setState(() => errorText = s.pinMustBe4DigitsMsg);
                  return;
                }
                Navigator.of(ctx).pop(true);
              },
              child: Text(s.save),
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
        SnackBar(content: Text(widget.controller.strings.caregiverPinLocked)),
      );
    }
  }

  Future<void> _removePin() async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    await widget.controller.clearCaregiverPin();
  }

  Future<void> _resetDemo() async {
    final s = widget.controller.strings;
    final confirmed = await showConfirmDialog(
      context,
      title: s.resetDemoTitle,
      message: s.resetDemoMessage,
      confirmLabel: s.resetConfirm,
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
        SnackBar(content: Text(widget.controller.strings.sampleRestoredMsg)),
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
        final s = controller.strings;

        return Scaffold(
          appBar: AppBar(title: Text(s.settingsTitle)),
          body: ListView(
            padding: const EdgeInsets.all(AppConstants.screenPaddingH),
            children: [
              SectionHeader(title: s.languageSection),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.languageDescription,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'en',
                              icon: Icon(Icons.language),
                              label: Text('English'),
                            ),
                            ButtonSegment(
                              value: 'ta',
                              icon: Icon(Icons.translate),
                              label: Text('தமிழ்'),
                            ),
                          ],
                          selected: {controller.languageCode},
                          onSelectionChanged: (v) => controller.setLanguageCode(v.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.displaySection),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.appearanceLabel, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(value: 'system', label: Text(s.themeSystem)),
                          ButtonSegment(value: 'light', label: Text(s.themeLight)),
                          ButtonSegment(value: 'dark', label: Text(s.themeDark)),
                        ],
                        selected: {profile.themeMode},
                        onSelectionChanged: (v) => controller.setThemeMode(v.first),
                      ),
                      const SizedBox(height: 18),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.highContrastTitle, style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text(s.highContrastSubtitle),
                        value: controller.highContrast,
                        onChanged: controller.setHighContrast,
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(s.textSizeLabel, style: Theme.of(context).textTheme.titleMedium),
                          ),
                          Text(
                            s.textScaleName(profile.textScale),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Semantics(
                            button: true,
                            label: s.decreaseTextSize,
                            child: IconButton.outlined(
                              tooltip: s.decreaseTextSize,
                              onPressed: profile.textScale > AppConstants.minTextScale
                                  ? () => controller.setTextScale(profile.textScale - AppConstants.textScaleStep)
                                  : null,
                              icon: const Text('A-', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              min: AppConstants.minTextScale,
                              max: AppConstants.maxTextScale,
                              divisions: 5,
                              value: profile.textScale.clamp(
                                AppConstants.minTextScale,
                                AppConstants.maxTextScale,
                              ),
                              label: '${(profile.textScale * 100).round()}%',
                              semanticFormatterCallback: (value) =>
                                  '${(value * 100).round()} percent',
                              onChanged: controller.setTextScale,
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: s.increaseTextSize,
                            child: IconButton.outlined(
                              tooltip: s.increaseTextSize,
                              onPressed: profile.textScale < AppConstants.maxTextScale
                                  ? () => controller.setTextScale(profile.textScale + AppConstants.textScaleStep)
                                  : null,
                              icon: const Text('A+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: controller.highContrast
                                ? Theme.of(context).colorScheme.outline
                                : Theme.of(context).colorScheme.outlineVariant,
                            width: controller.highContrast ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.textPreviewLabel,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(s.textPreviewSample, style: Theme.of(context).textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.profileSection),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _fullNameController,
                        decoration: InputDecoration(labelText: s.fullNameLabel),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _preferredNameController,
                        decoration: InputDecoration(labelText: s.preferredNameLabel),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _bloodTypeController,
                        decoration: InputDecoration(labelText: s.bloodTypeLabel),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _allergiesController,
                        decoration: InputDecoration(labelText: s.allergiesLabel),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _conditionsController,
                        decoration: InputDecoration(labelText: s.conditionsLabel),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _physicianController,
                        decoration: InputDecoration(labelText: s.physicianLabel),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveProfile,
                          icon: const Icon(Icons.save),
                          label: Text(s.saveProfileButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.caregiverPinSection),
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
                                ? s.caregiverPinUnlocked
                                : s.caregiverPinLocked)
                            : s.caregiverPinHint,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: _configurePin,
                            icon: const Icon(Icons.lock_outline),
                            label: Text(profile.hasCaregiverPin ? s.changePin : s.setPin),
                          ),
                          if (profile.hasCaregiverPin && controller.isCaregiverUnlocked)
                            OutlinedButton.icon(
                              onPressed: controller.lockCaregiverMode,
                              icon: const Icon(Icons.lock),
                              label: Text(s.lockNow),
                            ),
                          if (profile.hasCaregiverPin)
                            TextButton(
                              onPressed: _removePin,
                              child: Text(s.removePin),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.isTamil ? 'கணக்கு & கிளவுட் ஒத்திசைவு' : 'Account & Cloud Sync'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.isCloudSignedIn
                            ? (s.isTamil
                                ? 'உள்நுழைந்துள்ளது: ${controller.cloudUserEmail ?? ''}'
                                : 'Signed in as ${controller.cloudUserEmail ?? ''}')
                            : (s.isTamil
                                ? 'உங்கள் பிடித்தவை மற்றும் ஆவண நிலையை சாதனங்களுக்கிடையே ஒத்திசைக்க உள்நுழையுங்கள்.'
                                : 'Sign in with Supabase to sync favourites and checklist progress across devices.'),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: controller.isCloudSignedIn
                            ? [
                                FilledButton.tonalIcon(
                                  onPressed: controller.syncFromCloud,
                                  icon: const Icon(Icons.sync),
                                  label: Text(s.isTamil ? 'இப்போது ஒத்திசை' : 'Sync Now'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: controller.signOutCloud,
                                  icon: const Icon(Icons.logout),
                                  label: Text(s.isTamil ? 'வெளியேறு' : 'Sign Out'),
                                ),
                              ]
                            : [
                                FilledButton.tonalIcon(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => AuthScreen(
                                        authService: controller.authService,
                                        isTamil: s.isTamil,
                                        onSignedIn: controller.syncFromCloud,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.login),
                                  label: Text(s.isTamil ? 'உள்நுழைய / பதிவு செய்' : 'Sign In / Create Account'),
                                ),
                              ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.dataSection),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _resetDemo,
                icon: const Icon(Icons.restore),
                label: Text(s.restoreDemoData),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
