import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/dose_log.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/status_badge.dart';

class MedicationHistoryScreen extends StatefulWidget {
  const MedicationHistoryScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<MedicationHistoryScreen> createState() => _MedicationHistoryScreenState();
}

class _MedicationHistoryScreenState extends State<MedicationHistoryScreen> {
  DoseStatus? _filter; // null = All

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final logs = List<DoseLog>.from(controller.doseLogs)
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    final filtered = _filter == null ? logs : logs.where((l) => l.status == _filter).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Dose History')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              FilterChip(
                label: const Text('Taken'),
                selected: _filter == DoseStatus.taken,
                onSelected: (_) => setState(() => _filter = DoseStatus.taken),
              ),
              FilterChip(
                label: const Text('Skipped'),
                selected: _filter == DoseStatus.skipped,
                onSelected: (_) => setState(() => _filter = DoseStatus.skipped),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            const EmptyStateView(
              icon: Icons.history,
              title: 'No matching logs',
              subtitle: 'Logged doses will appear here as you mark them taken or skipped.',
            )
          else
            for (final log in filtered) ...[
              Builder(
                builder: (context) {
                  final med = controller.findMedication(log.medicationId);
                  final statusColor = log.status == DoseStatus.taken
                      ? (isDark ? const Color(0xFF6EE7B7) : AppTheme.successGreen)
                      : (isDark ? const Color(0xFFFCD34D) : AppTheme.warningAmber);
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      title: Text(med?.name ?? 'Removed medication'),
                      subtitle: Text(
                        '${log.dateKey} · ${DateFormatters.timeFrom24h(log.scheduledTime)}'
                        '${log.note.isNotEmpty ? '\n${log.note}' : ''}',
                      ),
                      trailing: StatusBadge(label: log.status.label, color: statusColor),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
