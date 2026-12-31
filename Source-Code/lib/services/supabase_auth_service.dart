import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';

class SupabaseAuthResult {
  const SupabaseAuthResult({required this.success, this.message});
  final bool success;
  final String? message;
}

/// Safe mobile client wrapper for Supabase Auth & RLS-protected PostgreSQL sync.
/// Only uses the public anon/publishable key; never holds secret keys.
class SupabaseAuthService {
  SupabaseAuthService({this.isInitialized = false});

  final bool isInitialized;

  SupabaseClient? get _client => isInitialized ? Supabase.instance.client : null;

  static Future<SupabaseAuthService> initializeIfConfigured() async {
    if (!SupabaseConfig.isConfigured) {
      return SupabaseAuthService(isInitialized: false);
    }
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
    return SupabaseAuthService(isInitialized: true);
  }

  User? get currentUser => _client?.auth.currentUser;
  bool get isSignedIn => currentUser != null;
  String? get userEmail => currentUser?.email;

  Future<SupabaseAuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Cloud sign-in is not configured in this build.',
      );
    }
    try {
      await client.auth.signInWithPassword(email: email.trim(), password: password);
      return const SupabaseAuthResult(success: true);
    } on AuthException catch (e) {
      return SupabaseAuthResult(success: false, message: e.message);
    } catch (_) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Unable to sign in right now. Please try again.',
      );
    }
  }

  Future<SupabaseAuthResult> signUp({
    required String email,
    required String password,
    required String fullName,
    String role = 'senior',
  }) async {
    final client = _client;
    if (client == null) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Cloud sign-up is not configured in this build.',
      );
    }
    try {
      final safeRole = role == 'caregiver' ? 'caregiver' : 'senior';
      await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'role': safeRole,
        },
      );
      return const SupabaseAuthResult(
        success: true,
        message: 'Account created. Check your email if verification is required.',
      );
    } on AuthException catch (e) {
      return SupabaseAuthResult(success: false, message: e.message);
    } catch (_) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Unable to create account right now. Please try again.',
      );
    }
  }

  Future<SupabaseAuthResult> sendPasswordReset(String email) async {
    final client = _client;
    if (client == null) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Cloud password reset is not configured in this build.',
      );
    }
    try {
      await client.auth.resetPasswordForEmail(email.trim());
      return const SupabaseAuthResult(
        success: true,
        message: 'Password reset link sent if the email exists.',
      );
    } on AuthException catch (e) {
      return SupabaseAuthResult(success: false, message: e.message);
    } catch (_) {
      return const SupabaseAuthResult(
        success: false,
        message: 'Unable to send reset email right now.',
      );
    }
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }

  // --- RLS-enforced PostgreSQL sync helpers ---

  Future<List<String>> fetchFavouriteSchemeIds() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return const [];
    final rows = await client
        .from('user_favourites')
        .select('scheme_id')
        .eq('user_id', user.id);
    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((r) => r['scheme_id'].toString())
        .toList();
  }

  Future<void> setFavourite(String schemeId, bool isFavourite) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    if (isFavourite) {
      await client.from('user_favourites').upsert({
        'user_id': user.id,
        'scheme_id': schemeId,
      });
    } else {
      await client
          .from('user_favourites')
          .delete()
          .eq('user_id', user.id)
          .eq('scheme_id', schemeId);
    }
  }

  Future<void> clearFavourites() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    await client.from('user_favourites').delete().eq('user_id', user.id);
  }

  Future<Set<String>> fetchCompletedDocuments() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return {};
    final rows = await client
        .from('user_document_progress')
        .select('doc_key')
        .eq('user_id', user.id)
        .eq('is_completed', true);
    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((r) => r['doc_key'].toString())
        .toSet();
  }

  Future<void> setDocumentCompleted(String docKey, bool isCompleted) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    await client.from('user_document_progress').upsert({
      'user_id': user.id,
      'doc_key': docKey,
      'is_completed': isCompleted,
    });
  }

  Future<void> clearCompletedDocuments() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    await client.from('user_document_progress').delete().eq('user_id', user.id);
  }

  Future<void> syncPreferences({
    required String languageCode,
    required String themeMode,
    required double textScale,
    required bool highContrast,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    await client.from('profiles').update({
      'language_code': languageCode,
      'theme_mode': themeMode,
      'text_scale': textScale,
      'high_contrast': highContrast,
    }).eq('id', user.id);
  }
}
