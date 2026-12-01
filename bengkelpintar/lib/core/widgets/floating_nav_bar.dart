import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.compact = false,
  });
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final contentHeight = AppSpacing.navContentHeight;
    return Material(
      color: AppColors.surface,
      child: Container(
        width: double.infinity,
        height: contentHeight + safeBottom,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: AppColors.navShadow,
              blurRadius: AppSpacing.navShadowBlur,
              offset: Offset(0, AppSpacing.navShadowOffsetY),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            safeBottom + AppSpacing.xs,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _item(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int index) {
    final selected = index == selectedIndex;
    return InkWell(
      onTap: () => onSelected(index),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySoft : AppColors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              _iconFor(index),
              color: selected ? AppColors.primary : AppColors.textMuted,
              size: AppSpacing.iconSmall,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              items[index],
              style: AppText.bodySmall.copyWith(
                 color: selected ? AppColors.primary : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(int index) => switch (items[index].toLowerCase()) {
    'beranda' => AppIcons.home,
    'riwayat' => AppIcons.history,
    'diagnosis' => AppIcons.stethoscope,
    'transaksi' => AppIcons.receiptLong,
    'kasir' => AppIcons.pointOfSale,
    'draft' => AppIcons.description,
    'katalog' => AppIcons.inventory,
    'profil' => AppIcons.person,
    _ => AppIcons.roundedCircle,
  };
}
