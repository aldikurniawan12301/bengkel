import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

enum AppStatus {
  draft,
  finalised,
  aktif,
  nonaktif,
  stokAman,
  stokMenipis,
  stokHabis,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, soft) = switch (status) {
      AppStatus.draft => (
        'Draft',
        AppColors.warningText,
        AppColors.warningSoft,
      ),
      AppStatus.finalised => (
        'Final',
        AppColors.success,
        AppColors.successSoft,
      ),
      AppStatus.aktif => ('Aktif', AppColors.success, AppColors.successSoft),
      AppStatus.nonaktif => (
        'Nonaktif',
        AppColors.textMuted,
        AppColors.surfaceRaised,
      ),
      AppStatus.stokAman => (
        'Stok aman',
        AppColors.success,
        AppColors.successSoft,
      ),
      AppStatus.stokMenipis => (
        'Stok menipis',
        AppColors.warningText,
        AppColors.warningSoft,
      ),
      AppStatus.stokHabis => (
        'Stok habis',
        AppColors.danger,
        AppColors.dangerSoft,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.label.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
