import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../routes/app_routes.dart';
import '../widgets/action_hero_card.dart';
import '../widgets/section_header.dart';

class EligibilityScreen extends StatelessWidget {
  const EligibilityScreen({
    super.key,
    required this.onOpenTab,
    this.showBackButton = false,
  });

  final ValueChanged<int> onOpenTab;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: const Text('Eligibility'),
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
          ActionHeroCard(
            eyebrow: 'Quick Screening',
            title: 'Find schemes you may qualify for',
            subtitle: 'Eligibility rules will evaluate age, residency, and income details locally.',
            buttonLabel: 'Browse Schemes',
            buttonIcon: Icons.account_balance_outlined,
            onPressed: () => onOpenTab(AppRoutes.schemesTab),
          ),
          const SizedBox(height: AppConstants.sectionGap),
          const SectionHeader(title: 'Common Criteria'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Age Verification', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Most senior programs apply starting at age 60 or 65.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Text('Residency & ID', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Keep proof of address and government-issued ID ready in Documents.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => onOpenTab(AppRoutes.documentsTab),
                    icon: const Icon(Icons.folder_outlined),
                    label: const Text('Review Required Documents'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
