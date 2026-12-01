import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_card.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/mutasi_stok.dart';
import '../../data/models/produk.dart';
import '../../services/service_interfaces.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Produk product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Produk _product = widget.product;
  late Future<List<MutasiStok>> _future;
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _stockIn = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _reload() =>
      _future = context.read<ProdukService>().listStockMovements(_product.id);

  Future<void> _editProduct() async {
    final updated = await Navigator.pushNamed(
      context,
      AppRoutes.productForm,
      arguments: _product,
    );
    if (!mounted) return;
    if (updated is Produk) {
      setState(() => _product = updated);
    }
  }

  Future<void> _adjust() async {
    final amount = int.tryParse(_amount.text);
    if (amount == null || amount <= 0 || _reason.text.trim().isEmpty) {
      _msg('Kolom ini wajib diisi.');
      return;
    }
    try {
      _product = await context.read<ProdukService>().adjustStock(
        _product.id,
        jumlah: _stockIn ? amount : -amount,
        alasan: _reason.text.trim(),
      );
      _amount.clear();
      _reason.clear();
      setState(_reload);
    } catch (e) {
      _msg(e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  void _msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        (context.read<RoleProvider?>()?.role ?? UserRole.admin) ==
        UserRole.admin;
    final stockStatus = _product.stok == 0
        ? AppStatus.stokHabis
        : _product.stok <= _product.stokMinimum
        ? AppStatus.stokMenipis
        : AppStatus.stokAman;
    final hasPhoto =
        _product.fotoUrl != null && _product.fotoUrl!.trim().isNotEmpty;

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BlueHeader(
            title: 'Detail Produk',
            type: BlueHeaderType.h3,
            onBack: () => Navigator.maybePop(context, _product),
            action: isAdmin
                ? CircleIconButton(
                    icon: AppIcons.edit,
                    tooltip: 'Ubah produk',
                    onHeader: true,
                    medium: true,
                    onPressed: _editProduct,
                  )
                : null,
          ),
          Expanded(
            child: ListView(
              padding: AppInsets.page(
                context,
                top: AppSpacing.contentTopGap,
                bottom: AppInsets.bottom(context, extra: AppSpacing.xl),
              ),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ProductImage(
                              fotoUrl: _product.fotoUrl,
                              category: _product.kategoriNama,
                              borderRadius: 0,
                              showBorder: false,
                              expandOnTap: hasPhoto,
                            ),
                            if (!hasPhoto && isAdmin)
                              Positioned(
                                right: AppSpacing.md,
                                bottom: AppSpacing.md,
                                child: OutlinedButton.icon(
                                  onPressed: _editProduct,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surface,
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(
                                      color: AppColors.borderStrong,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusFull,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    AppIcons.photoCamera,
                                    size: 16,
                                  ),
                                  label: const Text('Tambah Foto'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: AppSpacing.cardInsets,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_product.nama, style: AppText.title),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              formatRupiah(_product.harga),
                              style: AppText.metric.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge(status: stockStatus),
                                Text(
                                  'Stok ${_product.stok} (min ${_product.stokMinimum})',
                                  style: AppText.body,
                                ),
                                Text(
                                  '· ${_product.kategoriNama}',
                                  style: AppText.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ListCard(
                  title: 'Sesuaikan stok',
                  footer: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Masuk')),
                          ButtonSegment(
                            value: false,
                            label: Text('Rusak/keluar'),
                          ),
                        ],
                        selected: {_stockIn},
                        showSelectedIcon: false,
                        onSelectionChanged: (values) =>
                            setState(() => _stockIn = values.first),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Jumlah',
                        style: AppText.label.copyWith(
                          color: AppColors.textBody,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _amount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Masukkan jumlah',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Alasan',
                        style: AppText.label.copyWith(
                          color: AppColors.textBody,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _reason,
                        decoration: const InputDecoration(
                          hintText: 'Alasan penyesuaian',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton.primary(
                        label: 'Simpan penyesuaian',
                        onPressed: _adjust,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Riwayat Mutasi', style: AppText.heading),
                const SizedBox(height: AppSpacing.sm),
                FutureBuilder<List<MutasiStok>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const LoadingSkeleton();
                    }
                    if (snap.hasError) {
                      return ErrorState(
                        message: 'Mutasi belum dapat dimuat',
                        onRetry: () => setState(_reload),
                      );
                    }
                    final list = snap.data ?? const <MutasiStok>[];
                    if (list.isEmpty) {
                      return const ListCard(
                        title: 'Belum ada mutasi stok',
                        leading: Icon(
                          AppIcons.info,
                          color: AppColors.textMuted,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final item in list)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: ListCard(
                              title:
                                  '${item.jumlah > 0 ? '+' : ''}${item.jumlah} stok',
                              subtitle:
                                  '${item.alasan} · ${formatTanggalIndonesia(item.waktu)}',
                              trailing: Text(
                                item.dibuatOleh,
                                style: AppText.bodySmall,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
