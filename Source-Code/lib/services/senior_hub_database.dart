import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/government_scheme.dart';

/// Preference keys stored in the SQLite `app_preferences` table.
abstract final class DbPrefKeys {
  static const languageCode = 'language_code';
  static const themeMode = 'theme_mode';
  static const textScale = 'text_scale';
  static const highContrast = 'high_contrast';
}

/// Offline SQLite database storing cached schemes, favourites,
/// document checklist progress, and user preferences (language/accessibility).
class SeniorHubDatabase {
  SeniorHubDatabase._(this._db);

  static const int schemaVersion = 1;
  static const String dbFileName = 'senior_hub.db';

  final Database _db;

  bool get isOpen => _db.isOpen;

  static Future<SeniorHubDatabase> open({
    DatabaseFactory? factory,
    String? pathOverride,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = pathOverride ?? p.join(await dbFactory.getDatabasesPath(), dbFileName);

    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE schemes (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              category TEXT NOT NULL,
              provider TEXT NOT NULL,
              summary TEXT NOT NULL,
              benefits TEXT NOT NULL,
              eligibility_summary TEXT NOT NULL,
              conditions_json TEXT NOT NULL,
              required_documents_json TEXT NOT NULL,
              application_links_json TEXT NOT NULL,
              min_age INTEGER NOT NULL,
              requires_low_income INTEGER NOT NULL,
              requires_bank_account INTEGER NOT NULL,
              requires_local_residency INTEGER NOT NULL,
              requires_prescription INTEGER NOT NULL,
              requires_utility_holder INTEGER NOT NULL,
              requires_gov_id INTEGER NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          await database.execute('''
            CREATE TABLE favourites (
              scheme_id TEXT PRIMARY KEY,
              saved_at TEXT NOT NULL
            )
          ''');
          await database.execute('''
            CREATE TABLE document_checklist (
              doc_key TEXT PRIMARY KEY,
              is_completed INTEGER NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          await database.execute('''
            CREATE TABLE app_preferences (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    return SeniorHubDatabase._(db);
  }

  // --- Cached Schemes ---

  Future<void> cacheSchemes(List<GovernmentScheme> schemes) async {
    final now = DateTime.now().toIso8601String();
    await _db.transaction((txn) async {
      final batch = txn.batch();
      for (final scheme in schemes) {
        batch.insert(
          'schemes',
          {
            'id': scheme.id,
            'title': scheme.title,
            'category': scheme.category.name,
            'provider': scheme.provider,
            'summary': scheme.summary,
            'benefits': scheme.benefits,
            'eligibility_summary': scheme.eligibilitySummary,
            'conditions_json': jsonEncode(scheme.conditions),
            'required_documents_json': jsonEncode(scheme.requiredDocuments),
            'application_links_json': jsonEncode(
              scheme.applicationLinks.map((e) => e.toJson()).toList(),
            ),
            'min_age': scheme.minAge,
            'requires_low_income': scheme.requiresLowIncome ? 1 : 0,
            'requires_bank_account': scheme.requiresBankAccount ? 1 : 0,
            'requires_local_residency': scheme.requiresLocalResidency ? 1 : 0,
            'requires_prescription': scheme.requiresPrescription ? 1 : 0,
            'requires_utility_holder': scheme.requiresUtilityHolder ? 1 : 0,
            'requires_gov_id': scheme.requiresGovId ? 1 : 0,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<GovernmentScheme>> getCachedSchemes() async {
    final rows = await _db.query('schemes', orderBy: 'rowid ASC');
    return rows.map((row) {
      final conditions = (jsonDecode(row['conditions_json'] as String) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
      final docs = (jsonDecode(row['required_documents_json'] as String) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
      final links = (jsonDecode(row['application_links_json'] as String) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(SchemeApplicationLink.fromJson)
          .toList();

      return GovernmentScheme(
        id: row['id'] as String,
        title: row['title'] as String,
        category: SchemeCategory.values.firstWhere(
          (c) => c.name == row['category'],
          orElse: () => SchemeCategory.other,
        ),
        provider: row['provider'] as String,
        summary: row['summary'] as String,
        benefits: row['benefits'] as String,
        eligibilitySummary: row['eligibility_summary'] as String,
        conditions: conditions,
        requiredDocuments: docs,
        applicationLinks: links,
        minAge: row['min_age'] as int,
        requiresLowIncome: (row['requires_low_income'] as int) == 1,
        requiresBankAccount: (row['requires_bank_account'] as int) == 1,
        requiresLocalResidency: (row['requires_local_residency'] as int) == 1,
        requiresPrescription: (row['requires_prescription'] as int) == 1,
        requiresUtilityHolder: (row['requires_utility_holder'] as int) == 1,
        requiresGovId: (row['requires_gov_id'] as int) == 1,
      );
    }).toList();
  }

  // --- Favourites ---

  Future<List<String>> getFavouriteIds() async {
    final rows = await _db.query('favourites', orderBy: 'saved_at ASC');
    return rows.map((row) => row['scheme_id'] as String).toList();
  }

  Future<void> setFavourite(String schemeId, bool isFavourite) async {
    if (isFavourite) {
      await _db.insert(
        'favourites',
        {
          'scheme_id': schemeId,
          'saved_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await _db.delete(
        'favourites',
        where: 'scheme_id = ?',
        whereArgs: [schemeId],
      );
    }
  }

  Future<void> clearFavourites() async {
    await _db.delete('favourites');
  }

  // --- Document Checklist Progress ---

  Future<Set<String>> getCompletedDocuments() async {
    final rows = await _db.query(
      'document_checklist',
      where: 'is_completed = ?',
      whereArgs: [1],
    );
    return rows.map((row) => row['doc_key'] as String).toSet();
  }

  Future<void> setDocumentCompleted(String docKey, bool isCompleted) async {
    await _db.insert(
      'document_checklist',
      {
        'doc_key': docKey,
        'is_completed': isCompleted ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearCompletedDocuments() async {
    await _db.delete('document_checklist');
  }

  // --- Preferences (Language, Theme, Font Size, High Contrast) ---

  Future<String?> getPreference(String key) async {
    final rows = await _db.query(
      'app_preferences',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> setPreference(String key, String value) async {
    await _db.insert(
      'app_preferences',
      {
        'key': key,
        'value': value,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() => _db.close();
}
