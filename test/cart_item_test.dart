import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/cart/data/models/cart_item_model.dart';
import 'package:mini_shop_app/features/cart/domain/entities/cart_item.dart';
import 'package:mini_shop_app/features/products/domain/entities/product.dart';

Product _product({int id = 1, double price = 20, double discount = 25}) =>
    Product(
      id: id,
      title: 'Item $id',
      description: '',
      price: price,
      discountPercentage: discount,
      rating: 4,
      stock: 5,
      thumbnail: '',
      images: const [],
    );

void main() {
  test('line total uses discounted unit price times quantity', () {
    expect(CartItem(product: _product(), quantity: 3).lineTotal, 45);
  });

  test('copyWith changes only the quantity', () {
    final item = CartItem(product: _product(), quantity: 1).copyWith(quantity: 4);
    expect(item.quantity, 4);
    expect(item.product.id, 1);
  });

  test('CartItemModel serializes and parses quantity and product', () {
    final json = CartItemModel.fromEntity(
      CartItem(product: _product(id: 3, price: 10, discount: 0), quantity: 2),
    ).toJson();
    final copy = CartItemModel.fromJson(json);
    expect(copy.quantity, 2);
    expect(copy.product.id, 3);
    expect(copy.lineTotal, 20);
  });
}
