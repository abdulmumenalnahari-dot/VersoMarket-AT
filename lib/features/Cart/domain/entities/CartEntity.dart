import 'package:versomarket/features/Product/data/model/ProductModel.dart';

class CartItemEntity {
  final ProductModel product;
  final int quantity;

  CartItemEntity({
    required this.product,
    required this.quantity,
  });

  double get totalPrice {
    final price = double.tryParse(product.price?.toString() ?? '0') ?? 0.0;
    return price * quantity;
  }
}

class CartEntity {
  final List<CartItemEntity> items;

  CartEntity({required this.items});

  double get totalPrice {
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }
}
