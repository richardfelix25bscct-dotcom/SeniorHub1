import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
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

  Future<void> _toggleFavourite(BuildContext context, AppStrings s) async {
    final wasFav = controller.isFavouriteScheme(scheme.id);
    await controller.toggleFavouriteScheme(scheme.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(wasFav ? s.removedFromFavouritesMsg : s.addedToFavouritesMsg),
          action: SnackBarAction(
            label: s.undoLabel,
            onPressed: () => controller.toggleFavouriteScheme(scheme.id),
          ),
        ),
      );
  }

  Future<void> _copyLink(
    BuildContext context,
    AppStrings s,
    String label,
    String url,
  ) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.copiedLink(label))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final localized = s.schemeContent(scheme);
        final isFav = controller.isFavouriteScheme(scheme.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(s.schemeDetailsTitle),
            actions: [
              IconButton(
                tooltip: isFav ? s.removeFromFavourites : s.saveToFavourites,
                onPressed: () => _toggleFavourite(context, s),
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
                        StatusBadge(label: s.categoryLabel(scheme.category), color: colors.primary),
                        StatusBadge(label: s.agePlus(scheme.minAge), color: colors.onSurfaceVariant),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(localized.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                s.departmentLabel(localized.provider),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.descriptionHeading, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(localized.summary, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Text(s.benefitsHeading, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(localized.benefits, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Text(s.eligibilityHeading, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(localized.eligibilitySummary, style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.conditionsHeading),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: localized.conditions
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
              SectionHeader(title: s.requiredDocsHeading),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Column(
                    children: [
                      for (var i = 0; i < scheme.requiredDocuments.length; i++)
                        Builder(
                          builder: (context) {
                            final docKey = scheme.requiredDocuments[i];
                            final docLabel = i < localized.requiredDocuments.length
                                ? localized.requiredDocuments[i]
                                : s.documentInfo(docKey).$1;
                            final done = controller.isDocumentCompleted(docKey);
                            return CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              value: done,
                              title: Text(docLabel, style: Theme.of(context).textTheme.bodyLarge),
                              secondary: StatusBadge(
                                label: done ? s.docsReadyBadge : s.docsPendingBadge,
                                color: done ? colors.primary : colors.onSurfaceVariant,
                              ),
                              onChanged: (_) => controller.toggleDocumentCompleted(docKey),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.sectionGap),
              SectionHeader(title: s.officialLinksHeading),
              const SizedBox(height: 10),
              for (var i = 0; i < scheme.applicationLinks.length; i++) ...[
                Builder(
                  builder: (context) {
                    final link = scheme.applicationLinks[i];
                    final label = i < localized.linkLabels.length ? localized.linkLabels[i] : link.label;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: Icon(Icons.open_in_new, color: colors.onPrimaryContainer),
                        ),
                        title: Text(label, style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text(
                          link.url,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.primary),
                        ),
                        trailing: IconButton(
                          tooltip: s.copyLink,
                          onPressed: () => _copyLink(context, s, label, link.url),
                          icon: const Icon(Icons.copy),
                        ),
                        onTap: () => _copyLink(context, s, label, link.url),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              Text(
                s.sampleLinksNote,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _toggleFavourite(context, s),
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_outline),
                label: Text(isFav ? s.savedInFavourites : s.saveToFavourites),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenTab(AppRoutes.documentsTab);
                },
                icon: const Icon(Icons.folder_outlined),
                label: Text(s.openDocumentsChecklist),
              ),
            ],
          ),
        );
      },
    );
  }
}
