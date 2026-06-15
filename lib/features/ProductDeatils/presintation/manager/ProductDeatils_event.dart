part of 'ProductDeatils_bloc.dart';

abstract class ProductDeatilsEvent extends Equatable {
  const ProductDeatilsEvent();
}

class GetAllProductDeatils extends ProductDeatilsEvent {
  final String id;
  final bool forceRefresh;
  @override
  List<Object> get props => [id, forceRefresh];
  const GetAllProductDeatils({required this.id, this.forceRefresh = false});
}

class GetLast10Product extends ProductDeatilsEvent {
  @override
  List<Object> get props => [];
}
