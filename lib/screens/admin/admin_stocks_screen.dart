import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/product_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/product_thumbnail.dart';
import '../../widgets/state_views.dart';

class AdminStocksScreen extends StatefulWidget {
  const AdminStocksScreen({super.key});

  @override
  State<AdminStocksScreen> createState() => _AdminStocksScreenState();
}

class _AdminStocksScreenState extends State<AdminStocksScreen> {
  final _searchCtrl = TextEditingController();

  static const List<Map<String, String>> _filters = [
    {'key': 'all', 'label': 'All Stock'},
    {'key': 'highest', 'label': 'Highest'},
    {'key': 'lowest', 'label': 'Lowest'},
    {'key': 'out_of_stock', 'label': 'Out of Stock'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openProductForm({ProductModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? '${existing.basePrice}' : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.totalStock}' : '',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imgCtrl =
        TextEditingController(text: existing?.primaryImageUrl ?? '');
    bool isFeatured = existing?.isFeatured ?? false;

    final catalogCategories = context.read<CatalogProvider>().categories;
    final categoryOptions = catalogCategories.isNotEmpty
        ? catalogCategories
            .map((c) => {'id': c.id, 'name': c.name})
            .toList()
        : <Map<String, dynamic>>[
            {'id': 1, 'name': 'Mecha'},
            {'id': 2, 'name': 'Anime'},
            {'id': 3, 'name': 'Heroes'},
            {'id': 4, 'name': 'Kaiju'},
          ];
    int selectedCategoryId = existing?.categoryId ??
        (categoryOptions.first['id'] as int);
    if (!categoryOptions.any((c) => c['id'] == selectedCategoryId)) {
      selectedCategoryId = categoryOptions.first['id'] as int;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isMutating = context.watch<AdminProvider>().isMutating;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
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
                      existing == null ? 'Tambah Produk' : 'Edit Produk',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          Validators.requiredField(v, 'Nama produk'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: skuCtrl,
                            decoration: const InputDecoration(
                              labelText: 'SKU',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.requiredField(v, 'SKU'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga (Rp)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                Validators.requiredField(v, 'Harga'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Produk',
                        border: OutlineInputBorder(),
                      ),
                      items: categoryOptions
                          .map(
                            (cat) => DropdownMenuItem<int>(
                              value: cat['id'] as int,
                              child: Text(cat['name'] as String),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedCategoryId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok Varian Standard',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => Validators.requiredField(v, 'Stok'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: imgCtrl,
                      decoration: const InputDecoration(
                        labelText: 'URL Gambar Produk (opsional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi (min. 5 karakter)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final text = (v ?? '').trim();
                        if (text.length < 5) {
                          return 'Deskripsi minimal 5 karakter';
                        }
                        return null;
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Featured Product'),
                      activeThumbColor: const Color(0xFFE11D74),
                      value: isFeatured,
                      onChanged: (v) => setSheetState(() => isFeatured = v),
                    ),
                    const SizedBox(height: 10),
                    GradientButton(
                      label: existing == null ? 'Simpan Produk' : 'Update Produk',
                      width: double.infinity,
                      height: 48,
                      isLoading: isMutating,
                      onPressed: isMutating
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final price =
                                  int.tryParse(priceCtrl.text.trim()) ?? 0;
                              final stock =
                                  int.tryParse(stockCtrl.text.trim()) ?? 0;
                              final payload = <String, dynamic>{
                                'categoryId': selectedCategoryId,
                                'name': nameCtrl.text.trim(),
                                'sku': skuCtrl.text.trim(),
                                'basePrice': price,
                                'description': descCtrl.text.trim(),
                                'isFeatured': isFeatured,
                                if (imgCtrl.text.trim().isNotEmpty)
                                  'imageUrls': [imgCtrl.text.trim()],
                                'variants': [
                                  {
                                    'name': 'Standard',
                                    'price': price,
                                    'stock': stock,
                                  },
                                ],
                              };
                              final admin = context.read<AdminProvider>();
                              final ok = await admin.saveProduct(
                                payload,
                                editId: existing?.id,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Produk berhasil disimpan'
                                        : (admin.errorMessage ??
                                            'Gagal menyimpan produk'),
                                  ),
                                ),
                              );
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
    final admin = context.watch<AdminProvider>();

    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stocks',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText,
                    ),
                  ),
                  GradientButton(
                    label: '+ Tambah',
                    width: 105,
                    height: 38,
                    fontSize: 13.5,
                    borderRadius: 18,
                    onPressed: () => _openProductForm(),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: (v) => admin.loadProducts(search: v),
                decoration: InputDecoration(
                  hintText: 'Cari nama / SKU produk...',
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
            const SizedBox(height: 10),

            // Filter tabs
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final f = _filters[idx];
                  final active = admin.stockFilter == f['key'];
                  return ChoiceChip(
                    label: Text(f['label']!),
                    selected: active,
                    selectedColor: const Color(0xFFE11D74),
                    labelStyle: TextStyle(
                      color: active ? Colors.white : AppTheme.darkText,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) =>
                        admin.loadProducts(stockFilter: f['key']),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: admin.isLoading
                  ? const LoadingStateView(message: 'Memuat stok produk...')
                  : admin.errorMessage != null && admin.products.isEmpty
                      ? ErrorStateView(
                          message: admin.errorMessage!,
                          onRetry: () => admin.loadProducts(),
                        )
                      : admin.products.isEmpty
                          ? EmptyStateView(
                              icon: Icons.inventory_2_outlined,
                              title: 'Belum Ada Produk',
                              subtitle:
                                  'Tambahkan action figure baru untuk mulai mengelola stok.',
                              actionLabel: '+ Tambah Produk',
                              onAction: () => _openProductForm(),
                            )
                          : RefreshIndicator(
                              onRefresh: () => admin.loadProducts(),
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 24),
                                itemCount: admin.products.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, idx) {
                                  final p = admin.products[idx];
                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration:
                                        AppTheme.borderedCardDecoration(),
                                    child: Row(
                                      children: [
                                        ProductThumbnail(
                                          imageUrl: p.primaryImageUrl,
                                          width: 64,
                                          height: 74,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                'SKU: ${p.sku} • Stok: ${p.totalStock}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AppTheme.mutedText,
                                                ),
                                              ),
                                              Text(
                                                Formatters.rupiah(p.basePrice),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.pinkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'edit') {
                                              _openProductForm(existing: p);
                                            } else if (action == 'delete') {
                                              admin.deleteProduct(p.id);
                                            }
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit'),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Hapus'),
                                            ),
                                          ],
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
