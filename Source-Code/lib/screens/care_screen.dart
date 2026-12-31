import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/daily_check_in.dart';
import '../providers/senior_hub_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/appointment_card.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'appointment_detail_screen.dart';
import 'appointment_form_screen.dart';
import 'check_in_form_screen.dart';

class CareScreen extends StatefulWidget {
  const CareScreen({super.key, required this.controller});

  final SeniorHubController controller;

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  int _section = 0; // 0 = Appointments, 1 = Check-Ins

  Future<void> _addAppointment() async {
    final allowed = await ensureCaregiverAccess(context, widget.controller);
    if (!allowed || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppointmentFormScreen(controller: widget.controller),
      ),
    );
  }

  void _openCheckIn() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckInFormScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final upcoming = controller.upcomingAppointments;
    final past = controller.pastAppointments;
    final checkIns = controller.recentCheckIns;

    return Scaffold(
      appBar: AppBar(title: const Text('Care Schedule')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'care_fab',
        onPressed: _section == 0 ? _addAppointment : _openCheckIn,
        icon: Icon(_section == 0 ? Icons.event_available : Icons.favorite_outline),
        label: Text(_section == 0 ? 'Add Visit' : 'Check-In'),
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
              ButtonSegment(value: 0, icon: Icon(Icons.calendar_month), label: Text('Visits')),
              ButtonSegment(value: 1, icon: Icon(Icons.mood), label: Text('Check-Ins')),
            ],
            selected: {_section},
            onSelectionChanged: (values) => setState(() => _section = values.first),
          ),
          const SizedBox(height: 18),
          if (_section == 0) ...[
            SectionHeader(title: 'Upcoming Appointments'),
            const SizedBox(height: 8),
            if (upcoming.isEmpty)
              EmptyStateView(
                icon: Icons.event_note,
                title: 'No upcoming visits',
                subtitle: 'Add doctor visits or family appointments to keep everything in one place.',
                actionLabel: 'Add Appointment',
                onAction: _addAppointment,
              )
            else
              for (final appt in upcoming) ...[
                AppointmentCard(
                  appointment: appt,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AppointmentDetailScreen(
                        controller: controller,
                        appointmentId: appt.id,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            if (past.isNotEmpty) ...[
              const SizedBox(height: 18),
              SectionHeader(title: 'Past & Cancelled'),
              const SizedBox(height: 8),
              for (final appt in past) ...[
                AppointmentCard(
                  appointment: appt,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AppointmentDetailScreen(
                        controller: controller,
                        appointmentId: appt.id,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ] else ...[
            if (checkIns.isNotEmpty) ...[
              _SevenDayTrendCard(checkIns: checkIns),
              const SizedBox(height: 20),
            ],
            SectionHeader(title: 'Recent Check-Ins'),
            const SizedBox(height: 8),
            if (checkIns.isEmpty)
              EmptyStateView(
                icon: Icons.sentiment_satisfied_alt,
                title: 'No check-ins yet',
                subtitle: 'Log how you feel today and track optional blood pressure or blood sugar.',
                actionLabel: 'Log Check-In',
                onAction: _openCheckIn,
              )
            else
              for (final entry in checkIns) ...[
                _CheckInHistoryCard(entry: entry),
                const SizedBox(height: 10),
              ],
          ],
        ],
      ),
    );
  }
}

class _SevenDayTrendCard extends StatelessWidget {
  const _SevenDayTrendCard({required this.checkIns});

  final List<DailyCheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final byDate = {for (final c in checkIns) c.dateKey: c};
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('7-Day Mood Overview', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final day = now.subtract(Duration(days: 6 - index));
                final key = DateFormatters.dateKey(day);
                final entry = byDate[key];
                final height = entry == null ? 10.0 : (entry.moodLevel.score * 16.0);
                final barColor = entry == null
                    ? colors.outlineVariant.withValues(alpha: 0.45)
                    : switch (entry.moodLevel) {
                        MoodLevel.great => AppTheme.successGreen,
                        MoodLevel.okay => colors.primary,
                        MoodLevel.low => AppTheme.warningAmber,
                        MoodLevel.needHelp => AppTheme.emergencyRed,
                      };
                return Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 68,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 22,
                            height: height,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormatters.shortDayLabel(day),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckInHistoryCard extends StatelessWidget {
  const _CheckInHistoryCard({required this.entry});

  final DailyCheckIn entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final badgeColor = switch (entry.moodLevel) {
      MoodLevel.great => AppTheme.successGreen,
      MoodLevel.okay => colors.primary,
      MoodLevel.low => AppTheme.warningAmber,
      MoodLevel.needHelp => AppTheme.emergencyRed,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormatters.shortDate(entry.createdAt),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusBadge(label: entry.moodLevel.label, color: badgeColor),
              ],
            ),
            if (entry.bloodPressureText != null || entry.bloodSugar != null || entry.weightKg != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (entry.bloodPressureText != null) Text('BP: ${entry.bloodPressureText}'),
                  if (entry.bloodSugar != null) Text('Sugar: ${entry.bloodSugar!.toStringAsFixed(0)} mg/dL'),
                  if (entry.weightKg != null) Text('Weight: ${entry.weightKg!.toStringAsFixed(1)} kg'),
                ],
              ),
            ],
            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                entry.notes,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
