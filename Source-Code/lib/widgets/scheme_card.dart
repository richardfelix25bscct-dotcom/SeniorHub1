import 'package:material_ui/material_ui.dart';

import '../core/app_strings.dart';
import '../models/government_scheme.dart';
import 'status_badge.dart';

IconData iconForSchemeCategory(SchemeCategory category) => switch (category) {
      SchemeCategory.pension => Icons.savings_outlined,
      SchemeCategory.healthcare => Icons.local_hospital_outlined,
      SchemeCategory.travel => Icons.directions_bus_outlined,
      SchemeCategory.other => Icons.card_giftcard_outlined,
    };

class SchemeCard extends StatelessWidget {
  const SchemeCard({
    super.key,
    required this.scheme,
    required this.strings,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
    this.showRemoveButton = false,
  });

  final GovernmentScheme scheme;
  final AppStrings strings;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;
  final bool showRemoveButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localized = strings.schemeContent(scheme);
    final (badgeColor, iconBg, iconFg) = switch (scheme.category) {
      SchemeCategory.pension => (colors.primary, colors.primaryContainer, colors.onPrimaryContainer),
      SchemeCategory.healthcare => (colors.secondary, colors.secondaryContainer, colors.onSecondaryContainer),
      SchemeCategory.travel => (colors.tertiary, colors.tertiaryContainer, colors.onTertiaryContainer),
      SchemeCategory.other => (colors.primary, colors.surfaceContainerHighest, colors.onSurface),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(iconForSchemeCategory(scheme.category), color: iconFg, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localized.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          localized.provider,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    toggled: isFavourite,
                    label: isFavourite ? strings.removeFromFavourites : strings.saveToFavourites,
                    child: IconButton(
                      tooltip: isFavourite ? strings.removeFromFavourites : strings.saveToFavourites,
                      onPressed: onToggleFavourite,
                      icon: Icon(
                        isFavourite ? Icons.favorite : Icons.favorite_outline,
                        color: isFavourite ? colors.error : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(label: strings.categoryLabel(scheme.category), color: badgeColor),
                  StatusBadge(label: strings.agePlus(scheme.minAge), color: colors.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                localized.summary,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  strings.benefitPrefix(localized.benefits),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (showRemoveButton) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onToggleFavourite,
                    style: TextButton.styleFrom(foregroundColor: colors.error),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(strings.removeLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
