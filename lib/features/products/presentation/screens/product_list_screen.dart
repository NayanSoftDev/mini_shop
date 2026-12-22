import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/ui_constants.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../../theme/presentation/providers/theme_provider.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../providers/product_detail_provider.dart';
import '../providers/product_list_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.pixels > position.maxScrollExtent - 500) {
        context.read<ProductListProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openDetails(BuildContext context, int index) {
    final product = context.read<ProductListProvider>().products[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (context) =>
              ProductDetailProvider(context.read<GetProductDetail>())
                ..load(product.id),
          child: ProductDetailScreen(product: product),
        ),
      ),
    );
  }

  /// Lets empty and error screens be pulled down to refresh as well.
  Widget _pullToRefresh(ProductListProvider state, Widget child) =>
      RefreshIndicator(
        onRefresh: state.refresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          ),
        ),
      );

  Widget _footerCell(ProductListProvider state) {
    if (state.paginationError == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off),
              const SizedBox(height: 6),
              Text(
                state.paginationError!,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              TextButton.icon(
                onPressed: state.retryLoadMore,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ProductListProvider state) {
    if (state.loading) return const LoadingView();
    if (state.error != null && state.products.isEmpty) {
      return _pullToRefresh(
        state,
        ErrorView(
          message: state.error!,
          noInternet: state.noInternet,
          onRetry: state.loadInitial,
        ),
      );
    }
    if (state.products.isEmpty) {
      return _pullToRefresh(
        state,
        EmptyView(
          message: state.query.isNotEmpty
              ? 'No results for "${state.query}"'
              : 'No products found',
        ),
      );
    }
    final showFooter = state.loadingMore || state.paginationError != null;
    return RefreshIndicator(
      onRefresh: state.refresh,
      child: GridView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        itemCount: state.products.length + (showFooter ? 1 : 0),
        gridDelegate: productGridDelegate,
        itemBuilder: (context, i) {
          if (i >= state.products.length) return _footerCell(state);
          return ProductCard(
            product: state.products[i],
            onTap: () => _openDetails(context, i),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Mini Shop',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Toggle theme',
              onPressed: () => context.read<ThemeProvider>().toggle(),
              icon: Icon(
                context.watch<ThemeProvider>().dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
            Consumer<CartProvider>(
              builder: (_, cart, __) => CartBadge(
                count: cart.itemCount,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
              ),
            ),
          ],
        ),
        body: Consumer<ProductListProvider>(
          builder: (context, state, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SearchField(
                  query: state.query,
                  onChanged: state.setQuery,
                ),
              ),
              if (state.categories.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CategoryChips(
                    categories: state.categories,
                    selected: state.selectedCategory,
                    onSelected: state.selectCategory,
                  ),
                ),
              Expanded(child: _body(context, state)),
            ],
          ),
        ),
      );
}
