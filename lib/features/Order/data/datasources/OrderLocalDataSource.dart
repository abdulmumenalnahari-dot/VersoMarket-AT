import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:versomarket/features/Order/data/models/OrderModel.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';

abstract class OrderLocalDataSource {
  Future<List<OrderModel>> getOrders();
  Future<void> saveOrder(OrderEntity order);
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const _key = 'ORDERS_KEY';

  OrderLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<OrderModel>> getOrders() async {
    final data = sharedPreferences.getString(_key);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((j) => OrderModel.fromJson(j)).toList();
    }
    return [];
  }

  @override
  Future<void> saveOrder(OrderEntity order) async {
    final orders = await getOrders();
    // Convert entity to model for storage
    final model = OrderModel(
      id: order.id,
      userId: order.userId,
      date: order.date,
      status: order.status,
      total: order.total,
      itemsCount: order.itemsCount,
      trackingId: order.trackingId,
      shippingAddress: order.shippingAddress,
      paymentMethod: order.paymentMethod,
    );
    orders.insert(0, model); // Add new order at the top
    final jsonList = orders.map((o) => o.toJson()).toList();
    await sharedPreferences.setString(_key, jsonEncode(jsonList));
  }
}
