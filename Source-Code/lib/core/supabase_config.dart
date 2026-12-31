import 'dart:convert';

/// Public Supabase client configuration injected strictly via `--dart-define`.
///
/// SECURITY:
/// - Only `SUPABASE_URL` and the public `SUPABASE_ANON_KEY` (or publishable key)
///   are accepted in the mobile application.
/// - Never embed `service_role` keys, JWT secrets, or database passwords in Flutter.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      url.trim().isNotEmpty && anonKey.trim().isNotEmpty && isSafeClientKey(anonKey);

  /// Rejects accidentally injected `service_role` JWTs or secret-prefixed keys.
  static bool isSafeClientKey(String key) {
    final trimmed = key.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('sb_secret_')) return false;

    final parts = trimmed.split('.');
    if (parts.length == 3) {
      try {
        final normalized = base64Url.normalize(parts[1]);
        final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
        if (payload is Map<String, dynamic> && payload['role'] == 'service_role') {
          return false;
        }
      } catch (_) {
        // Non-JWT publishable keys (e.g., sb_publishable_...) are allowed.
      }
    }
    return true;
  }
}
