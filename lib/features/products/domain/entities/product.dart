import 'product_category.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.stock,
    required this.imageUrl,
    required this.description,
    required this.details,
    this.oldPrice,
    this.images = const [],
  });

  final int id;
  final String name;
  final String brand;
  final ProductCategory category;

  /// Price in Ethiopian Birr (ETB).
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviews;
  final int stock;
  final String imageUrl;
  final String description;
  final List<String> details;

  /// Extra photos for the gallery (the first one is usually [imageUrl]).
  final List<String> images;

  /// All photos to show on the detail page, never empty.
  List<String> get gallery => images.isEmpty ? [imageUrl] : images;

  bool get inStock => stock > 0;
  bool get onSale => oldPrice != null && oldPrice! > price;
  int get discountPercent =>
      onSale ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
