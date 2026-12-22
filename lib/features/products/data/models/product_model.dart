import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.thumbnail,
    required super.images,
    super.brand,
    super.category,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as String? ?? '';
    final images =
        (json['images'] as List?)?.whereType<String>().toList() ?? <String>[];
    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: thumbnail,
      images: images.isEmpty && thumbnail.isNotEmpty ? [thumbnail] : images,
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }

  factory ProductModel.fromEntity(Product p) => ProductModel(
        id: p.id,
        title: p.title,
        description: p.description,
        price: p.price,
        discountPercentage: p.discountPercentage,
        rating: p.rating,
        stock: p.stock,
        thumbnail: p.thumbnail,
        images: p.images,
        brand: p.brand,
        category: p.category,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'thumbnail': thumbnail,
        'images': images,
        'brand': brand,
        'category': category,
      };
}
