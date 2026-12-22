import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/products/domain/entities/category.dart';
import 'package:mini_shop_app/features/products/domain/entities/product.dart';
import 'package:mini_shop_app/features/products/domain/repositories/product_repository.dart';
import 'package:mini_shop_app/features/products/domain/usecases/get_categories.dart';
import 'package:mini_shop_app/features/products/domain/usecases/get_products.dart';
import 'package:mini_shop_app/features/products/domain/usecases/get_products_by_category.dart';
import 'package:mini_shop_app/features/products/domain/usecases/search_products.dart';
import 'package:mini_shop_app/features/products/presentation/providers/product_list_provider.dart';

class FakeProductRepository implements ProductRepository {
  FakeProductRepository(this.all);
  final List<Product> all;
  bool failNextPage = false;
  int getProductsCalls = 0;

  List<Product> _page(Iterable<Product> source, int skip) =>
      source.skip(skip).take(10).toList();

  @override
  Future<List<Product>> getProducts({int skip = 0}) async {
    getProductsCalls++;
    if (failNextPage) {
      failNextPage = false;
      throw Exception('temporary failure');
    }
    return _page(all, skip);
  }

  @override
  Future<List<Product>> searchProducts(String query, {int skip = 0}) async =>
      _page(all.where((p) => p.title.contains(query)), skip);

  @override
  Future<List<Category>> getCategories() async =>
      [const Category('even', 'Even')];

  @override
  Future<List<Product>> getProductsByCategory(String slug,
          {int skip = 0}) async =>
      _page(all.where((p) => p.category == slug), skip);

  @override
  Future<Product> getProductDetail(int id) async =>
      all.firstWhere((p) => p.id == id);
}

Product _product(int id) => Product(
      id: id,
      title: 'Item $id',
      description: '',
      price: 10,
      discountPercentage: 0,
      rating: 4,
      stock: 5,
      thumbnail: '',
      images: const [],
      category: id.isEven ? 'even' : 'odd',
    );

ProductListProvider _provider(FakeProductRepository repo) =>
    ProductListProvider(
      getProducts: GetProducts(repo),
      searchProducts: SearchProducts(repo),
      getCategories: GetCategories(repo),
      getProductsByCategory: GetProductsByCategory(repo),
    );

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late ProductListProvider provider;

  setUp(() {
    provider = _provider(
      FakeProductRepository(List.generate(25, (i) => _product(i + 1))),
    );
  });

  test('loads 10 products first, then 10 more per loadMore', () async {
    await provider.loadInitial();
    expect(provider.products.length, 10);

    await provider.loadMore();
    expect(provider.products.length, 20);

    await provider.loadMore();
    expect(provider.products.length, 25);

    await provider.loadMore(); // nothing left, must be a no-op
    expect(provider.products.length, 25);
  });

  test('pagination failure waits for explicit retry', () async {
    final repo = FakeProductRepository(
      List.generate(25, (i) => _product(i + 1)),
    );
    provider = _provider(repo);
    await provider.loadInitial();
    repo.failNextPage = true;

    await provider.loadMore();
    expect(provider.paginationError, isNotNull);
    final callsAfterFailure = repo.getProductsCalls;

    await provider.loadMore();
    expect(repo.getProductsCalls, callsAfterFailure);

    await provider.retryLoadMore();
    expect(repo.getProductsCalls, callsAfterFailure + 1);
    expect(provider.paginationError, isNull);
    expect(provider.products.length, 20);
  });

  test('category filter shows only that category and can page', () async {
    await provider.loadInitial();
    provider.selectCategory('even');
    await _settle();
    expect(provider.products.every((p) => p.category == 'even'), isTrue);
    expect(provider.products.length, 10);

    await provider.loadMore();
    expect(provider.products.length, 12);
  });

  test('a stale search response is ignored', () async {
    await provider.loadInitial();
    provider.setQuery('Item 2');
    provider.setQuery('Item 3');
    await _settle();
    expect(provider.query, 'Item 3');
    expect(provider.products.length, 1);
    expect(provider.products.first.title, 'Item 3');
  });

  test('searching resets the category and selecting one clears the query',
      () async {
    await provider.loadInitial();
    provider.selectCategory('even');
    await _settle();

    provider.setQuery('Item 1');
    await _settle();
    expect(provider.selectedCategory, isNull);

    provider.selectCategory('odd');
    await _settle();
    expect(provider.query, '');
    expect(provider.selectedCategory, 'odd');
  });
}
