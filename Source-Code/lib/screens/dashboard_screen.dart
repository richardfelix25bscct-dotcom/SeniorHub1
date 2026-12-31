import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../utils/date_formatters.dart';
import '../widgets/action_hero_card.dart';
import '../widgets/emergency_sheet.dart';
import '../widgets/emergency_sos_banner.dart';
import '../widgets/navigation_feature_card.dart';
import '../widgets/section_header.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
  });

  final SeniorHubController controller;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final colors = Theme.of(context).colorScheme;
    final profile = controller.profile;
    final primaryContact = controller.primaryContact;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPaddingH,
          16,
          AppConstants.screenPaddingH,
          28,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${profile.displayName}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormatters.greetingForHour(now.hour)} · ${DateFormatters.fullDate(now)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Settings & Accessibility',
                onPressed: () => AppRoutes.openSettings(context),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ActionHeroCard(
            eyebrow: 'Welcome to SeniorHub',
            title: 'Your guide to senior benefits',
            subtitle:
                'Explore government schemes, check your eligibility, and keep important documents ready in one simple place.',
            buttonLabel: 'Explore Schemes',
            buttonIcon: Icons.account_balance_outlined,
            onPressed: () => onOpenTab(AppRoutes.schemesTab),
          ),
          const SizedBox(height: AppConstants.sectionGap),
          const SectionHeader(title: 'Quick Navigation'),
          const SizedBox(height: 12),
          NavigationFeatureCard(
            title: 'Government Schemes',
            subtitle: 'Browse pension, healthcare, and concession programs.',
            icon: Icons.account_balance_outlined,
            iconBackgroundColor: colors.primaryContainer,
            iconColor: colors.onPrimaryContainer,
            onTap: () => onOpenTab(AppRoutes.schemesTab),
          ),
          const SizedBox(height: 12),
          NavigationFeatureCard(
            title: 'Eligibility Checker',
            subtitle: 'Find out which senior benefits match your profile.',
            icon: Icons.fact_check_outlined,
            iconBackgroundColor: colors.secondaryContainer,
            iconColor: colors.onSecondaryContainer,
            onTap: () => onOpenTab(AppRoutes.eligibilityTab),
          ),
          const SizedBox(height: 12),
          NavigationFeatureCard(
            title: 'Documents',
            subtitle: 'View checklists for ID, age, address, and bank proofs.',
            icon: Icons.folder_outlined,
            iconBackgroundColor: colors.tertiaryContainer,
            iconColor: colors.onTertiaryContainer,
            onTap: () => onOpenTab(AppRoutes.documentsTab),
          ),
          const SizedBox(height: 12),
          NavigationFeatureCard(
            title: 'Favourites',
            subtitle: 'Quickly return to schemes you saved for later.',
            icon: Icons.favorite_outline,
            iconBackgroundColor: colors.errorContainer,
            iconColor: colors.onErrorContainer,
            onTap: () => onOpenTab(AppRoutes.favouritesTab),
          ),
          const SizedBox(height: AppConstants.sectionGap),
          EmergencySosBanner(
            contactLabel: primaryContact != null
                ? 'Primary: ${primaryContact.name} · ${primaryContact.phoneNumber}'
                : 'View emergency numbers and Medical ID',
            onTap: () => showEmergencySheet(context, controller),
          ),
        ],
      ),
    );
  }
}
