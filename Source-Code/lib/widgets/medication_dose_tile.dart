import 'package:material_ui/material_ui.dart';

import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import 'status_badge.dart';

class MedicationDoseTile extends StatelessWidget {
  const MedicationDoseTile({
    super.key,
    required this.item,
    required this.onMarkTaken,
    required this.onMarkSkipped,
    required this.onUndo,
  });

  final ScheduledDoseItem item;
  final VoidCallback onMarkTaken;
  final VoidCallback onMarkSkipped;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final med = item.medication;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final takenColor = isDark ? const Color(0xFF6EE7B7) : AppTheme.successGreen;
    final skippedColor = isDark ? const Color(0xFFFCD34D) : AppTheme.warningAmber;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(Icons.medication, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(med.name, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${med.dosage} · ${DateFormatters.timeFrom24h(item.scheduledTime)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (item.isTaken)
                  StatusBadge(label: 'Taken', color: takenColor, icon: Icons.check_circle)
                else if (item.isSkipped)
                  StatusBadge(label: 'Skipped', color: skippedColor, icon: Icons.fast_forward),
              ],
            ),
            if (med.instructions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                med.instructions,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 14),
            if (item.isPending)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onMarkTaken,
                      icon: const Icon(Icons.check),
                      label: const Text('Mark Taken'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: onMarkSkipped,
                    child: const Text('Skip'),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onUndo,
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo status'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
