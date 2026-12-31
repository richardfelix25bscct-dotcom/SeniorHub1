import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/medication_dose_tile.dart';
import '../widgets/status_badge.dart';
import 'medication_form_screen.dart';
import 'medication_history_screen.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  int _section = 0; // 0 = Today, 1 = All meds

  Future<void> _openForm([Medication? medication]) async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MedicationFormScreen(
          controller: widget.controller,
          existing: medication,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Medication med) async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete ${med.name}?',
      message: 'This will remove ${med.name} and its dose history from this device.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed) {
      await widget.controller.deleteMedication(med.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final todayDoses = controller.todayDoses;
    final allMeds = controller.medications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
        actions: [
          IconButton(
            tooltip: 'Dose History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MedicationHistoryScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_med_fab',
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Med'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPaddingH,
          12,
          AppConstants.screenPaddingH,
          96,
        ),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, icon: Icon(Icons.today), label: Text('Today')),
              ButtonSegment(value: 1, icon: Icon(Icons.medication_outlined), label: Text('All Meds')),
            ],
            selected: {_section},
            onSelectionChanged: (values) => setState(() => _section = values.first),
          ),
          const SizedBox(height: 18),
          if (_section == 0) ...[
            if (todayDoses.isEmpty)
              EmptyStateView(
                icon: Icons.medication_outlined,
                title: 'No doses scheduled today',
                subtitle: 'Tap Add Med below to set up your daily medication schedule.',
                actionLabel: 'Add Medication',
                onAction: () => _openForm(),
              )
            else
              for (final item in todayDoses) ...[
                MedicationDoseTile(
                  item: item,
                  onMarkTaken: () => controller.logDose(
                    medication: item.medication,
                    dateKey: item.dateKey,
                    scheduledTime: item.scheduledTime,
                    status: DoseStatus.taken,
                  ),
                  onMarkSkipped: () => controller.logDose(
                    medication: item.medication,
                    dateKey: item.dateKey,
                    scheduledTime: item.scheduledTime,
                    status: DoseStatus.skipped,
                  ),
                  onUndo: () => controller.clearDoseLog(
                    medication: item.medication,
                    dateKey: item.dateKey,
                    scheduledTime: item.scheduledTime,
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ] else ...[
            if (allMeds.isEmpty)
              EmptyStateView(
                icon: Icons.list_alt,
                title: 'No medications saved',
                subtitle: 'Keep track of dosages, schedules, and remaining refills here.',
                actionLabel: 'Add Medication',
                onAction: () => _openForm(),
              )
            else
              for (final med in allMeds) ...[
                _MedicationListCard(
                  medication: med,
                  onEdit: () => _openForm(med),
                  onDelete: () => _confirmDelete(med),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ],
      ),
    );
  }
}

class _MedicationListCard extends StatelessWidget {
  const _MedicationListCard({
    required this.medication,
    required this.onEdit,
    required this.onDelete,
  });

  final Medication medication;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final times = medication.scheduledTimes.map(DateFormatters.timeFrom24h).join(', ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(medication.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                if (!medication.isActive)
                  StatusBadge(label: 'Paused', color: colors.onSurfaceVariant)
                else if (medication.isLowStock)
                  const StatusBadge(
                    label: 'Refill soon',
                    color: AppTheme.warningAmber,
                    icon: Icons.warning_amber_rounded,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${medication.dosage} · ${medication.frequency}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Text('Times: $times', style: Theme.of(context).textTheme.bodyMedium),
            Text('Remaining supply: ${medication.remainingQuantity}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
