import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../bloc/product_list_bloc.dart';
import '../widgets/product_list_body.dart';
import '../widgets/product_list_header.dart';
import '../widgets/product_sort_menu.dart';
import '../widgets/state_views.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ProductListBloc>();
      if (bloc.state.status == ProductListStatus.initial) {
        bloc.add(const ProductListLoadInitial());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<ProductListBloc>().add(ProductListSearchChanged(value));
    });
    setState(() {});
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<ProductListBloc>().add(const ProductListSearchChanged(''));
  }

  void _openProductDetail(Product product) {
    final repository = context.read<ProductRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailScreen(product: product, repository: repository),
      ),
    );
  }

  Future<void> _handleRefresh(ProductListBloc bloc) async {
    bloc.add(const ProductListRefreshed());
    await bloc.stream.firstWhere((s) => s.status != ProductListStatus.loading);
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductListBloc>();

    return BlocBuilder<ProductListBloc, ProductListState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Product Explorer'),
            actions: [
              IconButton(
                tooltip: _isGridView
                    ? 'Switch to list view'
                    : 'Switch to grid view',
                onPressed: () => setState(() => _isGridView = !_isGridView),
                icon: Icon(
                  _isGridView
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                ),
              ),
              ProductSortMenu(
                selectedSort: state.sortOption,
                onSelected: (option) =>
                    bloc.add(ProductListSortChanged(option)),
              ),
            ],
          ),
          body: Column(
            children: [
              ProductListHeader(
                searchController: _searchController,
                onSearchChanged: _onSearchChanged,
                onSearchSubmitted: (value) {
                  _debounce?.cancel();
                  bloc.add(ProductListSearchChanged(value));
                },
                onClearSearch: _clearSearch,
              ),
              if (state.isFromCache)
                OfflineBanner(
                  onRetry: () => bloc.add(const ProductListRefreshed()),
                ),
              Expanded(
                child: ProductListBody(
                  state: state,
                  isGridView: _isGridView,
                  onRetry: () => bloc.add(const ProductListRetried()),
                  onRefresh: () => _handleRefresh(bloc),
                  onClearSearch: _clearSearch,
                  onProductTap: _openProductDetail,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
