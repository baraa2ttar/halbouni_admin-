import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/admin_user_entity.dart';

abstract class AuthRepo {
  Future<Either<Failure, AdminUserEntity>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signOut();

  bool get isAuthenticated;

  bool get isAdmin;
}
