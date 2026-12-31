import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../models/government_scheme.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/scheme_card.dart';
import 'scheme_detail_screen.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    this.showBackButton = false,
  });

  final SeniorHubController controller;
  final ValueChanged<int> onOpenTab;
  final bool showBackButton;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  static final RegExp _whitespace = RegExp(r'\s+');
  final TextEditingController _searchController = TextEditingController();
  final Map<String, String> _searchIndexCache = {};
  SchemeCategory? _selectedCategory; // null = All
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  String _searchIndexFor(GovernmentScheme scheme, AppStrings s) {
    final cacheKey = '${s.languageCode}:${scheme.id}';
    return _searchIndexCache.putIfAbsent(cacheKey, () {
      final localized = s.schemeContent(scheme);
      return <String>[
        // Index both active language and English fields for seamless bilingual search.
        localized.title,
        localized.provider,
        s.categoryLabel(scheme.category),
        localized.summary,
        localized.benefits,
        localized.eligibilitySummary,
        ...localized.conditions,
        ...localized.requiredDocuments,
        scheme.title,
        scheme.provider,
        scheme.category.label,
        scheme.summary,
        scheme.benefits,
        scheme.eligibilitySummary,
        ...scheme.conditions,
        ...scheme.requiredDocuments,
      ].join(' ').toLowerCase();
    });
  }

  bool _matchesTokens(GovernmentScheme scheme, List<String> tokens, AppStrings s) {
    if (tokens.isEmpty) return true;
    final searchable = _searchIndexFor(scheme, s);
    return tokens.every(searchable.contains);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final trimmedQuery = _searchQuery.trim().toLowerCase();
        final tokens = trimmedQuery.isEmpty
            ? const <String>[]
            : trimmedQuery.split(_whitespace).where((t) => t.isNotEmpty).toList();
        final filtered = controller.schemes.where((scheme) {
          final matchesCategory = _selectedCategory == null || scheme.category == _selectedCategory;
          return matchesCategory && _matchesTokens(scheme, tokens, s);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBackButton,
            title: Text(s.schemesTitle),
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
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: s.searchSchemesHint,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: s.clearSearch,
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close),
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: Text(s.all),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  for (final category in SchemeCategory.values)
                    FilterChip(
                      avatar: Icon(iconForSchemeCategory(category), size: 18),
                      label: Text(s.categoryLabel(category)),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                s.schemesCountLabel(filtered.length),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off,
                  title: s.noMatchingSchemesTitle,
                  subtitle: s.noMatchingSchemesSubtitle,
                  actionLabel: s.clearFilters,
                  onAction: _clearFilters,
                )
              else
                for (final scheme in filtered) ...[
                  SchemeCard(
                    scheme: scheme,
                    strings: s,
                    isFavourite: controller.isFavouriteScheme(scheme.id),
                    onTap: () => AppRoutes.push(
                      context,
                      SchemeDetailScreen(
                        controller: controller,
                        scheme: scheme,
                        onOpenTab: widget.onOpenTab,
                      ),
                    ),
                    onToggleFavourite: () async {
                      final wasFav = controller.isFavouriteScheme(scheme.id);
                      await controller.toggleFavouriteScheme(scheme.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              wasFav ? s.removedFromFavouritesMsg : s.addedToFavouritesMsg,
                            ),
                            action: SnackBarAction(
                              label: s.undoLabel,
                              onPressed: () => controller.toggleFavouriteScheme(scheme.id),
                            ),
                          ),
                        );
                    },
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
