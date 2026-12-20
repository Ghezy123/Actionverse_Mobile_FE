import 'dart:convert';

class OrderItemModel {
  final int id;
  final int productId;
  final int variantId;
  final String productName;
  final String variantName;
  final String? imageUrl;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.variantName,
    this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productId: (json['productId'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          0,
      variantId: (json['variantId'] as num?)?.toInt() ??
          (json['variant_id'] as num?)?.toInt() ??
          0,
      productName: json['productNameSnapshot']?.toString() ??
          json['product_name_snapshot']?.toString() ??
          json['productName']?.toString() ??
          '',
      variantName: json['variantNameSnapshot']?.toString() ??
          json['variant_name_snapshot']?.toString() ??
          json['variantName']?.toString() ??
          'Standard',
      imageUrl: json['imageUrl']?.toString() ??
          json['image_url']?.toString() ??
          json['primary_image']?.toString(),
      unitPrice: (json['unitPrice'] as num?)?.toInt() ??
          (json['unit_price'] as num?)?.toInt() ??
          0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final String shippingAddressSnapshot;
  final String paymentMethod;
  final int subtotal;
  final int shippingCost;
  final int totalAmount;
  final String status; // PENDING, PROCESSING, SHIPPED, DELIVERED, CANCELLED
  final DateTime createdAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.shippingAddressSnapshot,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingCost,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.items = const [],
  });

  bool get canCancel => status.toUpperCase() == 'PENDING';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ??
        (json['order_items'] as List?) ??
        const [];

    String formatShippingAddress(Map<String, dynamic> src) {
      final addrObj = src['shipping_address'] ?? src['shippingAddress'];
      Map<String, dynamic>? parsed;
      if (addrObj is Map<String, dynamic>) {
        parsed = addrObj;
      } else {
        final rawSnap = src['shippingAddressSnapshot']?.toString() ??
            src['shipping_address_snapshot']?.toString() ??
            '';
        if (rawSnap.trim().startsWith('{')) {
          try {
            final decoded = jsonDecode(rawSnap);
            if (decoded is Map<String, dynamic>) parsed = decoded;
          } catch (_) {}
        }
        if (parsed == null) return rawSnap;
      }

      final label = parsed['label']?.toString() ?? '';
      final recipient = parsed['recipient_name']?.toString() ??
          parsed['recipientName']?.toString() ??
          '';
      final phone = parsed['phone']?.toString() ?? '';
      final fullAddr = parsed['full_address']?.toString() ??
          parsed['fullAddress']?.toString() ??
          '';
      final city = parsed['city']?.toString() ?? '';
      final postal = parsed['postal_code']?.toString() ??
          parsed['postalCode']?.toString() ??
          '';

      final header = [
        if (label.isNotEmpty) label,
        if (recipient.isNotEmpty) recipient,
        if (phone.isNotEmpty) '($phone)',
      ].join(' • ');
      final body = [
        if (fullAddr.isNotEmpty) fullAddr,
        if (city.isNotEmpty || postal.isNotEmpty) '$city $postal'.trim(),
      ].join(', ');
      return [if (header.isNotEmpty) header, if (body.isNotEmpty) body]
          .join('\n');
    }

    return OrderModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderNumber: json['orderNumber']?.toString() ??
          json['order_number']?.toString() ??
          '',
      shippingAddressSnapshot: formatShippingAddress(json),
      paymentMethod: json['paymentMethod']?.toString() ??
          json['payment_method']?.toString() ??
          '',
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      shippingCost: (json['shippingCost'] as num?)?.toInt() ??
          (json['shipping_cost'] as num?)?.toInt() ??
          0,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ??
          (json['total_amount'] as num?)?.toInt() ??
          0,
      status: (json['status']?.toString() ?? 'PENDING').toUpperCase(),
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ??
                json['created_at']?.toString() ??
                '',
          ) ??
          DateTime.now(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItemModel.fromJson)
          .toList(),
    );
  }
}
