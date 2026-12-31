import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/senior_hub_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/eligibility_evaluator.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/scheme_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'scheme_detail_screen.dart';

class EligibilityScreen extends StatefulWidget {
  const EligibilityScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    this.showBackButton = false,
  });

  final SeniorHubController controller;
  final ValueChanged<int> onOpenTab;
  final bool showBackButton;

  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  IncomeBracket _incomeBracket = IncomeBracket.belowLimit;
  bool _hasGovId = true;
  bool _hasBankAccount = true;
  bool _isLocalResident = true;
  bool _hasPrescription = false;
  bool _hasUtilityInName = false;
  EligibilityInput? _submittedInput;

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  void _checkEligibility() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final age = int.parse(_ageController.text.trim());
    setState(() {
      _submittedInput = EligibilityInput(
        age: age,
        incomeBracket: _incomeBracket,
        hasGovId: _hasGovId,
        hasBankAccount: _hasBankAccount,
        isLocalResident: _isLocalResident,
        hasPrescription: _hasPrescription,
        hasUtilityInName: _hasUtilityInName,
      );
    });
  }

  void _reset() {
    setState(() {
      _ageController.clear();
      _incomeBracket = IncomeBracket.belowLimit;
      _hasGovId = true;
      _hasBankAccount = true;
      _isLocalResident = true;
      _hasPrescription = false;
      _hasUtilityInName = false;
      _submittedInput = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor = isDark ? const Color(0xFF6EE7B7) : AppTheme.successGreen;
    final warningColor = isDark ? const Color(0xFFFCD34D) : AppTheme.warningAmber;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final submitted = _submittedInput;
        final allResults = submitted == null
            ? const <EligibilityResult>[]
            : EligibilityEvaluator.evaluateAll(controller.schemes, submitted);
        final suitable = allResults.where((r) => r.isPotentiallySuitable).toList();
        final partial = allResults.where((r) => !r.isPotentiallySuitable).toList();

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBackButton,
            title: Text(s.eligibilityTitle),
            actions: [
              IconButton(
                tooltip: s.settingsShortTooltip,
                onPressed: () => AppRoutes.openSettings(context),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPaddingH,
                12,
                AppConstants.screenPaddingH,
                32,
              ),
              children: [
                Text(s.eligibilityHeroTitle, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  s.eligibilityIntro,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: 3,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(
                            labelText: s.ageQuestionLabel,
                            hintText: s.ageHint,
                            prefixIcon: const Icon(Icons.cake_outlined),
                            counterText: '',
                          ),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '').trim());
                            if (parsed == null || parsed < 0 || parsed > 120) {
                              return s.ageValidationError;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(s.incomeQuestionLabel, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(s.incomeBelowLimit),
                              selected: _incomeBracket == IncomeBracket.belowLimit,
                              onSelected: (_) => setState(() => _incomeBracket = IncomeBracket.belowLimit),
                            ),
                            ChoiceChip(
                              label: Text(s.incomeAboveLimit),
                              selected: _incomeBracket == IncomeBracket.aboveLimit,
                              onSelected: (_) => setState(() => _incomeBracket = IncomeBracket.aboveLimit),
                            ),
                            ChoiceChip(
                              label: Text(s.incomeUnsure),
                              selected: _incomeBracket == IncomeBracket.unsure,
                              onSelected: (_) => setState(() => _incomeBracket = IncomeBracket.unsure),
                            ),
                          ],
                        ),
                        const Divider(height: 28),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.govIdQuestion),
                          value: _hasGovId,
                          onChanged: (v) => setState(() => _hasGovId = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.bankAccountQuestion),
                          value: _hasBankAccount,
                          onChanged: (v) => setState(() => _hasBankAccount = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.localResidentQuestion),
                          value: _isLocalResident,
                          onChanged: (v) => setState(() => _isLocalResident = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.prescriptionQuestion),
                          value: _hasPrescription,
                          onChanged: (v) => setState(() => _hasPrescription = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.utilityHolderQuestion),
                          value: _hasUtilityInName,
                          onChanged: (v) => setState(() => _hasUtilityInName = v),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _checkEligibility,
                            icon: const Icon(Icons.fact_check_outlined),
                            label: Text(s.checkEligibilityButton),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _reset,
                            icon: const Icon(Icons.refresh),
                            label: Text(s.resetFormButton),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (submitted != null) ...[
                  const SizedBox(height: AppConstants.sectionGap),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (suitable.isNotEmpty ? successColor : warningColor).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                      border: Border.all(
                        color: (suitable.isNotEmpty ? successColor : warningColor).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              suitable.isNotEmpty ? Icons.check_circle : Icons.info_outline,
                              color: suitable.isNotEmpty ? successColor : warningColor,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.eligibilitySummaryCount(suitable.length, allResults.length),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.eligibilityDisclaimer,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.sectionGap),
                  SectionHeader(title: s.suitableSchemesHeading),
                  const SizedBox(height: 10),
                  if (suitable.isEmpty)
                    EmptyStateView(
                      icon: Icons.info_outline,
                      title: s.noSuitableTitle,
                      subtitle: s.noSuitableSubtitle,
                    )
                  else
                    for (final result in suitable) ...[
                      SchemeCard(
                        scheme: result.scheme,
                        strings: s,
                        isFavourite: controller.isFavouriteScheme(result.scheme.id),
                        onTap: () => AppRoutes.push(
                          context,
                          SchemeDetailScreen(
                            controller: controller,
                            scheme: result.scheme,
                            onOpenTab: widget.onOpenTab,
                          ),
                        ),
                        onToggleFavourite: () => controller.toggleFavouriteScheme(result.scheme.id),
                      ),
                      const SizedBox(height: 12),
                    ],
                  if (partial.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SectionHeader(title: s.otherSchemesHeading),
                    const SizedBox(height: 10),
                    for (final result in partial) ...[
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                          onTap: () => AppRoutes.push(
                            context,
                            SchemeDetailScreen(
                              controller: controller,
                              scheme: result.scheme,
                              onOpenTab: widget.onOpenTab,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.schemeContent(result.scheme).title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                StatusBadge(
                                  label: s.unmetPrefix(
                                    result.unmet
                                        .map((c) => s.criterionLabel(c, result.scheme.minAge))
                                        .join(', '),
                                  ),
                                  color: warningColor,
                                  icon: Icons.warning_amber_rounded,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => widget.onOpenTab(AppRoutes.documentsTab),
                  icon: const Icon(Icons.folder_outlined),
                  label: Text(s.reviewDocuments),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
