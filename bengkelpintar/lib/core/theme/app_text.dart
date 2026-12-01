import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppText {
  static const _family = 'Plus Jakarta Sans';
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: _family,
    fontSize: 28,
    height: 1.18,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
    letterSpacing: -0.3,
    fontFeatures: _tabular,
  );
  static const displayOnPrimary = TextStyle(
    fontFamily: _family,
    fontSize: 28,
    height: 1.18,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
    fontFeatures: _tabular,
  );
  static const title = TextStyle(
    fontFamily: _family,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
  );
  static const heading = TextStyle(
    fontFamily: _family,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
  );
  static const subheading = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textTitle,
    fontFeatures: _tabular,
  );
  static const homeDiagnosisTitle = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textTitle,
  );
  static const transactionAmount = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
    fontFeatures: _tabular,
  );
  static const body = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.textBody,
    fontFeatures: _tabular,
  );
  static const bodySmall = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    fontFeatures: _tabular,
  );
  static const label = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textTitle,
    fontFeatures: _tabular,
  );
  static const button = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: AppColors.surface,
  );
  static const overline = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
  static const statNumber = TextStyle(
    fontFamily: _family,
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
    fontFeatures: _tabular,
  );

  static const splashTitle = TextStyle(
    fontFamily: _family,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
    letterSpacing: -0.3,
  );

  static const splashTagline = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.textBody,
  );

  static const splashSubtitle = TextStyle(
    fontFamily: _family,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static const metric = TextStyle(
    fontFamily: _family,
    fontSize: 22,
    height: 1.1,
    fontWeight: FontWeight.w600,
    color: AppColors.textTitle,
    fontFeatures: _tabular,
  );

  static const overlineOnPrimary = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  // Kept as aliases for callers while unifying typography to Plus Jakarta Sans.
  static const poppinsTitle = title;
  static const poppinsHeading = heading;
  static const poppinsBody = body;
  static const poppinsDisplay = display;
}
