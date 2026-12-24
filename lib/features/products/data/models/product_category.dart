import 'package:equatable/equatable.dart';

class ProductCategory extends Equatable {
  const ProductCategory({
    required this.slug,
    required this.name,
    required this.url,
  });

  final String slug;
  final String name;
  final String url;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      slug: (json['slug'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'slug': slug, 'name': name, 'url': url};

  @override
  List<Object?> get props => [slug, name, url];
}
