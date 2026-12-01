import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/navigation/home_menu_config.dart';
import '../../core/pos/draft_cart_controller.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_horizontal_chip_list.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/qty_stepper.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/jasa.dart';
import '../../data/models/produk.dart';
import '../../data/models/transaksi.dart';
import '../../services/service_interfaces.dart';

class CashierEntry {
  const CashierEntry({this.clear = false, this.items});

  final bool clear;
  final List<ItemTransaksiRequest>? items;
}

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key, this.entry});

  final CashierEntry? entry;

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  late Future<_CashierData> _future;
  late final TextEditingController _customer;
  late final TextEditingController _plate;
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'Semua';
  bool _products = true;
  bool _gridView = false;

  @override
  void initState() {
    super.initState();
    final cart = context.read<DraftCartController?>();
    if (widget.entry?.clear == true) cart?.clear();
    if (widget.entry?.items != null) cart?.replace(widget.entry!.items!);
    _customer = TextEditingController(text: cart?.customerName ?? '');
    _plate = TextEditingController(text: cart?.plateNumber ?? '');
    _future = _load();
  }

  Future<_CashierData> _load() async {
    final productService = context.read<ProdukService>();
    final serviceService = context.read<JasaService>();
    final products = await productService.listProducts();
    final services = await serviceService.listServices();
    return _CashierData(products: products, services: services);
  }

  @override
  void dispose() {
    _customer.dispose();
    _plate.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    await next;
  }

  void _syncCustomer() => context.read<DraftCartController?>()?.setCustomer(
    name: _customer.text,
    plate: _plate.text,
  );

  Future<void> _editCustomer() async {
    final saved = await showModalBottomSheet<_CustomerData>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (_) => _CustomerSheet(
        initialName: _customer.text,
        initialPlate: _plate.text,
      ),
    );
    if (saved == null || !mounted) {
      return;
    }
    _customer.text = saved.name;
    _plate.text = saved.plate;
    _syncCustomer();
    setState(() {});
  }

  void _openDraft() {
    final cart = context.read<DraftCartController>();
    if (cart.isEmpty) return;
    Navigator.pushNamed(context, AppRoutes.draft, arguments: cart.requests);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<RoleProvider?>()?.role ?? UserRole.mechanic;
    final nav = HomeMenuConfig.bottomNavigationFor(role);
    final cart = context.watch<DraftCartController>();
    return AppScaffold(
      body: Stack(
        children: [
          Column(
            children: [
              BlueHeader(
                title: 'Kasir',
                type: BlueHeaderType.h4,
                action: CircleIconButton(
                  icon: role == UserRole.admin
                      ? AppIcons.inventory
                      : AppIcons.description,
                  tooltip: role == UserRole.admin
                      ? 'Kelola katalog'
                      : 'Draft Saya',
                  medium: true,
                  onHeader: true,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    role == UserRole.admin
                        ? AppRoutes.productCatalog
                        : AppRoutes.transactions,
                  ).then((_) => _refresh()),
                ),
              ),
              Expanded(
                child: FutureBuilder<_CashierData>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: AppSpacing.pageInsets,
                        child: LoadingSkeleton(),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: AppSpacing.pageInsets,
                          child: AppButton.secondary(
                            label: 'Coba lagi',
                            onPressed: _refresh,
                          ),
                        ),
                      );
                    }
                    final data = snapshot.data ?? const _CashierData();
                    final queryLower = _query.trim().toLowerCase();
                    final List<dynamic> visible = _products
                        ? <dynamic>[
                            ...data.products.where(
                              (item) =>
                                  item.aktif &&
                                  (_category == 'Semua' ||
                                      item.kategoriNama == _category) &&
                                  (queryLower.isEmpty ||
                                      item.nama.toLowerCase().contains(
                                        queryLower,
                                      )),
                            ),
                          ]
                        : <dynamic>[
                            ...data.services.where(
                              (item) =>
                                  item.aktif &&
                                  (queryLower.isEmpty ||
                                      item.nama.toLowerCase().contains(
                                        queryLower,
                                      )),
                            ),
                          ];
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        padding: AppInsets.page(
                          context,
                          top: AppSpacing.contentTopGap,
                          bottom:
                              AppSpacing.bottomBarClearance +
                              MediaQuery.paddingOf(context).bottom +
                              (cart.isEmpty ? AppSpacing.md : 76),
                        ),
                        children: [
                          _CustomerCard(
                            name: _customer.text,
                            plate: _plate.text,
                            onTap: _editCustomer,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SegmentedCashier(
                            products: _products,
                            onChanged: (value) => setState(() {
                              _products = value;
                              _category = 'Semua';
                            }),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: AppSearchBar(
                                  controller: _searchController,
                                  hintText: _products
                                      ? 'Cari produk'
                                      : 'Cari jasa',
                                  onChanged: (value) =>
                                      setState(() => _query = value),
                                ),
                              ),
                              if (_products) ...[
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
                          if (_products) ...[
                            const SizedBox(height: AppSpacing.md),
                            AppHorizontalChipList(
                              children: [
                                for (final category in {
                                  'Semua',
                                  ...data.products
                                      .where((item) => item.aktif)
                                      .map((item) => item.kategoriNama),
                                })
                                  AppChip(
                                    label: category,
                                    selected: category == _category,
                                    onSelected: (_) =>
                                        setState(() => _category = category),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          if (visible.isEmpty)
                            const EmptyState(
                              title: 'Belum ada item',
                              message: 'Coba kata kunci atau kategori lain',
                            )
                          else if (_products && _gridView)
                            GridView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: visible.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: AppSpacing.md,
                                    crossAxisSpacing: AppSpacing.md,
                                    mainAxisExtent: 252,
                                  ),
                              itemBuilder: (context, index) {
                                final product = visible[index] as Produk;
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
                                  quantity: cart.quantity('produk', product.id),
                                  minimumQuantity: 0,
                                  onAdd: () => cart.add(
                                    'produk',
                                    product.id,
                                    price: product.harga,
                                    limit: product.stok,
                                  ),
                                  onQuantityChanged: (value) => cart
                                      .setQuantity('produk', product.id, value),
                                );
                              },
                            )
                          else if (_products)
                            for (final product in visible.cast<Produk>())
                              _CashierItemRow(
                                name: product.nama,
                                fotoUrl: product.fotoUrl,
                                category: product.kategoriNama,
                                description: 'Stok ${product.stok}',
                                price: product.harga,
                                quantity: cart.quantity('produk', product.id),
                                stock: product.stok,
                                disabled: product.stok == 0,
                                onAdd: () => cart.add(
                                  'produk',
                                  product.id,
                                  price: product.harga,
                                  limit: product.stok,
                                ),
                                onQuantityChanged: (value) => cart.setQuantity(
                                  'produk',
                                  product.id,
                                  value,
                                ),
                              )
                          else
                            for (final service in visible.cast<Jasa>())
                              _CashierItemRow(
                                name: service.nama,
                                fotoUrl: null,
                                category: null,
                                description: 'Jasa',
                                price: service.harga,
                                quantity: cart.quantity('jasa', service.id),
                                onAdd: () => cart.add(
                                  'jasa',
                                  service.id,
                                  price: service.harga,
                                ),
                                onQuantityChanged: (value) =>
                                    cart.setQuantity('jasa', service.id, value),
                              ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (!cart.isEmpty)
            Positioned(
              left: AppSpacing.pageMargin,
              right: AppSpacing.pageMargin,
              bottom:
                  AppSpacing.navContentHeight +
                  MediaQuery.paddingOf(context).bottom +
                  AppSpacing.sm,
              child: _CartBar(cart: cart, onTap: _openDraft),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FloatingNavBar(
              items: [for (final item in nav) item.label],
              selectedIndex: nav.indexWhere(
                (item) => item.route == AppRoutes.cashier,
              ),
              onSelected: (index) {
                final route = nav[index].route;
                if (route != AppRoutes.cashier) {
                  Navigator.pushReplacementNamed(context, route);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CashierData {
  const _CashierData({this.products = const [], this.services = const []});
  final List<Produk> products;
  final List<Jasa> services;
}

class _CustomerData {
  const _CustomerData({required this.name, required this.plate});

  final String name;
  final String plate;
}

class _CustomerSheet extends StatefulWidget {
  const _CustomerSheet({required this.initialName, required this.initialPlate});

  final String initialName;
  final String initialPlate;

  @override
  State<_CustomerSheet> createState() => _CustomerSheetState();
}

class _CustomerSheetState extends State<_CustomerSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  late final TextEditingController _plate = TextEditingController(
    text: widget.initialPlate,
  );
  String? _validationMessage;

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final plate = _plate.text.trim();
    if (name.isEmpty || plate.isEmpty) {
      setState(() {
        _validationMessage = 'Nama pelanggan dan plat nomor wajib diisi';
      });
      return;
    }
    Navigator.pop(context, _CustomerData(name: name, plate: plate));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      AppSpacing.lg,
      AppSpacing.pageMargin,
      AppInsets.bottom(context, extra: AppSpacing.lg),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Data pelanggan', style: AppText.heading),
        const SizedBox(height: AppSpacing.lg),
        const Text('Nama pelanggan', style: AppText.label),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(hintText: 'Contoh: Pak Agus'),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Plat nomor', style: AppText.label),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _plate,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(hintText: 'Contoh: B 1234 ABC'),
        ),
        if (_validationMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _validationMessage!,
            style: AppText.bodySmall.copyWith(color: AppColors.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton.primary(label: 'Simpan', onPressed: _save),
      ],
    ),
  );
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.name,
    required this.plate,
    required this.onTap,
  });

  final String name;
  final String plate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = name.trim().isEmpty ? 'Pelanggan Umum' : name.trim();
    final detail = plate.trim().isEmpty ? null : plate.trim();
    return Container(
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
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: const Icon(
                    AppIcons.person,
                    size: AppSpacing.iconSmall,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.subheading.copyWith(
                          color: name.trim().isEmpty
                              ? AppColors.textMuted
                              : AppColors.textTitle,
                        ),
                      ),
                      Text(
                        detail ?? 'Ketuk untuk isi nama & plat nomor',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  AppIcons.edit,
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
}

class _SegmentedCashier extends StatelessWidget {
  const _SegmentedCashier({required this.products, required this.onChanged});
  final bool products;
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
        for (final entry in [(true, 'Produk'), (false, 'Jasa')])
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(entry.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                height: 40,
                decoration: BoxDecoration(
                  color: products == entry.$1
                      ? AppColors.surface
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: products == entry.$1
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.$2,
                  style: AppText.label.copyWith(
                    color: products == entry.$1
                        ? AppColors.textTitle
                        : AppColors.textMuted,
                    fontWeight: products == entry.$1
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

class _CashierItemRow extends StatelessWidget {
  const _CashierItemRow({
    required this.name,
    required this.fotoUrl,
    required this.category,
    required this.description,
    required this.price,
    required this.quantity,
    required this.onAdd,
    required this.onQuantityChanged,
    this.stock,
    this.disabled = false,
  });

  final String name;
  final String? fotoUrl;
  final String? category;
  final String description;
  final int price;
  final int quantity;
  final int? stock;
  final VoidCallback onAdd;
  final ValueChanged<int> onQuantityChanged;
  final bool disabled;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Container(
      decoration: BoxDecoration(
        color: disabled ? AppColors.surfaceRaised : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: quantity > 0 ? AppColors.primary : AppColors.border,
          width: quantity > 0
              ? AppSpacing.selectedBorderWidth
              : AppSpacing.borderWidth,
        ),
        boxShadow: AppColors.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            ProductImage(
              fotoUrl: fotoUrl,
              category: category,
              service: stock == null,
              size: 60,
              borderRadius: AppSpacing.radiusMd,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subheading,
                  ),
                  const SizedBox(height: 2),
                  Text(description, style: AppText.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(price),
                    style: AppText.transactionAmount.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  if (disabled) ...[
                    const SizedBox(height: AppSpacing.xs),
                    const StatusBadge(status: AppStatus.stokHabis),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (quantity > 0)
              QtyStepper(
                value: quantity,
                minimum: 0,
                onChanged: onQuantityChanged,
              )
            else
              CircleIconButton(
                icon: AppIcons.addRounded,
                tooltip: 'Tambah',
                primary: true,
                medium: true,
                onPressed: disabled ? null : onAdd,
              ),
          ],
        ),
      ),
    ),
  );
}

class _CartBar extends StatelessWidget {
  const _CartBar({required this.cart, required this.onTap});
  final DraftCartController cart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = cart.requests.fold(
      0,
      (sum, item) => sum + cart.price(item.tipe, item.id) * item.jumlah,
    );
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      elevation: 4,
      shadowColor: AppColors.shadowStrong,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              const Icon(
                AppIcons.roundedShoppingCart,
                size: AppSpacing.iconSmall,
                color: AppColors.surface,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${cart.itemCount} item · ${formatRupiah(total)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.subheading.copyWith(color: AppColors.surface),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                flex: 0,
                child: Text(
                  'Lihat Keranjang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(color: AppColors.surface),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                AppIcons.chevronRight,
                size: AppSpacing.iconSmall,
                color: AppColors.surface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
