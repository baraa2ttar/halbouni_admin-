import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../domain/entities/book_entity.dart';
import '../validators/book_validators.dart';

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
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final book = widget.initialBook;
    _nameController = TextEditingController(text: book?.name ?? '');
    _descriptionController =
        TextEditingController(text: book?.description ?? '');
    _priceController = TextEditingController(
      text: book != null ? book.price.round().toString() : '',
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
      price: int.parse(_priceController.text.trim()).toDouble(),
      imageUrl: _imageUrlController.text.trim(),
      categoryId: _selectedCategoryId!,
      categoryName: category.name,
      isFeatured: _isFeatured,
      // Kept on the model for display, but never edited or sent by this form.
      rating: widget.initialBook?.rating,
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
                    helperText: 'Whole number of SYP, greater than 0',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: validateBookPrice,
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
                    labelText: 'Stock *',
                    helperText: 'Whole units currently available',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: validateBookStock,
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
            Text('Book Details', style: AppTextStyles.heading3),
            const SizedBox(height: 16),
            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(labelText: 'Author *'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Author is required'
                  : null,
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
