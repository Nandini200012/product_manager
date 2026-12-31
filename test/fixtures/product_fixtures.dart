import 'package:test_ecom/features/products/data/models/product.dart';

Map<String, dynamic> sampleProductJson({
  int id = 1,
  String title = 'Fjallraven Backpack',
  num price = 109.95,
  String description = 'Durable everyday backpack with padded laptop sleeve.',
  String category = "men's clothing",
  String image = '',
}) {
  return {
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'image': image,
  };
}

Product sampleProduct({
  int id = 1,
  String title = 'Fjallraven Backpack',
  double price = 109.95,
  String description = 'Durable everyday backpack with padded laptop sleeve.',
  String category = "men's clothing",
  String image = '',
}) {
  return Product.fromJson(
    sampleProductJson(
      id: id,
      title: title,
      price: price,
      description: description,
      category: category,
      image: image,
    ),
  );
}
