import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'features/cart/data/datasources/cart_local_datasource.dart';
import 'features/cart/data/repositories/cart_repository_impl.dart';
import 'features/cart/domain/repositories/cart_repository.dart';
import 'features/cart/domain/usecases/clear_cart.dart';
import 'features/cart/domain/usecases/get_cart.dart';
import 'features/cart/domain/usecases/save_cart.dart';
import 'features/cart/presentation/providers/cart_provider.dart';
import 'features/products/data/datasources/product_remote_datasource.dart';
import 'features/products/data/repositories/product_repository_impl.dart';
import 'features/products/domain/repositories/product_repository.dart';
import 'features/products/domain/usecases/get_categories.dart';
import 'features/products/domain/usecases/get_product_detail.dart';
import 'features/products/domain/usecases/get_products.dart';
import 'features/products/domain/usecases/get_products_by_category.dart';
import 'features/products/domain/usecases/search_products.dart';
import 'features/products/presentation/providers/product_list_provider.dart';
import 'features/theme/presentation/providers/theme_provider.dart';

class AppServices {
  AppServices(this.api, this.prefs);
  final ApiClient api;
  final SharedPreferences prefs;

  Widget wrap(Widget child) => MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          Provider<ProductRemoteDataSource>(
              create: (_) => ProductRemoteDataSource(api)),
          Provider<ProductRepository>(
            create: (context) =>
                ProductRepositoryImpl(context.read<ProductRemoteDataSource>()),
          ),
          Provider(create: (context) => GetProducts(context.read())),
          Provider(create: (context) => SearchProducts(context.read())),
          Provider(create: (context) => GetCategories(context.read())),
          Provider(create: (context) => GetProductsByCategory(context.read())),
          Provider(create: (context) => GetProductDetail(context.read())),
          ChangeNotifierProvider(
            create: (context) => ProductListProvider(
              getProducts: context.read(),
              searchProducts: context.read(),
              getCategories: context.read(),
              getProductsByCategory: context.read(),
            )..loadInitial(),
          ),
          Provider<CartLocalDataSource>(
              create: (_) => CartLocalDataSource(prefs)),
          Provider<CartRepository>(
            create: (context) =>
                CartRepositoryImpl(context.read<CartLocalDataSource>()),
          ),
          Provider(create: (context) => GetCart(context.read())),
          Provider(create: (context) => SaveCart(context.read())),
          Provider(create: (context) => ClearCart(context.read())),
          ChangeNotifierProvider(
            create: (context) => CartProvider(
              getCart: context.read(),
              saveCart: context.read(),
              clearCart: context.read(),
            )..load(),
          ),
          ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)..load()),
        ],
        child: child,
      );

  static Future<AppServices> create() async {
    final prefs = await SharedPreferences.getInstance();
    final api = ApiClient();
    return AppServices(api, prefs);
  }
}
