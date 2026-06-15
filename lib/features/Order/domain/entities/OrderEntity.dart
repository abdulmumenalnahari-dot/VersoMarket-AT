/// Extended Order entity that carries the tracking ID returned by Fieldwork API.
class OrderEntity {
  final String id;
  final String userId;
  final String date;
  final String status;
  final double total;
  final int itemsCount;
  final String? trackingId;      // e.g. "TRK-XXXXXXXX" from Fieldwork
  final String? shippingAddress;
  final String? paymentMethod;

  OrderEntity({
    required this.id,
    required this.userId,
    required this.date,
    required this.status,
    required this.total,
    required this.itemsCount,
    this.trackingId,
    this.shippingAddress,
    this.paymentMethod,
  });
}
