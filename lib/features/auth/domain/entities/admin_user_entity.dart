import 'package:equatable/equatable.dart';

class AdminUserEntity extends Equatable {
  final String id;
  final String email;

  const AdminUserEntity({
    required this.id,
    required this.email,
  });

  @override
  List<Object?> get props => [id, email];
}
