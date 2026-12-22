import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/cart_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: item.product.thumbnail,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const ShimmerBox(radius: 10),
                  errorWidget: (_, __, ___) => const SizedBox(
                    width: 70,
                    height: 70,
                    child: Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('\$${item.lineTotal.toStringAsFixed(2)} line total',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.primary)),
                    Row(
                      children: [
                        IconButton(
                            tooltip: 'Decrease quantity',
                            onPressed: onDecrement,
                            icon: const Icon(Icons.remove_circle_outline)),
                        Text('${item.quantity}'),
                        IconButton(
                            tooltip: 'Increase quantity',
                            onPressed: item.quantity >= item.product.stock
                                ? null
                                : onIncrement,
                            icon: const Icon(Icons.add_circle_outline)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                  tooltip: 'Remove item',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline)),
            ],
          ),
        ),
      );
}
