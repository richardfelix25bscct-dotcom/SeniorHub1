import 'package:material_ui/material_ui.dart';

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
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
  });

  final GovernmentScheme scheme;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
                          scheme.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          scheme.provider,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFavourite ? 'Remove from Favourites' : 'Save to Favourites',
                    onPressed: onToggleFavourite,
                    icon: Icon(
                      isFavourite ? Icons.favorite : Icons.favorite_outline,
                      color: isFavourite ? colors.error : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(label: scheme.category.label, color: badgeColor),
                  StatusBadge(label: 'Age ${scheme.minAge}+', color: colors.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                scheme.summary,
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
                  'Benefit: ${scheme.benefits}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
