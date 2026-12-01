import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

class HomeStatCard extends StatelessWidget {
  const HomeStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.warning = false,
    this.onTap,
    this.onPrimary = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool warning;
  final VoidCallback? onTap;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final bgColor = onPrimary
        ? AppColors.navySoft
        : (warning ? AppColors.warningSoft : AppColors.surface);
    final borderColor = onPrimary
        ? AppColors.navyBorder
        : (warning
              ? AppColors.warning.withValues(alpha: 0.35)
              : AppColors.border);
    final iconBg = onPrimary
        ? (warning
              ? AppColors.warning.withValues(alpha: 0.22)
              : AppColors.primary.withValues(alpha: 0.24))
        : (warning ? AppColors.warningSoft : AppColors.primarySoft);
    final iconColor = onPrimary
        ? (warning ? const Color(0xFFFBBF24) : AppColors.lightBlue)
        : (warning ? AppColors.warningText : AppColors.primary);
    final valueColor = onPrimary
        ? (warning ? const Color(0xFFFDE68A) : AppColors.surface)
        : (warning ? AppColors.warningText : AppColors.textTitle);
    final labelColor = onPrimary
        ? (warning ? const Color(0xFFFCD34D) : AppColors.navyMuted)
        : (warning ? AppColors.warningText : AppColors.textBody);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: SizedBox(
          height: textScale >= 1.2
              ? AppSpacing.homeStatLargeTextHeight - 12
              : 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.metric.copyWith(
                          color: valueColor,
                          fontSize: 18,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodySmall.copyWith(
                            color: labelColor,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
