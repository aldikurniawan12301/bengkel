import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_horizontal_chip_list.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/produk.dart';
import '../../services/service_interfaces.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.services = false});

  final bool services;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late bool _services = widget.services;
  late Future<List<dynamic>> _future;
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'Semua';
  bool _gridView = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    _future = _services
        ? context.read<JasaService>().listServices()
        : context.read<ProdukService>().listProducts();
  }

  Future<void> _refresh() async {
    final next = _services
        ? context.read<JasaService>().listServices()
        : context.read<ProdukService>().listProducts();
    setState(() => _future = next);
    await next;
  }

  void _switchMode(bool services) {
    if (_services == services) return;
    setState(() {
      _services = services;
      _category = 'Semua';
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<RoleProvider?>()?.role ?? UserRole.admin;
    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BlueHeader(
            title: 'Katalog',
            type: BlueHeaderType.h4,
            onBack: () => Navigator.maybePop(context),
            action: role == UserRole.admin
                ? CircleIconButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      _services ? AppRoutes.serviceForm : AppRoutes.productForm,
                    ).then((_) => setState(_reload)),
                    tooltip: 'Tambah ${_services ? 'jasa' : 'produk'}',
                    icon: AppIcons.addRounded,
                    medium: true,
                    primary: true,
                  )
                : null,
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: AppSpacing.pageInsets,
                    child: LoadingSkeleton(),
                  );
                }
                if (snapshot.hasError) {
                  return ErrorState(
                    message: 'Katalog belum dapat dimuat',
                    onRetry: () => setState(_reload),
                  );
                }
                final raw = snapshot.data ?? const <dynamic>[];
                final queryLower = _query.trim().toLowerCase();
                final items = raw.where((item) {
                  if (item.aktif != true) return false;
                  if (queryLower.isNotEmpty &&
                      !item.nama.toString().toLowerCase().contains(
                        queryLower,
                      )) {
                    return false;
                  }
                  if (_services || _category == 'Semua') return true;
                  return item.kategoriNama == _category;
                }).toList();

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: AppInsets.page(
                      context,
                      top: AppSpacing.contentTopGap,
                      bottom: AppInsets.bottom(context, extra: AppSpacing.xl),
                    ),
                    children: [
                      _SegmentedCatalogControl(
                        services: _services,
                        onChanged: _switchMode,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppSearchBar(
                              controller: _searchController,
                              hintText: _services ? 'Cari jasa' : 'Cari produk',
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                          ),
                          if (!_services) ...[
                            const SizedBox(width: AppSpacing.sm),
                            CircleIconButton(
                              icon: _gridView
                                  ? AppIcons.viewList
                                  : AppIcons.gridView,
                              tooltip: _gridView
                                  ? 'Tampilan daftar'
                                  : 'Tampilan grid foto',
                              onHeader: true,
                              onPressed: () =>
                                  setState(() => _gridView = !_gridView),
                            ),
                          ],
                        ],
                      ),
                      if (!_services) ...[
                        const SizedBox(height: AppSpacing.md),
                        _CategoryFilter(
                          selected: _category,
                          items: [
                            'Semua',
                            ...{
                              for (final item in raw)
                                if (item.aktif == true)
                                  item.kategoriNama as String,
                            },
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      if (items.isEmpty)
                        EmptyState(
                          title: _services
                              ? 'Belum ada jasa'
                              : 'Belum ada produk',
                          message:
                              'Coba kata kunci lain atau tambahkan data baru',
                        )
                      else if (!_services && _gridView)
                        GridView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AppSpacing.md,
                                crossAxisSpacing: AppSpacing.md,
                                mainAxisExtent: 236,
                              ),
                          itemBuilder: (context, index) {
                            final product = items[index] as Produk;
                            return ProductCard(
                              name: product.nama,
                              price: product.harga,
                              fotoUrl: product.fotoUrl,
                              category: product.kategoriNama,
                              stock: product.stok,
                              stockStatus: product.stok == 0
                                  ? AppStatus.stokHabis
                                  : product.stok <= product.stokMinimum
                                  ? AppStatus.stokMenipis
                                  : AppStatus.stokAman,
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.productDetail,
                                arguments: product,
                              ).then((_) => setState(_reload)),
                            );
                          },
                        )
                      else
                        for (final item in items)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: _CatalogRow(
                              name: item.nama,
                              price: item.harga,
                              fotoUrl: _services
                                  ? null
                                  : (item as Produk).fotoUrl,
                              category: _services ? null : item.kategoriNama,
                              service: _services,
                              stock: _services ? null : item.stok,
                              stockStatus: _services
                                  ? AppStatus.stokAman
                                  : item.stok == 0
                                  ? AppStatus.stokHabis
                                  : item.stok <= item.stokMinimum
                                  ? AppStatus.stokMenipis
                                  : AppStatus.stokAman,
                              onTap: () => Navigator.pushNamed(
                                context,
                                _services
                                    ? AppRoutes.serviceForm
                                    : AppRoutes.productDetail,
                                arguments: item,
                              ).then((_) => setState(_reload)),
                            ),
                          ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedCatalogControl extends StatelessWidget {
  const _SegmentedCatalogControl({
    required this.services,
    required this.onChanged,
  });

  final bool services;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.xs),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        for (final entry in [(false, 'Produk'), (true, 'Jasa')])
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(entry.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                height: 40,
                decoration: BoxDecoration(
                  color: services == entry.$1
                      ? AppColors.surface
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: services == entry.$1
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.$2,
                  style: AppText.label.copyWith(
                    color: services == entry.$1
                        ? AppColors.textTitle
                        : AppColors.textMuted,
                    fontWeight: services == entry.$1
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.selected,
    required this.items,
    required this.onChanged,
  });

  final String selected;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => AppHorizontalChipList(
    children: [
      for (final item in items.toSet())
        AppChip(
          label: item,
          selected: item == selected,
          onSelected: (_) => onChanged(item),
        ),
    ],
  );
}

class _CatalogRow extends StatelessWidget {
  const _CatalogRow({
    required this.name,
    required this.price,
    required this.fotoUrl,
    required this.category,
    required this.service,
    required this.stock,
    required this.stockStatus,
    required this.onTap,
  });

  final String name;
  final int price;
  final String? fotoUrl;
  final String? category;
  final bool service;
  final int? stock;
  final AppStatus stockStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      border: Border.all(color: AppColors.border),
      boxShadow: AppColors.cardShadow,
    ),
    clipBehavior: Clip.antiAlias,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ProductImage(
                fotoUrl: fotoUrl,
                category: category,
                service: service,
                size: 52,
                borderRadius: AppSpacing.radiusMd,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.subheading,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service
                          ? 'Jasa'
                          : '${category ?? 'Produk'} · Stok $stock',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySmall,
                    ),
                    if (!service && stockStatus != AppStatus.stokAman) ...[
                      const SizedBox(height: AppSpacing.xs),
                      StatusBadge(status: stockStatus),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(formatRupiah(price), style: AppText.transactionAmount),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                AppIcons.chevronRight,
                size: AppSpacing.iconSmall,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
