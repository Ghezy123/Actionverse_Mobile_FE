import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final int? orderId;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.orderId,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        orderId: orderId,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'orderId': orderId,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        orderId: (json['orderId'] as num?)?.toInt(),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        isRead: json['isRead'] == true,
      );
}

class NotificationProvider extends ChangeNotifier {
  static const String _storageKey = 'actionverse_mobile_notifications_v1';

  List<AppNotification> _items = [];

  List<AppNotification> get items => _items;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _items = decoded
              .whereType<Map<String, dynamic>>()
              .map(AppNotification.fromJson)
              .toList();
        }
      }
      if (_items.isEmpty) {
        _items = [
          AppNotification(
            id: 'welcome-notif',
            title: 'Selamat datang di ActionVerse!',
            message:
                'Jelajahi katalog action figure 3D printing dan pantau status pesananmu di sini.',
            createdAt: DateTime.now(),
          ),
        ];
        await _persist();
      }
      notifyListeners();
    } catch (_) {
      // Abaikan jika penyimpanan lokal belum siap
    }
  }

  Future<void> addNotification({
    required String title,
    required String message,
    int? orderId,
  }) async {
    final notif = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      orderId: orderId,
      createdAt: DateTime.now(),
      isRead: false,
    );
    _items = [notif, ..._items].take(50).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> markAsRead(String id) async {
    _items = _items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> markAllAsRead() async {
    _items = _items.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items = [];
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}
