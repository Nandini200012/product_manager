import 'package:test_ecom/features/products/data/models/product.dart';

Map<String, dynamic> sampleProductJson({
  int id = 1,
  String title = 'Essence Mascara Lash Princess',
  String category = 'beauty',
  double price = 10.0,
  double discountPercentage = 10.0,
  double rating = 4.94,
  int stock = 5,
  String? brand = 'Essence',
  String updatedAt = '2024-05-23T08:56:21.618Z',
}) {
  return {
    'id': id,
    'title': title,
    'description':
        'The Essence Mascara Lash Princess is a popular mascara known for its volumizing and lengthening effects.',
    'category': category,
    'price': price,
    'discountPercentage': discountPercentage,
    'rating': rating,
    'stock': stock,
    'tags': ['beauty', 'mascara'],
    'brand': brand,
    'sku': 'RCH45Q1A',
    'weight': 2,
    'dimensions': {'width': 23.17, 'height': 14.43, 'depth': 28.01},
    'warrantyInformation': '1 month warranty',
    'shippingInformation': 'Ships in 1 month',
    'availabilityStatus': stock <= 10 ? 'Low Stock' : 'In Stock',
    'reviews': [
      {
        'rating': 5,
        'comment': 'Very satisfied!',
        'date': '2024-05-23T08:56:21.618Z',
        'reviewerName': 'Scarlett Wright',
        'reviewerEmail': 'scarlett.wright@x.dummyjson.com',
      },
    ],
    'returnPolicy': '30 days return policy',
    'minimumOrderQuantity': 24,
    'meta': {
      'createdAt': '2024-05-23T08:56:21.618Z',
      'updatedAt': updatedAt,
      'barcode': '9164035109868',
      'qrCode': 'https://example.com/qr.png',
    },
    'thumbnail': '',
    'images': <String>[],
  };
}

Product sampleProduct({
  int id = 1,
  String title = 'Essence Mascara Lash Princess',
  String category = 'beauty',
  double price = 10.0,
  double discountPercentage = 10.0,
  double rating = 4.94,
  int stock = 5,
  String? brand = 'Essence',
  String updatedAt = '2024-05-23T08:56:21.618Z',
}) {
  return Product.fromJson(
    sampleProductJson(
      id: id,
      title: title,
      category: category,
      price: price,
      discountPercentage: discountPercentage,
      rating: rating,
      stock: stock,
      brand: brand,
      updatedAt: updatedAt,
    ),
  );
}
