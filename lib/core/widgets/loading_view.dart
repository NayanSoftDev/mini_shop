import 'package:flutter/material.dart';

import '../constants/ui_constants.dart';
import 'shimmer_box.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        gridDelegate: productGridDelegate,
        itemBuilder: (_, __) => const ShimmerBox(radius: 18),
      );
}
