import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final total = cart.total;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order summary',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            _row(context, 'Subtotal', cart.subtotal),
            _row(context, 'Delivery', cart.deliveryFee),
            const Divider(height: 32),
            _row(context, 'Total', total, bold: true),
            const Spacer(),
            FilledButton(
              onPressed: cart.items.isEmpty
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      await cart.clear();
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const OrderSuccessScreen(),
                        ),
                        (route) => route.isFirst,
                      );
                    },
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text('Place order'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    double value, {
    bool bold = false,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style:
                    bold ? const TextStyle(fontWeight: FontWeight.bold) : null,
              ),
            ),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: bold
                  ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                  : null,
            ),
          ],
        ),
      );
}
