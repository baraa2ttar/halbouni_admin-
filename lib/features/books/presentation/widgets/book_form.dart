import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../domain/entities/book_entity.dart';

class BookForm extends StatefulWidget {
  final List<CategoryEntity> categories;
  final BookEntity? initialBook;
  final bool isLoading;
  final Future<bool> Function(BookEntity book) onSubmit;

  const BookForm({
    super.key,
    required this.categories,
    this.initialBook,
    this.isLoading = false,
    required this.onSubmit,
  });

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _authorController;
  late final TextEditingController _isbnController;
  late final TextEditingController _publisherController;
  late final TextEditingController _pageCountController;
  late final TextEditingController _previewLinkController;
  late final TextEditingController _stockController;
  late bool _isFeatured;
  late double _rating;
  String? _selectedCategoryId;

  /// `products.rating` is `numeric(0, 5)`.
  static const double maxRating = 5;

  @override
  void initState() {
    super.initState();
    final book = widget.initialBook;
    _nameController = TextEditingController(text: book?.name ?? '');
    _descriptionController =
        TextEditingController(text: book?.description ?? '');
    _priceController = TextEditingController(
      text: book != null ? book.price.toStringAsFixed(2) : '',
    );
    _imageUrlController = TextEditingController(text: book?.imageUrl ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _isbnController = TextEditingController(text: book?.isbn ?? '');
    _publisherController = TextEditingController(text: book?.publisher ?? '');
    _pageCountController = TextEditingController(
      text: book?.pageCount?.toString() ?? '',
    );
    _previewLinkController =
        TextEditingController(text: book?.previewLink ?? '');
    _stockController =
        TextEditingController(text: (book?.stockQuantity ?? 0).toString());
    _isFeatured = book?.isFeatured ?? false;
    _rating = (book?.rating ?? 0).clamp(0, maxRating);
    _selectedCategoryId = book?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _publisherController.dispose();
    _pageCountController.dispose();
    _previewLinkController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  /// A price has to be a real number and strictly greater than zero. NaN and
  /// infinity both slip past `double.tryParse` guards elsewhere, and Postgres
  /// will happily accept `NaN` into a `numeric` column.
  static String? _validatePrice(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return 'Price is required';

    final price = double.tryParse(value);
    if (price == null) return 'Invalid price';
    if (!price.isFinite) return 'Price must be a real number';
    if (price <= 0) return 'Price must be greater than 0';
    return null;
  }

  static String? _validateRating(double? value) {
    if (value == null) return 'Rating is required';
    if (!value.isFinite) return 'Rating must be a real number';
    if (value < 0 || value > maxRating) {
      return 'Rating must be between 0 and $maxRating';
    }
    return null;
  }

  static String? _validateStock(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    final stock = int.tryParse(value);
    if (stock == null) return 'Stock must be a whole number';
    if (stock < 0) return 'Stock cannot be negative';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final category = widget.categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
    );

    final book = BookEntity(
      id: widget.initialBook?.id ?? '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      imageUrl: _imageUrlController.text.trim(),
      categoryId: _selectedCategoryId!,
      categoryName: category.name,
      isFeatured: _isFeatured,
      rating: _rating,
      author: _authorController.text.trim().isEmpty
          ? null
          : _authorController.text.trim(),
      isbn: _isbnController.text.trim().isEmpty
          ? null
          : _isbnController.text.trim(),
      publisher: _publisherController.text.trim().isEmpty
          ? null
          : _publisherController.text.trim(),
      pageCount: int.tryParse(_pageCountController.text.trim()),
      previewLink: _previewLinkController.text.trim().isEmpty
          ? null
          : _previewLinkController.text.trim(),
      createdAt: widget.initialBook?.createdAt,
      isActive: widget.initialBook?.isActive ?? true,
      stockQuantity: int.tryParse(_stockController.text.trim()) ?? 0,
    );

    await widget.onSubmit(book);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      // Fields keep a comfortable reading width on a wide desktop instead of
      // stretching edge to edge; the responsive grid below decides how many
      // sit on a row.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Book Details', style: AppTextStyles.heading3),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ResponsiveGrid(
              maxColumns: 2,
              spacing: 16,
              children: [
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price *',
                    helperText: 'Must be greater than 0',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: _validatePrice,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Category *'),
                  items: widget.categories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCategoryId = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ResponsiveGrid(
              maxColumns: 2,
              spacing: 16,
              children: [
                TextFormField(
                  controller: _stockController,
                  decoration: const InputDecoration(
                    labelText: 'Stock',
                    helperText: 'products.stock_quantity',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: _validateStock,
                ),
                FormField<double>(
                  initialValue: _rating,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rating (0 - ${maxRating.toStringAsFixed(0)})',
                        style: AppTextStyles.bodySmall,
                      ),
                      Slider(
                        value: _rating,
                        min: 0,
                        max: maxRating,
                        divisions: 10,
                        label: _rating.toStringAsFixed(1),
                        onChanged: (value) {
                          field.didChange(value);
                          setState(() => _rating = value);
                        },
                      ),
                    ],
                  ),
                  validator: _validateRating,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL',
                helperText: 'Public URL of the cover image',
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Featured'),
              value: _isFeatured,
              onChanged: (value) => setState(() => _isFeatured = value),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            Text('Book Details (optional)', style: AppTextStyles.heading3),
            const SizedBox(height: 16),
            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(labelText: 'Author'),
            ),
            const SizedBox(height: 16),
            ResponsiveGrid(
              maxColumns: 2,
              spacing: 16,
              children: [
                TextFormField(
                  controller: _isbnController,
                  decoration: const InputDecoration(labelText: 'ISBN'),
                ),
                TextFormField(
                  controller: _publisherController,
                  decoration: const InputDecoration(labelText: 'Publisher'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ResponsiveGrid(
              maxColumns: 2,
              spacing: 16,
              children: [
                TextFormField(
                  controller: _pageCountController,
                  decoration: const InputDecoration(labelText: 'Page Count'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                TextFormField(
                  controller: _previewLinkController,
                  decoration: const InputDecoration(labelText: 'Preview Link'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            CustomButton(
              label: widget.initialBook == null ? 'Add Book' : 'Save Changes',
              width: double.infinity,
              isLoading: widget.isLoading,
              onPressed: widget.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
