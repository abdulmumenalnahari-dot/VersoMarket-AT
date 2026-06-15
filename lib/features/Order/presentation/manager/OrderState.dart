import 'package:equatable/equatable.dart';
import 'package:versomarket/features/Order/domain/entities/OrderEntity.dart';

abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  final List<OrderEntity> orders;

  const OrdersLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class OrderPlacedSuccess extends OrderState {
  final OrderEntity order;

  const OrderPlacedSuccess({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrderPlacedFailed extends OrderState {
  final String message;

  const OrderPlacedFailed({required this.message});

  @override
  List<Object?> get props => [message];
}

class OrderError extends OrderState {
  final String message;

  const OrderError({required this.message});

  @override
  List<Object?> get props => [message];
}
