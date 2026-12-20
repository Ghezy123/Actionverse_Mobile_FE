import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/custom_request_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/order_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/firebase_messaging_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final notificationProvider = NotificationProvider();
  await notificationProvider.loadNotifications();
  await FirebaseMessagingService.initialize(notificationProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => AdminProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => CatalogProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => WishlistProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => CartProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => OrderProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => CustomRequestProvider(apiClient)),
        ChangeNotifierProvider.value(value: notificationProvider),
      ],
      child: const ActionVerseApp(),
    ),
  );
}

class ActionVerseApp extends StatelessWidget {
  const ActionVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ActionVerse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
