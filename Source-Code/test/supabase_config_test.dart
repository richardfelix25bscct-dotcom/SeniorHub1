import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:senior_hub/core/supabase_config.dart';

String _fakeJwtWithRole(String role) {
  final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}')).replaceAll('=', '');
  final payload = base64Url.encode(utf8.encode('{"role":"$role"}')).replaceAll('=', '');
  return '$header.$payload.signature';
}

void main() {
  test('SupabaseConfig rejects service_role JWTs and sb_secret_ keys', () {
    expect(SupabaseConfig.isSafeClientKey(_fakeJwtWithRole('service_role')), isFalse);
    expect(SupabaseConfig.isSafeClientKey('sb_secret_abcdef123456'), isFalse);
    expect(SupabaseConfig.isSafeClientKey(''), isFalse);
  });

  test('SupabaseConfig allows public anon JWTs and sb_publishable_ keys', () {
    expect(SupabaseConfig.isSafeClientKey(_fakeJwtWithRole('anon')), isTrue);
    expect(SupabaseConfig.isSafeClientKey('sb_publishable_abcdef123456'), isTrue);
  });
}
