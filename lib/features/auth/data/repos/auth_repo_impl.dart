import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/friendly_error.dart';
import '../../domain/entities/admin_user_entity.dart';
import '../../domain/repos/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final SupabaseClient _supabase;

  AuthRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  @override
  bool get isAuthenticated => _supabase.auth.currentSession != null;

  /// UI/UX convenience only — hides admin navigation from non-admins.
  ///
  /// This is *not* a security boundary. RLS is the authority, and it reads
  /// `app_metadata.role` from the JWT. `user_metadata` is user-writable, so
  /// trusting it here would let anyone self-promote in their own client while
  /// still being denied by the database.
  @override
  bool get isAdmin {
    final session = _supabase.auth.currentSession;
    if (session == null) return false;
    return _appRole(session) == 'admin';
  }

  @override
  Future<Either<Failure, AdminUserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final session = response.session;
      final user = response.user;
      if (session == null || user == null) {
        return left(ServerFailure('Sign in failed'));
      }

      if (_appRole(session) != 'admin') {
        await _supabase.auth.signOut();
        return left(ServerFailure('Access denied. Admin privileges required.'));
      }

      return right(AdminUserEntity(
        id: user.id,
        email: user.email ?? email,
      ));
    } on AuthException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _supabase.auth.signOut();
      return right(null);
    } on AuthException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  /// The role RLS trusts. `app_metadata` is written by the auth server and is
  /// signed into the JWT; `user_metadata` is self-editable by the user and is
  /// deliberately not consulted.
  String? _appRole(Session session) => session.user.appMetadata['role']?.toString();
}
