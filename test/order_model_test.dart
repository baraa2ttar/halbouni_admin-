import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/features/orders/data/models/order_detail_model.dart';
import 'package:halbouni_admin/features/orders/data/models/order_model.dart';

void main() {
  group('OrderModel', () {
    test('parses every C1 customer and delivery field', () {
      final model = OrderModel.fromJson({
        'id': '12345678-abcd-efgh-ijkl-1234567890ab',
        'user_id': 'user-1',
        'total': 1200,
        'status': 'out_for_delivery',
        'created_at': '2026-12-01T10:30:00Z',
        'customer_name': 'Rana Ahmad',
        'customer_phone': '0944123456',
        'delivery_area': 'Mazzeh',
        'delivery_address': 'Building 4, Floor 2',
        'delivery_fee': 200,
        'notes': 'Call before delivery',
        'profiles': {'email': 'rana@example.com'},
      });

      expect(model.customerName, 'Rana Ahmad');
      expect(model.displayCustomerName, 'Rana Ahmad');
      expect(model.customerPhone, '0944123456');
      expect(model.deliveryArea, 'Mazzeh');
      expect(model.deliveryAddress, 'Building 4, Floor 2');
      expect(model.deliveryFee, 200);
      expect(model.notes, 'Call before delivery');
      expect(model.customerEmail, 'rana@example.com');
      expect(model.reference, '12345678');
      expect(model.itemsTotal, 1000);
    });

    test('deleted account has no profile and still renders safely', () {
      final model = OrderModel.fromJson({
        'id': 'order-2',
        'user_id': null,
        'total': 500,
        'status': 'pending',
        'created_at': '2026-12-01T10:30:00Z',
        'profiles': null,
      });

      expect(model.userId, isNull);
      expect(model.displayCustomerName, 'Deleted customer');
      expect(model.hasCustomerEmail, isFalse);
      expect(model.customerPhone, isNull);
      expect(model.deliveryFee, 0);
    });

    test('tolerates old rows missing optional C1 fields', () {
      final model = OrderModel.fromJson({
        'id': 'order-3',
        'total': 100,
        'status': 'pending',
        'created_at': '2026-12-01T10:30:00Z',
      });

      expect(model.deliveryFee, 0);
      expect(model.notes, isNull);
      expect(model.deliveryArea, isNull);
      expect(model.displayCustomerName, isNotEmpty);
    });
  });

  group('OrderDetailModel', () {
    test('uses the order_items product_name snapshot over the joined name', () {
      final detail = OrderDetailModel.fromJson({
        'id': 'order-1',
        'total': 1200,
        'status': 'confirmed',
        'created_at': '2026-12-01T10:30:00Z',
        'delivery_fee': 200,
        'order_items': [
          {
            'id': 'item-1',
            'order_id': 'order-1',
            'product_id': 'product-1',
            'product_name': 'Snapshot Name',
            'quantity': 2,
            'price': 500,
            'products': {'name': 'Current Product Name'},
          },
        ],
      });

      expect(detail.items, hasLength(1));
      expect(detail.items.first.productName, 'Snapshot Name');
      expect(detail.items.first.quantity, 2);
      expect(detail.items.first.lineTotal, 1000);
      expect(detail.order.itemsTotal, 1000);
    });

    test('falls back to the joined product name when the snapshot is missing',
        () {
      final detail = OrderDetailModel.fromJson({
        'id': 'order-1',
        'total': 500,
        'status': 'confirmed',
        'created_at': '2026-12-01T10:30:00Z',
        'order_items': [
          {
            'id': 'item-1',
            'order_id': 'order-1',
            'product_id': 'product-1',
            'quantity': 1,
            'price': 500,
            'products': {'name': 'Current Product Name'},
          },
        ],
      });

      expect(detail.items.first.productName, 'Current Product Name');
    });
  });
}
