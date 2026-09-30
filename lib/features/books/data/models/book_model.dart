import '../../domain/entities/book_entity.dart';

class BookModel extends BookEntity {
  const BookModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    required super.imageUrl,
    required super.categoryId,
    required super.categoryName,
    required super.isFeatured,
    super.rating,
    super.author,
    super.isbn,
    super.publisher,
    super.pageCount,
    super.previewLink,
    super.createdAt,
    super.isActive,
    super.stockQuantity,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final categories = json['categories'] as Map<String, dynamic>?;
    final bookDetails = json['book_details'];

    Map<String, dynamic>? detailsMap;
    if (bookDetails is Map<String, dynamic>) {
      detailsMap = bookDetails;
    } else if (bookDetails is List && bookDetails.isNotEmpty) {
      detailsMap = bookDetails.first as Map<String, dynamic>;
    }

    return BookModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String? ?? '',
      categoryId: json['category_id'] as String? ?? '',
      categoryName: categories?['name'] as String? ?? 'Uncategorized',
      isFeatured: json['is_featured'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble(),
      author: detailsMap?['author'] as String?,
      isbn: detailsMap?['isbn'] as String?,
      publisher: detailsMap?['publisher'] as String?,
      pageCount: (detailsMap?['page_count'] as num?)?.toInt(),
      previewLink: detailsMap?['preview_link'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
    );
  }
}
