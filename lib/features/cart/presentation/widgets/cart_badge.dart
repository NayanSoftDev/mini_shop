import 'package:flutter/material.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            tooltip: 'Cart',
            onPressed: onPressed,
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          if (count > 0)
            Positioned(
              right: 4,
              top: 4,
              child: CircleAvatar(
                radius: 9,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
        ],
      );
}
