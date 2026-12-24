import '../../../../core/error/exceptions.dart';
import '../../data/models/product.dart';
import '../../data/models/product_category.dart';
import '../../data/repositories/product_repository.dart';
import 'product_list_bloc.dart';

Future<List<ProductCategory>> loadCategoriesSafe(
  ProductRepository repository,
) async {
  try {
    return await repository.getCategories();
  } catch (_) {
    return const [];
  }
}

List<ProductCategory> deriveCategoriesFromProducts(List<Product> products) {
  final seen = <String>{};
  return products
      .where((p) => p.category.isNotEmpty && seen.add(p.category))
      .map(
        (p) => ProductCategory(
          slug: p.category,
          name: p.formattedCategory,
          url: '',
        ),
      )
      .toList();
}

Future<ProductListState> fetchProductListPage({
  required ProductRepository repository,
  required ProductListState state,
  required int pageSize,
  required int skip,
  required bool append,
}) async {
  try {
    final result = await repository.getProducts(
      limit: pageSize,
      skip: skip,
      query: state.searchQuery,
      category: state.selectedCategory,
      sort: state.sortOption,
    );
    final updatedList = append
        ? [...state.products, ...result.products]
        : result.products;
    return state.copyWith(
      products: updatedList,
      total: result.total,
      hasMore: result.hasMore,
      isFromCache: result.isFromCache,
      errorMessage: null,
      isLoadingMore: false,
      status: updatedList.isEmpty
          ? ProductListStatus.empty
          : ProductListStatus.loaded,
    );
  } on NetworkException catch (error) {
    return _errorState(state, error.message, append: append);
  } on ApiException catch (error) {
    return _errorState(state, error.message, append: append);
  } catch (_) {
    return _errorState(
      state,
      'Something went wrong while loading products.',
      append: append,
    );
  }
}

ProductListState _errorState(
  ProductListState state,
  String message, {
  required bool append,
}) {
  return state.copyWith(
    isLoadingMore: false,
    errorMessage: message,
    status: append ? state.status : ProductListStatus.error,
  );
}
