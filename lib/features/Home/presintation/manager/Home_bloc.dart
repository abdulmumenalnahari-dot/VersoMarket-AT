import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:versomarket/dataProviders/error/failures.dart';
import 'package:versomarket/features/Home/data/model/CategoriesModel.dart';
import 'package:versomarket/features/Product/data/model/ProductModel.dart';
import 'package:versomarket/features/Home/data/model/CarouselModel.dart';

import '../../data/repository/HomeRepository.dart';

part 'Home_event.dart';
part 'Home_state.dart';

class Home_bloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository repository;

  Home_bloc({required this.repository}) : super(carouselInitial()) {
    on<carouselEvent>(_onCarousel);
    on<categoriesEvent>(_onCategories);
    on<featuredProductsEvent>(_onFeaturedProducts);
  }

  Future<void> _onCarousel(
      carouselEvent event, Emitter<HomeState> emit) async {
    emit(carouselLoading());
    final failureOrData = await repository.carousel();
    failureOrData.fold(
      (failure) {
        log('carousel error: ${mapFailureToMessage(failure)}');
        emit(carouselError(errorMessage: mapFailureToMessage(failure)));
      },
      (data) {
        log('carousel loaded: ${data.length} items');
        emit(carouselLoaded(carouselModel: data));
      },
    );
  }

  Future<void> _onCategories(
      categoriesEvent event, Emitter<HomeState> emit) async {
    emit(categoriesLoading());
    final failureOrData = await repository.categories();
    failureOrData.fold(
      (failure) {
        log('categories error: ${mapFailureToMessage(failure)}');
        emit(categoriesError(errorMessage: mapFailureToMessage(failure)));
      },
      (data) {
        log('categories loaded: ${data.length} items');
        emit(categoriesLoaded(categoriesModel: data));
      },
    );
  }

  Future<void> _onFeaturedProducts(
      featuredProductsEvent event, Emitter<HomeState> emit) async {
    emit(featuredProductsLoading());
    final failureOrData = await repository.featuredProducts();
    failureOrData.fold(
      (failure) {
        log('featured error: ${mapFailureToMessage(failure)}');
        emit(featuredProductsError(errorMessage: mapFailureToMessage(failure)));
      },
      (data) {
        log('featured loaded: ${data.length} items');
        emit(featuredProductsLoaded(productModel: data));
      },
    );
  }
}
