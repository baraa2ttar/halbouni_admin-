/// Validates the book form's price: a whole number greater than zero.
String? validateBookPrice(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return 'Price is required';

  final price = int.tryParse(value);
  if (price == null) return 'Price must be a whole number';
  if (price <= 0) return 'Price must be greater than 0';
  return null;
}

/// Validates the book form's stock: a required whole number of 0 or more.
String? validateBookStock(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return 'Stock is required';

  final stock = int.tryParse(value);
  if (stock == null) return 'Stock must be a whole number';
  if (stock < 0) return 'Stock cannot be negative';
  return null;
}
