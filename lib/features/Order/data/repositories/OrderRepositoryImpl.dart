import 'package:dartz/dartz.dart';
import 'package:versomarket/core/util/common.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Order/data/datasources/OrderLocalDataSource.dart';
import 'package:versomarket/features/Order/data/datasources/OrderRemoteDataSource.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';
import 'package:versomarket/features/Order/domain/repositories/OrderRepository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource localDataSource;
  final OrderRemoteDataSource remoteDataSource;

  OrderRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<OrderEntity>>> getMyOrders() async {
    try {
      final userId = await getCoreUserId();
      try {
        final remoteOrders = await remoteDataSource.getUserOrders(userId);
        // Cache locally
        for (final order in remoteOrders) {
          await localDataSource.saveOrder(order);
        }
        if (remoteOrders.isNotEmpty) return Right(remoteOrders);
      } catch (e) {
        print('[Orders] Remote fetch failed: $e');
      }
      // Fallback to local
      final local = await localDataSource.getOrders();
      return Right(local);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> placeOrder({
    required double totalAmount,
    required String paymentMethod,
    required int itemsCount,
    required String address,
    required String phone,
  }) async {
    try {
      final userId = await getCoreUserId();
      final order = await remoteDataSource.checkoutOrder(
        userId: userId,
        paymentMethod: paymentMethod,
        shippingAddress: address,
      );
      // Cache locally
      await localDataSource.saveOrder(order);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}
