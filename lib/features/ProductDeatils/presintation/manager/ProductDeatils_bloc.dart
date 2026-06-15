import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/ProductDeatils/data/model/ProductDeatilsModel.dart';

import '../../data/repository/ProductDeatilsRepository.dart';

part 'ProductDeatils_event.dart';
part 'ProductDeatils_state.dart';

class ProductDeatils_bloc
    extends Bloc<ProductDeatilsEvent, ProductDeatilsState> {
  final ProductDeatilsRepository repository;

  ProductDeatils_bloc({required this.repository})
      : super(ProductDeatilsInitial()) {
    on<GetAllProductDeatils>(_onGetProductDetails);
  }

  Future<void> _onGetProductDetails(
      GetAllProductDeatils event, Emitter<ProductDeatilsState> emit) async {
    emit(ProductDeatilsLoading());
    final failureOrData = await repository.getAllProductDeatils(event.id, forceRefresh: event.forceRefresh);
    failureOrData.fold(
      (failure) {
        log('product details error: ${mapFailureToMessage(failure)}');
        emit(ProductDeatilsError(errorMessage: mapFailureToMessage(failure)));
      },
      (data) {
        log('product details loaded: ${data.id}');
        emit(ProductDeatilsILoaded(productDeatilsModel: data));
      },
    );
  }
}
