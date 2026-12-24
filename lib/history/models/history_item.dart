import 'package:flutter/foundation.dart';

enum HistoryToolType {
  all,
  calculator,
  converter,
  khata,
  budget,
  mandi,
  warranty,
  notes,
  habits,
  doc_vault,
  astrology,
  money_counter,
  vault,
  timer,
  stopwatch,
  datecalc,
  qrcode,
}

extension HistoryToolTypeX on HistoryToolType {
  String get id => name;

  String get label {
    switch (this) {
      case HistoryToolType.all:
        return 'All';
      case HistoryToolType.calculator:
        return 'Calculator';
      case HistoryToolType.converter:
        return 'Converter';
      case HistoryToolType.khata:
        return 'Apna Khata';
      case HistoryToolType.budget:
        return 'ArthaFlow';
      case HistoryToolType.mandi:
        return 'Mandi Bhav';
      case HistoryToolType.warranty:
        return 'Warranty';
      case HistoryToolType.notes:
        return 'Notes';
      case HistoryToolType.habits:
        return 'Habits';
      case HistoryToolType.doc_vault:
        return 'Pahchan Vault';
      case HistoryToolType.astrology:
        return 'Rashifal';
      case HistoryToolType.money_counter:
        return 'Cash Counter';
      case HistoryToolType.vault:
        return 'Password Vault';
      case HistoryToolType.timer:
        return 'Timer';
      case HistoryToolType.stopwatch:
        return 'Stopwatch';
      case HistoryToolType.datecalc:
        return 'Date Calc';
      case HistoryToolType.qrcode:
        return 'QR Code';
    }
  }

  String get toolDestinationName {
    switch (this) {
      case HistoryToolType.all:
        return 'All Tools';
      case HistoryToolType.calculator:
        return 'Calculator';
      case HistoryToolType.converter:
        return 'Unit FX Converter';
      case HistoryToolType.khata:
        return 'Apna Khata Ledger';
      case HistoryToolType.budget:
        return 'ArthaFlow Budget Tracker';
      case HistoryToolType.mandi:
        return 'Mandi Bhav Mandi Galla';
      case HistoryToolType.warranty:
        return 'Warranty Vault';
      case HistoryToolType.notes:
        return 'Pinned Notes';
      case HistoryToolType.habits:
        return 'Habit Hub Tracker';
      case HistoryToolType.doc_vault:
        return 'Pahchan Document Vault';
      case HistoryToolType.astrology:
        return 'Rashifal & Astro Suite';
      case HistoryToolType.money_counter:
        return 'Cash Denomination Counter';
      case HistoryToolType.vault:
        return 'Password & Key Vault';
      case HistoryToolType.timer:
        return 'Timer';
      case HistoryToolType.stopwatch:
        return 'Stopwatch';
      case HistoryToolType.datecalc:
        return 'Date Calculator';
      case HistoryToolType.qrcode:
        return 'QR Scanner & Studio';
    }
  }
}

@immutable
class StopwatchLap {
  final int lap;
  final String split;
  final String total;
  final bool isBest;

  const StopwatchLap({
    required this.lap,
    required this.split,
    required this.total,
    this.isBest = false,
  });
}

@immutable
class HistoryItem {
  final String id;
  final HistoryToolType type;
  final String dateGroup; // 'Today', 'Yesterday', 'Earlier this week'
  final String timestamp;
  final bool starred;

  // Calculator fields
  final String? label;
  final String? expression;
  final String? result;
  final String? subNote;

  // Converter fields
  final String? category;
  final String? fromValue;
  final String? fromUnit;
  final String? toValue;
  final String? toUnit;
  final String? rateInfo;

  // Timer fields
  final String? presetName;
  final String? duration;
  final String? status;

  // Stopwatch fields
  final String? sessionName;
  final String? totalDuration;
  final int? lapsCount;
  final String? bestLap;
  final List<StopwatchLap> laps;

  // Date Calc fields
  final String? mode;
  final String? query;
  final String? breakdown;

  // QR Code fields
  final String? qrType; // 'Wi-Fi', 'URL', 'Contact'
  final String? action;
  final String? title;
  final String? displayValue;
  final String? payload;

  const HistoryItem({
    required this.id,
    required this.type,
    required this.dateGroup,
    required this.timestamp,
    this.starred = false,
    this.label,
    this.expression,
    this.result,
    this.subNote,
    this.category,
    this.fromValue,
    this.fromUnit,
    this.toValue,
    this.toUnit,
    this.rateInfo,
    this.presetName,
    this.duration,
    this.status,
    this.sessionName,
    this.totalDuration,
    this.lapsCount,
    this.bestLap,
    this.laps = const [],
    this.mode,
    this.query,
    this.breakdown,
    this.qrType,
    this.action,
    this.title,
    this.displayValue,
    this.payload,
  });

  HistoryItem copyWith({
    String? id,
    HistoryToolType? type,
    String? dateGroup,
    String? timestamp,
    bool? starred,
    String? label,
    String? expression,
    String? result,
    String? subNote,
    String? category,
    String? fromValue,
    String? fromUnit,
    String? toValue,
    String? toUnit,
    String? rateInfo,
    String? presetName,
    String? duration,
    String? status,
    String? sessionName,
    String? totalDuration,
    int? lapsCount,
    String? bestLap,
    List<StopwatchLap>? laps,
    String? mode,
    String? query,
    String? breakdown,
    String? qrType,
    String? action,
    String? title,
    String? displayValue,
    String? payload,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      type: type ?? this.type,
      dateGroup: dateGroup ?? this.dateGroup,
      timestamp: timestamp ?? this.timestamp,
      starred: starred ?? this.starred,
      label: label ?? this.label,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      subNote: subNote ?? this.subNote,
      category: category ?? this.category,
      fromValue: fromValue ?? this.fromValue,
      fromUnit: fromUnit ?? this.fromUnit,
      toValue: toValue ?? this.toValue,
      toUnit: toUnit ?? this.toUnit,
      rateInfo: rateInfo ?? this.rateInfo,
      presetName: presetName ?? this.presetName,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      sessionName: sessionName ?? this.sessionName,
      totalDuration: totalDuration ?? this.totalDuration,
      lapsCount: lapsCount ?? this.lapsCount,
      bestLap: bestLap ?? this.bestLap,
      laps: laps ?? this.laps,
      mode: mode ?? this.mode,
      query: query ?? this.query,
      breakdown: breakdown ?? this.breakdown,
      qrType: qrType ?? this.qrType,
      action: action ?? this.action,
      title: title ?? this.title,
      displayValue: displayValue ?? this.displayValue,
      payload: payload ?? this.payload,
    );
  }

  String get formattedCopyText {
    switch (type) {
      case HistoryToolType.all:
      case HistoryToolType.calculator:
      case HistoryToolType.khata:
      case HistoryToolType.budget:
      case HistoryToolType.mandi:
      case HistoryToolType.warranty:
      case HistoryToolType.notes:
      case HistoryToolType.habits:
      case HistoryToolType.doc_vault:
      case HistoryToolType.astrology:
      case HistoryToolType.money_counter:
      case HistoryToolType.vault:
        if (expression != null && result != null) {
          return '$expression = $result';
        }
        return result ?? expression ?? label ?? '';
      case HistoryToolType.converter:
        return '$fromValue $fromUnit = $toValue $toUnit';
      case HistoryToolType.timer:
        return '$presetName ($duration)';
      case HistoryToolType.stopwatch:
        return '$sessionName: $totalDuration';
      case HistoryToolType.datecalc:
        return '$query: $result';
      case HistoryToolType.qrcode:
        return payload ?? displayValue ?? title ?? '';
    }
  }

  bool matchesSearch(String queryText) {
    final q = queryText.trim().toLowerCase();
    if (q.isEmpty) return true;

    final fields = [
      label,
      expression,
      result,
      subNote,
      category,
      fromValue,
      fromUnit,
      toValue,
      toUnit,
      rateInfo,
      presetName,
      duration,
      status,
      sessionName,
      totalDuration,
      bestLap,
      mode,
      query,
      breakdown,
      qrType,
      action,
      title,
      displayValue,
      payload,
    ];

    return fields.any((f) => f != null && f.toLowerCase().contains(q));
  }
}

class HistoryGroup {
  final String title;
  final List<HistoryItem> items;

  const HistoryGroup({
    required this.title,
    required this.items,
  });
}

List<HistoryItem> createDefaultHistoryItems() {
  return [];
}
