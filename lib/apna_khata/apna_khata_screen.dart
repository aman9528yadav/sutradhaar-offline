// Combined Apna Khata Pro Flutter App (Parts 1 + 2 + 3)
// Place this file at `lib/main.dart` and pair with `pubspec.yaml`.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// CONSTANTS & KEYS
// ============================================================================

const String kKhataStorageKey = 'apna_khata_pro_state_v2';
const Duration kThemeTransitionDuration = Duration(milliseconds: 260);
const Duration kSurfaceTransitionDuration = Duration(milliseconds: 300);
const Duration kToastDuration = Duration(milliseconds: 2800);

// ============================================================================
// ENUMS & DATA MODELS
// ============================================================================

enum PartyType { customer, supplier }

enum EntryType { gave, got }

enum PaymentMode { cash, upi, bank, cheque }

extension PaymentModeX on PaymentMode {
  String get label {
    switch (this) {
      case PaymentMode.cash:
        return 'Cash';
      case PaymentMode.upi:
        return 'UPI';
      case PaymentMode.bank:
        return 'Bank';
      case PaymentMode.cheque:
        return 'Cheque';
    }
  }

  static PaymentMode fromLabel(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'upi':
        return PaymentMode.upi;
      case 'bank':
        return PaymentMode.bank;
      case 'cheque':
        return PaymentMode.cheque;
      case 'cash':
      default:
        return PaymentMode.cash;
    }
  }
}

enum MainTab { parties, cashbook, reports, more }

enum PartyFilter { all, receivable, payable, settled, overdue }

enum ReportPeriod { d7, d30, all }

enum KhataThemeMode { emeraldLight, emeraldDark }

enum ToastTone { success, info, warning }

class LedgerEntry {
  final String id;
  final String partyId;
  final EntryType type;
  final double amount;
  final String note;
  final String date;
  final String time;
  final PaymentMode mode;
  final String? billNo;
  final String? dueDate;
  final bool settled;

  const LedgerEntry({
    required this.id,
    required this.partyId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    required this.time,
    required this.mode,
    this.billNo,
    this.dueDate,
    this.settled = false,
  });

  LedgerEntry copyWith({
    String? id,
    String? partyId,
    EntryType? type,
    double? amount,
    String? note,
    String? date,
    String? time,
    PaymentMode? mode,
    String? billNo,
    String? dueDate,
    bool? settled,
  }) {
    return LedgerEntry(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      time: time ?? this.time,
      mode: mode ?? this.mode,
      billNo: billNo ?? this.billNo,
      dueDate: dueDate ?? this.dueDate,
      settled: settled ?? this.settled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'partyId': partyId,
        'type': type.name,
        'amount': amount,
        'note': note,
        'date': date,
        'time': time,
        'mode': mode.label,
        if (billNo != null) 'billNo': billNo,
        if (dueDate != null) 'dueDate': dueDate,
        'settled': settled,
      };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: (json['id'] ?? '').toString(),
      partyId: (json['partyId'] ?? '').toString(),
      type: (json['type']?.toString() == 'got') ? EntryType.got : EntryType.gave,
      amount: ((json['amount'] ?? 0) as num).toDouble(),
      note: (json['note'] ?? '').toString(),
      date: (json['date'] ?? KhataFormatters.todayIso()).toString(),
      time: (json['time'] ?? KhataFormatters.nowTimeFormatted()).toString(),
      mode: PaymentModeX.fromLabel(json['mode']?.toString()),
      billNo: json['billNo']?.toString(),
      dueDate: json['dueDate']?.toString(),
      settled: json['settled'] == true,
    );
  }
}

class Party {
  final String id;
  final String name;
  final String phone;
  final PartyType type;
  final String? gstin;
  final String? address;
  final double? creditLimit;
  final String createdAt;

  const Party({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.gstin,
    this.address,
    this.creditLimit,
    required this.createdAt,
  });

  Party copyWith({
    String? id,
    String? name,
    String? phone,
    PartyType? type,
    String? gstin,
    String? address,
    double? creditLimit,
    String? createdAt,
  }) {
    return Party(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      creditLimit: creditLimit ?? this.creditLimit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'type': type.name,
        if (gstin != null) 'gstin': gstin,
        if (address != null) 'address': address,
        if (creditLimit != null) 'creditLimit': creditLimit,
        'createdAt': createdAt,
      };

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      type: (json['type']?.toString() == 'supplier')
          ? PartyType.supplier
          : PartyType.customer,
      gstin: json['gstin']?.toString(),
      address: json['address']?.toString(),
      creditLimit:
          json['creditLimit'] != null ? ((json['creditLimit'] as num)).toDouble() : null,
      createdAt: (json['createdAt'] ?? KhataFormatters.todayIso()).toString(),
    );
  }
}

class CashbookEntry {
  final String id;
  final String type;
  final double amount;
  final String category;
  final String note;
  final String date;
  final String time;
  final PaymentMode mode;
  final String? partyName;

  const CashbookEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.time,
    required this.mode,
    this.partyName,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'category': category,
        'note': note,
        'date': date,
        'time': time,
        'mode': mode.label,
        if (partyName != null) 'partyName': partyName,
      };

  factory CashbookEntry.fromJson(Map<String, dynamic> json) {
    return CashbookEntry(
      id: (json['id'] ?? '').toString(),
      type: (json['type']?.toString() == 'out') ? 'out' : 'in',
      amount: ((json['amount'] ?? 0) as num).toDouble(),
      category: (json['category'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      date: (json['date'] ?? KhataFormatters.todayIso()).toString(),
      time: (json['time'] ?? KhataFormatters.nowTimeFormatted()).toString(),
      mode: PaymentModeX.fromLabel(json['mode']?.toString()),
      partyName: json['partyName']?.toString(),
    );
  }
}

class BusinessProfile {
  final String businessName;
  final String ownerName;
  final String phone;
  final String upiId;
  final String gstin;
  final String address;
  final String currency;
  final int defaultReminderDays;

  const BusinessProfile({
    this.businessName = '',
    this.ownerName = '',
    this.phone = '',
    this.upiId = '',
    this.gstin = '',
    this.address = '',
    this.currency = '₹',
    this.defaultReminderDays = 7,
  });

  BusinessProfile copyWith({
    String? businessName,
    String? ownerName,
    String? phone,
    String? upiId,
    String? gstin,
    String? address,
    String? currency,
    int? defaultReminderDays,
  }) {
    return BusinessProfile(
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      upiId: upiId ?? this.upiId,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      currency: currency ?? this.currency,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'ownerName': ownerName,
        'phone': phone,
        'upiId': upiId,
        'gstin': gstin,
        'address': address,
        'currency': currency,
        'defaultReminderDays': defaultReminderDays,
      };

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      businessName: (json['businessName'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      upiId: (json['upiId'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      currency: (json['currency'] ?? '₹').toString(),
      defaultReminderDays: (json['defaultReminderDays'] as num?)?.toInt() ?? 7,
    );
  }
}

class StaffMember {
  final String id;
  final String name;
  final String role;
  final String phone;
  final bool active;

  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.active,
  });

  StaffMember copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    bool? active,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'phone': phone,
        'active': active,
      };

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role']?.toString() == 'Manager') ? 'Manager' : 'Staff',
      phone: (json['phone'] ?? '').toString(),
      active: json['active'] != false,
    );
  }
}

class PartyBalanceInfo {
  final double net;
  final double gaveTotal;
  final double gotTotal;
  final String lastEntryDate;
  final double overdueAmount;
  final String? nextDueDate;

  const PartyBalanceInfo({
    required this.net,
    required this.gaveTotal,
    required this.gotTotal,
    required this.lastEntryDate,
    required this.overdueAmount,
    this.nextDueDate,
  });
}

class SummaryStats {
  final double toReceive;
  final double toPay;
  final int overdueCount;
  final double cashInTotal;
  final double cashOutTotal;
  final double netCashInHand;
  final double todayIn;
  final double todayOut;

  const SummaryStats({
    required this.toReceive,
    required this.toPay,
    required this.overdueCount,
    required this.cashInTotal,
    required this.cashOutTotal,
    required this.netCashInHand,
    required this.todayIn,
    required this.todayOut,
  });
}

class DeletedSnapshot {
  final String label;
  final List<LedgerEntry> entries;
  final List<CashbookEntry> cashbook;
  final List<Party> parties;

  const DeletedSnapshot({
    required this.label,
    required this.entries,
    required this.cashbook,
    required this.parties,
  });
}

class ToastMessage {
  final int id;
  final String text;
  final ToastTone tone;

  const ToastMessage({
    required this.id,
    required this.text,
    this.tone = ToastTone.success,
  });
}

// ============================================================================
// FORMATTING & DATE HELPERS
// ============================================================================

class KhataFormatters {
  static String twoDigits(int n) => n.toString().padLeft(2, '0');

  static String todayIso() {
    final now = DateTime.now();
    return '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)}';
  }

  static String daysAheadIso(int days) {
    final dt = DateTime.now().add(Duration(days: days));
    return '${dt.year}-${twoDigits(dt.month)}-${twoDigits(dt.day)}';
  }

  static String nowTimeFormatted() {
    final now = DateTime.now();
    final hour24 = now.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '${twoDigits(hour12)}:${twoDigits(now.minute)} $period';
  }

  static String formatInr(double amount, {bool showSign = false}) {
    final isNeg = amount < 0;
    final absVal = amount.abs();
    final whole = absVal % 1 == 0;
    final fixed = whole ? absVal.round().toString() : absVal.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : null;

    String grouped;
    if (intPart.length <= 3) {
      grouped = intPart;
    } else {
      final last3 = intPart.substring(intPart.length - 3);
      var rest = intPart.substring(0, intPart.length - 3);
      final chunks = <String>[];
      while (rest.length > 2) {
        chunks.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) chunks.insert(0, rest);
      grouped = '${chunks.join(',')},$last3';
    }

    final numberStr = decPart != null ? '$grouped.$decPart' : grouped;
    if (showSign && amount != 0) {
      return '${amount > 0 ? '+' : '-'}₹$numberStr';
    }
    return '${isNeg ? '-' : ''}₹$numberStr';
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static DateTime? parseIsoDate(String? iso) {
    if (iso == null || iso.trim().isEmpty) return null;
    final parts = iso.trim().split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static String formatShortDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = parseIsoDate(iso);
    if (dt == null) return iso;
    return '${twoDigits(dt.day)} ${_months[dt.month - 1]}';
  }

  static int? daysDiffFromToday(String? iso) {
    final dt = parseIsoDate(iso);
    if (dt == null) return null;
    final now = DateTime.now();
    final targetMidnight = DateTime(dt.year, dt.month, dt.day);
    final todayMidnight = DateTime(now.year, now.month, now.day);
    return targetMidnight.difference(todayMidnight).inDays;
  }

  static String csvEscape(String raw) {
    final safe = raw.replaceAll('"', '""');
    return '"$safe"';
  }
}

// ============================================================================
// DESIGN TOKENS (EMERALD LIGHT & EMERALD DARK)
// ============================================================================

class KhataThemeTokens {
  final KhataThemeMode mode;
  final bool isDark;
  final Color outerBackground;
  final Color shellBackground;
  final Color headerBackground;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color inputBackground;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentPrimary;
  final Color accentHover;
  final Color accentSoftBg;
  final Color accentSoftText;
  final Color onAccent;
  final Color positiveText;
  final Color negativeText;
  final Color negativeSoftBg;
  final Color negativeSoftText;
  final Color warningText;
  final Color warningSoftBg;
  final Color warningSoftText;
  final Color amberBadgeBg;
  final Color amberBadgeText;

  const KhataThemeTokens._({
    required this.mode,
    required this.isDark,
    required this.outerBackground,
    required this.shellBackground,
    required this.headerBackground,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.inputBackground,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentPrimary,
    required this.accentHover,
    required this.accentSoftBg,
    required this.accentSoftText,
    required this.onAccent,
    required this.positiveText,
    required this.negativeText,
    required this.negativeSoftBg,
    required this.negativeSoftText,
    required this.warningText,
    required this.warningSoftBg,
    required this.warningSoftText,
    required this.amberBadgeBg,
    required this.amberBadgeText,
  });

  factory KhataThemeTokens.fromMode(KhataThemeMode mode) {
    if (mode == KhataThemeMode.emeraldDark) {
      return const KhataThemeTokens._(
        mode: KhataThemeMode.emeraldDark,
        isDark: true,
        outerBackground: Color(0xFF03140E),
        shellBackground: Color(0xFF06281E),
        headerBackground: Color(0xFF073125),
        surfaceCard: Color(0xFF09382B),
        surfaceElevated: Color(0xFF0D4233),
        surfaceMuted: Color(0xFF051F17),
        inputBackground: Color(0xFF051F17),
        borderSubtle: Color(0xFF134E3C),
        borderStrong: Color(0xFF1D6B53),
        textPrimary: Color(0xFFECFDF5),
        textSecondary: Color(0xFFA7F3D0),
        textMuted: Color(0xFF6EE7B7),
        accentPrimary: Color(0xFF059669),
        accentHover: Color(0xFF047857),
        accentSoftBg: Color(0xFF0D4233),
        accentSoftText: Color(0xFFA7F3D0),
        onAccent: Color(0xFFFFFFFF),
        positiveText: Color(0xFF10B981),
        negativeText: Color(0xFFF43F5E),
        negativeSoftBg: Color(0xFF4C0519),
        negativeSoftText: Color(0xFFFDA4AF),
        warningText: Color(0xFFFBBF24),
        warningSoftBg: Color(0xFF451A03),
        warningSoftText: Color(0xFFFCD34D),
        amberBadgeBg: Color(0xFF451A03),
        amberBadgeText: Color(0xFFFCD34D),
      );
    }

    return const KhataThemeTokens._(
      mode: KhataThemeMode.emeraldLight,
      isDark: false,
      outerBackground: Color(0xFFF0FDF4),
      shellBackground: Color(0xFFFFFFFF),
      headerBackground: Color(0xFFFFFFFF),
      surfaceCard: Color(0xFFFFFFFF),
      surfaceElevated: Color(0xFFF0FDF4),
      surfaceMuted: Color(0xFFDCFCE7),
      inputBackground: Color(0xFFFFFFFF),
      borderSubtle: Color(0xFFD1FAE5),
      borderStrong: Color(0xFFA7F3D0),
      textPrimary: Color(0xFF022C22),
      textSecondary: Color(0xFF065F46),
      textMuted: Color(0xFF047857),
      accentPrimary: Color(0xFF059669),
      accentHover: Color(0xFF047857),
      accentSoftBg: Color(0xFFECFDF5),
      accentSoftText: Color(0xFF065F46),
      onAccent: Color(0xFFFFFFFF),
      positiveText: Color(0xFF059669),
      negativeText: Color(0xFFE11D48),
      negativeSoftBg: Color(0xFFFFE4E6),
      negativeSoftText: Color(0xFFBE123C),
      warningText: Color(0xFFD97706),
      warningSoftBg: Color(0xFFFEF3C7),
      warningSoftText: Color(0xFF92400E),
      amberBadgeBg: Color(0xFFFEF3C7),
      amberBadgeText: Color(0xFF92400E),
    );
  }

  ThemeData toMaterialTheme() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: outerBackground,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accentPrimary,
        onPrimary: onAccent,
        secondary: accentSoftText,
        onSecondary: shellBackground,
        error: negativeText,
        onError: Colors.white,
        surface: shellBackground,
        onSurface: textPrimary,
      ),
      fontFamily: 'Roboto',
    );
  }
}

// ============================================================================
// SAFE NON-BLOCKING SOUND & HAPTIC HELPER
// ============================================================================

class KhataFeedback {
  static Future<void> tapSelection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> tapLight() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> success() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> warningOrDelete() async {
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {
      try {
        await HapticFeedback.vibrate();
      } catch (_) {}
    }
  }
}

// ============================================================================
// UNIVERSAL ICON RESOLVER (LUCIDE FIRST + FALLBACK)
// ============================================================================

class KhataIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const KhataIcon({
    super.key,
    required this.name,
    required this.size,
    required this.color,
  });

  static IconData _resolveLucide(String key) {
    switch (key) {
      case 'IndianRupee':
        return LucideIcons.indianRupee;
      case 'Building2':
        return LucideIcons.building2;
      case 'Users':
        return LucideIcons.users;
      case 'Wallet':
        return LucideIcons.wallet;
      case 'BarChart3':
        return LucideIcons.barChart3;
      case 'MoreHorizontal':
        return LucideIcons.moreHorizontal;
      case 'Plus':
        return LucideIcons.plus;
      case 'ChevronRight':
        return LucideIcons.chevronRight;
      case 'CheckCircle2':
        return LucideIcons.checkCircle2;
      case 'Undo2':
        return LucideIcons.undo2;
      case 'UserCheck':
        return LucideIcons.userCheck;
      case 'Search':
        return LucideIcons.search;
      case 'Phone':
        return LucideIcons.phone;
      case 'MessageSquare':
        return LucideIcons.messageSquare;
      case 'Bell':
        return LucideIcons.bell;
      case 'ArrowUpRight':
        return LucideIcons.arrowUpRight;
      case 'ArrowDownLeft':
        return LucideIcons.arrowDownLeft;
      case 'Calendar':
        return LucideIcons.calendar;
      case 'FileText':
        return LucideIcons.fileText;
      case 'Download':
        return LucideIcons.download;
      case 'QrCode':
        return LucideIcons.qrCode;
      case 'Edit3':
        return LucideIcons.edit3;
      case 'Trash2':
        return LucideIcons.trash2;
      case 'Check':
        return LucideIcons.check;
      case 'X':
        return LucideIcons.x;
      case 'Clock':
        return LucideIcons.clock;
      case 'ShieldCheck':
        return LucideIcons.shieldCheck;
      case 'Copy':
        return LucideIcons.copy;
      case 'Share2':
        return LucideIcons.share2;
      case 'UserPlus':
        return LucideIcons.userPlus;
      case 'ChevronDown':
        return LucideIcons.chevronDown;
      case 'Sun':
        return LucideIcons.sun;
      case 'Moon':
        return LucideIcons.moon;
      default:
        return LucideIcons.circle;
    }
  }

  static IconData _resolveFallback(String key) {
    switch (key) {
      case 'Building2':
        return Icons.business_rounded;
      case 'Users':
        return Icons.people_alt_rounded;
      case 'Wallet':
        return Icons.account_balance_wallet_rounded;
      case 'BarChart3':
        return Icons.bar_chart_rounded;
      case 'MoreHorizontal':
        return Icons.more_horiz_rounded;
      case 'Plus':
        return Icons.add_rounded;
      case 'ChevronRight':
        return Icons.chevron_right_rounded;
      case 'CheckCircle2':
        return Icons.check_circle_rounded;
      case 'Undo2':
        return Icons.undo_rounded;
      case 'UserCheck':
        return Icons.verified_user_rounded;
      case 'Search':
        return Icons.search_rounded;
      case 'Phone':
        return Icons.call_rounded;
      case 'MessageSquare':
        return Icons.chat_rounded;
      case 'Bell':
        return Icons.notifications_rounded;
      case 'ArrowUpRight':
        return Icons.north_east_rounded;
      case 'ArrowDownLeft':
        return Icons.south_west_rounded;
      case 'Calendar':
        return Icons.calendar_today_rounded;
      case 'FileText':
        return Icons.description_rounded;
      case 'Download':
        return Icons.download_rounded;
      case 'QrCode':
        return Icons.qr_code_2_rounded;
      case 'Edit3':
        return Icons.edit_rounded;
      case 'Trash2':
        return Icons.delete_outline_rounded;
      case 'X':
        return Icons.close_rounded;
      case 'Clock':
        return Icons.schedule_rounded;
      case 'ShieldCheck':
        return Icons.verified_rounded;
      case 'Copy':
        return Icons.copy_rounded;
      case 'Share2':
        return Icons.share_rounded;
      case 'UserPlus':
        return Icons.person_add_alt_1_rounded;
      case 'ChevronDown':
        return Icons.keyboard_arrow_down_rounded;
      case 'Sun':
        return Icons.wb_sunny_rounded;
      case 'Moon':
        return Icons.nightlight_round;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = _resolveLucide(name);
    if (primary.fontFamily != null) {
      return Icon(primary, size: size, color: color);
    }
    return Icon(_resolveFallback(name), size: size, color: color);
  }
}

// ============================================================================
// APPLICATION STATE CONTROLLER
// ============================================================================

class KhataController extends ChangeNotifier {
  KhataThemeMode _themeMode = KhataThemeMode.emeraldLight;
  bool _themeFading = false;
  Timer? _themeFadeTimer;

  MainTab _activeTab = MainTab.parties;
  PartyType _partySegment = PartyType.customer;
  PartyFilter _partyFilter = PartyFilter.all;
  String _searchQuery = '';
  String? _selectedPartyId;
  ReportPeriod _reportPeriod = ReportPeriod.d30;
  PaymentMode? _cashFilterMode;

  BusinessProfile _business = const BusinessProfile();
  List<Party> _parties = const [];
  List<LedgerEntry> _entries = const [];
  List<CashbookEntry> _cashbook = const [];
  List<StaffMember> _staff = const [];

  DeletedSnapshot? _deletedSnapshot;
  final List<ToastMessage> _toasts = [];
  int _toastCounter = 1;
  final Map<int, Timer> _toastTimers = {};

  KhataThemeMode get themeMode => _themeMode;
  bool get themeFading => _themeFading;
  MainTab get activeTab => _activeTab;
  PartyType get partySegment => _partySegment;
  PartyFilter get partyFilter => _partyFilter;
  String get searchQuery => _searchQuery;
  String? get selectedPartyId => _selectedPartyId;
  ReportPeriod get reportPeriod => _reportPeriod;
  PaymentMode? get cashFilterMode => _cashFilterMode;

  BusinessProfile get business => _business;
  List<Party> get parties => List.unmodifiable(_parties);
  List<LedgerEntry> get entries => List.unmodifiable(_entries);
  List<CashbookEntry> get cashbook => List.unmodifiable(_cashbook);
  List<StaffMember> get staff => List.unmodifiable(_staff);

  DeletedSnapshot? get deletedSnapshot => _deletedSnapshot;
  List<ToastMessage> get toasts => List.unmodifiable(_toasts);

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kKhataStorageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      if (decoded['business'] is Map<String, dynamic>) {
        _business = BusinessProfile.fromJson(decoded['business'] as Map<String, dynamic>);
      }
      if (decoded['parties'] is List) {
        _parties = (decoded['parties'] as List)
            .whereType<Map<String, dynamic>>()
            .map(Party.fromJson)
            .toList();
      }
      if (decoded['entries'] is List) {
        _entries = (decoded['entries'] as List)
            .whereType<Map<String, dynamic>>()
            .map(LedgerEntry.fromJson)
            .toList();
      }
      if (decoded['cashbook'] is List) {
        _cashbook = (decoded['cashbook'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CashbookEntry.fromJson)
            .toList();
      }
      if (decoded['staff'] is List) {
        _staff = (decoded['staff'] as List)
            .whereType<Map<String, dynamic>>()
            .map(StaffMember.fromJson)
            .toList();
      }
      if (decoded['themeMode']?.toString() == 'emeraldDark') {
        _themeMode = KhataThemeMode.emeraldDark;
      } else if (decoded['themeMode']?.toString() == 'emeraldLight') {
        _themeMode = KhataThemeMode.emeraldLight;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'business': _business.toJson(),
        'parties': _parties.map((p) => p.toJson()).toList(),
        'entries': _entries.map((e) => e.toJson()).toList(),
        'cashbook': _cashbook.map((c) => c.toJson()).toList(),
        'staff': _staff.map((s) => s.toJson()).toList(),
        'themeMode': _themeMode.name,
      });
      await prefs.setString(kKhataStorageKey, payload);
    } catch (_) {}
  }

  void pushToast(String text, {ToastTone tone = ToastTone.success}) {
    final id = _toastCounter++;
    final updated = [..._toasts];
    if (updated.length >= 3) {
      final removed = updated.removeAt(0);
      _toastTimers.remove(removed.id)?.cancel();
    }
    updated.add(ToastMessage(id: id, text: text, tone: tone));
    _toasts
      ..clear()
      ..addAll(updated);
    notifyListeners();

    _toastTimers[id] = Timer(kToastDuration, () {
      _toastTimers.remove(id);
      _toasts.removeWhere((item) => item.id == id);
      notifyListeners();
    });
  }

  void _triggerUndoSnapshot(String label) {
    _deletedSnapshot = DeletedSnapshot(
      label: label,
      entries: List<LedgerEntry>.from(_entries),
      cashbook: List<CashbookEntry>.from(_cashbook),
      parties: List<Party>.from(_parties),
    );
  }

  void undoDelete() {
    final snap = _deletedSnapshot;
    if (snap == null) return;
    _entries = List<LedgerEntry>.from(snap.entries);
    _cashbook = List<CashbookEntry>.from(snap.cashbook);
    _parties = List<Party>.from(snap.parties);
    _deletedSnapshot = null;
    KhataFeedback.success();
    pushToast('Restored: ${snap.label}', tone: ToastTone.info);
    _persistToStorage();
    notifyListeners();
  }

  void toggleTheme() {
    KhataFeedback.success();
    _themeFading = true;
    _themeMode = _themeMode == KhataThemeMode.emeraldLight
        ? KhataThemeMode.emeraldDark
        : KhataThemeMode.emeraldLight;
    notifyListeners();
    _persistToStorage();

    _themeFadeTimer?.cancel();
    _themeFadeTimer = Timer(kThemeTransitionDuration, () {
      _themeFading = false;
      notifyListeners();
    });
  }

  void setActiveTab(MainTab tab) {
    KhataFeedback.tapSelection();
    _activeTab = tab;
    notifyListeners();
  }

  void setPartySegment(PartyType segment) {
    KhataFeedback.tapSelection();
    _partySegment = segment;
    _partyFilter = PartyFilter.all;
    notifyListeners();
  }

  void setPartyFilter(PartyFilter filter) {
    KhataFeedback.tapSelection();
    _partyFilter = filter;
    notifyListeners();
  }

  void toggleSummaryFilter({required PartyType targetSegment, required PartyFilter filter}) {
    KhataFeedback.tapLight();
    _partySegment = targetSegment;
    _partyFilter = _partyFilter == filter ? PartyFilter.all : filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectParty(String? partyId) {
    KhataFeedback.tapLight();
    _selectedPartyId = partyId;
    notifyListeners();
  }

  void setReportPeriod(ReportPeriod period) {
    KhataFeedback.tapSelection();
    _reportPeriod = period;
    notifyListeners();
  }

  void setCashFilterMode(PaymentMode? mode) {
    KhataFeedback.tapSelection();
    _cashFilterMode = mode;
    notifyListeners();
  }

  Map<String, PartyBalanceInfo> get partyBalances {
    final map = <String, PartyBalanceInfo>{};
    final gaveMap = <String, double>{};
    final gotMap = <String, double>{};
    final lastDateMap = <String, String>{};
    final overdueMap = <String, double>{};
    final nextDueMap = <String, String?>{};

    for (final p in _parties) {
      gaveMap[p.id] = 0;
      gotMap[p.id] = 0;
      lastDateMap[p.id] = p.createdAt;
      overdueMap[p.id] = 0;
      nextDueMap[p.id] = null;
    }

    final partyById = {for (final p in _parties) p.id: p};

    for (final e in _entries) {
      if (!partyById.containsKey(e.partyId)) continue;
      if (e.type == EntryType.gave) {
        gaveMap[e.partyId] = (gaveMap[e.partyId] ?? 0) + e.amount;
      } else {
        gotMap[e.partyId] = (gotMap[e.partyId] ?? 0) + e.amount;
      }

      final prevLast = lastDateMap[e.partyId] ?? '';
      if (e.date.compareTo(prevLast) >= 0) {
        lastDateMap[e.partyId] = e.date;
      }

      if (e.dueDate != null && !e.settled) {
        final diff = KhataFormatters.daysDiffFromToday(e.dueDate);
        if (diff != null && diff < 0) {
          overdueMap[e.partyId] = (overdueMap[e.partyId] ?? 0) + e.amount;
        }
        final currentNext = nextDueMap[e.partyId];
        if (currentNext == null || e.dueDate!.compareTo(currentNext) < 0) {
          nextDueMap[e.partyId] = e.dueDate;
        }
      }
    }

    for (final p in _parties) {
      final gave = gaveMap[p.id] ?? 0;
      final got = gotMap[p.id] ?? 0;
      final net = p.type == PartyType.customer ? (gave - got) : (got - gave);
      map[p.id] = PartyBalanceInfo(
        net: net,
        gaveTotal: gave,
        gotTotal: got,
        lastEntryDate: lastDateMap[p.id] ?? p.createdAt,
        overdueAmount: overdueMap[p.id] ?? 0,
        nextDueDate: nextDueMap[p.id],
      );
    }

    return map;
  }

  SummaryStats get summaryStats {
    final balances = partyBalances;
    double toReceive = 0;
    double toPay = 0;
    int overdueCount = 0;

    for (final p in _parties) {
      final info = balances[p.id];
      final bal = info?.net ?? 0;
      if (p.type == PartyType.customer) {
        if (bal > 0) {
          toReceive += bal;
        } else if (bal < 0) {
          toPay += bal.abs();
        }
      } else {
        if (bal > 0) {
          toPay += bal;
        } else if (bal < 0) {
          toReceive += bal.abs();
        }
      }
      if ((info?.overdueAmount ?? 0) > 0 && bal != 0) {
        overdueCount += 1;
      }
    }

    double cashInTotal = 0;
    double cashOutTotal = 0;
    double todayIn = 0;
    double todayOut = 0;
    final today = KhataFormatters.todayIso();

    for (final c in _cashbook) {
      if (c.type == 'in') {
        cashInTotal += c.amount;
        if (c.date == today) todayIn += c.amount;
      } else {
        cashOutTotal += c.amount;
        if (c.date == today) todayOut += c.amount;
      }
    }

    return SummaryStats(
      toReceive: toReceive,
      toPay: toPay,
      overdueCount: overdueCount,
      cashInTotal: cashInTotal,
      cashOutTotal: cashOutTotal,
      netCashInHand: cashInTotal - cashOutTotal,
      todayIn: todayIn,
      todayOut: todayOut,
    );
  }

  List<Party> get filteredParties {
    final balances = partyBalances;
    final q = _searchQuery.trim().toLowerCase();

    final list = _parties.where((p) {
      if (p.type != _partySegment) return false;
      final bal = balances[p.id]?.net ?? 0;
      final overdue = balances[p.id]?.overdueAmount ?? 0;

      if (_partyFilter == PartyFilter.receivable && !(bal > 0)) return false;
      if (_partyFilter == PartyFilter.payable && !(bal < 0)) return false;
      if (_partyFilter == PartyFilter.settled && bal != 0) return false;
      if (_partyFilter == PartyFilter.overdue && !(overdue > 0 && bal != 0)) {
        return false;
      }

      if (q.isNotEmpty) {
        final matchName = p.name.toLowerCase().contains(q);
        final matchPhone = p.phone.contains(q);
        final matchAddr = p.address?.toLowerCase().contains(q) ?? false;
        if (!matchName && !matchPhone && !matchAddr) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final balA = (balances[a.id]?.net ?? 0).abs();
      final balB = (balances[b.id]?.net ?? 0).abs();
      return balB.compareTo(balA);
    });
    return list;
  }

  Party? get selectedParty {
    final id = _selectedPartyId;
    if (id == null) return null;
    for (final p in _parties) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<LedgerEntry> get selectedPartyEntries {
    final id = _selectedPartyId;
    if (id == null) return const [];
    final items = _entries.where((e) => e.partyId == id).toList();
    items.sort((a, b) => '${b.date} ${b.time}'.compareTo('${a.date} ${a.time}'));
    return items;
  }

  List<CashbookEntry> get filteredCashbook {
    final mode = _cashFilterMode;
    if (mode == null) return cashbook;
    return _cashbook.where((c) => c.mode == mode).toList();
  }

  void saveParty({
    required String name,
    required String phone,
    required PartyType type,
    String? address,
    String? gstin,
    double? creditLimit,
    String? existingId,
  }) {
    KhataFeedback.success();
    if (existingId != null) {
      _parties = _parties
          .map(
            (p) => p.id == existingId
                ? p.copyWith(
                    name: name,
                    phone: phone,
                    type: type,
                    address: address,
                    gstin: gstin,
                    creditLimit: creditLimit,
                  )
                : p,
          )
          .toList();
      pushToast('Party details updated');
    } else {
      final created = Party(
        id: 'p-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        phone: phone,
        type: type,
        address: address,
        gstin: gstin,
        creditLimit: creditLimit,
        createdAt: KhataFormatters.todayIso(),
      );
      _parties = [created, ..._parties];
      _partySegment = created.type;
      pushToast(
        '${created.name} added to ${created.type == PartyType.customer ? 'Customers' : 'Suppliers'}',
      );
    }
    _persistToStorage();
    notifyListeners();
  }

  void deleteParty(String partyId) {
    Party? target;
    for (final p in _parties) {
      if (p.id == partyId) {
        target = p;
        break;
      }
    }
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot(target?.name ?? 'Party');
    _parties = _parties.where((p) => p.id != partyId).toList();
    _entries = _entries.where((e) => e.partyId != partyId).toList();
    if (_selectedPartyId == partyId) {
      _selectedPartyId = null;
    }
    pushToast('Party removed', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void saveLedgerEntry({
    required String partyId,
    required EntryType type,
    required double amount,
    required String note,
    required String date,
    required PaymentMode mode,
    String? billNo,
    String? dueDate,
    bool syncCashbook = false,
    String? editingId,
  }) {
    Party? party;
    for (final p in _parties) {
      if (p.id == partyId) {
        party = p;
        break;
      }
    }

    KhataFeedback.success();
    if (editingId != null) {
      _entries = _entries
          .map(
            (e) => e.id == editingId
                ? e.copyWith(
                    type: type,
                    amount: amount,
                    note: note,
                    date: date,
                    mode: mode,
                    billNo: billNo,
                    dueDate: dueDate,
                  )
                : e,
          )
          .toList();
      pushToast('Entry updated');
    } else {
      final timeNow = KhataFormatters.nowTimeFormatted();
      final trimmedNote = note.trim().isNotEmpty
          ? note.trim()
          : (type == EntryType.gave
              ? 'Udhaar / Payment given'
              : 'Payment / Goods received');

      final newEntry = LedgerEntry(
        id: 'e-${DateTime.now().millisecondsSinceEpoch}',
        partyId: partyId,
        type: type,
        amount: amount,
        note: trimmedNote,
        date: date,
        time: timeNow,
        mode: mode,
        billNo: billNo?.trim().isNotEmpty == true ? billNo!.trim() : null,
        dueDate: dueDate?.isNotEmpty == true ? dueDate : null,
      );
      _entries = [newEntry, ..._entries];

      if (syncCashbook && party != null) {
        final isCashIn = (party.type == PartyType.customer && type == EntryType.got) ||
            (party.type == PartyType.supplier && type == EntryType.gave);
        final cbEntry = CashbookEntry(
          id: 'c-${DateTime.now().millisecondsSinceEpoch + 1}',
          type: isCashIn ? 'in' : 'out',
          amount: amount,
          category: party.type == PartyType.customer
              ? 'Party Collection'
              : 'Supplier Payment',
          note: '${party.name}${note.trim().isNotEmpty ? ' — ${note.trim()}' : ''}',
          date: date,
          time: timeNow,
          mode: mode,
          partyName: party.name,
        );
        _cashbook = [cbEntry, ..._cashbook];
      }

      pushToast('${KhataFormatters.formatInr(amount)} recorded for ${party?.name ?? 'Party'}');
    }

    _persistToStorage();
    notifyListeners();
  }

  void deleteLedgerEntry(String entryId) {
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot('Ledger Entry');
    _entries = _entries.where((e) => e.id != entryId).toList();
    pushToast('Entry deleted', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void addCashEntry({
    required String type,
    required double amount,
    required String category,
    required String note,
    required String date,
    required PaymentMode mode,
    String? partyName,
  }) {
    KhataFeedback.success();
    final entry = CashbookEntry(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      category: category,
      note: note.trim().isNotEmpty ? note.trim() : category,
      date: date,
      time: KhataFormatters.nowTimeFormatted(),
      mode: mode,
      partyName: partyName,
    );
    _cashbook = [entry, ..._cashbook];
    pushToast(
      '${type == 'in' ? 'Cash In' : 'Cash Out'} of ${KhataFormatters.formatInr(amount)} saved',
    );
    _persistToStorage();
    notifyListeners();
  }

  void deleteCashEntry(String id) {
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot('Cashbook Entry');
    _cashbook = _cashbook.where((c) => c.id != id).toList();
    pushToast('Cash entry deleted', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void saveBusinessProfile(BusinessProfile updated) {
    KhataFeedback.success();
    _business = updated;
    pushToast('Business profile saved');
    _persistToStorage();
    notifyListeners();
  }

  void toggleStaffActive(String id) {
    KhataFeedback.tapLight();
    _staff = _staff
        .map((s) => s.id == id ? s.copyWith(active: !s.active) : s)
        .toList();
    pushToast('Staff status updated');
    _persistToStorage();
    notifyListeners();
  }

  void addStaffMember({
    required String name,
    required String phone,
    required String role,
  }) {
    KhataFeedback.success();
    final member = StaffMember(
      id: 's-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      phone: phone,
      role: role,
      active: true,
    );
    _staff = [..._staff, member];
    pushToast('$name added');
    _persistToStorage();
    notifyListeners();
  }

  Future<void> exportLedgerCsv() async {
    KhataFeedback.success();
    final partyNames = {for (final p in _parties) p.id: p.name};
    final buffer = StringBuffer();
    buffer.writeln('Date,Time,Party,Type,Mode,Amount,BillNo,Note');

    for (final e in _entries) {
      final pName = partyNames[e.partyId] ?? 'Unknown';
      final row = [
        KhataFormatters.csvEscape(e.date),
        KhataFormatters.csvEscape(e.time),
        KhataFormatters.csvEscape(pName),
        KhataFormatters.csvEscape(e.type.name),
        KhataFormatters.csvEscape(e.mode.label),
        e.amount.toString(),
        KhataFormatters.csvEscape(e.billNo ?? ''),
        KhataFormatters.csvEscape(e.note),
      ].join(',');
      buffer.writeln(row);
    }

    final baseName = (_business.businessName.trim().isNotEmpty
            ? _business.businessName.trim()
            : 'Apna_Khata')
        .replaceAll(RegExp(r'\s+'), '_');
    final fileName = '${baseName}_khata_${KhataFormatters.todayIso()}.csv';

    try {
      if (!kIsWeb) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsString(buffer.toString(), flush: true);
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/csv', name: fileName)],
          subject: fileName,
        );
      } else {
        await Clipboard.setData(ClipboardData(text: buffer.toString()));
      }
      pushToast('Ledger CSV exported');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: buffer.toString()));
      pushToast('Ledger CSV copied to clipboard', tone: ToastTone.info);
    }
  }

  @override
  void dispose() {
    _themeFadeTimer?.cancel();
    for (final t in _toastTimers.values) {
      t.cancel();
    }
    _toastTimers.clear();
    super.dispose();
  }
}

// ============================================================================
// NATIVE DATE PICKER & SHARED ANIMATED WIDGETS
// ============================================================================

Future<String?> pickKhataDate({
  required BuildContext context,
  required KhataThemeTokens tokens,
  required String currentIso,
  String? helpText,
}) async {
  KhataFeedback.tapSelection();
  final parsed = KhataFormatters.parseIsoDate(currentIso) ?? DateTime.now();
  final initial = DateTime(parsed.year, parsed.month, parsed.day);
  final firstDate = DateTime(2000, 1, 1);
  final lastDate = DateTime(2100, 12, 31);
  final clampedInitial = initial.isBefore(firstDate)
      ? firstDate
      : (initial.isAfter(lastDate) ? lastDate : initial);

  final picked = await showDatePicker(
    context: context,
    initialDate: clampedInitial,
    firstDate: firstDate,
    lastDate: lastDate,
    helpText: helpText,
    builder: (ctx, child) {
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          brightness: tokens.isDark ? Brightness.dark : Brightness.light,
          colorScheme: ColorScheme(
            brightness: tokens.isDark ? Brightness.dark : Brightness.light,
            primary: tokens.accentPrimary,
            onPrimary: tokens.onAccent,
            secondary: tokens.accentSoftText,
            onSecondary: tokens.surfaceCard,
            error: tokens.negativeText,
            onError: Colors.white,
            surface: tokens.surfaceCard,
            onSurface: tokens.textPrimary,
          ),
          dialogBackgroundColor: tokens.surfaceCard,
          datePickerTheme: DatePickerThemeData(
            backgroundColor: tokens.surfaceCard,
            headerBackgroundColor: tokens.headerBackground,
            headerForegroundColor: tokens.textPrimary,
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.onAccent;
              if (states.contains(WidgetState.disabled)) {
                return tokens.textMuted.withOpacity(0.4);
              }
              return tokens.textPrimary;
            }),
            dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.accentPrimary;
              return null;
            }),
            todayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.onAccent;
              return tokens.accentPrimary;
            }),
            todayBorder: BorderSide(color: tokens.accentPrimary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );

  if (picked == null) return null;
  KhataFeedback.tapLight();
  return '${picked.year}-${KhataFormatters.twoDigits(picked.month)}-${KhataFormatters.twoDigits(picked.day)}';
}

class KhataPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;
  final Curve curve;

  const KhataPressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 110),
    this.curve = Curves.easeInOut,
  });

  @override
  State<KhataPressScale> createState() => _KhataPressScaleState();
}

class _KhataPressScaleState extends State<KhataPressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final targetScale = (!reduceMotion && _isPressed) ? widget.pressedScale : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap?.call();
      },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: reduceMotion ? Duration.zero : widget.duration,
        curve: widget.curve,
        child: widget.child,
      ),
    );
  }
}

class KhataCreditProgressBar extends StatelessWidget {
  final KhataThemeTokens tokens;
  final double usedAmount;
  final double creditLimit;

  const KhataCreditProgressBar({
    super.key,
    required this.tokens,
    required this.usedAmount,
    required this.creditLimit,
  });

  @override
  Widget build(BuildContext context) {
    if (creditLimit <= 0) return const SizedBox.shrink();
    final safeUsed = usedAmount < 0 ? 0.0 : usedAmount;
    final ratio = (safeUsed / creditLimit).clamp(0.0, 1.0);
    final exceeded = safeUsed > creditLimit;
    final barColor = exceeded ? tokens.negativeText : tokens.accentPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Credit Limit Usage',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
            Text(
              '${KhataFormatters.formatInr(safeUsed)} / ${KhataFormatters.formatInr(creditLimit)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: tokens.isDark
                ? const Color(0xFF03140E)
                : tokens.accentPrimary.withOpacity(0.18),
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  width: constraints.maxWidth * ratio,
                  height: 6,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class KhataToastOverlay extends StatelessWidget {
  final KhataThemeTokens tokens;
  final List<ToastMessage> toasts;
  final bool hasUndo;
  final String? undoLabel;
  final VoidCallback onUndo;

  const KhataToastOverlay({
    super.key,
    required this.tokens,
    required this.toasts,
    required this.hasUndo,
    this.undoLabel,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final dur = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return IgnorePointer(
      ignoring: !hasUndo,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: dur,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: hasUndo
                ? IgnorePointer(
                    key: const ValueKey('undo-active'),
                    ignoring: false,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF022C22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF047857).withOpacity(0.65),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Deleted "${undoLabel ?? ''}"',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: onUndo,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                KhataIcon(
                                  name: 'Undo2',
                                  size: 14,
                                  color: Color(0xFFFCD34D),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'UNDO',
                                  style: TextStyle(
                                    color: Color(0xFFFCD34D),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('undo-empty')),
          ),
          ...toasts.map((t) {
            final isWarn = t.tone == ToastTone.warning;
            return AnimatedSwitcher(
              key: ValueKey('toast-${t.id}'),
              duration: dur,
              child: Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: isWarn ? const Color(0xFF451A03) : const Color(0xFF022C22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isWarn
                        ? const Color(0xFFB45309).withOpacity(0.65)
                        : const Color(0xFF047857).withOpacity(0.65),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KhataIcon(
                      name: 'CheckCircle2',
                      size: 14,
                      color: Color(0xFF34D399),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        t.text,
                        style: TextStyle(
                          color: isWarn
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFECFDF5),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

Future<T?> showKhataSheet<T>({
  required BuildContext context,
  required KhataThemeTokens tokens,
  required Widget Function(BuildContext sheetContext) builder,
}) {
  KhataFeedback.tapLight();
  final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.5),
    transitionAnimationController: reduceMotion
        ? (AnimationController(vsync: Navigator.of(context), duration: Duration.zero)
          ..value = 1.0)
        : null,
    builder: (ctx) {
      final viewInsets = MediaQuery.of(ctx).viewInsets;
      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: tokens.shellBackground,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border.all(color: tokens.borderSubtle),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x38000000),
                      blurRadius: 24,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: builder(ctx),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// ============================================================================
// SHEETS / MODALS
// ============================================================================

class PartyFormModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party? initialParty;
  final PartyType defaultType;

  const PartyFormModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    this.initialParty,
    required this.defaultType,
  });

  @override
  State<PartyFormModalSheet> createState() => _PartyFormModalSheetState();
}

class _PartyFormModalSheetState extends State<PartyFormModalSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _creditLimitCtrl;
  late PartyType _type;

  @override
  void initState() {
    super.initState();
    final p = widget.initialParty;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _addressCtrl = TextEditingController(text: p?.address ?? '');
    _gstinCtrl = TextEditingController(text: p?.gstin ?? '');
    _creditLimitCtrl = TextEditingController(
      text: p?.creditLimit != null && p!.creditLimit! > 0
          ? (p.creditLimit! % 1 == 0
              ? p.creditLimit!.round().toString()
              : p.creditLimit!.toString())
          : '',
    );
    _type = p?.type ?? widget.defaultType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _gstinCtrl.dispose();
    _creditLimitCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final limitVal = double.tryParse(_creditLimitCtrl.text.trim());
    widget.controller.saveParty(
      name: name,
      phone: _phoneCtrl.text.trim(),
      type: _type,
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim().isEmpty
          ? null
          : _gstinCtrl.text.trim().toUpperCase(),
      creditLimit: (limitVal != null && limitVal > 0) ? limitVal : null,
      existingId: widget.initialParty?.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isEdit = widget.initialParty != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEdit ? 'Edit Party' : 'Add New Party',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: PartyType.values.map((pt) {
                final active = _type == pt;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _type = pt);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? t.surfaceCard : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        pt.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? t.textPrimary : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Party Name *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration('e.g. Gupta Provision Store'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phone Number',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('98XXXXXXXX'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Credit Limit (₹)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _creditLimitCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Optional'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Area / Address',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _addressCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Market / Street'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GSTIN (Optional)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _gstinCtrl,
                      textCapitalization: TextCapitalization.characters,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('22AAAAA0000A1Z5'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (isEdit) ...[
                GestureDetector(
                  onTap: () {
                    widget.controller.deleteParty(widget.initialParty!.id);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: t.negativeSoftBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KhataIcon(name: 'Trash2', size: 14, color: t.negativeSoftText),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.negativeSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: KhataPressScale(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isEdit ? 'Save Changes' : 'Save Party',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LedgerEntryModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final String initialPartyId;
  final EntryType initialType;
  final LedgerEntry? editingEntry;
  final int defaultReminderDays;

  const LedgerEntryModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.initialPartyId,
    required this.initialType,
    this.editingEntry,
    required this.defaultReminderDays,
  });

  @override
  State<LedgerEntryModalSheet> createState() => _LedgerEntryModalSheetState();
}

class _LedgerEntryModalSheetState extends State<LedgerEntryModalSheet> {
  late String _partyId;
  late EntryType _type;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _billNoCtrl;
  late String _date;
  late String _dueDate;
  late PaymentMode _mode;
  late bool _syncCashbook;

  @override
  void initState() {
    super.initState();
    final e = widget.editingEntry;
    _partyId = e?.partyId ??
        (widget.initialPartyId.isNotEmpty
            ? widget.initialPartyId
            : (widget.controller.parties.isNotEmpty
                ? widget.controller.parties.first.id
                : ''));
    _type = e?.type ?? widget.initialType;
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount % 1 == 0 ? e.amount.round().toString() : e.amount.toString())
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _billNoCtrl = TextEditingController(text: e?.billNo ?? '');
    _date = e?.date ?? KhataFormatters.todayIso();
    _dueDate = e?.dueDate ??
        (widget.initialType == EntryType.gave
            ? KhataFormatters.daysAheadIso(widget.defaultReminderDays)
            : '');
    _mode = e?.mode ?? PaymentMode.cash;
    _syncCashbook = e == null;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _billNoCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final amt = double.tryParse(_amountCtrl.text.trim());
    if (amt == null || amt <= 0 || _partyId.isEmpty) return;
    widget.controller.saveLedgerEntry(
      partyId: _partyId,
      type: _type,
      amount: amt,
      note: _noteCtrl.text,
      date: _date,
      mode: _mode,
      billNo: _billNoCtrl.text,
      dueDate: _dueDate.isEmpty ? null : _dueDate,
      syncCashbook: _syncCashbook,
      editingId: widget.editingEntry?.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    Party? party;
    for (final p in widget.controller.parties) {
      if (p.id == _partyId) {
        party = p;
        break;
      }
    }
    final isCustomer = (party?.type ?? PartyType.customer) == PartyType.customer;
    final isEditing = widget.editingEntry != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEditing ? 'Edit Entry' : 'Record Ledger Entry',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    KhataFeedback.tapSelection();
                    setState(() => _type = EntryType.gave);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _type == EntryType.gave
                          ? t.negativeText
                          : (t.isDark ? t.surfaceMuted : t.negativeSoftBg.withOpacity(0.65)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _type == EntryType.gave ? t.negativeText : t.borderSubtle,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isCustomer ? 'You Gave (Udhaar)' : 'You Paid (Payment)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _type == EntryType.gave ? Colors.white : t.negativeSoftText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    KhataFeedback.tapSelection();
                    setState(() => _type = EntryType.got);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _type == EntryType.got
                          ? t.accentPrimary
                          : (t.isDark ? t.surfaceMuted : t.accentSoftBg),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _type == EntryType.got ? t.accentPrimary : t.borderSubtle,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isCustomer ? 'You Got (Payment)' : 'You Got (Purchase)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _type == EntryType.got ? t.onAccent : t.accentSoftText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Amount (₹) *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: t.textPrimary,
            ),
            decoration: _fieldDecoration('0'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description / Items',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _noteCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Items, bill note...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill #',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _billNoCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Opt'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _date,
                          helpText: 'Select entry date',
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _date,
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                            KhataIcon(
                              name: 'Calendar',
                              size: 14,
                              color: t.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Due Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _dueDate.isEmpty ? _date : _dueDate,
                          helpText: 'Select payment due date',
                        );
                        if (picked != null) {
                          setState(() => _dueDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _dueDate.isEmpty ? 'Optional' : _dueDate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _dueDate.isEmpty
                                      ? t.textMuted.withOpacity(0.65)
                                      : t.textPrimary,
                                ),
                              ),
                            ),
                            if (_dueDate.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  KhataFeedback.tapSelection();
                                  setState(() => _dueDate = '');
                                },
                                child: KhataIcon(
                                  name: 'X',
                                  size: 13,
                                  color: t.textSecondary,
                                ),
                              )
                            else
                              KhataIcon(
                                name: 'Calendar',
                                size: 14,
                                color: t.textSecondary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Payment Mode',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: PaymentMode.values.map((m) {
              final active = _mode == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == PaymentMode.cheque ? 0 : 6),
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _mode = m);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? t.accentPrimary : t.inputBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active ? t.accentPrimary : t.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (!isEditing) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                KhataFeedback.tapSelection();
                setState(() => _syncCashbook = !_syncCashbook);
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _syncCashbook,
                      activeColor: t.accentPrimary,
                      checkColor: t.onAccent,
                      onChanged: (val) {
                        KhataFeedback.tapSelection();
                        setState(() => _syncCashbook = val ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Also record in Cashbook',
                    style: TextStyle(
                      fontSize: 12,
                      color: t.textPrimary.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (isEditing) ...[
                GestureDetector(
                  onTap: () {
                    widget.controller.deleteLedgerEntry(widget.editingEntry!.id);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: t.negativeSoftBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KhataIcon(name: 'Trash2', size: 14, color: t.negativeSoftText),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.negativeSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: KhataPressScale(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isEditing ? 'Update Entry' : 'Save Entry',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CashbookModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final String type;

  const CashbookModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.type,
  });

  @override
  State<CashbookModalSheet> createState() => _CashbookModalSheetState();
}

class _CashbookModalSheetState extends State<CashbookModalSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late String _category;
  late String _date;
  PaymentMode _mode = PaymentMode.cash;

  List<String> get _categories => widget.type == 'in'
      ? const ['Counter Sales', 'Party Collection', 'Advance', 'Other In']
      : const [
          'Shop Expense',
          'Supplier Payment',
          'Salary / Wages',
          'Transport',
          'Other Out',
        ];

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController();
    _noteCtrl = TextEditingController();
    _category = widget.type == 'in' ? 'Counter Sales' : 'Shop Expense';
    _date = KhataFormatters.todayIso();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final amt = double.tryParse(_amountCtrl.text.trim());
    if (amt == null || amt <= 0) return;
    widget.controller.addCashEntry(
      type: widget.type,
      amount: amt,
      category: _category,
      note: _noteCtrl.text,
      date: _date,
      mode: _mode,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isIn = widget.type == 'in';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isIn ? 'Add Cash In' : 'Add Cash Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Amount (₹) *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: t.textPrimary,
            ),
            decoration: _fieldDecoration('0'),
          ),
          const SizedBox(height: 10),
          Text(
            'Category',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _categories.map((cat) {
              final active = _category == cat;
              return GestureDetector(
                onTap: () {
                  KhataFeedback.tapSelection();
                  setState(() => _category = cat);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: active ? t.accentPrimary : t.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? t.accentPrimary : t.borderSubtle,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: active ? t.onAccent : t.accentSoftText,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Note',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _noteCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Details...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _date,
                          helpText: 'Select cashbook date',
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _date,
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                            KhataIcon(
                              name: 'Calendar',
                              size: 14,
                              color: t.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Mode',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: PaymentMode.values.map((m) {
              final active = _mode == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == PaymentMode.cheque ? 0 : 6),
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _mode = m);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? t.accentPrimary : t.inputBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active ? t.accentPrimary : t.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          KhataPressScale(
            onTap: _submit,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isIn ? t.accentPrimary : t.negativeText,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                isIn ? 'Save Cash In' : 'Save Cash Out',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UpiQrModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final double? amount;
  final String? partyName;

  const UpiQrModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    this.amount,
    this.partyName,
  });

  @override
  State<UpiQrModalSheet> createState() => _UpiQrModalSheetState();
}

class _UpiQrModalSheetState extends State<UpiQrModalSheet> {
  late final TextEditingController _amountCtrl;

  @override
  void initState() {
    super.initState();
    final amt = widget.amount;
    _amountCtrl = TextEditingController(
      text: amt != null && amt > 0
          ? (amt % 1 == 0 ? amt.round().toString() : amt.toString())
          : '',
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  String _buildUpiUri(BusinessProfile b) {
    final pa = Uri.encodeComponent(b.upiId.isNotEmpty ? b.upiId : 'merchant@upi');
    final pn = Uri.encodeComponent(
      b.businessName.trim().isNotEmpty ? b.businessName.trim() : 'Apna Khata Pro',
    );
    final parsed = double.tryParse(_amountCtrl.text.trim());
    final amPart = (parsed != null && parsed > 0) ? '&am=$parsed' : '';
    return 'upi://pay?pa=$pa&pn=$pn$amPart&cu=INR';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final b = widget.controller.business;
    final parsedAmt = double.tryParse(_amountCtrl.text.trim());
    final hasAmt = parsedAmt != null && parsedAmt > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Collect Payment via UPI',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    widget.partyName ??
                        (b.businessName.trim().isNotEmpty
                            ? b.businessName.trim()
                            : 'Apna Khata Pro'),
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.borderSubtle),
            ),
            child: Column(
              children: [
                Container(
                  width: 144,
                  height: 144,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD1FAE5)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      KhataIcon(
                        name: 'QrCode',
                        size: 96,
                        color: Color(0xFF022C22),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'SCAN TO PAY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  b.upiId,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                if (hasAmt) ...[
                  const SizedBox(height: 4),
                  Text(
                    KhataFormatters.formatInr(parsedAmt),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: t.positiveText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Request Amount (₹)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter amount (optional)',
              hintStyle: TextStyle(
                color: t.textMuted.withOpacity(0.65),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              isDense: true,
              filled: true,
              fillColor: t.inputBackground,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _buildUpiUri(b)));
                    widget.controller.pushToast('UPI payment link copied');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderStrong),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Copy', size: 14, color: t.accentSoftText),
                        const SizedBox(width: 6),
                        Text(
                          'Copy UPI Link',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KhataPressScale(
                  onTap: () async {
                    KhataFeedback.success();
                    final bizName = b.businessName.trim().isNotEmpty
                        ? b.businessName.trim()
                        : 'Apna Khata Pro';
                    final amtText = hasAmt ? KhataFormatters.formatInr(parsedAmt) : 'balance';
                    await Clipboard.setData(
                      ClipboardData(text: 'Pay $amtText to $bizName via UPI: ${b.upiId}'),
                    );
                    widget.controller.pushToast('Payment details copied to share');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Share2', size: 14, color: t.onAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Share Request',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReminderModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party party;
  final double balance;

  const ReminderModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.party,
    required this.balance,
  });

  @override
  State<ReminderModalSheet> createState() => _ReminderModalSheetState();
}

class _ReminderModalSheetState extends State<ReminderModalSheet> {
  late final TextEditingController _msgCtrl;

  @override
  void initState() {
    super.initState();
    final biz = widget.controller.business.businessName;
    final upi = widget.controller.business.upiId;
    final formattedBal = KhataFormatters.formatInr(widget.balance.abs());
    _msgCtrl = TextEditingController(
      text:
          'Namaste ${widget.party.name}, a friendly reminder from $biz: your pending balance is $formattedBal. UPI: $upi',
    );
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send Payment Reminder',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    '${widget.party.name} • ${widget.party.phone.isNotEmpty ? widget.party.phone : 'No phone'}',
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _msgCtrl,
            maxLines: 4,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: t.inputBackground,
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _msgCtrl.text));
                    widget.controller.pushToast('Reminder copied to clipboard');
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderStrong),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Copy', size: 14, color: t.accentSoftText),
                        const SizedBox(width: 6),
                        Text(
                          'Copy Text',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KhataPressScale(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _msgCtrl.text));
                    widget.controller.pushToast(
                      widget.party.phone.isNotEmpty
                          ? 'Opening WhatsApp reminder'
                          : 'Reminder copied',
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(
                          name: 'MessageSquare',
                          size: 14,
                          color: t.onAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.party.phone.isNotEmpty ? 'WhatsApp' : 'Copy Reminder',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BusinessProfileModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const BusinessProfileModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
  });

  @override
  State<BusinessProfileModalSheet> createState() => _BusinessProfileModalSheetState();
}

class _BusinessProfileModalSheetState extends State<BusinessProfileModalSheet> {
  late final TextEditingController _bizNameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _dueDaysCtrl;
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final b = widget.controller.business;
    _bizNameCtrl = TextEditingController(text: b.businessName);
    _ownerCtrl = TextEditingController(text: b.ownerName);
    _phoneCtrl = TextEditingController(text: b.phone);
    _upiCtrl = TextEditingController(text: b.upiId);
    _dueDaysCtrl = TextEditingController(text: b.defaultReminderDays.toString());
    _addressCtrl = TextEditingController(text: b.address);
  }

  @override
  void dispose() {
    _bizNameCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _upiCtrl.dispose();
    _dueDaysCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration() {
    final t = widget.tokens;
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _save() {
    final name = _bizNameCtrl.text.trim();
    if (name.isEmpty) return;
    final days = int.tryParse(_dueDaysCtrl.text.trim());
    final clampedDays = (days == null || days <= 0) ? 7 : days.clamp(1, 365);
    widget.controller.saveBusinessProfile(
      widget.controller.business.copyWith(
        businessName: name,
        ownerName: _ownerCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        upiId: _upiCtrl.text.trim(),
        defaultReminderDays: clampedDays,
        address: _addressCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business Profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Business / Shop Name',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _bizNameCtrl,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner Name',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _ownerCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phone',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPI ID',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _upiCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Default Due Days',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _dueDaysCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Address',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _addressCtrl,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration(),
          ),
          const SizedBox(height: 16),
          KhataPressScale(
            onTap: _save,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: t.accentPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'Save Business Profile',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StaffModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const StaffModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
  });

  @override
  State<StaffModalSheet> createState() => _StaffModalSheetState();
}

class _StaffModalSheetState extends State<StaffModalSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _role = 'Staff';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  InputDecoration _miniField(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final staffList = widget.controller.staff;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Staff & Roles',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 176),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: staffList.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: t.borderSubtle.withOpacity(0.6),
              ),
              itemBuilder: (context, index) {
                final s = staffList[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            '${s.role} • ${s.phone}',
                            style: TextStyle(fontSize: 11, color: t.textSecondary),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          widget.controller.toggleStaffActive(s.id);
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: s.active ? t.accentSoftBg : t.surfaceMuted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.active ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: s.active ? t.accentSoftText : t.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: t.borderSubtle),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  style: TextStyle(fontSize: 12, color: t.textPrimary),
                  decoration: _miniField('Staff name'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 12, color: t.textPrimary),
                  decoration: _miniField('Phone'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: t.inputBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _role,
                    dropdownColor: t.surfaceCard,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    items: const [
                      DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                      DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        KhataFeedback.tapSelection();
                        setState(() => _role = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    final n = _nameCtrl.text.trim();
                    if (n.isEmpty) return;
                    widget.controller.addStaffMember(
                      name: n,
                      phone: _phoneCtrl.text.trim(),
                      role: _role,
                    );
                    _nameCtrl.clear();
                    _phoneCtrl.clear();
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '+ Add Member',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ENTRY POINT & SCREENS
// ============================================================================

class ApnaKhataScreen extends StatefulWidget {
  final bool darkMode;
  const ApnaKhataScreen({super.key, this.darkMode = false});

  @override
  State<ApnaKhataScreen> createState() => _ApnaKhataScreenState();
}

class _ApnaKhataScreenState extends State<ApnaKhataScreen> {
  late final KhataController _controller;

  @override
  void initState() {
    super.initState();
    _controller = KhataController();
    _controller.addListener(_handleControllerChanged);
    _controller.loadFromStorage();
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final tokens = KhataThemeTokens.fromMode(ctrl.themeMode);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final transitionDur = reduceMotion ? Duration.zero : kThemeTransitionDuration;

    return Theme(
      data: tokens.toMaterialTheme(),
      child: AnimatedContainer(
        duration: transitionDur,
        curve: Curves.easeInOut,
        color: tokens.outerBackground,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: AnimatedOpacity(
                duration: transitionDur,
                curve: Curves.easeInOut,
                opacity: ctrl.themeFading ? 0.95 : 1.0,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: tokens.shellBackground,
                    border: Border.symmetric(
                      vertical: BorderSide(color: tokens.borderSubtle),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ctrl.selectedParty != null
                      ? _PartyDetailLedgerView(
                          tokens: tokens,
                          controller: ctrl,
                          party: ctrl.selectedParty!,
                        )
                      : _MainKhataShell(
                          tokens: tokens,
                          controller: ctrl,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartyDetailLedgerView extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party party;

  const _PartyDetailLedgerView({
    required this.tokens,
    required this.controller,
    required this.party,
  });

  Future<void> _callParty(BuildContext context) async {
    if (party.phone.trim().isEmpty) return;
    KhataFeedback.tapLight();
    final digits = party.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: digits);
    try {
      await Clipboard.setData(ClipboardData(text: digits));
      controller.pushToast('Copied phone: $digits');
    } catch (_) {
      controller.pushToast('Call action unavailable', tone: ToastTone.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balInfo = controller.partyBalances[party.id];
    final net = balInfo?.net ?? 0;
    final nextDueDate = balInfo?.nextDueDate;
    final isCustomer = party.type == PartyType.customer;

    String balanceLabel() {
      if (net == 0) return 'Settled';
      if (isCustomer) {
        return net > 0 ? 'You will get' : 'Advance / You owe';
      } else {
        return net > 0 ? 'You will give' : 'Advance / Supplier owes';
      }
    }

    final balancePositiveTone = isCustomer ? net > 0 : net < 0;
    final amountColor = net == 0
        ? tokens.positiveText
        : (balancePositiveTone ? tokens.positiveText : tokens.negativeText);

    final entries = controller.selectedPartyEntries;
    final daysDiff = KhataFormatters.daysDiffFromToday(nextDueDate);
    final isOverdue = daysDiff != null && daysDiff < 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.headerBackground.withOpacity(0.96),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => controller.selectParty(null),
                      icon: KhataIcon(
                        name: 'ChevronRight',
                        size: 20,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Back to parties',
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  party.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isCustomer
                                      ? tokens.accentSoftBg
                                      : tokens.amberBadgeBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  party.type.name.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: isCustomer
                                        ? tokens.accentSoftText
                                        : tokens.amberBadgeText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${party.phone}${party.address != null && party.address!.isNotEmpty ? ' • ${party.address}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: tokens.textSecondary.withOpacity(0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: controller.toggleTheme,
                      icon: KhataIcon(
                        name: tokens.isDark ? 'Sun' : 'Moon',
                        size: 16,
                        color: tokens.isDark
                            ? tokens.warningText
                            : tokens.textSecondary,
                      ),
                      tooltip: 'Switch Emerald Light / Dark',
                    ),
                    IconButton(
                      onPressed: () => _callParty(context),
                      icon: KhataIcon(
                        name: 'Phone',
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Call Party',
                    ),
                    IconButton(
                      onPressed: () {
                        showKhataSheet(
                          context: context,
                          tokens: tokens,
                          builder: (_) => ReminderModalSheet(
                            tokens: tokens,
                            controller: controller,
                            party: party,
                            balance: net,
                          ),
                        );
                      },
                      icon: KhataIcon(
                        name: 'Bell',
                        size: 16,
                        color: tokens.warningText,
                      ),
                      tooltip: 'Send Reminder',
                    ),
                    IconButton(
                      onPressed: () {
                        showKhataSheet(
                          context: context,
                          tokens: tokens,
                          builder: (_) => PartyFormModalSheet(
                            tokens: tokens,
                            controller: controller,
                            initialParty: party,
                            defaultType: party.type,
                          ),
                        );
                      },
                      icon: KhataIcon(
                        name: 'Edit3',
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Edit Party',
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: tokens.surfaceElevated,
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              balanceLabel(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: tokens.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(net.abs()),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: amountColor,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (net != 0)
                              GestureDetector(
                                onTap: () {
                                  showKhataSheet(
                                    context: context,
                                    tokens: tokens,
                                    builder: (_) => UpiQrModalSheet(
                                      tokens: tokens,
                                      controller: controller,
                                      amount: net.abs(),
                                      partyName: party.name,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.surfaceCard,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: tokens.borderStrong),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      KhataIcon(
                                        name: 'QrCode',
                                        size: 14,
                                        color: tokens.positiveText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Collect UPI',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: tokens.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (nextDueDate != null && net != 0) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isOverdue
                                      ? tokens.negativeSoftBg
                                      : tokens.warningSoftBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Due ${KhataFormatters.formatShortDate(nextDueDate)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: isOverdue
                                        ? tokens.negativeSoftText
                                        : tokens.warningSoftText,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    if (party.creditLimit != null && party.creditLimit! > 0) ...[
                      const SizedBox(height: 10),
                      KhataCreditProgressBar(
                        tokens: tokens,
                        usedAmount: net,
                        creditLimit: party.creditLimit!,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.surfaceMuted.withOpacity(tokens.isDark ? 0.55 : 0.45),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Text(
                        'ENTRY & DATE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.textSecondary.withOpacity(0.75),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        isCustomer ? 'YOU GAVE' : 'YOU PAID',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.negativeText,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        isCustomer ? 'YOU GOT' : 'GOODS/CREDIT',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.positiveText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              KhataIcon(
                                name: 'FileText',
                                size: 40,
                                color: tokens.borderStrong,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No entries yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap the buttons below to record udhaar or payment.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.textMuted.withOpacity(0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 84),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: tokens.borderSubtle.withOpacity(0.55),
                        ),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final isGave = entry.type == EntryType.gave;
                          return InkWell(
                            onTap: () {
                              showKhataSheet(
                                context: context,
                                tokens: tokens,
                                builder: (_) => LedgerEntryModalSheet(
                                  tokens: tokens,
                                  controller: controller,
                                  initialPartyId: party.id,
                                  initialType: entry.type,
                                  editingEntry: entry,
                                  defaultReminderDays:
                                      controller.business.defaultReminderDays,
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.note.isNotEmpty
                                                ? entry.note
                                                : (isGave ? 'Given' : 'Received'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: tokens.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                KhataFormatters.formatShortDate(entry.date),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.75),
                                                ),
                                              ),
                                              Text(
                                                '•',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.5),
                                                ),
                                              ),
                                              Text(
                                                entry.time,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.75),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: tokens.accentSoftBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  entry.mode.label,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w500,
                                                    color: tokens.accentSoftText,
                                                  ),
                                                ),
                                              ),
                                              if (entry.billNo != null)
                                                Text(
                                                  '#${entry.billNo}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: tokens.textSecondary.withOpacity(0.75),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      isGave ? KhataFormatters.formatInr(entry.amount) : '—',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.negativeText,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      !isGave ? KhataFormatters.formatInr(entry.amount) : '—',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.positiveText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.headerBackground,
                  border: Border(top: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: KhataPressScale(
                        pressedScale: 0.99,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => LedgerEntryModalSheet(
                              tokens: tokens,
                              controller: controller,
                              initialPartyId: party.id,
                              initialType: EntryType.gave,
                              defaultReminderDays:
                                  controller.business.defaultReminderDays,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          decoration: BoxDecoration(
                            color: tokens.negativeText,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const KhataIcon(
                                name: 'ArrowUpRight',
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isCustomer ? 'You Gave ₹' : 'You Paid ₹',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KhataPressScale(
                        pressedScale: 0.99,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => LedgerEntryModalSheet(
                              tokens: tokens,
                              controller: controller,
                              initialPartyId: party.id,
                              initialType: EntryType.got,
                              defaultReminderDays:
                                  controller.business.defaultReminderDays,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          decoration: BoxDecoration(
                            color: tokens.accentPrimary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              KhataIcon(
                                name: 'ArrowDownLeft',
                                size: 16,
                                color: tokens.onAccent,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isCustomer ? 'You Got ₹' : 'You Got Goods ₹',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: tokens.onAccent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 76,
            left: 16,
            right: 16,
            child: KhataToastOverlay(
              tokens: tokens,
              toasts: controller.toasts,
              hasUndo: controller.deletedSnapshot != null,
              undoLabel: controller.deletedSnapshot?.label,
              onUndo: controller.undoDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _MainKhataShell extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _MainKhataShell({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bizName = controller.business.businessName.trim().isNotEmpty
        ? controller.business.businessName.trim()
        : 'Apna Khata Pro';
    final ownerName = controller.business.ownerName.trim();
    final initialChar = bizName.substring(0, 1).toUpperCase();

    Widget currentBody;
    switch (controller.activeTab) {
      case MainTab.parties:
        currentBody = _PartiesTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.cashbook:
        currentBody = _CashbookTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.reports:
        currentBody = _ReportsTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.more:
        currentBody = _MoreTabBody(tokens: tokens, controller: controller);
        break;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.headerBackground.withOpacity(0.96),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => BusinessProfileModalSheet(
                              tokens: tokens,
                              controller: controller,
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: tokens.accentPrimary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initialChar,
                                style: TextStyle(
                                  color: tokens.onAccent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          bizName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: tokens.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      KhataIcon(
                                        name: 'ChevronDown',
                                        size: 14,
                                        color: tokens.textSecondary.withOpacity(0.7),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${ownerName.isNotEmpty ? '$ownerName • ' : ''}Ledger',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary.withOpacity(0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KhataPressScale(
                          pressedScale: 0.95,
                          onTap: controller.toggleTheme,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tokens.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: tokens.borderSubtle),
                            ),
                            child: KhataIcon(
                              name: tokens.isDark ? 'Sun' : 'Moon',
                              size: 16,
                              color: tokens.isDark
                                  ? tokens.warningText
                                  : tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            showKhataSheet(
                              context: context,
                              tokens: tokens,
                              builder: (_) => UpiQrModalSheet(
                                tokens: tokens,
                                controller: controller,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: tokens.borderSubtle),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                KhataIcon(
                                  name: 'QrCode',
                                  size: 14,
                                  color: tokens.positiveText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'QR',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: KeyedSubtree(
                    key: ValueKey(controller.activeTab),
                    child: currentBody,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: tokens.headerBackground,
                  border: Border(top: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.parties,
                      iconName: 'Users',
                      label: 'Parties',
                      onTap: () => controller.setActiveTab(MainTab.parties),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.cashbook,
                      iconName: 'Wallet',
                      label: 'Cashbook',
                      onTap: () => controller.setActiveTab(MainTab.cashbook),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.reports,
                      iconName: 'BarChart3',
                      label: 'Reports',
                      onTap: () => controller.setActiveTab(MainTab.reports),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.more,
                      iconName: 'MoreHorizontal',
                      label: 'More',
                      onTap: () => controller.setActiveTab(MainTab.more),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 72,
            left: 16,
            right: 16,
            child: KhataToastOverlay(
              tokens: tokens,
              toasts: controller.toasts,
              hasUndo: controller.deletedSnapshot != null,
              undoLabel: controller.deletedSnapshot?.label,
              onUndo: controller.undoDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final KhataThemeTokens tokens;
  final bool active;
  final String iconName;
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.tokens,
    required this.active,
    required this.iconName,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active
        ? tokens.positiveText
        : tokens.textSecondary.withOpacity(0.65);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KhataIcon(name: iconName, size: 16, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartiesTabBody extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _PartiesTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  State<_PartiesTabBody> createState() => _PartiesTabBodyState();
}

class _PartiesTabBodyState extends State<_PartiesTabBody> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final ctrl = widget.controller;
    final stats = ctrl.summaryStats;
    final list = ctrl.filteredParties;
    final customerCount = ctrl.parties.where((p) => p.type == PartyType.customer).length;
    final supplierCount = ctrl.parties.where((p) => p.type == PartyType.supplier).length;

    return Stack(
      children: [
        Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: t.headerBackground.withOpacity(0.75),
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => ctrl.toggleSummaryFilter(
                        targetSegment: PartyType.customer,
                        filter: PartyFilter.receivable,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ctrl.partyFilter == PartyFilter.receivable
                              ? t.accentSoftBg.withOpacity(0.75)
                              : Colors.transparent,
                          border: Border(right: BorderSide(color: t.borderSubtle)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You will get (Lena Hai)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: t.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(stats.toReceive),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.positiveText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => ctrl.toggleSummaryFilter(
                        targetSegment: PartyType.supplier,
                        filter: PartyFilter.payable,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        color: ctrl.partyFilter == PartyFilter.payable
                            ? t.negativeSoftBg.withOpacity(0.55)
                            : Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You will give (Dena Hai)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: t.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(stats.toPay),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.negativeText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.surfaceElevated.withOpacity(0.75),
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: t.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.setPartySegment(PartyType.customer),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: ctrl.partySegment == PartyType.customer
                                    ? t.surfaceCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  KhataIcon(
                                    name: 'Users',
                                    size: 14,
                                    color: ctrl.partySegment == PartyType.customer
                                        ? t.textPrimary
                                        : t.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Customers ($customerCount)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: ctrl.partySegment == PartyType.customer
                                          ? t.textPrimary
                                          : t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.setPartySegment(PartyType.supplier),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: ctrl.partySegment == PartyType.supplier
                                    ? t.surfaceCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  KhataIcon(
                                    name: 'Building2',
                                    size: 14,
                                    color: ctrl.partySegment == PartyType.supplier
                                        ? t.textPrimary
                                        : t.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Suppliers ($supplierCount)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: ctrl.partySegment == PartyType.supplier
                                          ? t.textPrimary
                                          : t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: ctrl.setSearchQuery,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search ${ctrl.partySegment.name} by name or phone...',
                      hintStyle: TextStyle(
                        color: t.textMuted.withOpacity(0.6),
                        fontSize: 12,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: t.inputBackground,
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: KhataIcon(
                          name: 'Search',
                          size: 15,
                          color: t.textSecondary.withOpacity(0.7),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 34),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                ctrl.setSearchQuery('');
                              },
                              icon: KhataIcon(
                                name: 'X',
                                size: 14,
                                color: t.textSecondary,
                              ),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 9),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _FilterPill(
                          tokens: t,
                          label: 'All',
                          selected: ctrl.partyFilter == PartyFilter.all,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.all),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'To Collect',
                          selected: ctrl.partyFilter == PartyFilter.receivable,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.receivable),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'To Pay',
                          selected: ctrl.partyFilter == PartyFilter.payable,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.payable),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'Overdue (${stats.overdueCount})',
                          selected: ctrl.partyFilter == PartyFilter.overdue,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.overdue),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'Settled',
                          selected: ctrl.partyFilter == PartyFilter.settled,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.settled),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KhataIcon(
                              name: 'UserPlus',
                              size: 40,
                              color: t.borderStrong,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No ${ctrl.partySegment.name}s match',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try clearing filters or add a new ${ctrl.partySegment.name}.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textSecondary.withOpacity(0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 84),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: t.borderSubtle.withOpacity(0.55),
                      ),
                      itemBuilder: (context, index) {
                        final party = list[index];
                        final info = ctrl.partyBalances[party.id];
                        final net = info?.net ?? 0;
                        final lastDate = info?.lastEntryDate ?? party.createdAt;
                        final overdue = info?.overdueAmount ?? 0;
                        final isCust = party.type == PartyType.customer;

                        final subLabel = net == 0
                            ? 'Settled'
                            : (isCust
                                ? (net > 0 ? 'Lena Hai' : 'Advance')
                                : (net > 0 ? 'Dena Hai' : 'Advance'));

                        final amtColor = net == 0
                            ? t.textSecondary.withOpacity(0.7)
                            : (isCust
                                ? (net > 0 ? t.positiveText : t.negativeText)
                                : (net > 0 ? t.negativeText : t.positiveText));

                        return InkWell(
                          onTap: () => ctrl.selectParty(party.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isCust
                                        ? t.accentSoftBg
                                        : t.amberBadgeBg,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    party.name.isNotEmpty
                                        ? party.name.substring(0, 1).toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isCust
                                          ? t.accentSoftText
                                          : t.amberBadgeText,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              party.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: t.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (overdue > 0 && net != 0) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: t.negativeSoftBg,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                'Due',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: t.negativeSoftText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${KhataFormatters.formatShortDate(lastDate)}${party.phone.isNotEmpty ? ' • ${party.phone}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: t.textSecondary.withOpacity(0.75),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      KhataFormatters.formatInr(net.abs()),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: amtColor,
                                      ),
                                    ),
                                    Text(
                                      subLabel,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: t.textMuted.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: KhataPressScale(
            pressedScale: 0.95,
            onTap: () {
              showKhataSheet(
                context: context,
                tokens: t,
                builder: (_) => PartyFormModalSheet(
                  tokens: t,
                  controller: ctrl,
                  defaultType: ctrl.partySegment,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: t.accentPrimary,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KhataIcon(name: 'Plus', size: 16, color: t.onAccent),
                  const SizedBox(width: 6),
                  Text(
                    'Add ${ctrl.partySegment == PartyType.customer ? 'Customer' : 'Supplier'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.onAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? tokens.accentPrimary : tokens.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.accentPrimary : tokens.borderStrong,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? tokens.onAccent : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CashbookTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _CashbookTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final stats = ctrl.summaryStats;
    final items = ctrl.filteredCashbook;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [t.surfaceElevated, t.shellBackground],
            ),
            border: Border(bottom: BorderSide(color: t.borderSubtle)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Net Cash / Balance in Hand',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: t.textSecondary.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        KhataFormatters.formatInr(stats.netCashInHand),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.textSecondary.withOpacity(0.8),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            TextSpan(
                              text: '+${KhataFormatters.formatInr(stats.todayIn)} ',
                              style: TextStyle(color: t.positiveText),
                            ),
                            TextSpan(
                              text: '-${KhataFormatters.formatInr(stats.todayOut)}',
                              style: TextStyle(color: t.negativeText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.surfaceCard.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Cash In',
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary.withOpacity(0.8),
                            ),
                          ),
                          Text(
                            '+${KhataFormatters.formatInr(stats.cashInTotal)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: t.positiveText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.surfaceCard.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Cash Out',
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary.withOpacity(0.8),
                            ),
                          ),
                          Text(
                            '-${KhataFormatters.formatInr(stats.cashOutTotal)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: t.negativeText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: t.surfaceElevated.withOpacity(0.6),
            border: Border(bottom: BorderSide(color: t.borderSubtle)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _FilterPill(
                  tokens: t,
                  label: 'All Modes',
                  selected: ctrl.cashFilterMode == null,
                  onTap: () => ctrl.setCashFilterMode(null),
                ),
                ...PaymentMode.values.map(
                  (m) => _FilterPill(
                    tokens: t,
                    label: m.label,
                    selected: ctrl.cashFilterMode == m,
                    onTap: () => ctrl.setCashFilterMode(m),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: t.borderSubtle.withOpacity(0.55),
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final isIn = item.type == 'in';
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isIn ? t.accentSoftBg : t.negativeSoftBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: KhataIcon(
                        name: isIn ? 'ArrowDownLeft' : 'ArrowUpRight',
                        size: 15,
                        color: isIn ? t.accentSoftText : t.negativeSoftText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                item.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.75),
                                ),
                              ),
                              Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.5),
                                ),
                              ),
                              Text(
                                KhataFormatters.formatShortDate(item.date),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.75),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: t.accentSoftBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.mode.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: t.accentSoftText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${isIn ? '+' : '-'}${KhataFormatters.formatInr(item.amount)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isIn ? t.positiveText : t.negativeText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => ctrl.deleteCashEntry(item.id),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: KhataIcon(
                          name: 'Trash2',
                          size: 14,
                          color: t.textMuted.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.headerBackground,
            border: Border(top: BorderSide(color: t.borderSubtle)),
          ),
          child: Row(
            children: [
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    showKhataSheet(
                      context: context,
                      tokens: t,
                      builder: (_) => CashbookModalSheet(
                        tokens: t,
                        controller: ctrl,
                        type: 'in',
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Plus', size: 15, color: t.onAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Cash In',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    showKhataSheet(
                      context: context,
                      tokens: t,
                      builder: (_) => CashbookModalSheet(
                        tokens: t,
                        controller: ctrl,
                        type: 'out',
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                    decoration: BoxDecoration(
                      color: t.negativeText,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Plus', size: 15, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          'Cash Out',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReportsTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _ReportsTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final stats = ctrl.summaryStats;
    final balances = ctrl.partyBalances;

    final customerReceivableCount = ctrl.parties
        .where((p) => p.type == PartyType.customer && (balances[p.id]?.net ?? 0) > 0)
        .length;
    final supplierPayableCount = ctrl.parties
        .where((p) => p.type == PartyType.supplier && (balances[p.id]?.net ?? 0) > 0)
        .length;

    double bucket0To7 = 0;
    double bucket8To30 = 0;
    double bucket30Plus = 0;
    final todayMidnight = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    for (final p in ctrl.parties) {
      if (p.type != PartyType.customer) continue;
      final info = balances[p.id];
      final net = info?.net ?? 0;
      if (net <= 0) continue;
      final lastDt = KhataFormatters.parseIsoDate(info?.lastEntryDate ?? p.createdAt);
      final ageDays = lastDt != null
          ? (todayMidnight.difference(DateTime(lastDt.year, lastDt.month, lastDt.day)).inDays)
              .clamp(0, 99999)
          : 0;
      if (ageDays <= 7) {
        bucket0To7 += net;
      } else if (ageDays <= 30) {
        bucket8To30 += net;
      } else {
        bucket30Plus += net;
      }
    }

    final totalAge = (bucket0To7 + bucket8To30 + bucket30Plus).clamp(1.0, double.infinity);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Business Statement',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    'Receivables, payables & payment modes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: t.textSecondary.withOpacity(0.75),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: t.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Row(
                children: [
                  (ReportPeriod.d7, '7D'),
                  (ReportPeriod.d30, '30D'),
                  (ReportPeriod.all, 'All'),
                ].map((pair) {
                  final active = ctrl.reportPeriod == pair.$1;
                  return GestureDetector(
                    onTap: () => ctrl.setReportPeriod(pair.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: active ? t.surfaceCard : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        pair.$2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? t.textPrimary : t.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.accentSoftBg.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Receivable',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.accentSoftText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KhataFormatters.formatInr(stats.toReceive),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.positiveText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'From $customerReceivableCount customers',
                      style: TextStyle(
                        fontSize: 10,
                        color: t.textSecondary.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.negativeSoftBg.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.negativeText.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Payable',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.negativeSoftText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KhataFormatters.formatInr(stats.toPay),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.negativeText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'To $supplierPayableCount suppliers',
                      style: TextStyle(
                        fontSize: 10,
                        color: t.negativeSoftText.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RECEIVABLE AGEING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: t.textPrimary,
                    ),
                  ),
                  KhataIcon(name: 'Clock', size: 15, color: t.warningText),
                ],
              ),
              const SizedBox(height: 12),
              _AgeingRow(
                tokens: t,
                label: '0 – 7 Days (Fresh)',
                amount: bucket0To7,
                fraction: bucket0To7 / totalAge,
                barColor: t.positiveText,
              ),
              const SizedBox(height: 10),
              _AgeingRow(
                tokens: t,
                label: '8 – 30 Days',
                amount: bucket8To30,
                fraction: bucket8To30 / totalAge,
                barColor: t.warningText,
              ),
              const SizedBox(height: 10),
              _AgeingRow(
                tokens: t,
                label: '30+ Days (Delayed)',
                amount: bucket30Plus,
                fraction: bucket30Plus / totalAge,
                barColor: t.negativeText,
                highlightNegative: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'LEDGER VOLUME BY MODE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.8,
                children: PaymentMode.values.map((mode) {
                  double modeTotal = 0;
                  for (final e in ctrl.entries) {
                    if (e.mode == mode) modeTotal += e.amount;
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.textSecondary.withOpacity(0.85),
                          ),
                        ),
                        Text(
                          KhataFormatters.formatInr(modeTotal),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        KhataPressScale(
          onTap: ctrl.exportLedgerCsv,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
            decoration: BoxDecoration(
              color: t.accentPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KhataIcon(name: 'Download', size: 15, color: t.onAccent),
                const SizedBox(width: 8),
                Text(
                  'Download Ledger Statement (CSV)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: t.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AgeingRow extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String label;
  final double amount;
  final double fraction;
  final Color barColor;
  final bool highlightNegative;

  const _AgeingRow({
    required this.tokens,
    required this.label,
    required this.amount,
    required this.fraction,
    required this.barColor,
    this.highlightNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    final safeFrac = fraction.clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
            Text(
              KhataFormatters.formatInr(amount),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: highlightNegative ? tokens.negativeText : tokens.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: tokens.isDark ? const Color(0xFF03140E) : tokens.accentSoftBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  width: constraints.maxWidth * safeFrac,
                  height: 8,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MoreTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _MoreTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final biz = ctrl.business;
    final activeStaffCount = ctrl.staff.where((s) => s.active).length;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVE BUSINESS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: t.positiveText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      biz.businessName.trim().isNotEmpty
                          ? biz.businessName.trim()
                          : 'Set Business Name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      biz.address.trim().isNotEmpty
                          ? biz.address.trim()
                          : 'Add shop address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: t.textSecondary.withOpacity(0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => BusinessProfileModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: t.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.borderSubtle),
                  ),
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.accentSoftText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            children: [
              _MoreRow(
                tokens: t,
                iconName: t.isDark ? 'Moon' : 'Sun',
                iconBg: t.accentSoftBg,
                iconColor: t.isDark ? t.warningText : t.accentSoftText,
                title: 'Emerald Theme Mode',
                subtitle: t.isDark ? 'Emerald Dark active' : 'Emerald Light active',
                trailing: Text(
                  t.isDark ? 'Dark' : 'Light',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: t.positiveText,
                  ),
                ),
                onTap: ctrl.toggleTheme,
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'QrCode',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'My QR Code & UPI',
                subtitle: biz.upiId.isNotEmpty
                    ? biz.upiId
                    : 'Set UPI ID to collect payments',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => UpiQrModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'UserCheck',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'Staff & Access',
                subtitle: '$activeStaffCount active team members',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => StaffModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'Download',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'Backup & Export CSV',
                subtitle: 'Auto-saved locally on device',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: ctrl.exportLedgerCsv,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.surfaceElevated.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: KhataIcon(
                  name: 'ShieldCheck',
                  size: 16,
                  color: t.positiveText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'All customer and supplier entries are stored automatically on your device with instant Undo protection.',
                  style: TextStyle(
                    fontSize: 12,
                    color: t.textSecondary.withOpacity(0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoreRow extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String iconName;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const _MoreRow({
    required this.tokens,
    required this.iconName,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: KhataIcon(name: iconName, size: 16, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: tokens.textSecondary.withOpacity(0.75),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
