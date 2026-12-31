import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/government_scheme.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/scheme_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

class SchemeDetailScreen extends StatelessWidget {
  const SchemeDetailScreen({
    super.key,
    required this.controller,
    required this.scheme,
    required this.onOpenTab,
  });

  final SeniorHubController controller;
  final GovernmentScheme scheme;
  final ValueChanged<int> onOpenTab;

  Future<void> _copyLink(BuildContext context, SchemeApplicationLink link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied link: ${link.label}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isFav = controller.isFavouriteScheme(scheme.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Scheme Details'),
            actions: [
              IconButton(
                tooltip: isFav ? 'Remove from Favourites' : 'Save to Favourites',
                onPressed: () => controller.toggleFavouriteScheme(scheme.id),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_outline,
                  color: isFav ? colors.error : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPaddingH,
              12,
              AppConstants.screenPaddingH,
              32,
            ),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      iconForSchemeCategory(scheme.category),
                      color: colors.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(label: scheme.category.label, color: colors.primary),
                        StatusBadge(label: 'Age ${scheme.minAge}+', color: colors.onSurfaceVariant),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(scheme.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Department: ${scheme.provider}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(scheme.summary, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Text('Benefits', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(scheme.benefits, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Text('Eligibility', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(scheme.eligibilitySummary, style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Conditions'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: scheme.conditions
                        .map(
                          (condition) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline, color: colors.secondary, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(condition, style: Theme.of(context).textTheme.bodyLarge),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Required Documents'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: scheme.requiredDocuments
                        .map(
                          (doc) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline, color: colors.primary, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(doc, style: Theme.of(context).textTheme.bodyLarge),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              const SectionHeader(title: 'Official Application Links'),
              const SizedBox(height: 10),
              for (final link in scheme.applicationLinks) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      child: Icon(Icons.open_in_new, color: colors.onPrimaryContainer),
                    ),
                    title: Text(link.label, style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text(
                      link.url,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.primary),
                    ),
                    trailing: IconButton(
                      tooltip: 'Copy application link',
                      onPressed: () => _copyLink(context, link),
                      icon: const Icon(Icons.copy),
                    ),
                    onTap: () => _copyLink(context, link),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                'Sample URLs shown for offline demo. Replace with verified official portal links before production release.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => controller.toggleFavouriteScheme(scheme.id),
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_outline),
                label: Text(isFav ? 'Saved in Favourites' : 'Save to Favourites'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenTab(AppRoutes.documentsTab);
                },
                icon: const Icon(Icons.folder_outlined),
                label: const Text('Open Documents Checklist'),
              ),
            ],
          ),
        );
      },
    );
  }
}
