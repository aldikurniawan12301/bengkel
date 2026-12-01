import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

/// Sapaan + ringkasan statistik. Dipasang di dalam daftar yang bisa di-scroll,
/// jadi tidak menempel di atas layar.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    required this.role,
    required this.onNotifications,
    this.stats = const [],
  });

  final String name;
  final String role;
  final VoidCallback onNotifications;
  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.paddingOf(context);
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final initial = firstName.isEmpty ? '?' : firstName[0].toUpperCase();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin + media.left,
        media.top + AppSpacing.lg,
        AppSpacing.pageMargin + media.right,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: AppText.heading.copyWith(color: AppColors.surface),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading,
                    ),
                    Text(
                      role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onNotifications,
                tooltip: 'Notifikasi',
                icon: const Icon(
                  AppIcons.notifications,
                  size: AppSpacing.iconSmall,
                   color: AppColors.textTitle,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                   backgroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                     side: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ],
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.cardShadow,
              ),
              child: _grid(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _grid() {
    Widget row(int a, int b) => Row(
      children: [
        Expanded(child: stats[a]),
        const SizedBox(width: AppSpacing.sm),
        if (b < stats.length) Expanded(child: stats[b]) else const Spacer(),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row(0, 1),
        if (stats.length > 2) ...[
          const SizedBox(height: AppSpacing.sm),
          row(2, 3),
        ],
      ],
    );
  }
}
