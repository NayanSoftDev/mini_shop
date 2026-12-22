import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource(this.api);
  final ApiClient api;

  Future<List<Product>> products({
    int skip = 0,
    String? search,
    String? category,
  }) async {
    final text = search ?? '';
    final isSearch = text.isNotEmpty;
    final path = isSearch
        ? '/products/search'
        : category != null
            ? '/products/category/${Uri.encodeComponent(category)}'
            : '/products';
    final query = <String, String>{
      if (isSearch) 'q': text,
      'limit': '${AppConstants.pageSize}',
      'skip': '$skip',
    };
    final data = await api.get(path, query) as Map<String, dynamic>;
    return (data['products'] as List? ?? [])
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> categories() async =>
      ((await api.get('/products/categories')) as List)
          .map(CategoryModel.fromJson)
          .toList();

  Future<Product> detail(int id) async => ProductModel.fromJson(
      await api.get('/products/$id') as Map<String, dynamic>);
}
