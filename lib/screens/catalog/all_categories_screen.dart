import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/state_views.dart';
import 'search_result_screen.dart';

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catalog = context.read<CatalogProvider>();
      if (catalog.categories.isEmpty) {
        catalog.loadHomeData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'All Categories'),
              Expanded(
                child: catalog.isHomeLoading
                    ? const LoadingStateView(message: 'Memuat kategori...')
                    : catalog.homeError != null
                        ? ErrorStateView(
                            message: catalog.homeError!,
                            onRetry: () => catalog.loadHomeData(),
                          )
                        : catalog.categories.isEmpty
                            ? EmptyStateView(
                                icon: Icons.category_outlined,
                                title: 'Belum Ada Kategori',
                                subtitle:
                                    'Daftar kategori akan muncul setelah data tersedia dari server.',
                                actionLabel: 'Muat Ulang',
                                onAction: () => catalog.loadHomeData(),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.all(20),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 0.92,
                                ),
                                itemCount: catalog.categories.length,
                                itemBuilder: (context, index) {
                                  final cat = catalog.categories[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => SearchResultScreen(
                                            initialCategorySlug: cat.slug,
                                            initialCategoryName: cat.name,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppTheme.categoryCircleBg,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppTheme.pinkBorder
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (cat.imageUrl != null &&
                                              cat.imageUrl!.isNotEmpty)
                                            Expanded(
                                              child: Image.network(
                                                cat.imageUrl!,
                                                fit: BoxFit.contain,
                                                errorBuilder: (_, _, _) =>
                                                    const Icon(
                                                  Icons.category_outlined,
                                                  size: 34,
                                                  color: AppTheme.pinkAccent,
                                                ),
                                              ),
                                            )
                                          else
                                            const Icon(
                                              Icons.category_outlined,
                                              size: 34,
                                              color: AppTheme.pinkAccent,
                                            ),
                                          const SizedBox(height: 8),
                                          Text(
                                            cat.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.darkText,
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
