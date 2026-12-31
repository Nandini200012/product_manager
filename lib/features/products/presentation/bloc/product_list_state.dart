part of 'product_list_bloc.dart';

enum ProductListStatus { initial, loading, loaded, empty, error }

class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.initial,
    this.products = const [],
    this.isFromCache = false,
    this.errorMessage,
    this.searchQuery = '',
    this.sortOption = ProductSortOption.none,
  });

  final ProductListStatus status;
  final List<Product> products;
  final bool isFromCache;
  final String? errorMessage;
  final String searchQuery;
  final ProductSortOption sortOption;

  static const _sentinel = Object();

  ProductListState copyWith({
    ProductListStatus? status,
    List<Product>? products,
    bool? isFromCache,
    Object? errorMessage = _sentinel,
    String? searchQuery,
    ProductSortOption? sortOption,
  }) {
    return ProductListState(
      status: status ?? this.status,
      products: products ?? this.products,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    isFromCache,
    errorMessage,
    searchQuery,
    sortOption,
  ];
}
