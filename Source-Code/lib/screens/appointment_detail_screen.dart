import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/appointment.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/status_badge.dart';
import 'appointment_form_screen.dart';

class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.controller,
    required this.appointmentId,
  });

  final SeniorHubController controller;
  final String appointmentId;

  Appointment? _find() {
    for (final a in controller.appointments) {
      if (a.id == appointmentId) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final appt = _find();
        if (appt == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Appointment')),
            body: const Center(child: Text('Appointment no longer exists.')),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final badgeColor = switch (appt.status) {
          AppointmentStatus.scheduled => colors.primary,
          AppointmentStatus.completed => AppTheme.successGreen,
          AppointmentStatus.cancelled => colors.error,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Visit Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () async {
                  final allowed = await ensureCaregiverAccess(context, controller);
                  if (!allowed || !context.mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AppointmentFormScreen(
                        controller: controller,
                        existing: appt,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppConstants.screenPaddingH),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(label: appt.status.label, color: badgeColor),
                      const SizedBox(height: 12),
                      Text(appt.title, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 16),
                      _DetailLine(icon: Icons.schedule, text: DateFormatters.friendlyDateTime(appt.scheduledAt)),
                      const SizedBox(height: 10),
                      _DetailLine(icon: Icons.person_outline, text: appt.providerName),
                      if (appt.location.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailLine(icon: Icons.location_on_outlined, text: appt.location),
                      ],
                      if (appt.notes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('Notes', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(appt.notes, style: Theme.of(context).textTheme.bodyLarge),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (appt.status == AppointmentStatus.scheduled) ...[
                FilledButton.icon(
                  onPressed: () => controller.updateAppointmentStatus(appt.id, AppointmentStatus.completed),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Mark Completed'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => controller.updateAppointmentStatus(appt.id, AppointmentStatus.cancelled),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Visit'),
                ),
              ] else
                OutlinedButton.icon(
                  onPressed: () => controller.updateAppointmentStatus(appt.id, AppointmentStatus.scheduled),
                  icon: const Icon(Icons.restore),
                  label: const Text('Re-open as Scheduled'),
                ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () async {
                  final allowed = await ensureCaregiverAccess(context, controller);
                  if (!allowed || !context.mounted) return;
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Delete appointment?',
                    message: 'Remove "${appt.title}" permanently?',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                  if (ok && context.mounted) {
                    await controller.deleteAppointment(appt.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Appointment'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    );
  }
}
