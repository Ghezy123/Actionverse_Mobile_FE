class CustomRequestImageModel {
  final int id;
  final String imageUrl;
  final int sortOrder;

  const CustomRequestImageModel({
    required this.id,
    required this.imageUrl,
    this.sortOrder = 0,
  });

  factory CustomRequestImageModel.fromJson(Map<String, dynamic> json) {
    return CustomRequestImageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString() ?? '',
      sortOrder: (json['sortOrder'] as num? ?? json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class CustomRequestUserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;

  const CustomRequestUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
  });

  factory CustomRequestUserModel.fromJson(Map<String, dynamic> json) {
    return CustomRequestUserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      avatarUrl: json['avatarUrl']?.toString() ?? json['avatar_url']?.toString(),
    );
  }
}

class CustomRequestModel {
  final int id;
  final String requestNumber;
  final int userId;
  final String title;
  final String categoryName;
  final String scaleSize;
  final String finishType;
  final int? budgetEstimate;
  final int? quotedPrice;
  final String description;
  final String status;
  final String? adminNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CustomRequestImageModel> images;
  final CustomRequestUserModel? user;

  const CustomRequestModel({
    required this.id,
    required this.requestNumber,
    required this.userId,
    required this.title,
    required this.categoryName,
    required this.scaleSize,
    required this.finishType,
    this.budgetEstimate,
    this.quotedPrice,
    required this.description,
    required this.status,
    this.adminNote,
    this.createdAt,
    this.updatedAt,
    this.images = const [],
    this.user,
  });

  String? get firstImageUrl => images.isNotEmpty ? images.first.imageUrl : null;

  bool get canApprove => status == 'QUOTED' && quotedPrice != null && quotedPrice! > 0;
  bool get canCancel =>
      status == 'SUBMITTED' || status == 'REVIEWING' || status == 'QUOTED';

  String get finishLabel {
    switch (finishType) {
      case 'RAW_PRINT':
        return 'Raw Print';
      case 'PRIMED':
        return 'Primed';
      case 'FULL_COLOR':
      default:
        return 'Full Color';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'SUBMITTED':
        return 'Diajukan';
      case 'REVIEWING':
        return 'Ditinjau';
      case 'QUOTED':
        return 'Penawaran Harga';
      case 'APPROVED':
        return 'Disetujui';
      case 'IN_PRODUCTION':
        return 'Produksi 3D';
      case 'COMPLETED':
        return 'Selesai';
      case 'REJECTED':
        return 'Ditolak';
      case 'CANCELLED':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  factory CustomRequestModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) =>
        v != null && v.toString().isNotEmpty ? DateTime.tryParse(v.toString()) : null;

    final rawImages = (json['images'] as List?) ?? const [];
    final rawUser = json['user'] as Map<String, dynamic>?;

    return CustomRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      requestNumber:
          json['requestNumber']?.toString() ?? json['request_number']?.toString() ?? '',
      userId: (json['userId'] as num? ?? json['user_id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      categoryName:
          json['categoryName']?.toString() ?? json['category_name']?.toString() ?? '',
      scaleSize: json['scaleSize']?.toString() ?? json['scale_size']?.toString() ?? '',
      finishType:
          (json['finishType'] ?? json['finish_type'] ?? 'FULL_COLOR').toString().toUpperCase(),
      budgetEstimate:
          (json['budgetEstimate'] as num? ?? json['budget_estimate'] as num?)?.toInt(),
      quotedPrice:
          (json['quotedPrice'] as num? ?? json['quoted_price'] as num?)?.toInt(),
      description: json['description']?.toString() ?? '',
      status: (json['status'] ?? 'SUBMITTED').toString().toUpperCase(),
      adminNote: json['adminNote']?.toString() ?? json['admin_note']?.toString(),
      createdAt: parseDate(json['createdAt'] ?? json['created_at']),
      updatedAt: parseDate(json['updatedAt'] ?? json['updated_at']),
      images: rawImages
          .whereType<Map<String, dynamic>>()
          .map(CustomRequestImageModel.fromJson)
          .toList(),
      user: rawUser != null ? CustomRequestUserModel.fromJson(rawUser) : null,
    );
  }
}
