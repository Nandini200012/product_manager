import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/products/data/datasources/product_local_data_source.dart';
import 'features/products/data/datasources/product_remote_data_source.dart';
import 'features/products/data/repositories/product_repository.dart';
import 'features/products/presentation/bloc/cart_cubit.dart';
import 'features/products/presentation/bloc/product_list_bloc.dart';
import 'features/products/presentation/screens/product_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final apiClient = ApiClient();
  final remoteDataSource = ProductRemoteDataSourceImpl(apiClient: apiClient);
  final localDataSource = ProductLocalDataSourceImpl(preferences: preferences);
  final repository = ProductRepository(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  runApp(ProductExplorerApp(repository: repository));
}

class ProductExplorerApp extends StatelessWidget {
  const ProductExplorerApp({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProductRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CartCubit>(create: (_) => CartCubit()),
          BlocProvider<ProductListBloc>(
            create: (_) =>
                ProductListBloc(repository: repository)
                  ..add(const ProductListLoadInitial()),
          ),
        ],
        child: MaterialApp(
          title: 'Product Explorer',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const ProductListScreen(),
        ),
      ),
    );
  }
}
