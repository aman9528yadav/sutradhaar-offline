import 'package:flutter/material.dart';

/// Immutable design tokens matching the Sutradhaar React splash screen palette.
@immutable
class SutradhaarTokens {
  const SutradhaarTokens._();

  // Surface & Gradient Colors
  static const Color surfaceTop = Color(0xFFFFFDF9);
  static const Color surfaceMid = Color(0xFFFBF5EB);
  static const Color surfaceBottom = Color(0xFFF2E6D3);
  static const Color outerCanvas = Color(0xFFF5EFE6);

  // Blueprint & Ambient Glow
  static const Color blueprintDot = Color(0x24B45309); // rgba(180, 83, 9, 0.14)
  static const Color ambientAmberGlow = Color(0x4DFBBF24); // amber-400 at 30%

  // Logo Palette
  static const Color logoCardFill = Color(0xFFFFFDF9);
  static const Color logoCardStroke = Color(0xFFE4D7C5);
  static const Color logoTopOrange = Color(0xFFE07A2B);
  static const Color logoBottomGold = Color(0xFFF5B841);
  static const Color logoCenterCharcoal = Color(0xFF18181B);

  // Vernier Ruler & Laser Needle
  static const Color laserTop = Color(0xFFF97316); // orange-500
  static const Color laserMid = Color(0xFFF59E0B); // amber-500
  static const Color laserGlow = Color(0xD9EA580C); // rgba(234, 88, 12, 0.85)
  static const Color tickMajor = Color(0xCCB45309); // amber-700 / 80%
  static const Color tickMid = Color(0x73B45309); // amber-700 / 45%
  static const Color tickMinor = Color(0x40B45309); // amber-700 / 25%

  // Typography & Badges
  static const Color inkPrimary = Color(0xFF18181B); // zinc-900
  static const Color inkSecondary = Color(0xFF3F3F46); // zinc-700
  static const Color accentOrange = Color(0xFFC2410C); // orange-700
  static const Color underlineOrange = Color(0xFFF97316); // orange-500
  static const Color yearMuted = Color(0x8C78350F); // amber-900 / 55%
  static const Color yearHighlightBg = Color(0x26F59E0B); // amber-500 / 15%
  static const Color progressTrack = Color(0x2678350F); // amber-900 / 15%
  static const Color madeInIndiaInk = Color(0xD9451A03); // amber-950 / 85%

  // Creator Badge Gradient & Border
  static const Color badgeAmberTint = Color(0x33F59E0B); // amber-500 / 20%
  static const Color badgeOrangeTint = Color(0x33F97316); // orange-500 / 20%
  static const Color badgeBorder = Color(0x59D97706); // amber-600 / 35%

  // Layout Constants
  static const double mobileFrameWidth = 412.0;
  static const double mobileFrameHeight = 844.0;
  static const double defaultSpeedMultiplier = 0.5;
  static const List<int> yearMarkers = <int>[
    2023,
    2024,
    2025,
    2026,
    2027,
    2028,
    2029,
    2030,
  ];
}
