import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../models/government_scheme.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/scheme_card.dart';
import '../widgets/section_header.dart';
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

  Future<void> _removeWithUndo(
    BuildContext context,
    AppStrings s,
    GovernmentScheme scheme,
  ) async {
    await controller.toggleFavouriteScheme(scheme.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.removedFromFavouritesMsg),
          action: SnackBarAction(
            label: s.undoLabel,
            onPressed: () => controller.toggleFavouriteScheme(scheme.id),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll(BuildContext context, AppStrings s) async {
    final confirmed = await showConfirmDialog(
      context,
      title: s.clearFavouritesTitle,
      message: s.clearFavouritesMessage,
      confirmLabel: s.clearAllLabel,
      destructive: true,
    );
    if (confirmed) {
      await controller.clearAllFavourites();
    }
  }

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
              else ...[
                SectionHeader(
                  title: s.savedSchemesCount(favourites.length),
                  actionLabel: s.clearAllLabel,
                  onAction: () => _confirmClearAll(context, s),
                ),
                const SizedBox(height: 12),
                for (final scheme in favourites) ...[
                  SchemeCard(
                    scheme: scheme,
                    strings: s,
                    isFavourite: true,
                    showRemoveButton: true,
                    onTap: () => AppRoutes.push(
                      context,
                      SchemeDetailScreen(
                        controller: controller,
                        scheme: scheme,
                        onOpenTab: onOpenTab,
                      ),
                    ),
                    onToggleFavourite: () => _removeWithUndo(context, s, scheme),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
