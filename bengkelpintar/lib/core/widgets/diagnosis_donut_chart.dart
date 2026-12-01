import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

class DiagnosisDonutChart extends StatelessWidget {
  const DiagnosisDonutChart({super.key, required this.values});
  final Map<String, int> values;

  @override
  Widget build(BuildContext context) {
    final total = values.values.fold<int>(0, (sum, item) => sum + item);
    const colors = [
      AppColors.primary,
      AppColors.navy,
      AppColors.success,
      AppColors.warning,
      AppColors.lightBlue,
      AppColors.borderStrong,
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          SizedBox(
            width: 176,
            height: 176,
            child: CustomPaint(
              painter: _DonutPainter(
                values: values,
                total: total,
                colors: colors,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: AppText.display.copyWith(
                        fontSize: 30,
                        color: AppColors.textTitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'diagnosis',
                      style: AppText.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < values.entries.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == values.entries.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: Builder(
                builder: (context) {
                  final entry = values.entries.elementAt(i);
                  final pct = total == 0
                      ? 0
                      : (entry.value / total * 100).round();
                  return Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors[i % colors.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          entry.key,
                          style: AppText.body.copyWith(
                            color: AppColors.textTitle,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '$pct%',
                        style: AppText.subheading.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.total,
    required this.colors,
  });
  final Map<String, int> values;
  final int total;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const strokeWidth = 18.0;
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2 - 4;
    final trackPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);
    if (total == 0) return;

    var start = -math.pi / 2;
    final count = values.length;
    final gap = count > 1 ? 0.04 : 0.0;
    for (var i = 0; i < count; i++) {
      final rawSweep = values.values.elementAt(i) / total * math.pi * 2;
      final sweep = math.max(0.02, rawSweep - gap);
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = count > 1 ? StrokeCap.round : StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start + gap / 2,
        sweep,
        false,
        paint,
      );
      start += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values;
}
