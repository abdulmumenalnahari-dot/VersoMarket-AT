import 'package:dartz/dartz.dart';
import 'package:versomarket/core/util/common.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Cart/data/datasources/CartLocalDataSource.dart';
import 'package:versomarket/features/Cart/data/datasources/CartRemoteDataSource.dart';
import 'package:versomarket/features/Cart/data/models/CartItemModel.dart';
import 'package:versomarket/features/Cart/domain/entities/CartEntity.dart';
import 'package:versomarket/features/Cart/domain/repositories/CartRepository.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource localDataSource;
  final CartRemoteDataSource remoteDataSource;

  CartRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, CartEntity>> getCart() async {
    try {
      final userId = await getCoreUserId();
      try {
        // Prefer remote (Fieldwork API)
        final remoteItems = await remoteDataSource.getCartRemote(userId);
        if (remoteItems.isNotEmpty) {
          await localDataSource.saveCartItems(remoteItems);
          return Right(CartEntity(items: remoteItems));
        }
      } catch (e) {
        print('[Cart] Remote fetch failed, falling back to local: $e');
      }
      // Fallback to local cache
      final localItems = await localDataSource.getCartItems();
      return Right(CartEntity(items: localItems));
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> addToCart(
      ProductModel product, int quantity) async {
    try {
      final userId = await getCoreUserId();

      // Parse product id as int (Fieldwork API requires int)
      final int productId = int.tryParse(product.id.toString()) ?? 0;

      // Add to local immediately for fast UI
      final items = await localDataSource.getCartItems();
      final index = items.indexWhere((i) => i.product.id == product.id);
      if (index >= 0) {
        items[index] = CartItemModel(
          product: items[index].product,
          quantity: items[index].quantity + quantity,
        );
      } else {
        items.add(CartItemModel(product: product, quantity: quantity));
      }
      await localDataSource.saveCartItems(items);

      // Sync to Fieldwork API (fire and forget)
      _addRemote(userId, productId, quantity);

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  void _addRemote(int userId, int productId, int quantity) async {
    try {
      await remoteDataSource.addToCartRemote(userId, productId, quantity);
    } catch (e) {
      print('[Cart] Remote add failed (offline): $e');
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await localDataSource.saveCartItems([]);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(
      dynamic productId, int quantity) async {
    try {
      final items = await localDataSource.getCartItems();
      if (quantity <= 0) {
        items.removeWhere((i) => i.product.id == productId);
      } else {
        final index = items.indexWhere((i) => i.product.id == productId);
        if (index >= 0) {
          items[index] = CartItemModel(
            product: items[index].product,
            quantity: quantity,
          );
        }
      }
      await localDataSource.saveCartItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}
