import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

enum Urgensi { rendah, sedang, tinggi }

class UrgensiBadge extends StatelessWidget {
  const UrgensiBadge({super.key, required this.level});
  final Urgensi level;

  @override
  Widget build(BuildContext context) {
    final (label, color, soft) = switch (level) {
      Urgensi.rendah => ('Rendah', AppColors.success, AppColors.successSoft),
      Urgensi.sedang => (
        'Sedang',
        AppColors.warningText,
        AppColors.warningSoft,
      ),
      Urgensi.tinggi => ('Tinggi', AppColors.danger, AppColors.dangerSoft),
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
