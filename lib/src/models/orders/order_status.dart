/// The status of an order.
enum OrderStatus {
  /// An unknown order status.
  unknownOrderStatus('UNKNOWN_ORDER_STATUS'),

  /// The order is open.
  open('OPEN'),

  /// The order is filled.
  filled('FILLED'),

  /// The order is cancelled.
  cancelled('CANCELLED'),

  /// The order has expired.
  expired('EXPIRED'),

  /// The order has failed.
  failed('FAILED'),

  /// The order is pending.
  pending('PENDING'),

  /// The order is accepted and queued, not yet working on the book.
  queued('QUEUED'),

  /// A cancel request has been queued for the order, not yet applied.
  cancelQueued('CANCEL_QUEUED'),

  /// An edit request has been queued for the order, not yet applied.
  editQueued('EDIT_QUEUED');

  const OrderStatus(this.value);

  /// The String value of the enum.
  final String value;

  /// Whether an order with this status is not yet in a terminal state (it may
  /// still fill).
  ///
  /// Returns `true` for [open], [pending], [queued], [cancelQueued], and
  /// [editQueued], and `false` for terminal statuses ([filled], [cancelled],
  /// [expired], [failed]) as well as [unknownOrderStatus]. Because
  /// [unknownOrderStatus] counts as not active — including any future status
  /// string unrecognised by [fromCB] — callers that need certainty should
  /// handle [unknownOrderStatus] explicitly or re-poll.
  bool get isActive => switch (this) {
        OrderStatus.open ||
        OrderStatus.pending ||
        OrderStatus.queued ||
        OrderStatus.cancelQueued ||
        OrderStatus.editQueued =>
          true,
        OrderStatus.filled ||
        OrderStatus.cancelled ||
        OrderStatus.expired ||
        OrderStatus.failed ||
        OrderStatus.unknownOrderStatus =>
          false,
      };

  /// Converts an OrderStatus to a Coinbase string.
  String toCB() {
    return value;
  }

  /// Creates an OrderStatus from a Coinbase string.
  ///
  /// Returns [OrderStatus.unknownOrderStatus] when [cb] is null or
  /// unrecognised, so a payload with an unknown status does not throw.
  static OrderStatus fromCB(String? cb) {
    if (cb == null) return OrderStatus.unknownOrderStatus;
    return OrderStatus.values.firstWhere((e) => e.value == cb,
        orElse: () => OrderStatus.unknownOrderStatus);
  }
}
