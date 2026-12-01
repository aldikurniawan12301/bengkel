import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

class ConfidenceRing extends StatelessWidget {
  const ConfidenceRing({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final accent = clamped >= 0.75
        ? AppColors.success
        : clamped >= 0.5
        ? AppColors.primary
        : AppColors.warning;

    return SizedBox(
      width: AppSpacing.confidenceRingSize + 4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: AppSpacing.confidenceRingSize + 4,
            height: AppSpacing.confidenceRingSize + 4,
            child: CustomPaint(
              painter: _ConfidenceArcPainter(
                progress: clamped,
                color: accent,
                trackColor: AppColors.border,
              ),
              child: Center(
                child: Text.rich(
                  TextSpan(
                    text: '$percent',
                    style: AppText.heading.copyWith(
                      color: AppColors.textTitle,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    children: const [
                      TextSpan(
                        text: '%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Keyakinan',
            style: AppText.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ConfidenceArcPainter extends CustomPainter {
  const _ConfidenceArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 7.0;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress * math.pi * 2,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConfidenceArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
