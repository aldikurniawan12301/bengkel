import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/blue_header.dart';
import '../../core/widgets/list_card.dart';

class DataMasterScreen extends StatelessWidget {
  const DataMasterScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScaffold(
    backgroundColor: AppColors.background,
    body: Column(
      children: [
        BlueHeader(
          title: 'Data Gejala dan Kerusakan',
          type: BlueHeaderType.h2,
          onBack: () => Navigator.maybePop(context),
        ),
        Expanded(
          child: ListView(
            padding: AppInsets.page(
              context,
              top: AppSpacing.contentTopGap,
              bottom: AppSpacing.xl,
            ),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                padding: AppSpacing.cardInsets,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      AppIcons.info,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Mengubah daftar ini memerlukan pelatihan ulang model.',
                        style: AppText.body.copyWith(
                          color: AppColors.textTitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ListCard(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    AppIcons.factCheckRounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: 'Daftar Gejala',
                subtitle: 'Kelola gejala aktif dan nonaktif',
                trailing: const Icon(
                  AppIcons.chevronRight,
                  color: AppColors.textMuted,
                ),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.symptomList),
              ),
              const SizedBox(height: AppSpacing.md),
              ListCard(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(
                    AppIcons.buildCircleRounded,
                    color: AppColors.warningText,
                    size: 20,
                  ),
                ),
                title: 'Daftar Kerusakan',
                subtitle: 'Kelola kelas kerusakan dan penautan POS',
                trailing: const Icon(
                  AppIcons.chevronRight,
                  color: AppColors.textMuted,
                ),
                onTap: () => Navigator.pushNamed(context, AppRoutes.damageList),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
