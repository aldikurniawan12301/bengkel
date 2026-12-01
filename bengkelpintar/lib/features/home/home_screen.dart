import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/navigation/home_menu_config.dart';
import '../../core/role/role_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_search_bar.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../core/widgets/home_diagnosis_row.dart';
import '../../core/widgets/home_header.dart';
import '../../core/widgets/home_stat_card.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/urgensi_badge.dart';
import '../../services/service_interfaces.dart';
import '../pos/cashier_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.role});

  final UserRole? role;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> _latest;
  late Future<_HomeSummary> _summary;
  String? _userName;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _latest = _loadLatest();
    _summary = _loadSummary();
    _loadUser();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    try {
      final user = await context.read<AuthService?>()?.currentUser();
      if (mounted && user != null && user.nama.trim().isNotEmpty) {
        setState(() => _userName = user.nama.trim());
      }
    } catch (_) {}
  }

  Future<List<dynamic>> _loadLatest() async {
    final service = context.read<DiagnosisService?>();
    if (service == null) return [];
    final history = await service.listHistory();
    return history.take(3).toList();
  }

  Future<_HomeSummary> _loadSummary() async {
    final diagnosisService = context.read<DiagnosisService?>();
    final transactionService = context.read<TransaksiService?>();
    final productService = context.read<ProdukService?>();
    final histories = diagnosisService == null
        ? <dynamic>[]
        : await diagnosisService.listHistory();
    final transactions = transactionService == null
        ? []
        : await transactionService.listTransactions();
    final products = productService == null
        ? []
        : await productService.listProducts();
    return _HomeSummary(
      diagnosisCount: histories.length,
      draftCount: transactions.where((item) => item.status == 'draft').length,
      finalCount: transactions.where((item) => item.status == 'final').length,
      lowStockCount: products
          .where((item) => item.aktif && item.stok <= item.stokMinimum)
          .length,
    );
  }

  Future<void> _refresh() async {
    final latest = _loadLatest();
    final summary = _loadSummary();
    setState(() {
      _latest = latest;
      _summary = summary;
    });
    await Future.wait([latest, summary]);
  }

  void _open(String route, {Object? arguments}) =>
      Navigator.pushNamed(context, route, arguments: arguments);

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    _open(AppRoutes.transactions, arguments: query);
  }

  @override
  Widget build(BuildContext context) {
    final role =
        widget.role ??
        context.watch<RoleProvider?>()?.role ??
        UserRole.mechanic;
    final admin = role == UserRole.admin;
    final nav = HomeMenuConfig.bottomNavigationFor(role);
    final name = _userName ?? (admin ? 'Admin Bengkel' : 'Mekanik Bengkel');
    final menus = [
      ('Katalog', AppRoutes.productCatalog, AppIcons.inventory),
      ('Laporan', AppRoutes.reports, AppIcons.barChart),
      ('Gejala & kerusakan', AppRoutes.dataMaster, AppIcons.factCheckRounded),
      ('Pengguna', AppRoutes.manageUsers, AppIcons.roundedPerson),
      ('Kategori', AppRoutes.categoryList, AppIcons.category),
      ('Pengaturan', AppRoutes.workshopSettings, AppIcons.settings),
    ];

    return AppScaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: EdgeInsets.only(
                      bottom:
                          AppSpacing.bottomBarClearance +
                          MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      FutureBuilder<_HomeSummary>(
                        future: _summary,
                        builder: (context, snapshot) {
                          final summary = snapshot.data ?? const _HomeSummary();
                          final values = admin
                              ? [
                                  (
                                    summary.diagnosisCount,
                                    'Diagnosis',
                                    AppIcons.analytics,
                                    AppRoutes.diagnosis,
                                    false,
                                  ),
                                  (
                                    summary.draftCount,
                                    'Draft',
                                    AppIcons.description,
                                    AppRoutes.transactions,
                                    false,
                                  ),
                                  (
                                    summary.finalCount,
                                    'Final',
                                    AppIcons.receiptLong,
                                    AppRoutes.transactions,
                                    false,
                                  ),
                                  (
                                    summary.lowStockCount,
                                    'Stok menipis',
                                    AppIcons.inventory,
                                    AppRoutes.productCatalog,
                                    summary.lowStockCount > 0,
                                  ),
                                ]
                              : [
                                  (
                                    summary.diagnosisCount,
                                    'Diagnosis',
                                    AppIcons.analytics,
                                    AppRoutes.diagnosis,
                                    false,
                                  ),
                                  (
                                    summary.draftCount,
                                    'Draft Saya',
                                    AppIcons.description,
                                    AppRoutes.cashier,
                                    false,
                                  ),
                                  (
                                    summary.finalCount,
                                    'Final',
                                    AppIcons.receiptLong,
                                    AppRoutes.transactions,
                                    false,
                                  ),
                                  (
                                    summary.diagnosisCount,
                                    'Riwayat',
                                    AppIcons.history,
                                    AppRoutes.history,
                                    false,
                                  ),
                                ];
                          return HomeHeader(
                            name: name,
                            role: admin ? 'Admin' : 'Mekanik',
                            onNotifications: () => ScaffoldMessenger.of(context)
                                .showSnackBar(
                                  const SnackBar(
                                    content: Text('Belum ada notifikasi baru'),
                                  ),
                                ),
                            stats: [
                              for (final value in values)
                                HomeStatCard(
                                  value: '${value.$1}',
                                  label: value.$2,
                                  icon: value.$3,
                                  warning: value.$5,
                                  onTap: () => _open(value.$4),
                                ),
                            ],
                          );
                        },
                      ),
                      Padding(
                        padding: AppInsets.page(
                          context,
                          top: AppSpacing.lg,
                          bottom: 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSearchBar(
                              controller: _searchController,
                              hintText: 'Cari pelanggan atau plat',
                              onSubmitted: _submitSearch,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            const Text('Aksi cepat', style: AppText.heading),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton.primary(
                                    label: 'Transaksi Baru',
                                    icon: AppIcons.addRounded,
                                    height: AppSpacing.inputHeight,
                                    onPressed: () => _open(
                                      AppRoutes.cashier,
                                      arguments: const CashierEntry(
                                        clear: true,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: AppButton.secondary(
                                    label: 'Diagnosis',
                                    icon: AppIcons.stethoscope,
                                    height: AppSpacing.inputHeight,
                                    onPressed: () => _open(AppRoutes.diagnosis),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sectionGap),
                            if (admin) ...[
                              const Text(
                                'Perlu tindakan',
                                style: AppText.heading,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              FutureBuilder<_HomeSummary>(
                                future: _summary,
                                builder: (context, snapshot) {
                                  final summary = snapshot.data;
                                  if (summary == null) {
                                    return const SizedBox.shrink();
                                  }
                                  final actions = <Widget>[
                                    if (summary.draftCount > 0)
                                      _ActionRow(
                                        label: 'draft menunggu finalisasi',
                                        count: summary.draftCount,
                                        icon: AppIcons.description,
                                        color: AppColors.primary,
                                        showDivider: summary.lowStockCount > 0,
                                        onTap: () =>
                                            _open(AppRoutes.transactions),
                                      ),
                                    if (summary.lowStockCount > 0)
                                      _ActionRow(
                                        label: 'produk stok menipis',
                                        count: summary.lowStockCount,
                                        icon: AppIcons.inventory,
                                        color: AppColors.warningText,
                                        showDivider: false,
                                        onTap: () =>
                                            _open(AppRoutes.productCatalog),
                                      ),
                                  ];
                                  return _HomeCard(
                                    children: actions.isEmpty
                                        ? const [
                                            Padding(
                                              padding: AppSpacing.cardInsets,
                                              child: Text(
                                                'Semua pekerjaan dan stok terpantau aman',
                                                style: AppText.body,
                                              ),
                                            ),
                                          ]
                                        : actions,
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.sectionGap),
                              const Text('Menu lain', style: AppText.heading),
                              const SizedBox(height: AppSpacing.sm),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final columns = constraints.maxWidth < 300
                                      ? 2
                                      : 3;
                                  const gap = AppSpacing.sm;
                                  final itemWidth =
                                      (constraints.maxWidth -
                                          gap * (columns - 1)) /
                                      columns;
                                  return Wrap(
                                    spacing: gap,
                                    runSpacing: gap,
                                    children: [
                                      for (final menu in menus)
                                        SizedBox(
                                          width: itemWidth,
                                          child: _MenuTile(
                                            label: menu.$1,
                                            icon: menu.$3,
                                            onTap: () => _open(menu.$2),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ] else ...[
                              const Text('Draft saya', style: AppText.heading),
                              const SizedBox(height: AppSpacing.sm),
                              _HomeCard(
                                children: [
                                  _ActionRow(
                                    label: 'Lihat draft saya',
                                    icon: AppIcons.description,
                                    color: AppColors.primary,
                                    showDivider: false,
                                    onTap: () => _open(AppRoutes.transactions),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: AppSpacing.sectionGap),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Diagnosis terbaru',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.heading,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _open(AppRoutes.history),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Lihat semua'),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            FutureBuilder<List<dynamic>>(
                              future: _latest,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Column(
                                    children: [
                                      LoadingSkeleton(
                                        height: AppSpacing.homeDiagnosisIcon,
                                      ),
                                      SizedBox(height: AppSpacing.sm),
                                      LoadingSkeleton(
                                        height: AppSpacing.homeDiagnosisIcon,
                                      ),
                                    ],
                                  );
                                }
                                if (snapshot.hasError) {
                                  return ErrorState(
                                    message:
                                        'Data diagnosis belum dapat dimuat',
                                    onRetry: () =>
                                        setState(() => _latest = _loadLatest()),
                                  );
                                }
                                final items =
                                    snapshot.data ?? const <dynamic>[];
                                if (items.isEmpty) {
                                  return const EmptyState(
                                    title: 'Belum ada diagnosis terbaru',
                                    message: 'Mulai diagnosis pertama dari tombol di atas',
                                  );
                                }
                                return _HomeCard(
                                  children: [
                                    for (
                                      var index = 0;
                                      index < items.take(3).length;
                                      index++
                                    )
                                      HomeDiagnosisRow(
                                        showDivider:
                                            index < items.take(3).length - 1,
                                        title: items[index]
                                            .hasil
                                            .kerusakanUtama
                                            .nama,
                                        subtitle:
                                            '${items[index].penggunaNama} · ${_formatTime(items[index].waktu)}',
                                        urgency: _urgency(
                                          items[index].hasil.urgensi,
                                        ),
                                        onTap: () => _open(
                                          AppRoutes.historyDetail,
                                          arguments: items[index],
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
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FloatingNavBar(
              items: [for (final item in nav) item.label],
              selectedIndex: 0,
              compact: true,
              onSelected: (index) => _open(nav[index].route),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Urgensi _urgency(String value) => switch (value.toLowerCase()) {
    'rendah' => Urgensi.rendah,
    'tinggi' => Urgensi.tinggi,
    _ => Urgensi.sedang,
  };
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.children});

  final List<Widget> children;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.onTap,
    this.count,
    this.icon,
    this.color,
    this.showDivider = false,
  });

  final String label;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;
  final Color? color;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final isWarning =
        color == AppColors.warning || color == AppColors.warningText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                if (icon != null)
                  Container(
                    width: AppSpacing.homeActionIcon,
                    height: AppSpacing.homeActionIcon,
                    decoration: BoxDecoration(
                      color: isWarning
                          ? AppColors.warningSoft
                          : AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      icon,
                      color: isWarning
                          ? AppColors.warningText
                          : AppColors.textBody,
                      size: AppSpacing.iconSmall,
                    ),
                  ),
                if (icon != null) const SizedBox(width: AppSpacing.md),
                if (count != null)
                  Text('$count', style: AppText.transactionAmount),
                if (count != null) const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(label, style: AppText.body)),
                const Icon(
                  AppIcons.chevronRight,
                  size: AppSpacing.iconSmall,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent:
                AppSpacing.cardPadding +
                AppSpacing.homeActionIcon +
                AppSpacing.md,
            endIndent: AppSpacing.cardPadding,
          ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 120),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: AppColors.borderStrong.withValues(alpha: .65)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A0F172A),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 32,
                child: Center(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.bodySmall.copyWith(
                      color: AppColors.textTitle,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _HomeSummary {
  const _HomeSummary({
    this.diagnosisCount = 0,
    this.draftCount = 0,
    this.finalCount = 0,
    this.lowStockCount = 0,
  });

  final int diagnosisCount;
  final int draftCount;
  final int finalCount;
  final int lowStockCount;
}
