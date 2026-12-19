import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_page_header.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'Bagaimana cara memesan action figure di ActionVerse?',
      'a': 'Pilih figur favorit Anda, tentukan varian edisi (Standard/Deluxe), lalu tekan Add to Cart dan lanjutkan ke Checkout.',
    },
    {
      'q': 'Berapa ongkos kirim untuk setiap pemesanan?',
      'a': 'Ongkos kirim simulasi ditetapkan flat sebesar Rp 25.000 per transaksi ke seluruh Indonesia.',
    },
    {
      'q': 'Apakah pesanan bisa dibatalkan?',
      'a': 'Pesanan dengan status PENDING dapat dibatalkan melalui halaman Order History. Stok produk akan otomatis dikembalikan.',
    },
    {
      'q': 'Bagaimana cara menghubungi tim dukungan?',
      'a': 'Anda dapat menghubungi kami melalui email support@actionverse.id pada jam operasional Senin–Jumat.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Help & Support'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Pertanyaan Umum (FAQ)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._faqs.map(
                      (faq) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: ExpansionTile(
                          title: Text(
                            faq['q']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            Text(
                              faq['a']!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.mutedText,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: AppTheme.borderedCardDecoration(),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kontak Dukungan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text('Email: support@actionverse.id'),
                          SizedBox(height: 4),
                          Text('Jam Operasional: Senin – Jumat, 09:00 – 17:00 WIB'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
