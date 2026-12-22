import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/products/data/models/category_model.dart';
import 'package:mini_shop_app/features/products/data/models/product_model.dart';

void main() {
  group('ProductModel', () {
    test('parses API json and calculates discounted price', () {
      final product = ProductModel.fromJson({
        'id': 1,
        'title': 'Lamp',
        'brand': 'Acme',
        'price': 100,
        'discountPercentage': 20,
        'rating': 4.5,
        'stock': 8,
        'thumbnail': 'https://example.com/a.png',
        'images': ['https://example.com/a.png', 'https://example.com/b.png'],
      });
      expect(product.title, 'Lamp');
      expect(product.brand, 'Acme');
      expect(product.images.length, 2);
      expect(product.hasDiscount, isTrue);
      expect(product.discountedPrice, 80);
    });

    test('falls back to safe defaults when fields are missing', () {
      final product = ProductModel.fromJson({
        'id': 2,
        'thumbnail': 'https://example.com/t.png',
      });
      expect(product.title, '');
      expect(product.price, 0);
      expect(product.hasDiscount, isFalse);
      expect(product.images, ['https://example.com/t.png']);
    });

    test('toJson and fromJson round trip', () {
      final original = ProductModel.fromJson({
        'id': 3,
        'title': 'Book',
        'price': 10.5,
        'discountPercentage': 0,
        'rating': 3,
        'stock': 2,
        'thumbnail': 't',
        'images': ['t'],
      });
      final copy = ProductModel.fromJson(original.toJson());
      expect(copy.id, 3);
      expect(copy.price, 10.5);
      expect(copy.title, 'Book');
    });
  });

  group('CategoryModel', () {
    test('parses object and plain string formats', () {
      expect(
        CategoryModel.fromJson({'slug': 'home-decoration', 'name': 'Home'}).name,
        'Home',
      );
      final fromString = CategoryModel.fromJson('mens-shirts');
      expect(fromString.slug, 'mens-shirts');
      expect(fromString.name, 'Mens Shirts');
    });
  });
}
