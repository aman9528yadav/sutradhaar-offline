import 'package:flutter/material.dart';

/// Exact color, typography, and easing tokens extracted from the React source.
@immutable
class SutradhaarTokens {
  const SutradhaarTokens._();

  // Deep Space & Surface Colors
  static const Color bgDeepSpace = Color(0xFF030408);
  static const Color bgDeepSpace85 = Color(0xD9030408);
  static const Color surfaceGlass = Color(0x12FFFFFF);
  static const Color surfaceGlassHover = Color(0x24FFFFFF);
  static const Color borderSubtle = Color(0x26FFFFFF);
  static const Color borderHairline = Color(0x12FFFFFF);
  static const Color trackBackground = Color(0x1AFFFFFF);

  // Amber, Gold & Celestial Accent Tokens
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber200_90 = Color(0xE6FDE68A);
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber300_90 = Color(0xE6FCD34D);
  static const Color amber300_80 = Color(0xCCFCD34D);
  static const Color amber300Border = Color(0x33FCD34D);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color amber400_80 = Color(0xCCFBBF24);
  static const Color amber400Glow = Color(0x40FBBF24);
  static const Color amber500Glow = Color(0x2EF59E0B);
  static const Color amberBadgeBg = Color(0x14FBBF24);

  // Particle & Orbital Spectrum Colors
  static const Color particleAmber = Color(0xFFFBBF24);
  static const Color particleCyan = Color(0xFF38BDF8);
  static const Color particleCyanGlow = Color(0x1738BDF8);
  static const Color particleRose = Color(0xFFF472B6);
  static const Color particleWhite = Color(0xFFFEF3C7);
  static const Color starSlate = Color(0xFFE2E8F0);
  static const Color rose400 = Color(0xFFFB7185);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSlate100 = Color(0xFFF1F5F9);
  static const Color textSlate400 = Color(0xFF94A3B8);

  // Sutradhaar Vector Logo Exact Palette
  static const Color logoSquircleFill = Color(0xFFFAF7F2);
  static const Color logoSquircleStroke = Color(0xFFDFD5C5);
  static const Color logoTopRibbon = Color(0xFFDE7626);
  static const Color logoCenterBar = Color(0xFF18191C);
  static const Color logoBottomRibbon = Color(0xFFF0B537);

  // Exact Easing Functions matching React implementation
  static double easeInOutCubic(double x) {
    final t = x.clamp(0.0, 1.0);
    return t < 0.5
        ? 4.0 * t * t * t
        : 1.0 - ((-2.0 * t + 2.0) * (-2.0 * t + 2.0) * (-2.0 * t + 2.0)) / 2.0;
  }

  static double easeOutExpo(double x) {
    final t = x.clamp(0.0, 1.0);
    if (t == 1.0) return 1.0;
    return 1.0 - _pow2(-10.0 * t);
  }

  static double _pow2(double exponent) {
    return _exp(exponent * 0.6931471805599453);
  }

  static double _exp(double x) {
    double sum = 1.0;
    double term = 1.0;
    for (int i = 1; i <= 18; i++) {
      term *= x / i;
      sum += term;
    }
    return sum;
  }
}
