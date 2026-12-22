import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shimmer_box.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../domain/entities/product.dart';
import '../providers/product_detail_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  /// The product already loaded by the list. It is shown immediately (this is
  /// what lets the Hero animation run) while fresh details load in the
  /// background.
  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Widget _image(String url) => CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        placeholder: (_, __) => const ShimmerBox(),
        errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
      );

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<ProductDetailProvider>();
    final p = detail.product ?? widget.product;
    final cart = context.watch<CartProvider>();
    final cartQuantity = cart.items
        .where((item) => item.product.id == p.id)
        .fold<int>(0, (quantity, item) => quantity + item.quantity);
    final images = p.images.isEmpty ? [p.thumbnail] : p.images;
    final current = _index.clamp(0, images.length - 1);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(
            height: 4,
            child: detail.loading ? const LinearProgressIndicator() : null,
          ),
          if (detail.error != null)
            Card(
              child: ListTile(
                leading: Icon(
                  detail.noInternet ? Icons.wifi_off_rounded : Icons.error_outline,
                ),
                title: Text(
                  detail.noInternet
                      ? 'No internet connection'
                      : 'Could not refresh details',
                ),
                trailing: TextButton(
                  onPressed: () => detail.load(widget.product.id),
                  child: const Text('Retry'),
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 310,
            child: PageView.builder(
              controller: _page,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => i == 0
                  ? Hero(tag: 'product-${p.id}', child: _image(images[i]))
                  : _image(images[i]),
            ),
          ),
          if (images.length > 1)
            Center(child: Text('${current + 1} / ${images.length}')),
          const SizedBox(height: 20),
          Text(
            p.title,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (p.brand.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(p.brand, style: theme.textTheme.titleMedium),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber),
              Text(' ${p.rating.toStringAsFixed(1)}   •   ${p.stock} in stock'),
            ],
          ),
          const SizedBox(height: 18),
          Text(p.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                '\$${p.discountedPrice.toStringAsFixed(2)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              if (p.hasDiscount) ...[
                const SizedBox(width: 10),
                Text(
                  '\$${p.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '-${p.discountPercentage.toStringAsFixed(0)}%',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: p.stock <= cartQuantity ? null
                : () async {
                    final cart = context.read<CartProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    await cart.add(p);
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Added to cart')),
                    );
                  },
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(
              p.stock <= cartQuantity ? 'Stock limit reached'
                  : 'Add to cart',
            ),
          ),
        ],
      ),
    );
  }
}
