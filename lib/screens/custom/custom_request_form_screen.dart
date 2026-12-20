import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_snackbar.dart';
import '../../providers/custom_request_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/gradient_button.dart';

class CustomRequestFormScreen extends StatefulWidget {
  const CustomRequestFormScreen({super.key});

  @override
  State<CustomRequestFormScreen> createState() =>
      _CustomRequestFormScreenState();
}

class _CustomRequestFormScreenState extends State<CustomRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _customScaleCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  static const List<String> _categories = [
    'Mecha',
    'Anime',
    'Heroes',
    'Kaiju',
    'Other',
  ];
  static const List<String> _scales = [
    '10 cm',
    '15 cm',
    '20 cm',
    '30 cm',
    'Custom',
  ];
  static const Map<String, String> _finishOptions = {
    'RAW_PRINT': 'Raw Print (Polos)',
    'PRIMED': 'Primed (Siap Cat)',
    'FULL_COLOR': 'Full Color (Painted)',
  };

  String _selectedCategory = 'Mecha';
  String _selectedScale = '15 cm';
  String _selectedFinish = 'FULL_COLOR';
  final List<MultipartUploadFile> _selectedImages = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _customScaleCtrl.dispose();
    _budgetCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String? _resolveMime(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return null;
  }

  Future<void> _pickImages() async {
    final remaining = 5 - _selectedImages.length;
    if (remaining <= 0) {
      AppSnackBar.info(context, 'Maksimal 5 gambar referensi.');
      return;
    }

    try {
      final pickedList = await ImagePicker().pickMultiImage(
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (pickedList.isEmpty || !mounted) return;

      int skipped = 0;
      for (final xfile in pickedList.take(remaining)) {
        final mime = _resolveMime(xfile.name);
        if (mime == null) {
          skipped++;
          continue;
        }
        final bytes = await xfile.readAsBytes();
        if (bytes.length > 3 * 1024 * 1024) {
          skipped++;
          continue;
        }
        _selectedImages.add(
          MultipartUploadFile(
            fieldName: 'images',
            bytes: bytes,
            filename: xfile.name,
            mimeType: mime,
          ),
        );
      }
      if (!mounted) return;
      setState(() {});
      if (skipped > 0) {
        AppSnackBar.error(
          context,
          '$skipped file dilewati (harus JPG/PNG/WEBP maksimal 3 MB).',
        );
      }
    } on PlatformException {
      if (!mounted) return;
      AppSnackBar.error(
        context,
        'Izin galeri ditolak. Aktifkan izin di pengaturan HP Anda.',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.error(context, 'Gagal memilih gambar: $e');
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final scaleSize = _selectedScale == 'Custom'
        ? _customScaleCtrl.text.trim()
        : _selectedScale;

    final rawBudget = _budgetCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    final budgetEstimate =
        rawBudget.isNotEmpty ? int.tryParse(rawBudget) : null;

    final provider = context.read<CustomRequestProvider>();
    final created = await provider.createRequest(
      title: _titleCtrl.text,
      categoryName: _selectedCategory,
      scaleSize: scaleSize,
      finishType: _selectedFinish,
      budgetEstimate: budgetEstimate,
      description: _descCtrl.text,
      images: _selectedImages,
    );

    if (!mounted) return;
    if (created != null) {
      AppSnackBar.success(
        context,
        'Request ${created.requestNumber} berhasil diajukan!',
      );
      Navigator.of(context).pop(true);
    } else {
      AppSnackBar.error(
        context,
        provider.errorMessage ?? 'Gagal mengirim request custom',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<CustomRequestProvider>().isSubmitting;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.softBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader(title: 'Buat Request Custom'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Judul / Nama Karakter *',
                            hintText: 'Contoh: Mecha RX-78 Pose Battle',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 5) {
                              return 'Judul minimal 5 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Kategori *',
                          ),
                          items: _categories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedCategory = v);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ukuran / Skala *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _scales.map((scale) {
                            final selected = _selectedScale == scale;
                            return ChoiceChip(
                              label: Text(scale),
                              selected: selected,
                              selectedColor: AppTheme.pinkAccent,
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.darkText,
                                fontWeight: FontWeight.w500,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedScale = scale),
                            );
                          }).toList(),
                        ),
                        if (_selectedScale == 'Custom') ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customScaleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Tulis Ukuran Kustom *',
                              hintText: 'Contoh: 25 cm atau Skala 1:8',
                            ),
                            validator: (v) {
                              if (_selectedScale == 'Custom' &&
                                  (v == null || v.trim().length < 2)) {
                                return 'Ukuran kustom wajib diisi';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedFinish,
                          decoration: const InputDecoration(
                            labelText: 'Finishing Material *',
                          ),
                          items: _finishOptions.entries
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedFinish = v);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _budgetCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Perkiraan Budget (Rp, opsional)',
                            hintText: 'Contoh: 750000',
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi Detail Desain *',
                            hintText:
                                'Jelaskan pose, warna dominan, base diorama, atau detail khusus lainnya (min. 15 karakter)...',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 15) {
                              return 'Deskripsi minimal 15 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Gambar Referensi (${_selectedImages.length}/5)',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkText,
                              ),
                            ),
                            TextButton.icon(
                              onPressed:
                                  _selectedImages.length >= 5 || isSubmitting
                                      ? null
                                      : _pickImages,
                              icon: const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 18,
                              ),
                              label: const Text('Tambah Foto'),
                            ),
                          ],
                        ),
                        if (_selectedImages.isNotEmpty)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _selectedImages.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemBuilder: (_, idx) {
                              final img = _selectedImages[idx];
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      img.bytes,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _selectedImages.removeAt(idx),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: AppTheme.borderedCardDecoration(),
                            child: const Text(
                              'Opsional: unggah hingga 5 gambar referensi (JPG/PNG/WEBP, maks. 3 MB/foto).',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.mutedText,
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        GradientButton(
                          label: 'Kirim Request',
                          width: double.infinity,
                          height: 50,
                          isLoading: isSubmitting,
                          onPressed: isSubmitting ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
