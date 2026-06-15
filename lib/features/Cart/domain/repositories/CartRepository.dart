import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Cart/domain/entities/CartEntity.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

abstract class CartRepository {
  Future<Either<Failure, CartEntity>> getCart();
  Future<Either<Failure, void>> addToCart(ProductModel product, int quantity);
  Future<Either<Failure, void>> updateQuantity(dynamic productId, int quantity);
  Future<Either<Failure, void>> clearCart();
}
