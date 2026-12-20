import '../core/constants/api_constants.dart';

class CartItemModel {
  final int id;
  final int productId;
  final int variantId;
  final String productName;
  final String variantName;
  final String? imageUrl;
  final int unitPrice;
  final int quantity;
  final int availableStock;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantName,
    this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.availableStock,
  });

  int get lineTotal => unitPrice * quantity;
  bool get exceedsStock => quantity > availableStock || availableStock <= 0;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    final variant = json['variant'] as Map<String, dynamic>?;

    String? img = json['imageUrl']?.toString() ??
        json['image_url']?.toString() ??
        json['primary_image']?.toString();
    if (img == null && product != null) {
      img = product['primary_image']?.toString() ??
          product['primaryImage']?.toString();
      if (img == null) {
        final imgs = product['images'] as List?;
        if (imgs != null && imgs.isNotEmpty && imgs.first is Map) {
          img = (imgs.first as Map)['imageUrl']?.toString() ??
              (imgs.first as Map)['image_url']?.toString();
        }
      }
    }

    return CartItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productId: (json['productId'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          (product?['id'] as num?)?.toInt() ??
          0,
      variantId: (json['variantId'] as num?)?.toInt() ??
          (json['variant_id'] as num?)?.toInt() ??
          (variant?['id'] as num?)?.toInt() ??
          0,
      productName: json['productName']?.toString() ??
          product?['name']?.toString() ??
          '',
      variantName: json['variantName']?.toString() ??
          variant?['name']?.toString() ??
          'Standard',
      imageUrl: img,
      unitPrice: (json['unitPrice'] as num?)?.toInt() ??
          (variant?['price'] as num?)?.toInt() ??
          (product?['basePrice'] as num?)?.toInt() ??
          0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      availableStock: (json['availableStock'] as num?)?.toInt() ??
          (variant?['stock'] as num?)?.toInt() ??
          0,
    );
  }
}

class CartSummaryModel {
  final List<CartItemModel> items;
  final int subtotal;
  final int shippingCost;
  final int total;

  const CartSummaryModel({
    this.items = const [],
    this.subtotal = 0,
    this.shippingCost = 0,
    this.total = 0,
  });

  bool get isEmpty => items.isEmpty;
  bool get hasStockIssue => items.any((item) => item.exceedsStock);
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(CartItemModel.fromJson)
        .toList();

    final computedSubtotal =
        items.fold<int>(0, (sum, item) => sum + item.lineTotal);
    final subtotal = (json['subtotal'] as num?)?.toInt() ?? computedSubtotal;
    final shipping = items.isEmpty
        ? 0
        : ((json['shippingCost'] as num?)?.toInt() ??
            (json['shipping_cost'] as num?)?.toInt() ??
            ApiConstants.defaultShippingCost);
    final total = (json['total'] as num?)?.toInt() ??
        (json['totalAmount'] as num?)?.toInt() ??
        (json['total_amount'] as num?)?.toInt() ??
        (subtotal + shipping);

    return CartSummaryModel(
      items: items,
      subtotal: subtotal,
      shippingCost: shipping,
      total: total,
    );
  }
}
