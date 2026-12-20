import 'product_model.dart';

class WishlistItemModel {
  final int id;
  final int productId;
  final ProductModel product;
  final DateTime? createdAt;

  const WishlistItemModel({
    required this.id,
    required this.productId,
    required this.product,
    this.createdAt,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'] as Map<String, dynamic>? ?? json;
    final product = ProductModel.fromJson(productJson);
    return WishlistItemModel(
      id: (json['id'] as num?)?.toInt() ?? product.id,
      productId: (json['productId'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          product.id,
      product: product,
      createdAt: (json['createdAt'] ?? json['created_at']) != null
          ? DateTime.tryParse((json['createdAt'] ?? json['created_at']).toString())
          : null,
    );
  }
}
