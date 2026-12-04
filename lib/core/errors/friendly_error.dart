import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns backend exceptions into messages that are safe to show an admin.
///
/// Raw Postgres/PostgREST text is never surfaced: it can contain table names,
/// SQL fragments or stack details that mean nothing to the person using the
/// dashboard.
abstract final class FriendlyErrors {
  static const generic = 'Something went wrong. Please try again.';
  static const invalidDeliveryFee =
      'Delivery fee must be a whole number of 0 or more.';
  static const transitionNotAllowed =
      'This change is not allowed for the current status';
  static const notFound = 'The requested item could not be found.';
  static const permissionDenied =
      'You do not have permission to do that.';
  static const signInFailed =
      'Sign in failed. Check your email and password and try again.';

  static String from(Object error, {String fallback = generic}) {
    if (error is AuthException) return signInFailed;

    if (error is PostgrestException) {
      final raw = error.message.toUpperCase();

      if (raw.contains('INVALID_FEE')) return invalidDeliveryFee;
      if (raw.contains('INVALID_TRANSITION') ||
          raw.contains('NOT_ALLOWED') ||
          raw.contains('TRANSITION')) {
        return transitionNotAllowed;
      }
      if (raw.contains('JWT') ||
          raw.contains('PERMISSION') ||
          raw.contains('ROW-LEVEL') ||
          error.code == '42501') {
        return permissionDenied;
      }
      if (error.code == 'PGRST116') return notFound;

      return fallback;
    }

    return fallback;
  }
}
