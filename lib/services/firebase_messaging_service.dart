import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../providers/notification_provider.dart';

/// Top-level background handler wajib untuk Firebase Cloud Messaging (FCM).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    debugPrint('[FCM Background] ${message.notification?.title}');
  } catch (_) {}
}

/// Service terpusat untuk inisialisasi Firebase Cloud Messaging (FCM).
///
/// Aman dijalankan meskipun `google-services.json` / `firebase_options.dart`
/// belum dikonfigurasi (tidak akan membuat aplikasi crash).
class FirebaseMessagingService {
  FirebaseMessagingService._();

  static String? _fcmToken;
  static String? get fcmToken => _fcmToken;

  static Future<void> initialize(NotificationProvider notificationProvider) async {
    try {
      await Firebase.initializeApp();

      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      }

      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        '[FCM] Authorization status: ${settings.authorizationStatus.name}',
      );

      _fcmToken = await messaging.getToken();
      if (_fcmToken != null) {
        debugPrint('[FCM] Device Token: $_fcmToken');
      }

      // Subscribe ke topic broadcast promo pelanggan (Android/iOS)
      if (!kIsWeb) {
        try {
          await messaging.subscribeToTopic('all_customers');
          debugPrint('[FCM] Subscribed to topic: all_customers');
        } catch (e) {
          debugPrint('[FCM] Gagal subscribe topic all_customers: $e');
        }
      }

      // Dengarkan refresh token agar selalu terbarui di memori
      messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('[FCM] Token refreshed');
      });

      void recordMessage(RemoteMessage message) {
        final type = (message.data['type'] ?? '').toString().toUpperCase();
        String defaultTitle = 'Pembaruan ActionVerse';
        if (type == 'PROMOTION') {
          defaultTitle = 'Promo Terbaru ActionVerse';
        } else if (type == 'CUSTOM_REQUEST') {
          defaultTitle = 'Update Custom Figure';
        } else if (type == 'ORDER') {
          defaultTitle = 'Pembaruan Pesanan ActionVerse';
        }

        final title = message.notification?.title ?? defaultTitle;
        final body = message.notification?.body ??
            message.data['message']?.toString() ??
            'Ada pembaruan baru untuk akun Anda.';
        final orderId = int.tryParse(message.data['orderId']?.toString() ?? '');

        notificationProvider.addNotification(
          title: title,
          message: body,
          orderId: orderId,
        );
      }

      // Terima notifikasi saat aplikasi sedang terbuka (foreground)
      FirebaseMessaging.onMessage.listen(recordMessage);

      // Ketika notifikasi di-tap dari background
      FirebaseMessaging.onMessageOpenedApp.listen(recordMessage);
    } catch (e) {
      debugPrint(
        '[FCM] Firebase belum dikonfigurasi (tambahkan google-services.json / flutterfire configure): $e',
      );
    }
  }
}
