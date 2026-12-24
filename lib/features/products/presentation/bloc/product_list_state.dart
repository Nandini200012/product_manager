part of 'product_list_bloc.dart';

enum ProductListStatus { initial, loading, loaded, empty, error }

class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.initial,
    this.products = const [],
    this.categories = const [],
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.errorMessage,
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = ProductSortOption.none,
  });

  final ProductListStatus status;
  final List<Product> products;
  final List<ProductCategory> categories;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isFromCache;
  final String? errorMessage;
  final String searchQuery;
  final String? selectedCategory;
  final ProductSortOption sortOption;

  static const _sentinel = Object();

  ProductListState copyWith({
    ProductListStatus? status,
    List<Product>? products,
    List<ProductCategory>? categories,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isFromCache,
    Object? errorMessage = _sentinel,
    String? searchQuery,
    Object? selectedCategory = _sentinel,
    ProductSortOption? sortOption,
  }) {
    return ProductListState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: identical(selectedCategory, _sentinel)
          ? this.selectedCategory
          : selectedCategory as String?,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    categories,
    total,
    hasMore,
    isLoadingMore,
    isFromCache,
    errorMessage,
    searchQuery,
    selectedCategory,
    sortOption,
  ];
}
