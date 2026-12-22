import '../../../products/domain/entities/product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});
  final Product product;
  final int quantity;

  double get lineTotal =>
      (product.discountedPrice * quantity * 100).round() / 100;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}
