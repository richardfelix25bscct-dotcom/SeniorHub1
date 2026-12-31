import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

Future<void> showEmergencySheet(BuildContext context, SeniorHubController controller) async {
  HapticFeedback.mediumImpact();
  final profile = controller.profile;
  final primary = controller.primaryContact;
  final colors = Theme.of(context).colorScheme;
  final s = controller.strings;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.emergency, color: AppTheme.emergencyRed, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.emergencyBannerTitle, style: Theme.of(ctx).textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _NumberTile(
              title: s.emergencyServices,
              subtitle: s.emergencyImmediateHelp,
              number: AppConstants.emergencyFallbackNumber,
              accent: AppTheme.emergencyRed,
              strings: s,
            ),
            if (primary != null) ...[
              const SizedBox(height: 10),
              _NumberTile(
                title: primary.name,
                subtitle: primary.relationship,
                number: primary.phoneNumber,
                accent: colors.primary,
                strings: s,
              ),
            ],
            const SizedBox(height: 20),
            Text(s.medicalIdCard, style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: s.fullNameLabel, value: profile.fullName.isEmpty ? s.notSet : profile.fullName),
                    _InfoRow(label: s.bloodTypeLabel, value: profile.bloodType.isEmpty ? s.notSet : profile.bloodType),
                    _InfoRow(label: s.allergiesLabel, value: profile.allergies.isEmpty ? s.noneListed : profile.allergies),
                    _InfoRow(label: s.conditionsLabel, value: profile.conditions.isEmpty ? s.noneListed : profile.conditions),
                    _InfoRow(
                      label: s.physicianLabel,
                      value: profile.primaryPhysician.isEmpty ? s.notSet : profile.primaryPhysician,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.dialerTip,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.title,
    required this.subtitle,
    required this.number,
    required this.accent,
    required this.strings,
  });

  final String title;
  final String subtitle;
  final String number;
  final Color accent;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  number,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: accent),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: strings.copyNumber,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: number));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.copiedNumber(number))),
              );
            },
            icon: const Icon(Icons.copy),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Prompts for the Caregiver PIN when configured and locked.
Future<bool> ensureCaregiverAccess(BuildContext context, SeniorHubController controller) async {
  if (controller.isCaregiverUnlocked) return true;
  final s = controller.strings;
  final pinController = TextEditingController();
  String? errorText;

  final unlocked = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(s.pinDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.pinDialogBody),
            const SizedBox(height: 12),
            TextField(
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
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () {
              final validation = Validators.pinCode(pinController.text);
              if (validation != null) {
                setState(() => errorText = s.pinMustBe4DigitsMsg);
                return;
              }
              if (controller.unlockCaregiverMode(pinController.text)) {
                Navigator.of(ctx).pop(true);
              } else {
                setState(() => errorText = s.incorrectPinMsg);
              }
            },
            child: Text(s.unlockLabel),
          ),
        ],
      ),
    ),
  );
  pinController.dispose();
  return unlocked ?? false;
}
