import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:senior_hub/core/storage_keys.dart';
import 'package:senior_hub/models/government_scheme.dart';
import 'package:senior_hub/providers/senior_hub_controller.dart';
import 'package:senior_hub/services/local_storage_service.dart';
import 'package:senior_hub/services/senior_hub_database.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('senior_hub_sqlite_test_');
    dbPath = p.join(tempDir.path, 'senior_hub_test.db');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('SQLite persists cached schemes, favourites, language, and checklist across restart', () async {
    // --- Session 1: First launch ---
    SharedPreferences.setMockInitialValues({});
    final storage1 = await LocalStorageService.create();
    final db1 = await SeniorHubDatabase.open(
      factory: databaseFactoryFfi,
      pathOverride: dbPath,
    );
    final controller1 = SeniorHubController(storage: storage1, database: db1);
    await controller1.initialize();

    expect(controller1.schemes.length, 8);
    expect(controller1.languageCode, 'en');
    expect(controller1.favouriteSchemeIds, isEmpty);
    expect(controller1.completedDocumentsCount, 0);

    // Save user state into SQLite.
    await controller1.toggleFavouriteScheme('scheme_pension_1');
    await controller1.toggleFavouriteScheme('scheme_travel_2');
    await controller1.setLanguageCode('ta');
    await controller1.setThemeMode('dark');
    await controller1.setTextScale(1.3);
    await controller1.setHighContrast(true);
    await controller1.toggleDocumentCompleted('Identity Proof');
    await controller1.toggleDocumentCompleted('Age Proof');

    // Simulate app termination.
    await db1.close();

    // --- Session 2: Fresh app restart with empty SharedPreferences ---
    // Keeping only the `seeded` flag forces the controller to restore
    // schemes, favourites, preferences, and checklist strictly from SQLite.
    SharedPreferences.setMockInitialValues({StorageKeys.seeded: true});
    final storage2 = await LocalStorageService.create();
    final db2 = await SeniorHubDatabase.open(
      factory: databaseFactoryFfi,
      pathOverride: dbPath,
    );
    final controller2 = SeniorHubController(storage: storage2, database: db2);
    await controller2.initialize();

    // Verify cached schemes restored from SQLite with all fields intact.
    expect(controller2.schemes.length, 8);
    final pension = controller2.schemes.firstWhere((s) => s.id == 'scheme_pension_1');
    expect(pension.category, SchemeCategory.pension);
    expect(pension.requiresLowIncome, isTrue);
    expect(pension.applicationLinks, isNotEmpty);

    // Verify favourites restored from SQLite.
    expect(controller2.favouriteSchemeIds.toSet(), {'scheme_pension_1', 'scheme_travel_2'});

    // Verify language and accessibility preferences restored from SQLite.
    expect(controller2.languageCode, 'ta');
    expect(controller2.isTamil, isTrue);
    expect(controller2.profile.themeMode, 'dark');
    expect(controller2.textScale, 1.3);
    expect(controller2.highContrast, isTrue);

    // Verify document checklist progress restored from SQLite.
    expect(controller2.completedDocumentsCount, 2);
    expect(controller2.isDocumentCompleted('Identity Proof'), isTrue);
    expect(controller2.isDocumentCompleted('Age Proof'), isTrue);
    expect(controller2.isDocumentCompleted('Bank Details'), isFalse);

    await db2.close();
  });

  test('SQLite cacheSchemes updates existing scheme records cleanly', () async {
    final db = await SeniorHubDatabase.open(
      factory: databaseFactoryFfi,
      pathOverride: dbPath,
    );

    const sample = GovernmentScheme(
      id: 'custom_1',
      title: 'Original Title',
      category: SchemeCategory.other,
      provider: 'Dept A',
      summary: 'Summary',
      benefits: 'Benefit',
      eligibilitySummary: 'Age 60+',
      conditions: ['Rule 1'],
      requiredDocuments: ['Identity Proof'],
      applicationLinks: [SchemeApplicationLink(label: 'Apply', url: 'https://example.gov/apply')],
      minAge: 60,
    );

    await db.cacheSchemes([sample]);
    var cached = await db.getCachedSchemes();
    expect(cached.length, 1);
    expect(cached.first.title, 'Original Title');

    const updated = GovernmentScheme(
      id: 'custom_1',
      title: 'Updated Offline Title',
      category: SchemeCategory.pension,
      provider: 'Dept B',
      summary: 'Updated Summary',
      benefits: 'Updated Benefit',
      eligibilitySummary: 'Age 65+',
      conditions: ['Rule 1', 'Rule 2'],
      requiredDocuments: ['Identity Proof', 'Age Proof'],
      applicationLinks: [SchemeApplicationLink(label: 'Portal', url: 'https://example.gov/v2')],
      minAge: 65,
      requiresLowIncome: true,
    );

    await db.cacheSchemes([updated]);
    cached = await db.getCachedSchemes();
    expect(cached.length, 1);
    expect(cached.first.title, 'Updated Offline Title');
    expect(cached.first.minAge, 65);
    expect(cached.first.requiresLowIncome, isTrue);
    expect(cached.first.conditions.length, 2);

    await db.close();
  });
}
