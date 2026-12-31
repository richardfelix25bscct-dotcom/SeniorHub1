import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:senior_hub/app.dart';
import 'package:senior_hub/providers/senior_hub_controller.dart';
import 'package:senior_hub/screens/auth_screen.dart';
import 'package:senior_hub/services/local_storage_service.dart';
import 'package:senior_hub/services/supabase_auth_service.dart';
import 'package:senior_hub/utils/date_formatters.dart';

Future<SeniorHubController> _createController() async {
  SharedPreferences.setMockInitialValues({});
  final storage = await LocalStorageService.create();
  final controller = SeniorHubController(storage: storage);
  await controller.initialize();
  return controller;
}

void main() {
  testWidgets('AuthScreen renders offline notice, toggles Sign Up, and supports Tamil', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: SupabaseAuthService(isInitialized: false),
          isTamil: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Offline SQLite mode continues to work'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    await tester.tap(find.text('Create Account').first);
    await tester.pumpAndSettle();
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Senior'), findsOneWidget);
    expect(find.text('Caregiver'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: SupabaseAuthService(isInitialized: false),
          isTamil: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('உள்நுழை'), findsOneWidget);
    expect(find.text('பதிவு செய்'), findsOneWidget);
  });

  testWidgets('Settings opens AuthScreen cleanly and bilingual search works in Tamil mode', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = await _createController();
    await controller.setLanguageCode('ta');
    await tester.pumpWidget(SeniorHubApp(controller: controller));
    await tester.pumpAndSettle();

    // Verify Tamil search matches English keyword seamlessly (bilingual search)
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('திட்டங்கள்')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'transit');
    await tester.pumpAndSettle();
    expect(find.text('மூத்த குடிமக்கள் நகரப் போக்குவரத்துச் சலுகை'), findsOneWidget);

    // Open Settings -> Account & Cloud Sync -> AuthScreen
    await tester.tap(find.byTooltip('அமைப்புகள்'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('உள்நுழைய / பதிவு செய்'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('உள்நுழைய / பதிவு செய்'));
    await tester.pumpAndSettle();
    expect(find.text('உள்நுழை'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('SupabaseAuthService returns clear message when unconfigured', () async {
    final service = SupabaseAuthService(isInitialized: false);
    expect(service.isSignedIn, isFalse);

    final signIn = await service.signIn(email: 'a@b.com', password: 'password123');
    expect(signIn.success, isFalse);
    expect(signIn.message, contains('not configured'));

    final signUp = await service.signUp(
      email: 'a@b.com',
      password: 'password123',
      fullName: 'Margaret',
    );
    expect(signUp.success, isFalse);
    expect(signUp.message, contains('not configured'));

    final reset = await service.sendPasswordReset('a@b.com');
    expect(reset.success, isFalse);
  });

  test('DateFormatters formats fullDate in both English and Tamil', () {
    final sampleDate = DateTime(2026, 12, 31); // Thursday
    expect(DateFormatters.fullDate(sampleDate), 'Thursday, December 31');
    expect(DateFormatters.fullDate(sampleDate, isTamil: true), 'வியாழன், டிசம்பர் 31');
  });

  testWidgets('Accessibility guidelines & 1.5x max font scale pass across core tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = await _createController();
    await controller.setHighContrast(true);
    await controller.setTextScale(1.5);

    await tester.pumpWidget(SeniorHubApp(controller: controller));
    await tester.pumpAndSettle();

    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();

    final navBar = find.byType(NavigationBar);
    for (final tab in ['Home', 'Schemes', 'Eligibility', 'Documents', 'Favourites']) {
      await tester.tap(find.descendant(of: navBar, matching: find.text(tab)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Unexpected error on $tab at 1.5x text scale');
    }
  });
}
