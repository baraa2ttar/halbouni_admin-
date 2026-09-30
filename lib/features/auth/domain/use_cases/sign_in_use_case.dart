import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/admin_user_entity.dart';
import '../repos/auth_repo.dart';

class SignInParams extends Equatable {
  final String email;
  final String password;

  const SignInParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignInUseCase extends UseCase<AdminUserEntity, SignInParams> {
  final AuthRepo authRepo;

  SignInUseCase(this.authRepo);

  @override
  Future<Either<Failure, AdminUserEntity>> call([SignInParams? param]) async {
    return authRepo.signIn(
      email: param!.email,
      password: param.password,
    );
  }
}
