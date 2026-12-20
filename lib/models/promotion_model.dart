class PromotionModel {
  final int id;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String actionType;
  final String? actionValue;
  final bool isActive;
  final bool pushSent;
  final DateTime? startDate;
  final DateTime? endDate;
  final int sortOrder;
  final DateTime? createdAt;

  const PromotionModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.actionType = 'CATALOG',
    this.actionValue,
    this.isActive = true,
    this.pushSent = false,
    this.startDate,
    this.endDate,
    this.sortOrder = 0,
    this.createdAt,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) =>
        v != null && v.toString().isNotEmpty ? DateTime.tryParse(v.toString()) : null;

    return PromotionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString(),
      imageUrl: json['imageUrl']?.toString() ?? json['image_url']?.toString(),
      actionType: (json['actionType'] ?? json['action_type'] ?? 'CATALOG')
          .toString()
          .toUpperCase(),
      actionValue:
          json['actionValue']?.toString() ?? json['action_value']?.toString(),
      isActive: (json['isActive'] ?? json['is_active'] ?? true) == true,
      pushSent: (json['pushSent'] ?? json['push_sent'] ?? false) == true,
      startDate: parseDate(json['startDate'] ?? json['start_date']),
      endDate: parseDate(json['endDate'] ?? json['end_date']),
      sortOrder: (json['sortOrder'] as num? ?? json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: parseDate(json['createdAt'] ?? json['created_at']),
    );
  }
}
