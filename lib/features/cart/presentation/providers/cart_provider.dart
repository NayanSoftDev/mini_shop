import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';

import '../../../products/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/usecases/clear_cart.dart';
import '../../domain/usecases/get_cart.dart';
import '../../domain/usecases/save_cart.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({
    required GetCart getCart,
    required SaveCart saveCart,
    required ClearCart clearCart,
  })  : _getCart = getCart,
        _saveCart = saveCart,
        _clearCart = clearCart;

  final GetCart _getCart;
  final SaveCart _saveCart;
  final ClearCart _clearCart;
  final List<CartItem> items = [];

  int get itemCount => items.fold(0, (n, i) => n + i.quantity);
  double get subtotal => items.fold(0, (n, i) => n + i.lineTotal);
  double get deliveryFee => AppConstants.deliveryFee;
  double get total => ((subtotal + deliveryFee) * 100).round() / 100;

  Future<void> load() async {
    items
      ..clear()
      ..addAll(await _getCart());
    notifyListeners();
  }

  /// Updates the UI first, then persists the new cart.
  Future<void> _commit() async {
    notifyListeners();
    await _saveCart(items);
  }

  Future<void> add(Product p) async {
    if (p.stock <= 0) return;
    final i = items.indexWhere((x) => x.product.id == p.id);
    if (i < 0) {
      items.add(CartItem(product: p, quantity: 1));
    } else {
      if (items[i].quantity >= p.stock) return;
      items[i] = items[i].copyWith(quantity: items[i].quantity + 1);
    }
    await _commit();
  }

  Future<void> increment(int id) async {
    final i = items.indexWhere((x) => x.product.id == id);
    if (i < 0) return;
    if (items[i].quantity >= items[i].product.stock) return;
    items[i] = items[i].copyWith(quantity: items[i].quantity + 1);
    await _commit();
  }

  Future<void> decrement(int id) async {
    final i = items.indexWhere((x) => x.product.id == id);
    if (i < 0) return;
    if (items[i].quantity <= 1) {
      items.removeAt(i);
    } else {
      items[i] = items[i].copyWith(quantity: items[i].quantity - 1);
    }
    await _commit();
  }

  Future<void> remove(int id) async {
    items.removeWhere((x) => x.product.id == id);
    await _commit();
  }

  Future<void> clear() async {
    items.clear();
    notifyListeners();
    await _clearCart();
  }
}
