import 'package:equatable/equatable.dart';

import 'product_metadata.dart';

export 'product_metadata.dart';
export 'products_response.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.tags,
    required this.brand,
    required this.sku,
    required this.weight,
    required this.dimensions,
    required this.warrantyInformation,
    required this.shippingInformation,
    required this.availabilityStatus,
    required this.reviews,
    required this.returnPolicy,
    required this.minimumOrderQuantity,
    required this.meta,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String? brand;
  final String sku;
  final num? weight;
  final Dimensions? dimensions;
  final String warrantyInformation;
  final String shippingInformation;
  final String availabilityStatus;
  final List<ProductReview> reviews;
  final String returnPolicy;
  final int minimumOrderQuantity;
  final ProductMeta? meta;
  final String thumbnail;
  final List<String> images;

  @override
  List<Object?> get props => [id, title, price, category, rating, stock];

  double get discountedPrice =>
      discountPercentage <= 0 ? price : price * (1 - discountPercentage / 100);

  String get formattedCategory {
    if (category.isEmpty) return 'General';
    return category
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  List<String> get galleryImages => {
    ...images.where((url) => url.trim().isNotEmpty),
    if (thumbnail.trim().isNotEmpty) thumbnail,
  }.toList();

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      tags: (json['tags'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => e.toString())
          .toList(),
      brand: json['brand'] as String?,
      sku: (json['sku'] as String?) ?? '',
      weight: json['weight'] as num?,
      dimensions: json['dimensions'] is Map<String, dynamic>
          ? Dimensions.fromJson(json['dimensions'] as Map<String, dynamic>)
          : null,
      warrantyInformation: (json['warrantyInformation'] as String?) ?? '',
      shippingInformation: (json['shippingInformation'] as String?) ?? '',
      availabilityStatus: (json['availabilityStatus'] as String?) ?? '',
      reviews: (json['reviews'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(ProductReview.fromJson)
          .toList(),
      returnPolicy: (json['returnPolicy'] as String?) ?? '',
      minimumOrderQuantity:
          (json['minimumOrderQuantity'] as num?)?.toInt() ?? 1,
      meta: json['meta'] is Map<String, dynamic>
          ? ProductMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
      thumbnail: (json['thumbnail'] as String?) ?? '',
      images: (json['images'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'discountPercentage': discountPercentage,
    'rating': rating,
    'stock': stock,
    'tags': tags,
    'brand': brand,
    'sku': sku,
    'weight': weight,
    'dimensions': dimensions?.toJson(),
    'warrantyInformation': warrantyInformation,
    'shippingInformation': shippingInformation,
    'availabilityStatus': availabilityStatus,
    'reviews': reviews.map((r) => r.toJson()).toList(),
    'returnPolicy': returnPolicy,
    'minimumOrderQuantity': minimumOrderQuantity,
    'meta': meta?.toJson(),
    'thumbnail': thumbnail,
    'images': images,
  };
}
