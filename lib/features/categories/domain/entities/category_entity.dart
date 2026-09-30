import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final int? productCount;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.productCount,
  });

  @override
  List<Object?> get props => [id, name, productCount];
}
