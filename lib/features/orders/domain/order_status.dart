/// The server's order statuses and their admin-facing labels.
///
/// The transition graph is deliberately absent: it is fetched from
/// `allowed_order_transitions` so the app can never drift from the server.
const Map<String, String> orderStatusLabels = {
  'pending': 'Received',
  'confirmed': 'Confirmed',
  'out_for_delivery': 'Out for delivery',
  'delivered': 'Delivered',
  'cancelled': 'Cancelled',
};

/// Filter/display order. Unknown statuses are still rendered with their raw
/// text and a neutral badge.
const List<String> orderStatuses = [
  'pending',
  'confirmed',
  'out_for_delivery',
  'delivered',
  'cancelled',
];

const String statusChangeNotAllowedMessage =
    'This change is not allowed for the current status';

const String cancelConfirmationMessage =
    'Cancelling returns the items to stock.';

String orderStatusLabel(String status) =>
    orderStatusLabels[status] ?? status;

bool statusChangeRequiresConfirmation(String targetStatus) =>
    targetStatus == 'cancelled' || targetStatus == 'delivered';

String? statusChangeConfirmationMessage(String targetStatus) {
  if (targetStatus == 'cancelled') return cancelConfirmationMessage;
  if (targetStatus == 'delivered') {
    return 'Mark this order as delivered? This cannot be undone.';
  }
  return null;
}

String? statusChangeConfirmationTitle(String targetStatus) {
  if (targetStatus == 'cancelled') return 'Cancel order';
  if (targetStatus == 'delivered') return 'Mark as delivered';
  return null;
}
