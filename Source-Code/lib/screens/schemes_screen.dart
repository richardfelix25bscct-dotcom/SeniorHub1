import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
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
  final TextEditingController _searchController = TextEditingController();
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

  bool _matchesQuery(GovernmentScheme scheme, String rawQuery) {
    final trimmed = rawQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return true;

    final searchable = <String>[
      scheme.title,
      scheme.provider,
      scheme.category.label,
      scheme.summary,
      scheme.benefits,
      scheme.eligibilitySummary,
      ...scheme.conditions,
      ...scheme.requiredDocuments,
    ].join(' ').toLowerCase();

    final tokens = trimmed.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    return tokens.every((token) => searchable.contains(token));
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final filtered = controller.schemes.where((scheme) {
          final matchesCategory = _selectedCategory == null || scheme.category == _selectedCategory;
          return matchesCategory && _matchesQuery(scheme, _searchQuery);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBackButton,
            title: const Text('Government Schemes'),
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
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search by name, keyword, or category',
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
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
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  for (final category in SchemeCategory.values)
                    FilterChip(
                      avatar: Icon(iconForSchemeCategory(category), size: 18),
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${filtered.length} ${filtered.length == 1 ? 'scheme' : 'schemes'} shown (sample data)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off,
                  title: 'No matching schemes',
                  subtitle: 'Try another keyword or clear the selected category.',
                  actionLabel: 'Clear Filters',
                  onAction: _clearFilters,
                )
              else
                for (final scheme in filtered) ...[
                  SchemeCard(
                    scheme: scheme,
                    isFavourite: controller.isFavouriteScheme(scheme.id),
                    onTap: () => AppRoutes.push(
                      context,
                      SchemeDetailScreen(
                        controller: controller,
                        scheme: scheme,
                        onOpenTab: widget.onOpenTab,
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
