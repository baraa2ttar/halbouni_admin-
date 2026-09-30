import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/book_entity.dart';

class BooksDataTable extends StatefulWidget {
  final List<BookEntity> books;
  final void Function(String bookId, double newPrice) onPriceUpdate;

  /// Archives (`isActive: false`) or restores (`isActive: true`) a book.
  final void Function(String bookId, bool isActive) onActiveChanged;

  const BooksDataTable({
    super.key,
    required this.books,
    required this.onPriceUpdate,
    required this.onActiveChanged,
  });

  @override
  State<BooksDataTable> createState() => _BooksDataTableState();
}

class _BooksDataTableState extends State<BooksDataTable> {
  String? _editingBookId;
  String? _priceError;
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _startPriceEdit(BookEntity book) {
    setState(() {
      _editingBookId = book.id;
      _priceError = null;
      _priceController.text = book.price.toStringAsFixed(2);
    });
  }

  void _cancelPriceEdit() {
    setState(() {
      _editingBookId = null;
      _priceError = null;
    });
  }

  void _savePrice(String bookId) {
    final price = double.tryParse(_priceController.text.trim());
    if (price == null || !price.isFinite) {
      setState(() => _priceError = 'Enter a number');
      return;
    }
    if (price <= 0) {
      setState(() => _priceError = 'Must be > 0');
      return;
    }
    _cancelPriceEdit();
    widget.onPriceUpdate(bookId, price);
  }

  Future<void> _confirmArchive(BookEntity book) async {
    final archiving = book.isActive;
    final confirmed = await ConfirmDialog.show(
      context,
      title: archiving ? 'Archive Book' : 'Restore Book',
      message: archiving
          ? 'Archive "${book.name}"? It will be hidden from the storefront but '
              'keeps its order history.'
          : 'Restore "${book.name}" to the active catalog?',
      confirmLabel: archiving ? 'Archive' : 'Restore',
      isDestructive: archiving,
    );
    if (confirmed == true) widget.onActiveChanged(book.id, !archiving);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.books.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No books found'),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.divider),
        columns: const [
          DataColumn(label: Text('Cover')),
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Category')),
          DataColumn(label: Text('Price')),
          DataColumn(label: Text('Stock')),
          DataColumn(label: Text('Rating')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Actions')),
        ],
        rows: widget.books.map((book) {
          final isEditingPrice = _editingBookId == book.id;

          return DataRow(
            // Archived rows are dimmed rather than hidden, so an admin can see
            // what is in the archive when they ask for it.
            color: WidgetStatePropertyAll(
              book.isActive ? null : AppColors.divider.withValues(alpha: 0.4),
            ),
            cells: [
              DataCell(
                SizedBox(
                  width: 40,
                  height: 56,
                  child: book.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: book.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.book, size: 24),
                        )
                      : const Icon(Icons.book, size: 24),
                ),
              ),
              DataCell(
                Text(book.name, style: AppTextStyles.bodyMedium),
              ),
              DataCell(Text(book.categoryName)),
              DataCell(
                isEditingPrice
                    ? SizedBox(
                        width: 96,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _priceController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              autofocus: true,
                              decoration: InputDecoration(
                                isDense: true,
                                errorText: _priceError,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ),
                              onSubmitted: (_) => _savePrice(book.id),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () => _savePrice(book.id),
                                  child: const Text('Save'),
                                ),
                                TextButton(
                                  onPressed: _cancelPriceEdit,
                                  child: const Text('Cancel'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : InkWell(
                        onTap: () => _startPriceEdit(book),
                        child: Text(
                          '\$${book.price.toStringAsFixed(2)}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
              ),
              DataCell(
                Text(
                  '${book.stockQuantity}',
                  style: book.stockQuantity <= 5
                      ? AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.warning)
                      : AppTextStyles.bodyMedium,
                ),
              ),
              DataCell(
                Text(book.rating?.toStringAsFixed(1) ?? '—'),
              ),
              DataCell(
                book.isActive
                    ? const _StatusPill(
                        label: 'Active',
                        color: AppColors.success,
                      )
                    : const _StatusPill(
                        label: 'Archived',
                        color: AppColors.textMuted,
                      ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'Edit',
                      onPressed: () =>
                          context.push('/books/edit/${book.id}'),
                    ),
                    IconButton(
                      icon: Icon(
                        book.isActive
                            ? Icons.archive_outlined
                            : Icons.unarchive_outlined,
                        size: 20,
                        color: book.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      tooltip: book.isActive ? 'Archive' : 'Restore',
                      onPressed: () => _confirmArchive(book),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
