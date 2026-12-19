class ProductImageModel {
  final int id;
  final String imageUrl;
  final bool isPrimary;
  final int sortOrder;

  const ProductImageModel({
    required this.id,
    required this.imageUrl,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      imageUrl:
          json['imageUrl']?.toString() ?? json['image_url']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true || json['is_primary'] == true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ??
          (json['sort_order'] as num?)?.toInt() ??
          0,
    );
  }
}

class ProductVariantModel {
  final int id;
  final String name;
  final int price;
  final int stock;

  const ProductVariantModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  bool get isInStock => stock > 0;

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Standard',
      price: (json['price'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProductModel {
  final int id;
  final int categoryId;
  final String? categoryName;
  final String sku;
  final String name;
  final String slug;
  final String description;
  final int basePrice;
  final double rating;
  final int? reviewCount;
  final bool isFeatured;
  final bool isActive;
  final List<ProductImageModel> images;
  final List<ProductVariantModel> variants;

  const ProductModel({
    required this.id,
    required this.categoryId,
    this.categoryName,
    required this.sku,
    required this.name,
    required this.slug,
    required this.description,
    required this.basePrice,
    this.rating = 4.9,
    this.reviewCount,
    this.isFeatured = false,
    this.isActive = true,
    this.images = const [],
    this.variants = const [],
  });

  String? get primaryImageUrl {
    if (images.isEmpty) return null;
    final primary = images.where((e) => e.isPrimary).toList();
    return primary.isNotEmpty ? primary.first.imageUrl : images.first.imageUrl;
  }

  int get totalStock {
    if (variants.isEmpty) return 0;
    return variants.fold(0, (sum, v) => sum + v.stock);
  }

  bool get isInStock => totalStock > 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['images'] as List?) ??
        (json['product_images'] as List?) ??
        const [];
    final rawVariants = (json['variants'] as List?) ??
        (json['product_variants'] as List?) ??
        const [];
    final categoryObj = json['category'];

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      categoryId: (json['categoryId'] as num?)?.toInt() ??
          (json['category_id'] as num?)?.toInt() ??
          0,
      categoryName: categoryObj is Map
          ? categoryObj['name']?.toString()
          : json['categoryName']?.toString(),
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      basePrice: (json['basePrice'] as num?)?.toInt() ??
          (json['base_price'] as num?)?.toInt() ??
          0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ??
          (json['review_count'] as num?)?.toInt(),
      isFeatured: json['isFeatured'] == true || json['is_featured'] == true,
      isActive: json['isActive'] != false && json['is_active'] != false,
      images: rawImages
          .whereType<Map<String, dynamic>>()
          .map(ProductImageModel.fromJson)
          .toList(),
      variants: rawVariants
          .whereType<Map<String, dynamic>>()
          .map(ProductVariantModel.fromJson)
          .toList(),
    );
  }
}
