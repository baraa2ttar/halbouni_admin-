/// Supabase connection settings, supplied at build time so that project
/// credentials are not committed to the repository.
///
/// Build with:
/// ```sh
/// flutter run \
///   --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-or-anon-key>
/// ```
///
/// The publishable/anon key is safe to ship in a client. Authorisation is
/// enforced by RLS, which checks `app_metadata.role = 'admin'`.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Fails fast with an actionable message instead of letting Supabase throw
  /// an opaque network/URL error on startup.
  static void assertConfigured() {
    if (isConfigured) return;
    throw StateError(
      'Supabase is not configured. Rebuild with:\n'
      '  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co\n'
      '  --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>',
    );
  }
}
