import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Cari',
    this.onChanged,
    this.onSubmitted,
    this.onFilter,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilter;
  final bool autofocus;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  TextEditingController? _internalController;

  TextEditingController get _controller =>
      widget.controller ?? (_internalController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _onTextChange,
      );
      _controller.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChange);
    _internalController?.dispose();
    super.dispose();
  }

  void _onTextChange() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;
    final hasFilter = widget.onFilter != null;
    Widget? suffix;
    if (hasText || hasFilter) {
      suffix = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasText)
            IconButton(
              onPressed: _clear,
              tooltip: 'Hapus pencarian',
               icon: const Icon(
                AppIcons.close,
                size: AppSpacing.iconSmall,
                 color: AppColors.textMuted,
              ),
            ),
          if (hasFilter)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: IconButton(
                onPressed: widget.onFilter,
                tooltip: 'Filter',
                 icon: const Icon(
                  AppIcons.tune,
                   color: AppColors.textTitle,
                  size: AppSpacing.iconSmall,
                ),
                style: IconButton.styleFrom(
                   backgroundColor: AppColors.surfaceRaised,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return SizedBox(
      height:
          AppSpacing.searchHeight +
          (MediaQuery.textScalerOf(context).scale(1) > 1 ? AppSpacing.md : 0),
      child: TextField(
        controller: _controller,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
         style: AppText.body.copyWith(color: AppColors.textTitle),
        decoration: InputDecoration(
          hintText: widget.hintText,
           hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
           prefixIcon: const Icon(
             AppIcons.search,
             size: AppSpacing.iconSmall,
             color: AppColors.textMuted,
          ),
          suffixIcon: suffix,
          filled: true,
           fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
             borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
             borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
             borderSide: const BorderSide(
               color: AppColors.primary,
              width: AppSpacing.focusBorderWidth,
            ),
          ),
        ),
      ),
    );
  }
}
