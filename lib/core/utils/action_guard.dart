import 'dart:math';

/// Guard untuk mencegah double-submit / spam-click pada aksi krusial
/// seperti Login, Register, Add to Cart, Checkout, dan Cancel Order.
class ActionGuard {
  final Set<String> _inFlightKeys = <String>{};
  static final Random _random = Random.secure();

  bool isLocked(String key) => _inFlightKeys.contains(key);

  /// Menjalankan [action] hanya jika [key] tidak sedang berjalan.
  /// Mengembalikan `null` jika aksi sedang terkunci (spam click diabaikan).
  Future<T?> runLocked<T>(String key, Future<T> Function() action) async {
    if (_inFlightKeys.contains(key)) return null;
    _inFlightKeys.add(key);
    try {
      return await action();
    } finally {
      _inFlightKeys.remove(key);
    }
  }

  /// Membuat Idempotency-Key unik per transaksi (dikirim di header `Idempotency-Key`)
  /// agar Back-End dapat menolak request duplikat akibat retry jaringan / spam.
  static String generateIdempotencyKey() {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final randPart = List.generate(
      12,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return 'av-$timestamp-$randPart';
  }
}
