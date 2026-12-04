import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/features/orders/domain/order_status.dart';

void main() {
  test('maps every server status to its admin label', () {
    expect(orderStatusLabel('pending'), 'Received');
    expect(orderStatusLabel('confirmed'), 'Confirmed');
    expect(orderStatusLabel('out_for_delivery'), 'Out for delivery');
    expect(orderStatusLabel('delivered'), 'Delivered');
    expect(orderStatusLabel('cancelled'), 'Cancelled');
  });

  test('unknown statuses fall back to their raw text', () {
    expect(orderStatusLabel('refunded'), 'refunded');
  });

  test('only cancel and delivered require confirmation', () {
    expect(statusChangeRequiresConfirmation('cancelled'), isTrue);
    expect(statusChangeRequiresConfirmation('delivered'), isTrue);
    expect(statusChangeRequiresConfirmation('confirmed'), isFalse);
    expect(statusChangeRequiresConfirmation('out_for_delivery'), isFalse);
  });

  test('cancel confirmation wording is exact', () {
    expect(
      statusChangeConfirmationMessage('cancelled'),
      'Cancelling returns the items to stock.',
    );
    expect(statusChangeConfirmationMessage('delivered'), isNotNull);
    expect(statusChangeConfirmationMessage('confirmed'), isNull);
  });
}
