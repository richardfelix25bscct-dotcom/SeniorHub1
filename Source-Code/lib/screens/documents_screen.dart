import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({
    super.key,
    required this.controller,
    this.showBackButton = false,
  });

  final SeniorHubController controller;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final checklist = s.documentChecklist;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: showBackButton,
            title: Text(s.documentsTitle),
            actions: [
              IconButton(
                tooltip: s.settingsShortTooltip,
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
              SectionHeader(title: s.documentsChecklistHeading),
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
                    trailing: StatusBadge(label: s.checklistBadge, color: colors.primary),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}
