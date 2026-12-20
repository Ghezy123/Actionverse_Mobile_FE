/// Konfigurasi endpoint REST API ActionVerse sesuai kontrak PRD Bagian 7.
///
/// Secara otomatis mengarah ke localhost (Web/Chrome) atau 10.0.2.2 (Android Emulator)
/// saat pengembangan lokal, dan dapat di-override saat build/run produksi dengan:
/// `flutter run --dart-define=API_BASE_URL=https://domain-be.up.railway.app/api/v1`
class ApiConstants {
  ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://be-action-verse-production.up.railway.app/api/v1',
  );

  static String get baseUrl {
    final cleaned = _envBaseUrl
        .trim()
        .replaceAll(RegExp(r'''^["'\s]+|["'\s]+$'''), '');
    return cleaned.isNotEmpty
        ? cleaned
        : 'https://be-action-verse-production.up.railway.app/api/v1';
  }

  static const String _envGoogleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static String get googleClientId => _envGoogleClientId
      .trim()
      .replaceAll(RegExp(r'''^["'\s]+|["'\s]+$'''), '');

  static const Duration requestTimeout = Duration(seconds: 20);
  static const int defaultShippingCost = 25000; // Rp 25.000 (PRD 6.2)

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String googleLogin = '/auth/google';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Admin Panel (Role: ADMIN)
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProducts = '/admin/products';
  static String adminProductDetail(int id) => '/admin/products/$id';
  static const String adminOrders = '/admin/orders';
  static String adminOrderDetail(int id) => '/admin/orders/$id';
  static String adminOrderStatus(int id) => '/admin/orders/$id/status';
  static const String adminCustomers = '/admin/customers';

  // Katalog Publik (Guest Mode)
  static const String categories = '/categories';
  static const String products = '/products';
  static String productDetail(int id) => '/products/$id';

  // Wishlist (Customer)
  static const String wishlists = '/wishlists';
  static String wishlistDelete(int productId) => '/wishlists/$productId';

  // Cart (Customer)
  static const String cart = '/cart';
  static String cartItem(int itemId) => '/cart/$itemId';

  // Profile & Addresses (Customer)
  static const String profile = '/profile';
  static const String profileAvatar = '/profile/avatar';
  static const String fcmToken = '/profile/fcm-token';
  static const String changePassword = '/profile/password';
  static const String addresses = '/addresses';
  static String addressDetail(int id) => '/addresses/$id';

  // Promotions (F-02)
  static const String promotions = '/promotions';
  static const String adminPromotions = '/admin/promotions';
  static String adminPromotionDetail(int id) => '/admin/promotions/$id';
  static String adminPromotionPush(int id) => '/admin/promotions/$id/push';

  // Custom Action Figure Requests (F-03)
  static const String customRequests = '/custom-requests';
  static String customRequestDetail(int id) => '/custom-requests/$id';
  static String customRequestRespond(int id) => '/custom-requests/$id/respond';
  static const String adminCustomRequests = '/admin/custom-requests';
  static String adminCustomRequestDetail(int id) =>
      '/admin/custom-requests/$id';

  // Checkout & Orders (Customer)
  static const String checkout = '/orders/checkout';
  static const String orders = '/orders';
  static String orderDetail(int id) => '/orders/$id';
  static String cancelOrder(int id) => '/orders/$id/cancel';
}
