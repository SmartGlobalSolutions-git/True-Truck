import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryColor = Color(0xFF002B70);
  static const Color roleBorderColor = Color(0xFF023885);
  static const Color inactiveIndicatorColor = Color(0xFFD9D9D9);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF5D5D5D);
  static const Color textMuted = Color(0xFF757575);
  static const Color termsLinkColor = Color(0xFF00D2AB);

  // Home screen & bottom nav colors
  static const Color appBarBackground = Color(0xFFFEFEFE);
  static const Color brandDarkBlue = Color(0xFF0B2458);
  static const Color brandBrightBlue = Color(0xFF007BFF);
  static const Color ctaBlue = Color(0xFF0055E8);
  static const Color cardShadowColor = Color(0x40000000);
  static const Color statTruckBg = Color(0xFFF0F8FE);
  static const Color statBookingsBg = Color(0xFFFFFAF1);
  static const Color statNewBookingBg = Color(0xFFEDFBF5);
  static const Color statRepliedBg = Color(0xFFF6F1FD);
  static const Color badgeNewBg = Color(0xFFF3CDCD);
  static const Color badgeNewAccent = Color(0xFFDD0408);
  static const Color viewBookingCyan = Color(0xFF00C2FF);
  static const Color logoutRed = Color(0xFFBE000C);
  static const Color legalIntroBg = Color(0xFFEDF2F9);
  static const Color legalCardBorder = Color(0x66C5C6D3);

  static const Color splashTopColor = Color(0xFFEEFDFF);
  static const Color splashBottomColor = Color(0xFFA7D7F1);

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [splashTopColor, splashBottomColor],
    stops: [0.65, 1.0],
  );

  static const Color headlineGradientStart = Color(0xFF00B7BA);
  static const Color headlineGradientMid = Color(0xFF017DFA);

  /// Matches CSS:
  /// conic-gradient(from 180deg at 50% 50%, #00B7BA 0deg, #017DFA 27.69deg, #00B7BA 360deg)
  static const SweepGradient headlineGradient = SweepGradient(
    center: Alignment.center,
    startAngle: 0.0,
    endAngle: math.pi * 2,
    transform: GradientRotation(math.pi / 2),
    colors: [
      headlineGradientStart,
      headlineGradientMid,
      headlineGradientStart,
    ],
    stops: [0.0, 27.69 / 360.0, 1.0],
  );
}
