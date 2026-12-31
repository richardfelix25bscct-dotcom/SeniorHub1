import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/scheme_card.dart';
import 'scheme_detail_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({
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
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final favourites = controller.favouriteSchemes;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: showBackButton,
            title: Text(s.favouritesTitle),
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
              16,
              AppConstants.screenPaddingH,
              28,
            ),
            children: [
              if (favourites.isEmpty)
                EmptyStateView(
                  icon: Icons.favorite_outline,
                  title: s.noFavouritesTitle,
                  subtitle: s.noFavouritesSubtitle,
                  actionLabel: s.browseSchemes,
                  onAction: () => onOpenTab(AppRoutes.schemesTab),
                )
              else
                for (final scheme in favourites) ...[
                  SchemeCard(
                    scheme: scheme,
                    strings: s,
                    isFavourite: true,
                    onTap: () => AppRoutes.push(
                      context,
                      SchemeDetailScreen(
                        controller: controller,
                        scheme: scheme,
                        onOpenTab: onOpenTab,
                      ),
                    ),
                    onToggleFavourite: () => controller.toggleFavouriteScheme(scheme.id),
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
