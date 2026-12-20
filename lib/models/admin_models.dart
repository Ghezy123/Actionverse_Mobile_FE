class AdminRevenuePoint {
  final String label;
  final int amount;

  const AdminRevenuePoint({required this.label, required this.amount});

  factory AdminRevenuePoint.fromJson(Map<String, dynamic> json) {
    return AdminRevenuePoint(
      label: json['label']?.toString() ?? json['month']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ??
          (json['revenue'] as num?)?.toInt() ??
          0,
    );
  }
}

class AdminTopProduct {
  final int id;
  final String name;
  final int soldCount;
  final int revenue;

  const AdminTopProduct({
    required this.id,
    required this.name,
    required this.soldCount,
    required this.revenue,
  });

  factory AdminTopProduct.fromJson(Map<String, dynamic> json) {
    return AdminTopProduct(
      id: (json['id'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          0,
      name: json['name']?.toString() ?? '',
      soldCount: (json['soldCount'] as num?)?.toInt() ??
          (json['totalSold'] as num?)?.toInt() ??
          (json['total_sold'] as num?)?.toInt() ??
          0,
      revenue: (json['revenue'] as num?)?.toInt() ??
          (json['total_revenue'] as num?)?.toInt() ??
          0,
    );
  }
}

class AdminDashboardModel {
  final int ordersCompleted;
  final int totalRevenue;
  final int totalCustomers;
  final int totalProducts;
  final List<AdminRevenuePoint> revenueTrend;
  final List<AdminTopProduct> topProducts;

  const AdminDashboardModel({
    this.ordersCompleted = 0,
    this.totalRevenue = 0,
    this.totalCustomers = 0,
    this.totalProducts = 0,
    this.revenueTrend = const [],
    this.topProducts = const [],
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawTrend = (json['revenueTrend'] as List?) ??
        (json['revenue_trend'] as List?) ??
        const [];
    final rawTop = (json['topProducts'] as List?) ??
        (json['top_products'] as List?) ??
        const [];

    return AdminDashboardModel(
      ordersCompleted: (json['ordersCompleted'] as num?)?.toInt() ??
          (json['orders_completed'] as num?)?.toInt() ??
          0,
      totalRevenue: (json['totalRevenue'] as num?)?.toInt() ??
          (json['total_revenue'] as num?)?.toInt() ??
          0,
      totalCustomers: (json['totalCustomers'] as num?)?.toInt() ??
          (json['total_customers'] as num?)?.toInt() ??
          0,
      totalProducts: (json['totalProducts'] as num?)?.toInt() ??
          (json['total_products'] as num?)?.toInt() ??
          0,
      revenueTrend: rawTrend
          .whereType<Map<String, dynamic>>()
          .map(AdminRevenuePoint.fromJson)
          .toList(),
      topProducts: rawTop
          .whereType<Map<String, dynamic>>()
          .map(AdminTopProduct.fromJson)
          .toList(),
    );
  }
}

class AdminCustomerModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final int totalOrders;
  final DateTime? createdAt;

  const AdminCustomerModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.totalOrders = 0,
    this.createdAt,
  });

  factory AdminCustomerModel.fromJson(Map<String, dynamic> json) {
    return AdminCustomerModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      totalOrders: (json['totalOrders'] as num?)?.toInt() ??
          (json['ordersCount'] as num?)?.toInt() ??
          0,
      createdAt: (json['createdAt'] ?? json['created_at']) != null
          ? DateTime.tryParse((json['createdAt'] ?? json['created_at']).toString())
          : null,
    );
  }
}
