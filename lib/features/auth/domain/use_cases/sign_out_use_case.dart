import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/auth_repo.dart';

class SignOutUseCase extends UseCase<void, NoParam> {
  final AuthRepo authRepo;

  SignOutUseCase(this.authRepo);

  @override
  Future<Either<Failure, void>> call([NoParam? param]) async {
    return authRepo.signOut();
  }
}
