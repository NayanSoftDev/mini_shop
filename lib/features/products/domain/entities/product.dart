class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    this.brand = '',
    this.category = '',
  });

  final int id, stock;
  final String title, description, thumbnail, brand, category;
  final double price, discountPercentage, rating;
  final List<String> images;

  bool get hasDiscount => discountPercentage > 0;
  double get discountedPrice =>
      (price * (1 - discountPercentage / 100) * 100).round() / 100;
}
