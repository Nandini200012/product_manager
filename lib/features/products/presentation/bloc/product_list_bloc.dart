import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/product_remote_data_source.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import 'product_list_fetcher.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc({required ProductRepository repository})
    : _repository = repository,
      super(const ProductListState()) {
    on<ProductListLoadInitial>(_onLoadInitial);
    on<ProductListRefreshed>(_onRefreshed);
    on<ProductListRetried>(_onLoadInitial);
    on<ProductListSearchChanged>(_onSearchChanged);
    on<ProductListSortChanged>(_onSortChanged);
  }

  final ProductRepository _repository;

  Future<void> _onLoadInitial(
    ProductListEvent event,
    Emitter<ProductListState> emit,
  ) async {
    emit(state.copyWith(status: ProductListStatus.loading, errorMessage: null));
    emit(await fetchProductListState(repository: _repository, state: state));
  }

  Future<void> _onRefreshed(
    ProductListRefreshed event,
    Emitter<ProductListState> emit,
  ) async {
    emit(state.copyWith(errorMessage: null));
    emit(await fetchProductListState(repository: _repository, state: state));
  }

  Future<void> _onSearchChanged(
    ProductListSearchChanged event,
    Emitter<ProductListState> emit,
  ) async {
    final normalized = event.query.trim();
    if (normalized == state.searchQuery &&
        state.status != ProductListStatus.error) {
      return;
    }
    emit(
      state.copyWith(
        searchQuery: normalized,
        status: ProductListStatus.loading,
        errorMessage: null,
      ),
    );
    emit(await fetchProductListState(repository: _repository, state: state));
  }

  Future<void> _onSortChanged(
    ProductListSortChanged event,
    Emitter<ProductListState> emit,
  ) async {
    if (event.option == state.sortOption &&
        state.status != ProductListStatus.error) {
      return;
    }
    emit(
      state.copyWith(
        sortOption: event.option,
        status: ProductListStatus.loading,
        errorMessage: null,
      ),
    );
    emit(await fetchProductListState(repository: _repository, state: state));
  }
}
