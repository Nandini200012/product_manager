import '../../../../core/error/exceptions.dart';
import '../../data/repositories/product_repository.dart';
import 'product_list_bloc.dart';

Future<ProductListState> fetchProductListState({
  required ProductRepository repository,
  required ProductListState state,
}) async {
  try {
    final result = await repository.getProducts(
      query: state.searchQuery,
      sort: state.sortOption,
    );
    return state.copyWith(
      products: result.products,
      isFromCache: result.isFromCache,
      errorMessage: null,
      status: result.products.isEmpty
          ? ProductListStatus.empty
          : ProductListStatus.loaded,
    );
  } on NetworkException catch (error) {
    return state.copyWith(
      errorMessage: error.message,
      status: ProductListStatus.error,
    );
  } on ApiException catch (error) {
    return state.copyWith(
      errorMessage: error.message,
      status: ProductListStatus.error,
    );
  } catch (_) {
    return state.copyWith(
      errorMessage: 'Something went wrong while loading products.',
      status: ProductListStatus.error,
    );
  }
}
