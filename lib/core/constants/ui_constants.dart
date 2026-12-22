import 'package:flutter/rendering.dart';

/// Shared by the product grid and its loading skeleton so they line up.
const productGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  childAspectRatio: .68,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
);
