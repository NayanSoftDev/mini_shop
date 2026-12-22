import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/cart/domain/entities/cart_item.dart';
import 'package:mini_shop_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:mini_shop_app/features/cart/domain/usecases/clear_cart.dart';
import 'package:mini_shop_app/features/cart/domain/usecases/get_cart.dart';
import 'package:mini_shop_app/features/cart/domain/usecases/save_cart.dart';
import 'package:mini_shop_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:mini_shop_app/features/products/domain/entities/product.dart';

class FakeCartRepository implements CartRepository {
  List<CartItem> stored = [];

  @override
  Future<List<CartItem>> getCart() async => List.of(stored);

  @override
  Future<void> saveCart(List<CartItem> items) async {
    stored = List.of(items);
  }

  @override
  Future<void> clearCart() async {
    stored = [];
  }
}

CartProvider _provider(FakeCartRepository repo) => CartProvider(
      getCart: GetCart(repo),
      saveCart: SaveCart(repo),
      clearCart: ClearCart(repo),
    );

Product _product(int id, double price, {double discount = 0, int stock = 10}) => Product(
      id: id,
      title: 'Item $id',
      description: '',
      price: price,
      discountPercentage: discount,
      rating: 4,
      stock: stock,
      thumbnail: '',
      images: const [],
    );

void main() {
  late FakeCartRepository repo;
  late CartProvider cart;

  setUp(() {
    repo = FakeCartRepository();
    cart = _provider(repo);
  });

  test('adding the same product twice increases quantity', () async {
    await cart.add(_product(1, 10));
    await cart.add(_product(1, 10));
    expect(cart.items.length, 1);
    expect(cart.items.first.quantity, 2);
    expect(cart.itemCount, 2);
  });

  test('subtotal sums discounted line totals', () async {
    await cart.add(_product(1, 100, discount: 10)); // 90
    await cart.add(_product(2, 50)); // 50
    await cart.increment(2); // 100
    expect(cart.subtotal, 190);
  });

  test('total includes delivery fee and rounded line prices', () async {
    await cart.add(_product(1, 10, discount: 33.333));
    expect(cart.items.first.product.discountedPrice, 6.67);
    expect(cart.total, 11.67);
  });

  test('quantity cannot exceed product stock', () async {
    final limited = _product(1, 10, stock: 1);
    await cart.add(limited);
    await cart.add(limited);
    await cart.increment(1);
    expect(cart.items.single.quantity, 1);
  });

  test('decrement removes the item when quantity reaches zero', () async {
    await cart.add(_product(1, 10));
    await cart.decrement(1);
    expect(cart.items, isEmpty);
  });

  test('remove deletes the whole line', () async {
    await cart.add(_product(1, 10));
    await cart.increment(1);
    await cart.remove(1);
    expect(cart.items, isEmpty);
    expect(cart.itemCount, 0);
  });

  test('cart survives a restart (new provider, same storage)', () async {
    await cart.add(_product(7, 20));
    await cart.increment(7);

    final restarted = _provider(repo);
    await restarted.load();
    expect(restarted.items.length, 1);
    expect(restarted.items.first.quantity, 2);
    expect(restarted.subtotal, 40);
  });

  test('clear empties the cart and the storage', () async {
    await cart.add(_product(1, 10));
    await cart.clear();
    expect(cart.items, isEmpty);
    expect(repo.stored, isEmpty);
  });
}
