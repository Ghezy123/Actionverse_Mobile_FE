import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/state_views.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                'Customers',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: (v) => admin.loadCustomers(search: v),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau email pelanggan...',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: admin.isLoading
                  ? const LoadingStateView(message: 'Memuat data pelanggan...')
                  : admin.errorMessage != null && admin.customers.isEmpty
                      ? ErrorStateView(
                          message: admin.errorMessage!,
                          onRetry: () => admin.loadCustomers(),
                        )
                      : admin.customers.isEmpty
                          ? EmptyStateView(
                              icon: Icons.people_outline_rounded,
                              title: 'Belum Ada Pelanggan',
                              subtitle:
                                  'Data pelanggan terdaftar akan muncul di sini.',
                              actionLabel: 'Muat Ulang',
                              onAction: () => admin.loadCustomers(),
                            )
                          : RefreshIndicator(
                              onRefresh: () => admin.loadCustomers(),
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 24),
                                itemCount: admin.customers.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, idx) {
                                  final c = admin.customers[idx];
                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Row(
                                      children: [
                                        const CircleAvatar(
                                          backgroundColor:
                                              AppTheme.categoryCircleBg,
                                          child: Icon(
                                            Icons.person_outline,
                                            color: AppTheme.pinkAccent,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                c.name,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                c.email,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: AppTheme.mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '${c.totalOrders} orders',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.pinkText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
