import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dropdown.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/product_image.dart';
import '../../data/models/kategori.dart';
import '../../data/models/produk.dart';
import '../../services/service_interfaces.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.picker});

  final Produk? product;
  final ImagePicker? picker;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.product?.nama,
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.product?.harga.toString(),
  );
  late final TextEditingController _stock = TextEditingController(
    text: widget.product?.stok.toString(),
  );
  late final TextEditingController _minStock = TextEditingController(
    text: (widget.product?.stokMinimum ?? 2).toString(),
  );
  late final ImagePicker _picker = widget.picker ?? ImagePicker();

  Kategori? _category;
  bool _loading = false;
  bool _active = true;
  String? _pendingPhotoPath;
  bool _removePhoto = false;
  Future<List<Kategori>>? _categories;

  String? get _displayedPhoto {
    if (_pendingPhotoPath != null) return _pendingPhotoPath;
    if (_removePhoto) return null;
    return widget.product?.fotoUrl;
  }

  @override
  void initState() {
    super.initState();
    _active = widget.product?.aktif ?? true;
    _categories = context.read<KategoriService>().listCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _minStock.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _pendingPhotoPath = picked.path;
        _removePhoto = false;
      });
    } catch (_) {
      if (mounted) {
        _message('Foto tidak dapat diambil dari perangkat ini');
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.lg,
            AppSpacing.pageMargin,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Foto Produk', style: AppText.heading),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.photoLibrary),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.photoCamera),
                title: const Text('Ambil Foto dengan Kamera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              if (_displayedPhoto != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.delete, color: AppColors.danger),
                  title: Text(
                    'Hapus Foto',
                    style: AppText.body.copyWith(color: AppColors.danger),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _pendingPhotoPath = null;
                      _removePhoto = true;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final price = int.tryParse(_price.text.trim());
    final stock = int.tryParse(_stock.text.trim());
    final minStock = int.tryParse(_minStock.text.trim());
    if (_name.text.trim().isEmpty) return _message('Kolom ini wajib diisi.');
    if (price == null || price < 0) {
      return _message('Harga tidak boleh negatif.');
    }
    if (stock == null || stock < 0) {
      return _message('Stok tidak boleh negatif.');
    }
    if (minStock == null || minStock < 0) {
      return _message('Stok minimum tidak boleh negatif.');
    }
    if (_category == null && widget.product == null) {
      return _message('Kolom ini wajib diisi.');
    }
    setState(() => _loading = true);
    try {
      final current = widget.product;
      final item = Produk(
        id: current?.id ?? DateTime.now().millisecondsSinceEpoch % 1000000,
        nama: _name.text.trim(),
        kategoriId: _category?.id ?? current!.kategoriId,
        kategoriNama: _category?.nama ?? current!.kategoriNama,
        harga: price,
        stok: stock,
        stokMinimum: minStock,
        aktif: _active,
        fotoUrl: _removePhoto ? null : current?.fotoUrl,
      );
      final service = context.read<ProdukService>();
      var saved = current == null
          ? await service.addProduct(item)
          : await service.updateProduct(item);
      if (_pendingPhotoPath != null) {
        saved = await service.uploadProductPhoto(saved.id, _pendingPhotoPath!);
      } else if (_removePhoto && current?.fotoUrl != null) {
        saved = await service.deleteProductPhoto(saved.id);
      }
      if (mounted) Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) _message(error.toString().replaceFirst('Bad state: ', ''));
    }
    if (mounted) setState(() => _loading = false);
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _deactivate() async {
    if (widget.product == null) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text(
          'Nonaktifkan item ini? Item tidak akan muncul di pilihan baru.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Nonaktifkan',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await context.read<ProdukService>().deactivateProduct(widget.product!.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _message(e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        BlueHeader(
          title: widget.product == null ? 'Tambah Produk' : 'Ubah Produk',
          type: BlueHeaderType.h2,
          onBack: () => Navigator.maybePop(context),
        ),
        Expanded(
          child: FutureBuilder<List<Kategori>>(
            future: _categories,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.pageMargin),
                  child: LoadingSkeleton(),
                );
              }
              if (snap.hasError) {
                return ErrorState(
                  message: 'Kategori belum dapat dimuat',
                  onRetry: () => setState(
                    () => _categories = context
                        .read<KategoriService>()
                        .listCategories(),
                  ),
                );
              }
              final categories = snap.data ?? const <Kategori>[];
              final selectedCategory =
                  _category ??
                  (widget.product == null
                      ? null
                      : categories
                            .where((x) => x.id == widget.product!.kategoriId)
                            .firstOrNull);
              return ListView(
                padding: AppInsets.page(
                  context,
                  top: AppSpacing.contentTopGap,
                  bottom: AppInsets.bottom(context, extra: AppSpacing.xl),
                ),
                children: [
                  _PhotoPickerCard(
                    fotoUrl: _displayedPhoto,
                    category:
                        selectedCategory?.nama ?? widget.product?.kategoriNama,
                    onPickGallery: () => _pickPhoto(ImageSource.gallery),
                    onPickCamera: () => _pickPhoto(ImageSource.camera),
                    onTapPreview: _showPhotoOptions,
                    onRemove: _displayedPhoto == null
                        ? null
                        : () => setState(() {
                            _pendingPhotoPath = null;
                            _removePhoto = true;
                          }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppColors.cardShadow,
                    ),
                    padding: AppSpacing.cardInsets,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nama Produk',
                            hintText: 'Contoh: Busi NGK Standar',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppDropdown<Kategori>(
                          value: selectedCategory,
                          label: 'Kategori',
                          hint: 'Pilih kategori',
                          items: [
                            for (final item in categories.where((x) => x.aktif))
                              DropdownMenuItem(
                                value: item,
                                child: Text(item.nama),
                              ),
                          ],
                          onChanged: (v) => setState(() => _category = v),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextField(
                          controller: _price,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Harga',
                            prefixText: 'Rp ',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _stock,
                                enabled: widget.product == null,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: 'Stok',
                                  helperText: widget.product == null
                                      ? null
                                      : 'Ubah lewat detail produk',
                                  helperMaxLines: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: TextField(
                                controller: _minStock,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Stok Minimum',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Status aktif', style: AppText.body),
                            ),
                            AppSwitch(
                              value: _active,
                              onChanged: (value) =>
                                  setState(() => _active = value),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton.primary(
                    label: 'Simpan',
                    loading: _loading,
                    onPressed: _loading ? null : _save,
                  ),
                  if (widget.product != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: _deactivate,
                      child: const Text(
                        'Nonaktifkan produk',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _PhotoPickerCard extends StatelessWidget {
  const _PhotoPickerCard({
    required this.fotoUrl,
    required this.category,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onTapPreview,
    this.onRemove,
  });

  final String? fotoUrl;
  final String? category;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final VoidCallback onTapPreview;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = fotoUrl != null && fotoUrl!.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      padding: AppSpacing.cardInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Foto Produk', style: AppText.subheading),
              ),
              if (onRemove != null)
                TextButton.icon(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                  ),
                  icon: const Icon(AppIcons.delete, size: 16),
                  label: const Text('Hapus'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: onTapPreview,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: SizedBox(
                height: 176,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(
                      fotoUrl: fotoUrl,
                      category: category,
                      width: double.infinity,
                      height: 176,
                      borderRadius: AppSpacing.radiusMd,
                    ),
                    if (!hasPhoto)
                      Positioned(
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: Text(
                          'Format JPG, PNG, atau WebP (maks. 5 MB)',
                          textAlign: TextAlign.center,
                          style: AppText.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickGallery,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size(0, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(AppIcons.photoLibrary, size: 18),
                  label: Text(hasPhoto ? 'Ganti Foto' : 'Pilih Foto'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickCamera,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textTitle,
                    side: const BorderSide(color: AppColors.borderStrong),
                    minimumSize: const Size(0, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  icon: const Icon(AppIcons.photoCamera, size: 18),
                  label: const Text('Kamera'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
