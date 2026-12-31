import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:senior_hub/app.dart';
import 'package:senior_hub/models/appointment.dart';
import 'package:senior_hub/models/daily_check_in.dart';
import 'package:senior_hub/models/dose_log.dart';
import 'package:senior_hub/models/government_scheme.dart';
import 'package:senior_hub/models/medication.dart';
import 'package:senior_hub/providers/senior_hub_controller.dart';
import 'package:senior_hub/routes/app_routes.dart';
import 'package:senior_hub/services/local_storage_service.dart';
import 'package:senior_hub/utils/date_formatters.dart';
import 'package:senior_hub/utils/eligibility_evaluator.dart';
import 'package:senior_hub/utils/validators.dart';

Future<SeniorHubController> _createController() async {
  SharedPreferences.setMockInitialValues({});
  final storage = await LocalStorageService.create();
  final controller = SeniorHubController(storage: storage);
  await controller.initialize();
  return controller;
}

void main() {
  group('Utilities & Models', () {
    test('DateFormatters formats 24h time and date keys', () {
      expect(DateFormatters.timeFrom24h('08:05'), '8:05 AM');
      expect(DateFormatters.timeFrom24h('13:30'), '1:30 PM');
      expect(DateFormatters.timeFrom24h('00:00'), '12:00 AM');
      expect(DateFormatters.dateKey(DateTime(2026, 4, 7)), '2026-04-07');
    });

    test('Validators enforce required fields and 4-digit PIN', () {
      expect(Validators.requiredText('  ', label: 'Name'), isNotNull);
      expect(Validators.requiredText('Margaret', label: 'Name'), isNull);
      expect(Validators.pinCode('123'), isNotNull);
      expect(Validators.pinCode('1234'), isNull);
      expect(Validators.hashPin('1234'), Validators.hashPin('1234'));
      expect(Validators.hashPin('1234'), isNot(Validators.hashPin('4321')));
    });

    test('Medication JSON round-trip preserves fields', () {
      final original = Medication(
        id: 'm1',
        profileId: 'p1',
        name: 'Aspirin',
        dosage: '81 mg',
        instructions: 'With food',
        frequency: 'Daily',
        scheduledTimes: const ['08:00', '20:00'],
        remainingQuantity: 14,
        isActive: true,
        createdAt: DateTime(2026, 1, 1, 8),
      );
      final restored = Medication.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.scheduledTimes, original.scheduledTimes);
      expect(restored.remainingQuantity, original.remainingQuantity);
    });
  });

  group('SeniorHubController', () {
    test('Seeds default data and persists dose status updates', () async {
      final controller = await _createController();
      expect(controller.medications, isNotEmpty);
      expect(controller.appointments, isNotEmpty);
      expect(controller.contacts, isNotEmpty);

      final pending = controller.nextPendingDose;
      expect(pending, isNotNull);
      final initialQty = pending!.medication.remainingQuantity;

      await controller.logDose(
        medication: pending.medication,
        dateKey: pending.dateKey,
        scheduledTime: pending.scheduledTime,
        status: DoseStatus.taken,
      );
      expect(controller.findMedication(pending.medication.id)!.remainingQuantity, initialQty - 1);

      await controller.clearDoseLog(
        medication: pending.medication,
        dateKey: pending.dateKey,
        scheduledTime: pending.scheduledTime,
      );
      expect(controller.findMedication(pending.medication.id)!.remainingQuantity, initialQty);
    });

    test('Saves check-ins, appointment status, and caregiver PIN guard', () async {
      final controller = await _createController();
      await controller.saveCheckIn(
        moodLevel: MoodLevel.great,
        systolicBp: 120,
        diastolicBp: 76,
        notes: 'Feeling rested',
      );
      expect(controller.todayCheckIn?.moodLevel, MoodLevel.great);
      expect(controller.todayCheckIn?.bloodPressureText, '120/76 mmHg');

      final appt = controller.nextAppointment!;
      await controller.updateAppointmentStatus(appt.id, AppointmentStatus.completed);
      expect(controller.pastAppointments.any((a) => a.id == appt.id), isTrue);

      await controller.setCaregiverPin('2468');
      expect(controller.isCaregiverUnlocked, isFalse);
      expect(controller.unlockCaregiverMode('1111'), isFalse);
      expect(controller.unlockCaregiverMode('2468'), isTrue);
      expect(controller.isCaregiverUnlocked, isTrue);
    });
  });

  group('SeniorHubApp Navigation & Routes', () {
    testWidgets('Renders 5-tab navigation shell and navigates across all tabs', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);
      expect(find.descendant(of: navBar, matching: find.text('Home')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Schemes')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Eligibility')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Documents')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Favourites')), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Schemes')));
      await tester.pumpAndSettle();
      expect(find.text('Government Schemes'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Eligibility')));
      await tester.pumpAndSettle();
      expect(find.text('Find schemes you may qualify for'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Documents')));
      await tester.pumpAndSettle();
      expect(find.text('Scheme Application Checklist'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('Favourites')));
      await tester.pumpAndSettle();
      expect(find.text('No favourite schemes yet'), findsOneWidget);
    });

    testWidgets('Opens Settings route via header button and supports named routes', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings & Accessibility'));
      await tester.pumpAndSettle();
      expect(find.text('Settings & Accessibility'), findsOneWidget);

      expect(AppRoutes.tabIndexForRoute(AppRoutes.home), AppRoutes.homeTab);
      expect(AppRoutes.tabIndexForRoute(AppRoutes.schemes), AppRoutes.schemesTab);
      expect(AppRoutes.tabIndexForRoute(AppRoutes.eligibility), AppRoutes.eligibilityTab);
      expect(AppRoutes.tabIndexForRoute(AppRoutes.documents), AppRoutes.documentsTab);
      expect(AppRoutes.tabIndexForRoute(AppRoutes.favourites), AppRoutes.favouritesTab);
      expect(AppRoutes.tabIndexForRoute(AppRoutes.settings), isNull);
    });

    testWidgets('Home screen displays welcome message and navigates via cards', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Welcome, Margaret'), findsOneWidget);
      expect(find.text('Your guide to senior benefits'), findsOneWidget);
      expect(find.text('Government Schemes'), findsOneWidget);
      expect(find.text('Documents'), findsWidgets);
      expect(find.text('Favourites'), findsWidgets);

      await tester.tap(find.text('Government Schemes'));
      await tester.pumpAndSettle();
      expect(find.text('Old Age Monthly Pension Scheme'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Eligibility Checker'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Eligibility Checker'), findsOneWidget);
      await tester.tap(find.text('Eligibility Checker'));
      await tester.pumpAndSettle();
      expect(find.text('Find schemes you may qualify for'), findsOneWidget);
    });

    test('Loads all 4 scheme categories and toggles favourites', () async {
      final controller = await _createController();
      final categories = controller.schemes.map((s) => s.category).toSet();
      expect(categories, containsAll(SchemeCategory.values));

      final firstScheme = controller.schemes.first;
      expect(controller.isFavouriteScheme(firstScheme.id), isFalse);
      await controller.toggleFavouriteScheme(firstScheme.id);
      expect(controller.isFavouriteScheme(firstScheme.id), isTrue);
      expect(controller.favouriteSchemes.map((s) => s.id), contains(firstScheme.id));
    });

    testWidgets('Filters schemes by category and saves favourite', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Schemes')));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilterChip, 'Pension'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Health-Care'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Travel'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Other Benefits'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Travel'));
      await tester.pumpAndSettle();
      expect(find.text('Senior Transit Fare Concession'), findsOneWidget);
      expect(find.text('Old Age Monthly Pension Scheme'), findsNothing);

      await tester.tap(find.byTooltip('Save to Favourites').first);
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Favourites')));
      await tester.pumpAndSettle();
      expect(find.text('Senior Transit Fare Concession'), findsOneWidget);
    });

    testWidgets('Searches schemes by name, multi-word keyword, and category, then clears', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Schemes')));
      await tester.pumpAndSettle();

      // Search by keyword inside benefits
      await tester.enterText(find.byType(TextField), 'cashless inpatient');
      await tester.pumpAndSettle();
      expect(find.text('Senior Health Coverage Card'), findsOneWidget);
      expect(find.text('Old Age Monthly Pension Scheme'), findsNothing);

      // Search by category name
      await tester.enterText(find.byType(TextField), 'pension');
      await tester.pumpAndSettle();
      expect(find.text('Old Age Monthly Pension Scheme'), findsOneWidget);
      expect(find.text('Senior Health Coverage Card'), findsNothing);

      // Search with no match shows empty state and Clear Filters resets all
      await tester.enterText(find.byType(TextField), 'zzzz_no_match');
      await tester.pumpAndSettle();
      expect(find.text('No matching schemes'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();
      expect(find.text('8 schemes shown (sample data)'), findsOneWidget);
    });

    testWidgets('Opens Scheme Details with department, conditions, documents, and links', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Schemes')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Old Age Monthly Pension Scheme'));
      await tester.pumpAndSettle();

      expect(find.text('Scheme Details'), findsOneWidget);
      expect(find.text('Old Age Monthly Pension Scheme'), findsOneWidget);
      expect(find.text('Department: Social Welfare Department (Sample)'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Benefits'), findsOneWidget);
      expect(find.text('Eligibility'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Conditions'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Conditions'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Official Pension Portal (Sample)'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Required Documents'), findsOneWidget);
      expect(find.text('Official Application Links'), findsOneWidget);
      expect(find.text('Official Pension Portal (Sample)'), findsOneWidget);
    });

    testWidgets('Opens Emergency & Medical ID sheet from Home banner', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Emergency & Medical ID'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Emergency & Medical ID'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Services'), findsOneWidget);
      expect(find.text('Medical ID Card'), findsOneWidget);
    });

    test('Persists language preference and translates every scheme to Tamil', () async {
      final controller = await _createController();
      expect(controller.languageCode, 'en');
      expect(controller.isTamil, isFalse);

      await controller.setLanguageCode('ta');
      expect(controller.languageCode, 'ta');
      expect(controller.isTamil, isTrue);

      for (final scheme in controller.schemes) {
        final ta = controller.strings.schemeContent(scheme);
        expect(ta.title, isNot(scheme.title));
        expect(ta.provider, isNot(scheme.provider));
        expect(ta.summary, isNot(scheme.summary));
        expect(ta.requiredDocuments.length, scheme.requiredDocuments.length);
        expect(ta.linkLabels.length, scheme.applicationLinks.length);
      }
    });

    testWidgets('Switches between English and Tamil from Settings', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings & Accessibility'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('அமைப்புகள் & அணுகல்'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);
      expect(find.descendant(of: navBar, matching: find.text('முகப்பு')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('திட்டங்கள்')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('தகுதி')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('ஆவணங்கள்')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('பிடித்தவை')), findsOneWidget);
      expect(find.text('வணக்கம், Margaret'), findsOneWidget);

      await tester.tap(find.descendant(of: navBar, matching: find.text('திட்டங்கள்')));
      await tester.pumpAndSettle();
      expect(find.text('முதியோர் மாதாந்திர ஓய்வூதியத் திட்டம்'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'ஓய்வூதியம்'), findsOneWidget);
    });

    test('Persists high contrast mode and clamps adjustable text scale', () async {
      final controller = await _createController();
      expect(controller.highContrast, isFalse);
      await controller.setHighContrast(true);
      expect(controller.highContrast, isTrue);

      await controller.setTextScale(1.4);
      expect(controller.textScale, 1.4);
      await controller.setTextScale(2.5);
      expect(controller.textScale, 1.5);
      await controller.setTextScale(0.5);
      expect(controller.textScale, 1.0);
    });

    testWidgets('Toggles High Contrast and scales text cleanly without overflow', (tester) async {
      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings & Accessibility'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('High Contrast Mode'));
      await tester.pumpAndSettle();
      expect(controller.highContrast, isTrue);

      await tester.scrollUntilVisible(
        find.byTooltip('Increase text size'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();
      expect(controller.textScale, 1.2);
      expect(find.text('Live Preview'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);
      for (final label in ['Home', 'Schemes', 'Eligibility', 'Documents', 'Favourites']) {
        await tester.tap(find.descendant(of: navBar, matching: find.text(label)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    test('EligibilityEvaluator evaluates age and criteria rules accurately', () async {
      final controller = await _createController();
      final underAgeResults = EligibilityEvaluator.evaluateAll(
        controller.schemes,
        const EligibilityInput(age: 55),
      );
      expect(underAgeResults.where((r) => r.isPotentiallySuitable), isEmpty);

      final seniorResults = EligibilityEvaluator.evaluateAll(
        controller.schemes,
        const EligibilityInput(
          age: 67,
          incomeBracket: IncomeBracket.belowLimit,
          hasGovId: true,
          hasBankAccount: true,
          isLocalResident: true,
          hasPrescription: true,
          hasUtilityInName: true,
        ),
      );
      expect(seniorResults.where((r) => r.isPotentiallySuitable).length, controller.schemes.length);

      final partialResults = EligibilityEvaluator.evaluateAll(
        controller.schemes,
        const EligibilityInput(
          age: 62,
          incomeBracket: IncomeBracket.aboveLimit,
          hasGovId: true,
          hasBankAccount: false,
          isLocalResident: true,
          hasPrescription: false,
          hasUtilityInName: false,
        ),
      );
      final pension = partialResults.firstWhere((r) => r.scheme.id == 'scheme_pension_1');
      expect(pension.isPotentiallySuitable, isFalse);
      expect(pension.unmet, containsAll([EligibilityCriterion.lowIncome, EligibilityCriterion.bankAccount]));
    });

    testWidgets('Eligibility Checker validates age and displays matching schemes', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Eligibility')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '68');
      await tester.tap(find.text('Check Eligibility'));
      await tester.pumpAndSettle();

      expect(find.text('6 of 8 schemes may suit you'), findsOneWidget);
      expect(find.text('Potentially Suitable Schemes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('Tracks completed documents and per-scheme readiness progress', () async {
      final controller = await _createController();
      expect(controller.completedDocumentsCount, 0);
      expect(controller.allRequiredDocumentKeys, containsAll(['Identity Proof', 'Age Proof', 'Address Proof', 'Bank Details']));

      final health2 = controller.schemes.firstWhere((s) => s.id == 'scheme_health_2');
      expect(controller.schemeDocumentProgress(health2), (0, 2));

      await controller.toggleDocumentCompleted('Identity Proof');
      await controller.toggleDocumentCompleted('Age Proof');
      expect(controller.completedDocumentsCount, 2);
      expect(controller.schemeDocumentProgress(health2), (2, 2));

      await controller.resetCompletedDocuments();
      expect(controller.completedDocumentsCount, 0);
    });

    testWidgets('Documents screen marks items complete and updates By Scheme progress', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await _createController();
      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Documents')));
      await tester.pumpAndSettle();

      expect(find.text('0 of 4 documents ready'), findsOneWidget);
      await tester.tap(find.text('Identity Proof'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Age Proof'));
      await tester.pumpAndSettle();

      expect(find.text('2 of 4 documents ready'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      await tester.tap(find.text('By Scheme'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('All Ready'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Removes saved scheme from Favourites with Undo and supports Clear All', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await _createController();
      await controller.toggleFavouriteScheme('scheme_pension_1');
      await controller.toggleFavouriteScheme('scheme_travel_1');

      await tester.pumpWidget(SeniorHubApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Favourites')));
      await tester.pumpAndSettle();

      expect(find.text('2 saved schemes'), findsOneWidget);
      expect(find.text('Remove'), findsNWidgets(2));

      await tester.tap(find.text('Remove').first);
      await tester.pumpAndSettle();
      expect(find.text('1 saved scheme'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('2 saved schemes'), findsOneWidget);

      await controller.clearAllFavourites();
      await tester.pumpAndSettle();
      expect(find.text('No favourite schemes yet'), findsOneWidget);
    });
  });
}
