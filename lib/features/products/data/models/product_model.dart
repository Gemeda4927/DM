import '../../domain/entities/product.dart';
import '../../domain/entities/product_category.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.brand,
    required super.category,
    required super.price,
    required super.rating,
    required super.reviews,
    required super.stock,
    required super.imageUrl,
    required super.description,
    required super.details,
    super.oldPrice,
    super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      brand: json['brand'] as String,
      category: ProductCategory.fromKey(json['category'] as String),
      price: (json['price'] as num).toDouble(),
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      stock: json['stock'] as int,
      imageUrl: json['image'] as String,
      description: json['description'] as String,
      details: (json['details'] as List<dynamic>).cast<String>(),
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }
}
