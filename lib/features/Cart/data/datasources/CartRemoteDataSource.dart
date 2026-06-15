import 'package:versomarket/dataProviders/network/fieldwork_api_client.dart';
import 'package:versomarket/dataProviders/network/data_source_url.dart';
import 'package:versomarket/features/Cart/data/models/CartItemModel.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

abstract class CartRemoteDataSource {
  /// Adds a product to the user's cart via Fieldwork API.
  Future<void> addToCartRemote(int userId, int productId, int quantity);

  /// Fetches the current cart for [userId] from Fieldwork API.
  Future<List<CartItemModel>> getCartRemote(int userId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final FieldworkApiClient apiClient;

  CartRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> addToCartRemote(int userId, int productId, int quantity) async {
    await apiClient.post(DataSourceURL.cartAdd, {
      'core_user_id': userId,
      'core_product_id': productId,
      'quantity': quantity,
    });
  }

  @override
  Future<List<CartItemModel>> getCartRemote(int userId) async {
    final data = await apiClient.get(DataSourceURL.cartGet(userId));
    if (data == null) return [];

    // Response may be a list or a map wrapping a list
    final List<dynamic> items =
        data is List ? data : (data['items'] as List<dynamic>? ?? []);

    return items.map((item) => _cartItemFromJson(item)).toList();
  }

  CartItemModel _cartItemFromJson(Map<String, dynamic> json) {
    // Fieldwork cart item structure:
    // { id, core_user_id, core_product_id, quantity, product: {...} }
    final productJson = json['product'] as Map<String, dynamic>? ?? {};

    // Normalise product JSON to match ProductModel.fromJson expectations
    final normalisedProduct = {
      'id': json['core_product_id'] ?? productJson['id'],
      'name': productJson['name'] ?? productJson['title'] ?? '',
      'price': productJson['price'] ?? 0,
      'description': productJson['description'] ?? '',
      'image': productJson['image'] ?? productJson['imageUrl'] ?? '',
      'category': productJson['category'] ?? '',
      'rating': productJson['rating'] ?? 0,
    };

    return CartItemModel(
      product: ProductModel.fromJson(normalisedProduct),
      quantity: json['quantity'] ?? 1,
    );
  }
}
