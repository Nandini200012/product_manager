part of 'product_list_bloc.dart';

sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => [];
}

final class ProductListLoadInitial extends ProductListEvent {
  const ProductListLoadInitial();
}

final class ProductListRefreshed extends ProductListEvent {
  const ProductListRefreshed();
}

final class ProductListRetried extends ProductListEvent {
  const ProductListRetried();
}

final class ProductListSearchChanged extends ProductListEvent {
  const ProductListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ProductListSortChanged extends ProductListEvent {
  const ProductListSortChanged(this.option);

  final ProductSortOption option;

  @override
  List<Object?> get props => [option];
}
