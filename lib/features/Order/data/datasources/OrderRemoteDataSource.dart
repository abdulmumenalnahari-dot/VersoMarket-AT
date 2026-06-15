import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/features/Order/data/models/OrderModel.dart';

abstract class OrderRemoteDataSource {
  /// Places an order via Fieldwork checkout endpoint.
  Future<OrderModel> checkoutOrder({
    required int userId,
    required String paymentMethod,
    required String shippingAddress,
  });

  /// Fetches order history for [userId] from Fieldwork API.
  /// Returns empty list if endpoint not yet deployed (404).
  Future<List<OrderModel>> getUserOrders(int userId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final FieldworkApiClient apiClient;

  OrderRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<OrderModel> checkoutOrder({
    required int userId,
    required String paymentMethod,
    required String shippingAddress,
  }) async {
    final data = await apiClient.post(DataSourceURL.ordersCheckout, {
      'core_user_id': userId,
      'payment_method': paymentMethod,
      'shipping_address': shippingAddress,
    });

    if (data is Map<String, dynamic>) {
      return OrderModel.fromJson(data);
    }

    // Fallback: construct a minimal order
    return OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId.toString(),
      date: DateTime.now().toIso8601String(),
      status: 'قيد المعالجة',
      total: 0,
      itemsCount: 0,
      paymentMethod: paymentMethod,
      shippingAddress: shippingAddress,
    );
  }

  @override
  Future<List<OrderModel>> getUserOrders(int userId) async {
    // Returns null when endpoint is 404 (not yet deployed)
    final data = await apiClient.get(DataSourceURL.orderHistory(userId));
    if (data == null) return [];

    final List<dynamic> list =
        data is List ? data : (data['orders'] as List<dynamic>? ?? []);

    return list
        .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
