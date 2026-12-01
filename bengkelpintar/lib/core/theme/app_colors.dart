import 'package:flutter/material.dart';

abstract final class AppColors {
  static const transparent = Colors.transparent;
  static const primary = Color(0xFF2457E6);
  static const primaryDark = Color(0xFF1B43C2);
  static const primaryDeep = Color(0xFF14338F);
  static const navy = Color(0xFF0F172A);
  static const navySoft = Color(0xFF1E293B);
  static const navyBorder = Color(0xFF334155);
  static const navyMuted = Color(0xFF94A3B8);
  static const primarySoft = Color(0xFFEEF2FF);
  static const primaryTint = Color(0xFFF5F7FF);
  static const gradientEnd = primaryDark;
  static const lightBlue = Color(0xFF9DB8FF);

  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF1F5F9);
  static const surfaceRaised = Color(0xFFF8FAFC);
  static const textTitle = Color(0xFF0F172A);
  static const textBody = Color(0xFF475569);
  static const textMuted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const borderStrong = Color(0xFFCBD5E1);
  static const disabled = Color(0xFFCBD5E1);

  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFD97706);
  static const warningText = Color(0xFFB45309);
  static const danger = Color(0xFFDC2626);
  static const info = primary;

  static const primaryMuted = Color(0xB3FFFFFF);
  static const primaryOverlay = Color(0x142457E6);
  static const headerBackOverlay = Color(0xFFF1F5F9);
  static const successSoft = Color(0xFFECFDF3);
  static const warningSoft = Color(0xFFFFFBEB);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const shadowSoft = Color(0x0D0F172A);
  static const shadowStrong = Color(0x1A0F172A);
  static const navShadow = Color(0x120F172A);
  static const decoration = Color(0x0A0F172A);

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: shadowSoft, blurRadius: 10, offset: Offset(0, 2)),
  ];
}
