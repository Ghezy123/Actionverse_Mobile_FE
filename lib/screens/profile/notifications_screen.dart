import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/state_views.dart';
import 'order_history_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all'; // 'all' | 'unread'

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final visible = _filter == 'unread'
        ? provider.items.where((n) => !n.isRead).toList()
        : provider.items;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Notifications'),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _FilterPill(
                          label: 'All',
                          active: _filter == 'all',
                          onTap: () => setState(() => _filter = 'all'),
                        ),
                        const SizedBox(width: 8),
                        _FilterPill(
                          label: provider.unreadCount > 0
                              ? 'Unread (${provider.unreadCount})'
                              : 'Unread',
                          active: _filter == 'unread',
                          onTap: () => setState(() => _filter = 'unread'),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: provider.unreadCount == 0
                          ? null
                          : () {
                              provider.markAllAsRead();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Semua notifikasi ditandai sudah dibaca'),
                                ),
                              );
                            },
                      child: const Text(
                        'Mark all read',
                        style: TextStyle(
                          color: AppTheme.pinkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? EmptyStateView(
                        icon: Icons.notifications_none_rounded,
                        title: _filter == 'unread'
                            ? 'Tidak ada notifikasi belum dibaca'
                            : 'Belum ada notifikasi',
                        subtitle:
                            'Pembaruan status pesanan dan checkout Anda akan muncul di sini.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (ctx, index) {
                          final notif = visible[index];
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              if (!notif.isRead) {
                                provider.markAsRead(notif.id);
                              }
                              if (notif.orderId != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const OrderHistoryScreen(),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: notif.isRead
                                      ? AppTheme.pinkAccent.withValues(alpha: 0.25)
                                      : AppTheme.pinkAccent,
                                  width: notif.isRead ? 1 : 1.5,
                                ),
                                boxShadow: AppTheme.softShadow,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppTheme.pinkAccent
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: AppTheme.pinkAccent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                notif.title,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.darkText,
                                                ),
                                              ),
                                            ),
                                            if (!notif.isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: AppTheme.pinkAccent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          notif.message,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.black
                                                .withValues(alpha: 0.6),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          Formatters.dateTime(notif.createdAt),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.black
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: active ? AppTheme.primaryGradient : null,
          color: active ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: active
              ? null
              : Border.all(color: AppTheme.pinkAccent.withValues(alpha: 0.35)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppTheme.pinkText,
          ),
        ),
      ),
    );
  }
}
