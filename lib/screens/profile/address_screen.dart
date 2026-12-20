import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/validators.dart';
import '../../models/address_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isLoggedIn) {
        context.read<OrderProvider>().loadAddresses();
      }
    });
  }

  Future<void> _openAddressForm({AddressModel? existing}) async {
    final loggedIn = await LoginScreen.requireLogin(context);
    if (!loggedIn || !mounted) return;
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: existing?.label ?? 'Rumah');
    final recipientCtrl =
        TextEditingController(text: existing?.recipientName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final addressCtrl =
        TextEditingController(text: existing?.fullAddress ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final postalCtrl = TextEditingController(text: existing?.postalCode ?? '');
    bool isDefault = existing?.isDefault ?? false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isSubmitting = context.watch<OrderProvider>().isSubmitting;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              20,
              22,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null
                          ? 'Tambah Alamat Baru'
                          : 'Edit Alamat Pengiriman',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Label Alamat (Contoh: Rumah, Kantor)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          Validators.requiredField(v, 'Label alamat'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: recipientCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Penerima',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          Validators.requiredField(v, 'Nama penerima'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon Penerima',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => Validators.phone(v),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: addressCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Lengkap',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          Validators.requiredField(v, 'Alamat lengkap'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: cityCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Kota / Kab',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.requiredField(v, 'Kota'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: postalCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Kode Pos',
                              border: OutlineInputBorder(),
                            ),
                            validator: Validators.postalCode,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Jadikan alamat utama'),
                      activeThumbColor: AppTheme.pinkAccent,
                      value: isDefault,
                      onChanged: (v) => setSheetState(() => isDefault = v),
                    ),
                    const SizedBox(height: 12),
                    GradientButton(
                      label: 'Simpan Alamat',
                      width: double.infinity,
                      height: 48,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final orderProvider =
                                  context.read<OrderProvider>();
                              final model = AddressModel(
                                id: existing?.id ?? 0,
                                label: labelCtrl.text,
                                recipientName: recipientCtrl.text,
                                phone: phoneCtrl.text,
                                fullAddress: addressCtrl.text,
                                city: cityCtrl.text,
                                postalCode: postalCtrl.text,
                                isDefault: isDefault,
                              );
                              final ok = await orderProvider.saveAddress(
                                model,
                                editId: existing?.id,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              if (ok) {
                                AppSnackBar.success(
                                  context,
                                  'Alamat berhasil disimpan',
                                );
                              } else {
                                AppSnackBar.error(
                                  context,
                                  orderProvider.errorMessage ??
                                      'Gagal menyimpan alamat',
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Alamat Pengiriman'),
              Expanded(
                child: !isLoggedIn
                    ? EmptyStateView(
                        icon: Icons.location_on_outlined,
                        title: 'Masuk untuk Kelola Alamat',
                        subtitle:
                            'Login terlebih dahulu untuk menyimpan dan memilih alamat pengiriman.',
                        actionLabel: 'Login Sekarang',
                        onAction: () async {
                          final ok = await LoginScreen.requireLogin(context);
                          if (ok && context.mounted) {
                            context.read<OrderProvider>().loadAddresses();
                          }
                        },
                      )
                    : orderProvider.isAddressesLoading
                    ? const LoadingStateView(message: 'Memuat daftar alamat...')
                    : orderProvider.errorMessage != null &&
                            orderProvider.addresses.isEmpty
                        ? ErrorStateView(
                            message: orderProvider.errorMessage!,
                            onRetry: () => orderProvider.loadAddresses(),
                          )
                        : orderProvider.addresses.isEmpty
                            ? EmptyStateView(
                                icon: Icons.location_off_outlined,
                                title: 'Belum Ada Alamat',
                                subtitle:
                                    'Tambahkan alamat pengiriman agar checkout lebih cepat.',
                                actionLabel: 'Tambah Alamat',
                                onAction: () => _openAddressForm(),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(18, 10, 18, 24),
                                itemCount: orderProvider.addresses.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final addr = orderProvider.addresses[index];
                                  return Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              color: AppTheme.gradientEnd,
                                              size: 26,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${addr.label} • ${addr.recipientName}',
                                                style: const TextStyle(
                                                  fontSize: 16.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            if (addr.isDefault)
                                              const Icon(
                                                Icons.check_circle_outline,
                                                color: AppTheme.pinkAccent,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 34),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                addr.phone,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  color: AppTheme.mutedText,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                addr.formattedSummary,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppTheme.darkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            TextButton(
                                              onPressed: () => orderProvider
                                                  .deleteAddress(addr.id),
                                              child: const Text(
                                                'Hapus',
                                                style: TextStyle(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GradientButton(
                                              label: 'Edit',
                                              width: 68,
                                              height: 34,
                                              fontSize: 13,
                                              borderRadius: 16,
                                              onPressed: () => _openAddressForm(
                                                existing: addr,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: GradientButton(
                  label: '+ Tambah Alamat Baru',
                  width: double.infinity,
                  height: 48,
                  fontSize: 16,
                  onPressed: () => _openAddressForm(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
