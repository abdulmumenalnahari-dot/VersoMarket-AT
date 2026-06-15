import 'package:equatable/equatable.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class LoadCartEvent extends CartEvent {}

class AddToCartEvent extends CartEvent {
  final ProductModel product;
  final int quantity;

  const AddToCartEvent({required this.product, required this.quantity});

  @override
  List<Object?> get props => [product, quantity];
}

class UpdateCartItemEvent extends CartEvent {
  final dynamic productId;
  final int quantity;

  const UpdateCartItemEvent({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}

class ClearCartEvent extends CartEvent {}
