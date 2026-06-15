import 'package:dartz/dartz.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';
import 'package:versomarket/features/Order/domain/repositories/OrderRepository.dart';

class GetMyOrdersUseCase {
  final OrderRepository repository;
  GetMyOrdersUseCase(this.repository);

  Future<Either<Failure, List<OrderEntity>>> call() {
    return repository.getMyOrders();
  }
}

class PlaceOrderUseCase {
  final OrderRepository repository;
  PlaceOrderUseCase(this.repository);

  Future<Either<Failure, OrderEntity>> call({
    required double totalAmount,
    required String paymentMethod,
    required int itemsCount,
    required String address,
    required String phone,
  }) {
    return repository.placeOrder(
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      itemsCount: itemsCount,
      address: address,
      phone: phone,
    );
  }
}
