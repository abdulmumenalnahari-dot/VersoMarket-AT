import 'package:versomarket/features/Cart/domain/entities/CartEntity.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

class CartItemModel extends CartItemEntity {
  CartItemModel({
    required super.product,
    required super.quantity,
  });

  Map<String, dynamic> toJson() => {
        'product': super.product.toJson(),
        'quantity': super.quantity,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
    );
  }

  factory CartItemModel.fromEntity(CartItemEntity entity) {
    return CartItemModel(
      product: entity.product,
      quantity: entity.quantity,
    );
  }
}
