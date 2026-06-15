import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadMyOrdersEvent extends OrderEvent {}

class PlaceOrderEvent extends OrderEvent {
  final double totalAmount;
  final String paymentMethod; // 'wallet', 'cash', etc.
  final int itemsCount;
  final String address;
  final String phone;

  const PlaceOrderEvent({
    required this.totalAmount,
    required this.paymentMethod,
    required this.itemsCount,
    required this.address,
    required this.phone,
  });

  @override
  List<Object?> get props =>
      [totalAmount, paymentMethod, itemsCount, address, phone];
}
