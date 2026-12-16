import 'package:flutter_test/flutter_test.dart';
import 'package:railbondhu/src/data/supabase_client.dart';

void main() {
  test('configuration rejects missing values and the shipped placeholder', () {
    const missing = SupabaseConfig(url: '', anonKey: '');
    const placeholder = SupabaseConfig(
      url: 'https://example.supabase.co',
      anonKey: 'VITE_SUPABASE_ANON_KEY_PLACEHOLDER',
    );

    expect(missing.isConfigured, isFalse);
    expect(placeholder.isConfigured, isFalse);
  });

  test('configuration accepts a valid HTTPS URL and public anon key', () {
    const config = SupabaseConfig(
      url: 'https://example.supabase.co',
      anonKey: 'public-anon-key',
    );

    expect(config.isConfigured, isTrue);
  });

  test('environment configuration uses the documented variable names', () {
    const config = SupabaseConfig.fromEnvironment();

    expect(config.url, const String.fromEnvironment('SUPABASE_URL'));
    expect(config.anonKey, const String.fromEnvironment('SUPABASE_ANON_KEY'));
  });
}
