import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/server_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'category_icon.dart';

/// Displays a product photo from network, local file, or bundled asset,
/// falling back cleanly to a proportional [CategoryIcon] when unavailable.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    this.fotoUrl,
    this.category,
    this.service = false,
    this.size,
    this.width,
    this.height,
    this.borderRadius = AppSpacing.radiusSm,
    this.expandOnTap = false,
    this.showBorder = true,
  });

  final String? fotoUrl;
  final String? category;
  final bool service;
  final double? size;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool expandOnTap;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final targetWidth = width ?? size;
    final targetHeight = height ?? size;
    final raw = fotoUrl?.trim();
    final fallback = _FallbackBox(
      category: category,
      service: service,
      width: targetWidth,
      height: targetHeight,
      borderRadius: borderRadius,
      showBorder: showBorder,
    );

    if (service || raw == null || raw.isEmpty) {
      return fallback;
    }

    final resolved = _resolveImage(context, raw, fallback, BoxFit.cover);
    final frame = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: targetWidth,
        height: targetHeight,
        color: AppColors.surfaceRaised,
        child: expandOnTap
            ? Stack(
                fit: StackFit.expand,
                children: [
                  resolved,
                  Positioned(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            AppIcons.search,
                            size: 14,
                            color: AppColors.surface,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Perbesar',
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : resolved,
      ),
    );

    if (!expandOnTap) return frame;

    return GestureDetector(
      onTap: () => _showPreview(context, raw),
      child: frame,
    );
  }

  Widget _resolveImage(
    BuildContext context,
    String source,
    Widget fallback,
    BoxFit fit,
  ) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (source.startsWith('/uploads/')) {
      final base = _serverBaseUrl(context);
      if (base == null) return fallback;
      return Image.network(
        '$base$source',
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (!kIsWeb) {
      final file = File(source);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) => fallback,
        );
      }
    }
    return fallback;
  }

  String? _serverBaseUrl(BuildContext context) {
    try {
      final config = context.read<ServerConfig?>();
      final url = config?.effectiveUrl.trim();
      if (url == null || url.isEmpty) return null;
      return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    } catch (_) {
      return null;
    }
  }

  void _showPreview(BuildContext context, String source) {
    final fallback = _FallbackBox(
      category: category,
      service: service,
      width: 160,
      height: 160,
      borderRadius: AppSpacing.radiusLg,
      showBorder: false,
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.navy,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 3.5,
                child: _resolveImage(context, source, fallback, BoxFit.contain),
              ),
            ),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: IconButton(
                onPressed: () => Navigator.pop(dialogContext),
                tooltip: 'Tutup pratinjau',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.navy.withValues(alpha: 0.72),
                  foregroundColor: AppColors.surface,
                ),
                icon: const Icon(AppIcons.close, color: AppColors.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox({
    required this.category,
    required this.service,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.showBorder,
  });

  final String? category;
  final bool service;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(borderRadius),
      border: showBorder ? Border.all(color: AppColors.border) : null,
    ),
    alignment: Alignment.center,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final minSide = math.min(
          constraints.hasBoundedWidth ? constraints.maxWidth : (width ?? 56),
          constraints.hasBoundedHeight ? constraints.maxHeight : (height ?? 56),
        );
        final iconSize = (minSide * 0.36).clamp(18.0, 44.0);
        return Icon(
          service
              ? AppIcons.handymanRounded
              : CategoryIcon.forCategory(category),
          color: AppColors.textMuted,
          size: iconSize,
        );
      },
    ),
  );
}
