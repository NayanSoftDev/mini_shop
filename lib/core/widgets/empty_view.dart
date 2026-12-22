import 'package:flutter/material.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message = 'No products found'});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          
          children: [
            const Icon(Icons.inventory_2_outlined, size: 56),
            
            Text(message, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
}
