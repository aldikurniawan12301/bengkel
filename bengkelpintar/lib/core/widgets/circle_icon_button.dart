import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.onHeader = false,
    this.primary = false,
    this.compact = false,
    this.medium = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool onHeader;
  final bool primary;
  final bool compact;
  final bool medium;

  @override
  Widget build(BuildContext context) {
    final size = compact
        ? AppSpacing.stepperButtonSize
        : medium
        ? AppSpacing.backButtonSize
        : AppSpacing.touchMin;
    final foreground = primary ? AppColors.surface : AppColors.textTitle;
    final background = primary
        ? AppColors.primary
        : onHeader
        ? AppColors.surfaceRaised
        : AppColors.surfaceRaised;
    final iconButton = IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: AppSpacing.iconSmall,
           color: onPressed == null ? AppColors.textMuted : foreground,
      ),
      color: foreground,
      style: IconButton.styleFrom(
        minimumSize: Size(size, size),
        maximumSize: Size(size, size),
        padding: EdgeInsets.all(compact ? AppSpacing.xs : AppSpacing.sm),
        foregroundColor: foreground,
        backgroundColor: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: primary
              ? BorderSide.none
               : const BorderSide(color: AppColors.border),
        ),
          disabledForegroundColor: AppColors.textMuted,
          disabledBackgroundColor: AppColors.surfaceRaised,
      ),
    );
    final button = onHeader
        ? SizedBox(
            width: AppSpacing.touchMin,
            height: AppSpacing.touchMin,
            child: Center(child: iconButton),
          )
        : iconButton;
    return Semantics(button: true, label: tooltip, child: button);
  }
}
