import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/cart_item.dart';
import '../models/cart_item_model.dart';

class CartLocalDataSource {
  CartLocalDataSource(this._preferences);
  static const _storageKey = 'cart';
  final SharedPreferences _preferences;

  List<CartItem> readCart() {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeCart(List<CartItem> items) async {
    await _preferences.setString(
      _storageKey,
      jsonEncode(
        items.map((item) => CartItemModel.fromEntity(item).toJson()).toList(),
      ),
    );
  }

  Future<void> deleteCart() => _preferences.remove(_storageKey);
}
