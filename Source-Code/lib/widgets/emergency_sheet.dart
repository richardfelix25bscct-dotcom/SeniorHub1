import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

Future<void> showEmergencySheet(BuildContext context, SeniorHubController controller) async {
  HapticFeedback.mediumImpact();
  final profile = controller.profile;
  final primary = controller.primaryContact;
  final colors = Theme.of(context).colorScheme;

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
                  child: Text('Emergency & Medical ID', style: Theme.of(ctx).textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _NumberTile(
              title: 'Emergency Services',
              subtitle: 'Immediate emergency assistance',
              number: AppConstants.emergencyFallbackNumber,
              accent: AppTheme.emergencyRed,
            ),
            if (primary != null) ...[
              const SizedBox(height: 10),
              _NumberTile(
                title: primary.name,
                subtitle: primary.relationship,
                number: primary.phoneNumber,
                accent: colors.primary,
              ),
            ],
            const SizedBox(height: 20),
            Text('Medical ID Card', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: 'Full Name', value: profile.fullName.isEmpty ? 'Not set' : profile.fullName),
                    _InfoRow(label: 'Blood Type', value: profile.bloodType.isEmpty ? 'Not set' : profile.bloodType),
                    _InfoRow(label: 'Allergies', value: profile.allergies.isEmpty ? 'None listed' : profile.allergies),
                    _InfoRow(label: 'Conditions', value: profile.conditions.isEmpty ? 'None listed' : profile.conditions),
                    _InfoRow(
                      label: 'Physician',
                      value: profile.primaryPhysician.isEmpty ? 'Not set' : profile.primaryPhysician,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tip: Tap the copy icon to copy a phone number into your device dialer.',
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
  });

  final String title;
  final String subtitle;
  final String number;
  final Color accent;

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
            tooltip: 'Copy number',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: number));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Copied $number')),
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
  final pinController = TextEditingController();
  String? errorText;

  final unlocked = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Caregiver PIN Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter the 4-digit caregiver PIN to make changes.'),
            const SizedBox(height: 12),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: InputDecoration(
                labelText: '4-digit PIN',
                errorText: errorText,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final validation = Validators.pinCode(pinController.text);
              if (validation != null) {
                setState(() => errorText = validation);
                return;
              }
              if (controller.unlockCaregiverMode(pinController.text)) {
                Navigator.of(ctx).pop(true);
              } else {
                setState(() => errorText = 'Incorrect PIN. Please try again.');
              }
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    ),
  );
  pinController.dispose();
  return unlocked ?? false;
}
