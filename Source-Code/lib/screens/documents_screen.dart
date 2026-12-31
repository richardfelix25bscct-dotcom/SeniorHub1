import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../routes/app_routes.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({
    super.key,
    this.showBackButton = false,
  });

  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final checklist = const [
      ('Identity Proof', 'Senior citizen ID, passport, or national ID card'),
      ('Age Proof', 'Birth certificate or official ID showing date of birth'),
      ('Address Proof', 'Recent utility bill, lease, or bank statement'),
      ('Bank Details', 'Account passbook copy for direct benefit transfers'),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: const Text('Documents'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => AppRoutes.openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPaddingH,
          12,
          AppConstants.screenPaddingH,
          28,
        ),
        children: [
          const SectionHeader(title: 'Scheme Application Checklist'),
          const SizedBox(height: 10),
          for (final item in checklist) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(Icons.description_outlined, color: colors.onPrimaryContainer),
                ),
                title: Text(item.$1, style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text(item.$2),
                trailing: StatusBadge(label: 'Checklist', color: colors.primary),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
