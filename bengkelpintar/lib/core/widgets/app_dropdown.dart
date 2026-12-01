import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'app_scaffold.dart';

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint = 'Pilih',
  });
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    DropdownMenuItem<T>? selectedItem;
    if (value != null) {
      for (final item in items) {
        if (item.value == value) {
          selectedItem = item;
          break;
        }
      }
    }

    return InkWell(
      onTap: onChanged == null
          ? null
          : () async {
              final selected = await showModalBottomSheet<T>(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusXl),
                  ),
                ),
                builder: (context) => AppSheetPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.md,
                    AppSpacing.pageMargin,
                    AppSpacing.xl,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.borderStrong,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(label ?? hint, style: AppText.heading),
                        const SizedBox(height: AppSpacing.md),
                        ...items
                            .where((item) => item.value != null)
                            .map(
                              (item) => ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                selected: item.value == value,
                                selectedTileColor: AppColors.primarySoft,
                                title: item.child,
                                trailing: item.value == value
                                    ? const Icon(
                                        AppIcons.check,
                                        color: AppColors.primary,
                                      )
                                    : null,
                                onTap: () => Navigator.pop(context, item.value),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              );
              if (selected != null) onChanged!(selected);
            },
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InputDecorator(
        isEmpty: false,
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          labelStyle: AppText.bodySmall.copyWith(color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: selectedItem == null
                  ? Text(
                      hint,
                      style: AppText.body.copyWith(color: AppColors.textMuted),
                    )
                  : DefaultTextStyle(
                      style: AppText.body.copyWith(color: AppColors.textTitle),
                      child: selectedItem.child,
                    ),
            ),
            const Icon(
              AppIcons.keyboardArrowDownRounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
