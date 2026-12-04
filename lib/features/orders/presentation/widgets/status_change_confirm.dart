import 'package:flutter/material.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/order_status.dart';

/// Returns true when the admin may proceed with [targetStatus].
///
/// Cancelling and marking as delivered are irreversible/stock-affecting, so
/// they require confirmation. Every other target is immediate.
Future<bool> confirmOrderStatusChange(
  BuildContext context,
  String targetStatus,
) async {
  if (!statusChangeRequiresConfirmation(targetStatus)) return true;

  final message = statusChangeConfirmationMessage(targetStatus);
  if (message == null) return true;

  final confirmed = await ConfirmDialog.show(
    context,
    title: statusChangeConfirmationTitle(targetStatus) ?? 'Change status',
    message: message,
    confirmLabel: targetStatus == 'cancelled' ? 'Cancel order' : 'Confirm',
    isDestructive: targetStatus == 'cancelled',
  );
  return confirmed == true;
}
