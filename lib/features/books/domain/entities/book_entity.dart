import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String imageUrl;
  final String categoryId;
  final String categoryName;
  final bool isFeatured;
  final double? rating;
  final String? author;
  final String? isbn;
  final String? publisher;
  final int? pageCount;
  final String? previewLink;
  final DateTime? createdAt;

  /// Soft-delete flag. Books are archived (never hard-deleted) because
  /// `order_items` references them and a hard delete would destroy order
  /// history — the FK rejects it outright for any book that was ever ordered.
  final bool isActive;

  final int stockQuantity;

  const BookEntity({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.imageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.isFeatured,
    this.rating,
    this.author,
    this.isbn,
    this.publisher,
    this.pageCount,
    this.previewLink,
    this.createdAt,
    this.isActive = true,
    this.stockQuantity = 0,
  });

  bool get isArchived => !isActive;

  BookEntity copyWith({
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? categoryId,
    String? categoryName,
    bool? isFeatured,
    double? rating,
    String? author,
    String? isbn,
    String? publisher,
    int? pageCount,
    String? previewLink,
    bool? isActive,
    int? stockQuantity,
  }) {
    return BookEntity(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      isFeatured: isFeatured ?? this.isFeatured,
      rating: rating ?? this.rating,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      publisher: publisher ?? this.publisher,
      pageCount: pageCount ?? this.pageCount,
      previewLink: previewLink ?? this.previewLink,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        imageUrl,
        categoryId,
        categoryName,
        isFeatured,
        rating,
        author,
        isbn,
        publisher,
        pageCount,
        previewLink,
        createdAt,
        isActive,
        stockQuantity,
      ];
}
