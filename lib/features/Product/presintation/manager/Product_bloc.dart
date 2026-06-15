import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';
import 'package:versomarket/core/services/OutOfStockTracker.dart';

import '../../data/repository/ProductRepository.dart';

part 'Product_event.dart';
part 'Product_state.dart';

class Product_bloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  Product_bloc({required this.repository}) : super(ProductInitial()) {
    on<GetAllProduct>(_onGetAllProducts);
  }

  Future<void> _onGetAllProducts(
      GetAllProduct event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    final failureOrData = await repository.getAllProduct();
    failureOrData.fold(
      (failure) {
        log('products error: ${mapFailureToMessage(failure)}');
        emit(ProductError(errorMessage: mapFailureToMessage(failure)));
      },
      (data) {
        final List<ProductModel> products = data ?? [];
        final tracker = OutOfStockTracker.instance;

        // Track out-of-stock products and filter out those > 3 hours
        final visible = <ProductModel>[];
        for (final p in products) {
          final pid = p.id.toString();
          if (!p.inStock) {
            tracker.markOutOfStock(pid);
            if (!tracker.shouldHide(pid)) {
              visible.add(p); // Still within 3-hour window
            }
            // else: hidden, skip
          } else {
            tracker.markInStock(pid);
            visible.add(p);
          }
        }

        log('products loaded: ${products.length} total, ${visible.length} visible');
        emit(ProductILoaded(productModel: visible));
      },
    );
  }
}
