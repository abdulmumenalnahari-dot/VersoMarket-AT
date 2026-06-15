import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';

class OrderModel extends OrderEntity {
  OrderModel({
    required super.id,
    required super.userId,
    required super.date,
    required super.status,
    required super.total,
    required super.itemsCount,
    super.trackingId,
    super.shippingAddress,
    super.paymentMethod,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'date': date,
        'status': status,
        'total': total,
        'itemsCount': itemsCount,
        'trackingId': trackingId,
        'shippingAddress': shippingAddress,
        'paymentMethod': paymentMethod,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ??
          json['order_id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      userId: json['userId']?.toString() ??
          json['core_user_id']?.toString() ??
          '',
      date: json['date']?.toString() ??
          json['created_at']?.toString() ??
          DateTime.now().toIso8601String(),
      status: json['status']?.toString() ?? 'قيد المعالجة',
      total: _toDouble(json['total'] ?? json['total_amount']),
      itemsCount: (json['itemsCount'] ?? json['items_count'] ?? 1) as int,
      trackingId: json['tracking_id']?.toString() ?? json['trackingId']?.toString(),
      shippingAddress: json['shipping_address']?.toString(),
      paymentMethod: json['payment_method']?.toString(),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}
