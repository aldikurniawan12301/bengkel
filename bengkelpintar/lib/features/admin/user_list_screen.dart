import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_card.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/user.dart';
import '../../services/service_interfaces.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});
  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Future<List<User>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = context.read<PenggunaService>().listUsers();

  @override
  Widget build(BuildContext context) => AppScaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        BlueHeader(
          title: 'Kelola Pengguna',
          type: BlueHeaderType.h4,
          onBack: () => Navigator.maybePop(context),
          action: CircleIconButton(
            icon: AppIcons.addRounded,
            primary: true,
            medium: true,
            tooltip: 'Tambah pengguna',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.userForm,
            ).then((_) => setState(_reload)),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<User>>(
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
                  message: 'Pengguna belum dapat dimuat.',
                  onRetry: () => setState(_reload),
                );
              }
              final list = snap.data ?? const <User>[];
              if (list.isEmpty) {
                return const EmptyState(
                  title: 'Belum ada pengguna',
                  message: 'Tambahkan pengguna pertama.',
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
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.peran == 'admin'
                                ? AppColors.navy
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.nama.trim().isEmpty
                                ? '?'
                                : item.nama.trim()[0].toUpperCase(),
                            style: AppText.subheading.copyWith(
                              color: item.peran == 'admin'
                                  ? AppColors.surface
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                        title: item.nama,
                        subtitle: '${item.username ?? '-'} · ${item.peran}',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            StatusBadge(
                              status: item.aktif == true
                                  ? AppStatus.aktif
                                  : AppStatus.nonaktif,
                            ),
                            IconButton(
                              icon: const Icon(
                                AppIcons.lockReset,
                                size: 20,
                                color: AppColors.textBody,
                              ),
                              tooltip: 'Reset Password',
                              onPressed: item.username == null
                                  ? null
                                  : () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.resetPassword,
                                      arguments: item,
                                    ),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.userForm,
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
