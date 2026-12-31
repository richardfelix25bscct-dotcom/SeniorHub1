import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../models/government_scheme.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/scheme_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'scheme_detail_screen.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    this.showBackButton = false,
  });

  final SeniorHubController controller;
  final ValueChanged<int> onOpenTab;
  final bool showBackButton;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  int _viewMode = 0; // 0 = By Document, 1 = By Scheme

  Future<void> _confirmReset(BuildContext context, AppStrings s) async {
    final confirmed = await showConfirmDialog(
      context,
      title: s.resetChecklistTitle,
      message: s.resetChecklistMessage,
      confirmLabel: s.resetConfirm,
      destructive: true,
    );
    if (confirmed) {
      await widget.controller.resetCompletedDocuments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final readyColor = isDark ? const Color(0xFF6EE7B7) : AppTheme.successGreen;
    final pendingColor = isDark ? const Color(0xFFFCD34D) : AppTheme.warningAmber;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final docKeys = controller.allRequiredDocumentKeys;
        final doneCount = controller.completedDocumentsCount;
        final totalCount = docKeys.length;
        final progress = totalCount == 0 ? 0.0 : doneCount / totalCount;
        final pct = (progress * 100).round();

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBackButton,
            title: Text(s.documentsTitle),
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
              32,
            ),
            children: [
              // Overall progress hero card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.heroRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.docsProgressTitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$pct%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.docsProgressCount(doneCount, totalCount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        semanticsLabel: s.docsProgressTitle,
                        semanticsValue: '$pct%',
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.docsTip,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Icons.checklist),
                    label: Text(s.docsTabChecklist),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Icons.account_balance_outlined),
                    label: Text(s.docsTabByScheme),
                  ),
                ],
                selected: {_viewMode},
                onSelectionChanged: (values) => setState(() => _viewMode = values.first),
              ),
              const SizedBox(height: 20),
              if (_viewMode == 0) ...[
                SectionHeader(title: s.documentsChecklistHeading),
                const SizedBox(height: 10),
                for (final key in docKeys) ...[
                  Builder(
                    builder: (context) {
                      final done = controller.isDocumentCompleted(key);
                      final info = s.documentInfo(key);
                      final schemeCount = controller.schemesRequiringDocument(key);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: done,
                          onChanged: (_) => controller.toggleDocumentCompleted(key),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          title: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(info.$1, style: Theme.of(context).textTheme.titleMedium),
                              StatusBadge(
                                label: done ? s.docsReadyBadge : s.docsPendingBadge,
                                color: done ? readyColor : pendingColor,
                                icon: done ? Icons.check_circle : Icons.schedule,
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(info.$2),
                                const SizedBox(height: 4),
                                Text(
                                  s.docsUsedInSchemes(schemeCount),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ] else ...[
                for (final GovernmentScheme scheme in controller.schemes) ...[
                  _SchemeDocumentsCard(
                    controller: controller,
                    scheme: scheme,
                    strings: s,
                    readyColor: readyColor,
                    pendingColor: pendingColor,
                    onOpenDetail: () => AppRoutes.push(
                      context,
                      SchemeDetailScreen(
                        controller: controller,
                        scheme: scheme,
                        onOpenTab: widget.onOpenTab,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
              if (doneCount > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _confirmReset(context, s),
                  icon: const Icon(Icons.refresh),
                  label: Text(s.resetChecklistButton),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SchemeDocumentsCard extends StatelessWidget {
  const _SchemeDocumentsCard({
    required this.controller,
    required this.scheme,
    required this.strings,
    required this.readyColor,
    required this.pendingColor,
    required this.onOpenDetail,
  });

  final SeniorHubController controller;
  final GovernmentScheme scheme;
  final AppStrings strings;
  final Color readyColor;
  final Color pendingColor;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localized = strings.schemeContent(scheme);
    final (done, total) = controller.schemeDocumentProgress(scheme);
    final allReady = done == total && total > 0;
    final progress = total == 0 ? 0.0 : done / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onOpenDetail,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      iconForSchemeCategory(scheme.category),
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(localized.title, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          strings.categoryLabel(scheme.category),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      semanticsLabel: localized.title,
                      semanticsValue: '${(progress * 100).round()}%',
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(allReady ? readyColor : colors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                StatusBadge(
                  label: allReady ? strings.docsAllReadyBadge : strings.docsSchemeProgress(done, total),
                  color: allReady ? readyColor : pendingColor,
                  icon: allReady ? Icons.check_circle : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final docKey in scheme.requiredDocuments)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: controller.isDocumentCompleted(docKey),
                title: Text(
                  strings.documentInfo(docKey).$1,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                onChanged: (_) => controller.toggleDocumentCompleted(docKey),
              ),
          ],
        ),
      ),
    );
  }
}
