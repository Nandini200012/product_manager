import 'package:equatable/equatable.dart';

class Dimensions extends Equatable {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  @override
  List<Object?> get props => [width, height, depth];

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      width: (json['width'] as num?)?.toDouble() ?? 0.0,
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      depth: (json['depth'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'depth': depth,
  };
}

class ProductReview extends Equatable {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
    required this.reviewerEmail,
  });

  final int rating;
  final String comment;
  final DateTime? date;
  final String reviewerName;
  final String reviewerEmail;

  @override
  List<Object?> get props => [
    rating,
    comment,
    date,
    reviewerName,
    reviewerEmail,
  ];

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    return ProductReview(
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: (json['comment'] as String?) ?? '',
      date: rawDate != null ? DateTime.tryParse(rawDate) : null,
      reviewerName: (json['reviewerName'] as String?) ?? 'Anonymous',
      reviewerEmail: (json['reviewerEmail'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'date': date?.toIso8601String(),
    'reviewerName': reviewerName,
    'reviewerEmail': reviewerEmail,
  };
}

class ProductMeta extends Equatable {
  const ProductMeta({
    required this.createdAt,
    required this.updatedAt,
    required this.barcode,
    required this.qrCode,
  });

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String barcode;
  final String qrCode;

  @override
  List<Object?> get props => [createdAt, updatedAt, barcode, qrCode];

  factory ProductMeta.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'] as String?;
    final rawUpdated = json['updatedAt'] as String?;
    return ProductMeta(
      createdAt: rawCreated != null ? DateTime.tryParse(rawCreated) : null,
      updatedAt: rawUpdated != null ? DateTime.tryParse(rawUpdated) : null,
      barcode: (json['barcode'] as String?) ?? '',
      qrCode: (json['qrCode'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'barcode': barcode,
    'qrCode': qrCode,
  };
}
