import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';

class CalcSoundPlayer {
  static AudioPlayer? _player;

  static Future<void> playClick() async {
    try {
      _player ??= AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);
      await _player!.stop();
      await _player!.play(AssetSource('sounds/calc_click.wav'), volume: 1.0);
    } catch (_) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }
}

class AccentPaletteSpec {
  final String id;
  final String label;
  final Color swatch;
  final Color outerBg;
  final Color frameBg;
  final Color frameBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color pillBg;
  final Color pillHover;
  final Color pillBorder;
  final Color digitBg;
  final Color digitHover;
  final Color opBg;
  final Color opHover;
  final Color opBorder;
  final Color opText;
  final Color primaryBtnBg;
  final Color primaryBtnHover;
  final Color primaryBtnFg;
  final Color accentText;
  final Color accentSoftBg;
  final Color accentSoftBorder;
  final Color accentSoftFg;
  final Color focusBorder;
  final Color inputBg;
  final Color inputBorder;
  final Color inputHint;
  final Color menuBg;
  final Color menuItemActiveBg;
  final Color menuItemActiveFg;
  final Color menuItemActiveBorder;
  final Color menuItemIdleFg;
  final Color expenseActiveBg;
  final Color expenseActiveFg;
  final Color expenseSoftBg;
  final Color expenseSoftBorder;
  final Color expenseAmountText;
  final Color incomeSoftBg;
  final Color incomeSoftBorder;

  const AccentPaletteSpec({
    required this.id,
    required this.label,
    required this.swatch,
    required this.outerBg,
    required this.frameBg,
    required this.frameBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.pillBg,
    required this.pillHover,
    required this.pillBorder,
    required this.digitBg,
    required this.digitHover,
    required this.opBg,
    required this.opHover,
    required this.opBorder,
    required this.opText,
    required this.primaryBtnBg,
    required this.primaryBtnHover,
    required this.primaryBtnFg,
    required this.accentText,
    required this.accentSoftBg,
    required this.accentSoftBorder,
    required this.accentSoftFg,
    required this.focusBorder,
    required this.inputBg,
    required this.inputBorder,
    required this.inputHint,
    required this.menuBg,
    required this.menuItemActiveBg,
    required this.menuItemActiveFg,
    required this.menuItemActiveBorder,
    required this.menuItemIdleFg,
    required this.expenseActiveBg,
    required this.expenseActiveFg,
    required this.expenseSoftBg,
    required this.expenseSoftBorder,
    required this.expenseAmountText,
    required this.incomeSoftBg,
    required this.incomeSoftBorder,
  });
}

class ThemePalettes {
  static AccentPaletteSpec resolve(String accentId, bool isDark) {
    final list = isDark ? _darkPalettes : _lightPalettes;
    return list[accentId] ?? list['emerald']!;
  }

  static List<AccentPaletteSpec> swatches() {
    return [
      _lightPalettes['emerald']!,
      _lightPalettes['indigo']!,
      _lightPalettes['amber']!,
      _lightPalettes['rose']!,
      _lightPalettes['slate']!,
    ];
  }

  static final Map<String, AccentPaletteSpec> _lightPalettes = {
    'emerald': const AccentPaletteSpec(
      id: 'emerald',
      label: 'Emerald',
      swatch: Color(0xFF10B981),
      outerBg: Color(0xFFF2FBF7),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFA7F3D0),
      textPrimary: Color(0xFF06281E),
      textSecondary: Color(0xFF3F6A5B),
      textMuted: Color(0xFF5B8577),
      pillBg: Color(0xFFEAF7F1),
      pillHover: Color(0xFFDAF1E6),
      pillBorder: Color(0xFFCDE9DC),
      digitBg: Color(0xFFF6FCFA),
      digitHover: Color(0xFFE8F6F0),
      opBg: Color(0xFFECFDF5),
      opHover: Color(0xFFD1FAE5),
      opBorder: Color(0xFFA7F3D0),
      opText: Color(0xFF047857),
      primaryBtnBg: Color(0xFF059669),
      primaryBtnHover: Color(0xFF10B981),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF059669),
      accentSoftBg: Color(0x2610B981),
      accentSoftBorder: Color(0x6610B981),
      accentSoftFg: Color(0xFF064E3B),
      focusBorder: Color(0xFF10B981),
      inputBg: Color(0xFFF4FBF7),
      inputBorder: Color(0xFFCDE9DC),
      inputHint: Color(0xFF6D9487),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFECFDF5),
      menuItemActiveFg: Color(0xFF022C22),
      menuItemActiveBorder: Color(0xFFA7F3D0),
      menuItemIdleFg: Color(0xFF1F4739),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'indigo': const AccentPaletteSpec(
      id: 'indigo',
      label: 'Royal Indigo',
      swatch: Color(0xFF6366F1),
      outerBg: Color(0xFFF3F5FF),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFC7D2FE),
      textPrimary: Color(0xFF12163A),
      textSecondary: Color(0xFF48507D),
      textMuted: Color(0xFF6A739E),
      pillBg: Color(0xFFECEFFF),
      pillHover: Color(0xFFDFE4FF),
      pillBorder: Color(0xFFCFD6FF),
      digitBg: Color(0xFFF7F8FF),
      digitHover: Color(0xFFEBEEFF),
      opBg: Color(0xFFEEF2FF),
      opHover: Color(0xFFE0E7FF),
      opBorder: Color(0xFFC7D2FE),
      opText: Color(0xFF4338CA),
      primaryBtnBg: Color(0xFF4F46E5),
      primaryBtnHover: Color(0xFF6366F1),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF4F46E5),
      accentSoftBg: Color(0x266366F1),
      accentSoftBorder: Color(0x666366F1),
      accentSoftFg: Color(0xFF312E81),
      focusBorder: Color(0xFF6366F1),
      inputBg: Color(0xFFF4F6FF),
      inputBorder: Color(0xFFCFD6FF),
      inputHint: Color(0xFF7880AB),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFEEF2FF),
      menuItemActiveFg: Color(0xFF1E1B4B),
      menuItemActiveBorder: Color(0xFFC7D2FE),
      menuItemIdleFg: Color(0xFF28305E),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'amber': const AccentPaletteSpec(
      id: 'amber',
      label: 'Amber Gold',
      swatch: Color(0xFFD97706),
      outerBg: Color(0xFFFDF8EF),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFFDE68A),
      textPrimary: Color(0xFF2B1A04),
      textSecondary: Color(0xFF6E522B),
      textMuted: Color(0xFF8C6E45),
      pillBg: Color(0xFFFAF1E1),
      pillHover: Color(0xFFF4E5C8),
      pillBorder: Color(0xFFEAD3AB),
      digitBg: Color(0xFFFEFBF5),
      digitHover: Color(0xFFF7EDD9),
      opBg: Color(0xFFFFFBEB),
      opHover: Color(0xFFFEF3C7),
      opBorder: Color(0xFFFDE68A),
      opText: Color(0xFF92400E),
      primaryBtnBg: Color(0xFFD97706),
      primaryBtnHover: Color(0xFFF59E0B),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFD97706),
      accentSoftBg: Color(0x26D97706),
      accentSoftBorder: Color(0x66D97706),
      accentSoftFg: Color(0xFF78350F),
      focusBorder: Color(0xFFD97706),
      inputBg: Color(0xFFFCF7ED),
      inputBorder: Color(0xFFEAD3AB),
      inputHint: Color(0xFF9C7E54),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFFFFBEB),
      menuItemActiveFg: Color(0xFF451A03),
      menuItemActiveBorder: Color(0xFFFDE68A),
      menuItemIdleFg: Color(0xFF4D3719),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'rose': const AccentPaletteSpec(
      id: 'rose',
      label: 'Rose Quartz',
      swatch: Color(0xFFE11D48),
      outerBg: Color(0xFFFFF3F6),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFFECDD3),
      textPrimary: Color(0xFF2E0914),
      textSecondary: Color(0xFF754352),
      textMuted: Color(0xFF946070),
      pillBg: Color(0xFFFCE9EE),
      pillHover: Color(0xFFF8D8E1),
      pillBorder: Color(0xFFF2C2CF),
      digitBg: Color(0xFFFFF8FA),
      digitHover: Color(0xFFFAE6EC),
      opBg: Color(0xFFFFF1F2),
      opHover: Color(0xFFFFE4E6),
      opBorder: Color(0xFFFECDD3),
      opText: Color(0xFFBE123C),
      primaryBtnBg: Color(0xFFE11D48),
      primaryBtnHover: Color(0xFFF43F5E),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFE11D48),
      accentSoftBg: Color(0x26E11D48),
      accentSoftBorder: Color(0x66E11D48),
      accentSoftFg: Color(0xFF881337),
      focusBorder: Color(0xFFE11D48),
      inputBg: Color(0xFFFFF5F8),
      inputBorder: Color(0xFFF2C2CF),
      inputHint: Color(0xFFA36F7F),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFFFF1F2),
      menuItemActiveFg: Color(0xFF4C0519),
      menuItemActiveBorder: Color(0xFFFECDD3),
      menuItemIdleFg: Color(0xFF542936),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
    'slate': const AccentPaletteSpec(
      id: 'slate',
      label: 'Slate Mono',
      swatch: Color(0xFF475569),
      outerBg: Color(0xFFF4F6F8),
      frameBg: Color(0xFFFFFFFF),
      frameBorder: Color(0xFFE2E8F0),
      textPrimary: Color(0xFF0F172A),
      textSecondary: Color(0xFF475569),
      textMuted: Color(0xFF64748B),
      pillBg: Color(0xFFEEF1F5),
      pillHover: Color(0xFFE2E7EE),
      pillBorder: Color(0xFFCBD5E1),
      digitBg: Color(0xFFF8FAFC),
      digitHover: Color(0xFFEDF1F6),
      opBg: Color(0xFFF1F5F9),
      opHover: Color(0xFFE2E8F0),
      opBorder: Color(0xFFCBD5E1),
      opText: Color(0xFF1E293B),
      primaryBtnBg: Color(0xFF1E293B),
      primaryBtnHover: Color(0xFF334155),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF334155),
      accentSoftBg: Color(0x26475569),
      accentSoftBorder: Color(0x66475569),
      accentSoftFg: Color(0xFF0F172A),
      focusBorder: Color(0xFF64748B),
      inputBg: Color(0xFFF6F8FA),
      inputBorder: Color(0xFFCBD5E1),
      inputHint: Color(0xFF738296),
      menuBg: Color(0xFFFFFFFF),
      menuItemActiveBg: Color(0xFFF1F5F9),
      menuItemActiveFg: Color(0xFF020617),
      menuItemActiveBorder: Color(0xFFCBD5E1),
      menuItemIdleFg: Color(0xFF334155),
      expenseActiveBg: Color(0xFFDC2626),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0xE6FEF2F2),
      expenseSoftBorder: Color(0xFFFECACA),
      expenseAmountText: Color(0xFFDC2626),
      incomeSoftBg: Color(0xE6ECFDF5),
      incomeSoftBorder: Color(0xFFA7F3D0),
    ),
  };

  static final Map<String, AccentPaletteSpec> _darkPalettes = {
    'emerald': const AccentPaletteSpec(
      id: 'emerald',
      label: 'Emerald',
      swatch: Color(0xFF10B981),
      outerBg: Color(0xFF041712),
      frameBg: Color(0xFF08221A),
      frameBorder: Color(0xFF154738),
      textPrimary: Color(0xFFECFDF5),
      textSecondary: Color(0xBFA7F3D0),
      textMuted: Color(0x996EE7B7),
      pillBg: Color(0xFF0D2F25),
      pillHover: Color(0xFF123D30),
      pillBorder: Color(0xFF154738),
      digitBg: Color(0xFF0A281F),
      digitHover: Color(0xFF0F382B),
      opBg: Color(0xFF022C22),
      opHover: Color(0xFF064E3B),
      opBorder: Color(0x99047857),
      opText: Color(0xFF6EE7B7),
      primaryBtnBg: Color(0xFF10B981),
      primaryBtnHover: Color(0xFF34D399),
      primaryBtnFg: Color(0xFF022C22),
      accentText: Color(0xFF34D399),
      accentSoftBg: Color(0x3310B981),
      accentSoftBorder: Color(0x7310B981),
      accentSoftFg: Color(0xFFA7F3D0),
      focusBorder: Color(0xFF34D399),
      inputBg: Color(0xFF0D2F25),
      inputBorder: Color(0xFF154738),
      inputHint: Color(0x66A7F3D0),
      menuBg: Color(0xFF0B2A20),
      menuItemActiveBg: Color(0xB3064E3B),
      menuItemActiveFg: Color(0xFFD1FAE5),
      menuItemActiveBorder: Color(0x99059669),
      menuItemIdleFg: Color(0xD9D1FAE5),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'indigo': const AccentPaletteSpec(
      id: 'indigo',
      label: 'Royal Indigo',
      swatch: Color(0xFF6366F1),
      outerBg: Color(0xFF090C1F),
      frameBg: Color(0xFF0F1430),
      frameBorder: Color(0xFF242E63),
      textPrimary: Color(0xFFEEF2FF),
      textSecondary: Color(0xBFC7D2FE),
      textMuted: Color(0x99A5B4FC),
      pillBg: Color(0xFF161E45),
      pillHover: Color(0xFF1E2859),
      pillBorder: Color(0xFF242E63),
      digitBg: Color(0xFF121838),
      digitHover: Color(0xFF19224D),
      opBg: Color(0xFF1E1B4B),
      opHover: Color(0xFF312E81),
      opBorder: Color(0x994338CA),
      opText: Color(0xFFA5B4FC),
      primaryBtnBg: Color(0xFF6366F1),
      primaryBtnHover: Color(0xFF818CF8),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFF818CF8),
      accentSoftBg: Color(0x336366F1),
      accentSoftBorder: Color(0x736366F1),
      accentSoftFg: Color(0xFFC7D2FE),
      focusBorder: Color(0xFF818CF8),
      inputBg: Color(0xFF161E45),
      inputBorder: Color(0xFF242E63),
      inputHint: Color(0x66C7D2FE),
      menuBg: Color(0xFF131A3D),
      menuItemActiveBg: Color(0xB3312E81),
      menuItemActiveFg: Color(0xFFE0E7FF),
      menuItemActiveBorder: Color(0x994F46E5),
      menuItemIdleFg: Color(0xD9E0E7FF),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'amber': const AccentPaletteSpec(
      id: 'amber',
      label: 'Amber Gold',
      swatch: Color(0xFFD97706),
      outerBg: Color(0xFF171005),
      frameBg: Color(0xFF221808),
      frameBorder: Color(0xFF4A3512),
      textPrimary: Color(0xFFFFFBEB),
      textSecondary: Color(0xBFFDE68A),
      textMuted: Color(0x99FCD34D),
      pillBg: Color(0xFF2E210C),
      pillHover: Color(0xFF3D2C10),
      pillBorder: Color(0xFF4A3512),
      digitBg: Color(0xFF271B0A),
      digitHover: Color(0xFF36260E),
      opBg: Color(0xFF451A03),
      opHover: Color(0xFF78350F),
      opBorder: Color(0x99B45309),
      opText: Color(0xFFFCD34D),
      primaryBtnBg: Color(0xFFF59E0B),
      primaryBtnHover: Color(0xFFFBBF24),
      primaryBtnFg: Color(0xFF451A03),
      accentText: Color(0xFFFBBF24),
      accentSoftBg: Color(0x33F59E0B),
      accentSoftBorder: Color(0x73F59E0B),
      accentSoftFg: Color(0xFFFDE68A),
      focusBorder: Color(0xFFFBBF24),
      inputBg: Color(0xFF2E210C),
      inputBorder: Color(0xFF4A3512),
      inputHint: Color(0x66FDE68A),
      menuBg: Color(0xFF291D0A),
      menuItemActiveBg: Color(0xB378350F),
      menuItemActiveFg: Color(0xFFFEF3C7),
      menuItemActiveBorder: Color(0x99D97706),
      menuItemIdleFg: Color(0xD9FEF3C7),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'rose': const AccentPaletteSpec(
      id: 'rose',
      label: 'Rose Quartz',
      swatch: Color(0xFFE11D48),
      outerBg: Color(0xFF19070D),
      frameBg: Color(0xFF240B14),
      frameBorder: Color(0xFF521A2D),
      textPrimary: Color(0xFFFFF1F2),
      textSecondary: Color(0xBFFECDD3),
      textMuted: Color(0x99FDA4AF),
      pillBg: Color(0xFF300F1B),
      pillHover: Color(0xFF401524),
      pillBorder: Color(0xFF521A2D),
      digitBg: Color(0xFF290D17),
      digitHover: Color(0xFF381220),
      opBg: Color(0xFF4C0519),
      opHover: Color(0xFF881337),
      opBorder: Color(0x99BE123C),
      opText: Color(0xFFFDA4AF),
      primaryBtnBg: Color(0xFFF43F5E),
      primaryBtnHover: Color(0xFFFB7185),
      primaryBtnFg: Color(0xFFFFFFFF),
      accentText: Color(0xFFFB7185),
      accentSoftBg: Color(0x33F43F5E),
      accentSoftBorder: Color(0x73F43F5E),
      accentSoftFg: Color(0xFFFECDD3),
      focusBorder: Color(0xFFFB7185),
      inputBg: Color(0xFF300F1B),
      inputBorder: Color(0xFF521A2D),
      inputHint: Color(0x66FECDD3),
      menuBg: Color(0xFF2B0E18),
      menuItemActiveBg: Color(0xB3881337),
      menuItemActiveFg: Color(0xFFFFE4E6),
      menuItemActiveBorder: Color(0x99E11D48),
      menuItemIdleFg: Color(0xD9FFE4E6),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
    'slate': const AccentPaletteSpec(
      id: 'slate',
      label: 'Slate Mono',
      swatch: Color(0xFF475569),
      outerBg: Color(0xFF090D14),
      frameBg: Color(0xFF101622),
      frameBorder: Color(0xFF263247),
      textPrimary: Color(0xFFF8FAFC),
      textSecondary: Color(0xBFCBD5E1),
      textMuted: Color(0xA694A3B8),
      pillBg: Color(0xFF182133),
      pillHover: Color(0xFF212D45),
      pillBorder: Color(0xFF263247),
      digitBg: Color(0xFF131B29),
      digitHover: Color(0xFF1B263A),
      opBg: Color(0xFF1E293B),
      opHover: Color(0xFF334155),
      opBorder: Color(0x99475569),
      opText: Color(0xFFE2E8F0),
      primaryBtnBg: Color(0xFFE2E8F0),
      primaryBtnHover: Color(0xFFFFFFFF),
      primaryBtnFg: Color(0xFF020617),
      accentText: Color(0xFFCBD5E1),
      accentSoftBg: Color(0x3364748B),
      accentSoftBorder: Color(0x7394A3B8),
      accentSoftFg: Color(0xFFE2E8F0),
      focusBorder: Color(0xFF94A3B8),
      inputBg: Color(0xFF182133),
      inputBorder: Color(0xFF263247),
      inputHint: Color(0x66CBD5E1),
      menuBg: Color(0xFF151D2E),
      menuItemActiveBg: Color(0xB3334155),
      menuItemActiveFg: Color(0xFFFFFFFF),
      menuItemActiveBorder: Color(0x9964748B),
      menuItemIdleFg: Color(0xD9E2E8F0),
      expenseActiveBg: Color(0xFFEF4444),
      expenseActiveFg: Color(0xFFFFFFFF),
      expenseSoftBg: Color(0x80450A0A),
      expenseSoftBorder: Color(0xB3991B1B),
      expenseAmountText: Color(0xFFF87171),
      incomeSoftBg: Color(0x80022C22),
      incomeSoftBorder: Color(0xB3047857),
    ),
  };
}

class NumberFormatter {
  static String formatNumberRaw(double numVal, String precision) {
    if (!numVal.isFinite) return 'Error';
    if (numVal == 0.0) return '0';
    if (numVal.abs() > 1e13) {
      final expStr = numVal.toStringAsExponential(4);
      return expStr;
    }

    if (precision != 'auto') {
      final places = int.tryParse(precision);
      if (places != null && places >= 0 && places <= 8) {
        final factor = math.pow(10, places).toDouble();
        final fixed = (numVal * factor).round() / factor;
        if (places == 0) {
          return fixed.round().toString();
        }
        var asStr = fixed.toStringAsFixed(places);
        if (asStr.contains('.')) {
          asStr = asStr.replaceFirst(RegExp(r'0+$'), '');
          asStr = asStr.replaceFirst(RegExp(r'\.$'), '');
        }
        if (asStr == '-0') return '0';
        return asStr;
      }
    }

    final rounded = (numVal * 1e8).round() / 1e8;
    if (rounded.abs() < 1e-8) return '0';
    if ((rounded - rounded.roundToDouble()).abs() < 1e-9) {
      final intVal = rounded.round();
      return intVal.toString();
    }
    var asStr = rounded.toString();
    if (asStr.contains('e') || asStr.contains('E')) return asStr;
    if (asStr.contains('.')) {
      asStr = asStr.replaceFirst(RegExp(r'0+$'), '');
      asStr = asStr.replaceFirst(RegExp(r'\.$'), '');
    }
    return asStr == '-0' ? '0' : asStr;
  }

  static String formatGroupedNumber(String rawStr, NumberGrouping grouping) {
    if (rawStr.isEmpty ||
        rawStr == 'Error' ||
        rawStr.contains('e') ||
        rawStr.contains('E')) {
      return rawStr;
    }

    final isNeg = rawStr.startsWith('-');
    final unsigned = isNeg ? rawStr.substring(1) : rawStr;
    final dotIdx = unsigned.indexOf('.');
    final intPart = dotIdx >= 0 ? unsigned.substring(0, dotIdx) : unsigned;
    final decPart = dotIdx >= 0 ? unsigned.substring(dotIdx) : '';

    if (!RegExp(r'^\d+$').hasMatch(intPart)) return rawStr;
    if (intPart.length > 15) return rawStr;

    final groupedInt = grouping == NumberGrouping.indian
        ? _groupIndian(intPart)
        : _groupInternational(intPart);

    return '${isNeg ? '-' : ''}$groupedInt$decPart';
  }

  static String _groupInternational(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final firstGroupLen = digits.length % 3;
    var index = 0;
    if (firstGroupLen > 0) {
      buffer.write(digits.substring(0, firstGroupLen));
      index = firstGroupLen;
    }
    while (index < digits.length) {
      if (buffer.isNotEmpty) buffer.write(',');
      buffer.write(digits.substring(index, index + 3));
      index += 3;
    }
    return buffer.toString();
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rem = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rem.length > 2) {
      groups.add(rem.substring(rem.length - 2));
      rem = rem.substring(0, rem.length - 2);
    }
    if (rem.isNotEmpty) {
      groups.add(rem);
    }
    return '${groups.reversed.join(',')},$lastThree';
  }

  static String formatSignedCurrency(double amount, NumberGrouping grouping) {
    final safeVal = amount.isFinite ? amount : 0.0;
    final isNeg = safeVal < -0.004;
    final absFixed = safeVal.abs().toStringAsFixed(2);
    final grouped = formatGroupedNumber(absFixed, grouping);
    return isNeg ? '−₹$grouped' : '₹$grouped';
  }
}
