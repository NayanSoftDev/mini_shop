import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel(super.slug, super.name);

  /// DummyJSON returns objects ({slug, name, url}); older versions returned
  /// plain strings. Both are supported.
  factory CategoryModel.fromJson(dynamic json) {
    if (json is String) return CategoryModel(json, _titleCase(json));
    final map = json as Map<String, dynamic>;
    final slug = map['slug'] as String? ?? '';
    return CategoryModel(slug, map['name'] as String? ?? _titleCase(slug));
  }

  static String _titleCase(String slug) => slug
      .split('-')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
