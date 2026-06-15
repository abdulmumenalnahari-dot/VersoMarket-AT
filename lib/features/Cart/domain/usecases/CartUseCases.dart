import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Cart/domain/entities/CartEntity.dart';
import 'package:versomarket/features/Cart/domain/repositories/CartRepository.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

class GetCartUseCase {
  final CartRepository repository;
  GetCartUseCase(this.repository);

  Future<Either<Failure, CartEntity>> call() {
    return repository.getCart();
  }
}

class AddToCartUseCase {
  final CartRepository repository;
  AddToCartUseCase(this.repository);

  Future<Either<Failure, void>> call(ProductModel product, int quantity) {
    return repository.addToCart(product, quantity);
  }
}

class UpdateCartItemUseCase {
  final CartRepository repository;
  UpdateCartItemUseCase(this.repository);

  Future<Either<Failure, void>> call(dynamic productId, int quantity) {
    return repository.updateQuantity(productId, quantity);
  }
}

class ClearCartUseCase {
  final CartRepository repository;
  ClearCartUseCase(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.clearCart();
  }
}
