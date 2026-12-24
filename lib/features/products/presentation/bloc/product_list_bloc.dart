import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/product_remote_data_source.dart';
import '../../data/models/product.dart';
import '../../data/models/product_category.dart';
import '../../data/repositories/product_repository.dart';
import 'product_list_fetcher.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc({required ProductRepository repository, this.pageSize = 20})
    : _repository = repository,
      super(const ProductListState()) {
    on<ProductListLoadInitial>(_onLoadInitial);
    on<ProductListRefreshed>(_onRefreshed);
    on<ProductListRetried>(_onLoadInitial);
    on<ProductListLoadMore>(_onLoadMore);
    on<ProductListSearchChanged>(_onSearchChanged);
    on<ProductListCategorySelected>(_onCategorySelected);
    on<ProductListSortChanged>(_onSortChanged);
  }

  final ProductRepository _repository;
  final int pageSize;

  Future<void> _onLoadInitial(
    ProductListEvent event,
    Emitter<ProductListState> emit,
  ) async {
    emit(state.copyWith(status: ProductListStatus.loading, errorMessage: null));
    final categoriesFuture = state.categories.isEmpty
        ? loadCategoriesSafe(_repository)
        : Future.value(state.categories);
    final pageFuture = fetchProductListPage(
      repository: _repository,
      state: state,
      pageSize: pageSize,
      skip: 0,
      append: false,
    );

    final categories = await categoriesFuture;
    final nextState = await pageFuture;
    final resolvedCategories = categories.isNotEmpty
        ? categories
        : deriveCategoriesFromProducts(nextState.products);
    emit(nextState.copyWith(categories: resolvedCategories));
  }

  Future<void> _onRefreshed(
    ProductListRefreshed event,
    Emitter<ProductListState> emit,
  ) async {
    emit(state.copyWith(errorMessage: null));
    await _emitPage(emit, skip: 0, append: false);
  }

  Future<void> _onLoadMore(
    ProductListLoadMore event,
    Emitter<ProductListState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.status == ProductListStatus.loading) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    await _emitPage(emit, skip: state.products.length, append: true);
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
    await _resetAndFetch(
      emit,
      state.copyWith(
        searchQuery: normalized,
        selectedCategory: normalized.isNotEmpty ? null : state.selectedCategory,
      ),
    );
  }

  Future<void> _onCategorySelected(
    ProductListCategorySelected event,
    Emitter<ProductListState> emit,
  ) async {
    if (event.slug == state.selectedCategory &&
        state.status != ProductListStatus.error) {
      return;
    }
    final clearQuery = event.slug != null && event.slug!.isNotEmpty;
    await _resetAndFetch(
      emit,
      state.copyWith(
        selectedCategory: event.slug,
        searchQuery: clearQuery ? '' : state.searchQuery,
      ),
    );
  }

  Future<void> _onSortChanged(
    ProductListSortChanged event,
    Emitter<ProductListState> emit,
  ) async {
    if (event.option == state.sortOption &&
        state.status != ProductListStatus.error) {
      return;
    }
    await _resetAndFetch(emit, state.copyWith(sortOption: event.option));
  }

  Future<void> _resetAndFetch(
    Emitter<ProductListState> emit,
    ProductListState nextState,
  ) async {
    emit(
      nextState.copyWith(status: ProductListStatus.loading, errorMessage: null),
    );
    await _emitPage(emit, skip: 0, append: false);
  }

  Future<void> _emitPage(
    Emitter<ProductListState> emit, {
    required int skip,
    required bool append,
  }) async {
    emit(
      await fetchProductListPage(
        repository: _repository,
        state: state,
        pageSize: pageSize,
        skip: skip,
        append: append,
      ),
    );
  }
}
