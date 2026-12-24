import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/exceptions.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

class ProductDetailState extends Equatable {
  const ProductDetailState({
    required this.product,
    this.isRefreshing = false,
    this.isFromCache = false,
    this.errorMessage,
  });

  final Product product;
  final bool isRefreshing;
  final bool isFromCache;
  final String? errorMessage;

  static const _sentinel = Object();

  ProductDetailState copyWith({
    Product? product,
    bool? isRefreshing,
    bool? isFromCache,
    Object? errorMessage = _sentinel,
  }) {
    return ProductDetailState(
      product: product ?? this.product,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [product, isRefreshing, isFromCache, errorMessage];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({
    required ProductRepository repository,
    required Product initialProduct,
  }) : _repository = repository,
       super(ProductDetailState(product: initialProduct));

  final ProductRepository _repository;

  Future<void> refresh() async {
    emit(state.copyWith(isRefreshing: true, errorMessage: null));

    try {
      final result = await _repository.getProductById(state.product.id);
      if (isClosed) return;
      emit(
        state.copyWith(
          product: result.product,
          isFromCache: result.isFromCache,
          isRefreshing: false,
        ),
      );
    } on NetworkException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isFromCache: true,
          isRefreshing: false,
          errorMessage: error.message,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isRefreshing: false, errorMessage: error.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isRefreshing: false,
          errorMessage: 'Could not refresh product details.',
        ),
      );
    }
  }
}
