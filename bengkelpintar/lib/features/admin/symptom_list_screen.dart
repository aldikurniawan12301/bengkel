import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_card.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/gejala.dart';
import '../../services/service_interfaces.dart';

class SymptomListScreen extends StatefulWidget {
  const SymptomListScreen({super.key});
  @override
  State<SymptomListScreen> createState() => _SymptomListScreenState();
}

class _SymptomListScreenState extends State<SymptomListScreen> {
  late Future<List<Gejala>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = context.read<KerusakanService>().listGejala();

  @override
  Widget build(BuildContext context) => AppScaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        BlueHeader(
          title: 'Daftar Gejala',
          type: BlueHeaderType.h4,
          onBack: () => Navigator.maybePop(context),
          action: CircleIconButton(
            icon: AppIcons.addRounded,
            primary: true,
            medium: true,
            tooltip: 'Tambah gejala',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.symptomForm,
            ).then((_) => setState(_reload)),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Gejala>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.pageMargin),
                  child: LoadingSkeleton(),
                );
              }
              if (snap.hasError) {
                return ErrorState(
                  message: 'Gejala belum dapat dimuat.',
                  onRetry: () => setState(_reload),
                );
              }
              final list = snap.data ?? const <Gejala>[];
              if (list.isEmpty) {
                return const EmptyState(
                  title: 'Belum ada gejala',
                  message: 'Tambahkan gejala pertama.',
                );
              }
              return ListView(
                padding: AppInsets.page(
                  context,
                  top: AppSpacing.contentTopGap,
                  bottom: AppSpacing.xl,
                ),
                children: [
                  for (final item in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListCard(
                        title: '${item.kode} · ${item.nama}',
                        subtitle: item.kategori,
                        trailing: StatusBadge(
                          status: item.aktif
                              ? AppStatus.aktif
                              : AppStatus.nonaktif,
                        ),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.symptomForm,
                          arguments: item,
                        ).then((_) => setState(_reload)),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
