import 'package:bloc/bloc.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Cart/domain/usecases/CartUseCases.dart';
import 'CartEvent.dart';
import 'CartState.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartUseCase getCartUseCase;
  final AddToCartUseCase addToCartUseCase;
  final UpdateCartItemUseCase updateCartItemUseCase;
  final ClearCartUseCase clearCartUseCase;

  CartBloc({
    required this.getCartUseCase,
    required this.addToCartUseCase,
    required this.updateCartItemUseCase,
    required this.clearCartUseCase,
  }) : super(CartInitial()) {
    on<LoadCartEvent>(_onLoadCart);
    on<AddToCartEvent>(_onAddToCart);
    on<UpdateCartItemEvent>(_onUpdateCartItem);
    on<ClearCartEvent>(_onClearCart);
  }

  Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
    emit(CartLoading());
    final failureOrCart = await getCartUseCase();
    failureOrCart.fold(
      (failure) => emit(CartError(message: mapFailureToMessage(failure))),
      (cart) => emit(CartLoaded(cart: cart)),
    );
  }

  Future<void> _onAddToCart(AddToCartEvent event, Emitter<CartState> emit) async {
    final failureOrSuccess = await addToCartUseCase(event.product, event.quantity);
    failureOrSuccess.fold(
      (failure) => emit(CartError(message: mapFailureToMessage(failure))),
      (_) => add(LoadCartEvent()), // Reload cart after adding
    );
  }

  Future<void> _onUpdateCartItem(UpdateCartItemEvent event, Emitter<CartState> emit) async {
    final failureOrSuccess = await updateCartItemUseCase(event.productId, event.quantity);
    failureOrSuccess.fold(
      (failure) => emit(CartError(message: mapFailureToMessage(failure))),
      (_) => add(LoadCartEvent()), // Reload cart after updating
    );
  }

  Future<void> _onClearCart(ClearCartEvent event, Emitter<CartState> emit) async {
    final failureOrSuccess = await clearCartUseCase();
    failureOrSuccess.fold(
      (failure) => emit(CartError(message: mapFailureToMessage(failure))),
      (_) => add(LoadCartEvent()), // Reload cart after clearing
    );
  }
}
