import 'package:bloc/bloc.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Order/domain/usecases/OrderUseCases.dart';
import 'OrderEvent.dart';
import 'OrderState.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetMyOrdersUseCase getMyOrdersUseCase;
  final PlaceOrderUseCase placeOrderUseCase;

  OrderBloc({
    required this.getMyOrdersUseCase,
    required this.placeOrderUseCase,
  }) : super(OrderInitial()) {
    on<LoadMyOrdersEvent>(_onLoadMyOrders);
    on<PlaceOrderEvent>(_onPlaceOrder);
  }

  Future<void> _onLoadMyOrders(
      LoadMyOrdersEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final failureOrOrders = await getMyOrdersUseCase();
    failureOrOrders.fold(
      (failure) => emit(OrderError(message: mapFailureToMessage(failure))),
      (orders) => emit(OrdersLoaded(orders: orders)),
    );
  }

  Future<void> _onPlaceOrder(
      PlaceOrderEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final failureOrOrder = await placeOrderUseCase(
      totalAmount: event.totalAmount,
      paymentMethod: event.paymentMethod,
      itemsCount: event.itemsCount,
      address: event.address,
      phone: event.phone,
    );

    failureOrOrder.fold(
      (failure) => emit(OrderPlacedFailed(message: mapFailureToMessage(failure))),
      (order) => emit(OrderPlacedSuccess(order: order)),
    );
  }
}
