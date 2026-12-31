import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/action_hero_card.dart';
import '../widgets/section_header.dart';

class EligibilityScreen extends StatelessWidget {
  const EligibilityScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    this.showBackButton = false,
  });

  final SeniorHubController controller;
  final ValueChanged<int> onOpenTab;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: showBackButton,
            title: Text(s.eligibilityTitle),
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
              ActionHeroCard(
                eyebrow: s.eligibilityEyebrow,
                title: s.eligibilityHeroTitle,
                subtitle: s.eligibilityHeroSubtitle,
                buttonLabel: s.browseSchemes,
                buttonIcon: Icons.account_balance_outlined,
                onPressed: () => onOpenTab(AppRoutes.schemesTab),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.commonCriteria),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.ageVerificationTitle, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        s.ageVerificationBody,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      Text(s.residencyIdTitle, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        s.residencyIdBody,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => onOpenTab(AppRoutes.documentsTab),
                        icon: const Icon(Icons.folder_outlined),
                        label: Text(s.reviewDocuments),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
