class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isUnauthorized;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isUnauthorized = false,
  });

  @override
  String toString() => message;
}

class PaginationMeta {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const PaginationMeta({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 12,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
