import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getMyOrders();

  Future<Either<Failure, OrderEntity>> placeOrder({
    required double totalAmount,
    required String paymentMethod,
    required int itemsCount,
    required String address,
    required String phone,
  });
}
