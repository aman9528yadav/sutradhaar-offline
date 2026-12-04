import 'package:flutter/foundation.dart';

enum HistoryToolType {
  all,
  calculator,
  converter,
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
        return 'Unit Converter';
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
    bool? starred,
  }) {
    return HistoryItem(
      id: id,
      type: type,
      dateGroup: dateGroup,
      timestamp: timestamp,
      starred: starred ?? this.starred,
      label: label,
      expression: expression,
      result: result,
      subNote: subNote,
      category: category,
      fromValue: fromValue,
      fromUnit: fromUnit,
      toValue: toValue,
      toUnit: toUnit,
      rateInfo: rateInfo,
      presetName: presetName,
      duration: duration,
      status: status,
      sessionName: sessionName,
      totalDuration: totalDuration,
      lapsCount: lapsCount,
      bestLap: bestLap,
      laps: laps,
      mode: mode,
      query: query,
      breakdown: breakdown,
      qrType: qrType,
      action: action,
      title: title,
      displayValue: displayValue,
      payload: payload,
    );
  }

  String get formattedCopyText {
    switch (type) {
      case HistoryToolType.calculator:
        return '${expression ?? ''} = ${result ?? ''}';
      case HistoryToolType.converter:
        return '${fromValue ?? ''} ${fromUnit ?? ''} = ${toValue ?? ''} ${toUnit ?? ''}';
      case HistoryToolType.timer:
        return '${presetName ?? ''} (${duration ?? ''})';
      case HistoryToolType.stopwatch:
        return '${sessionName ?? ''}: ${totalDuration ?? ''}';
      case HistoryToolType.datecalc:
        return '${query ?? ''} → ${result ?? ''}';
      case HistoryToolType.qrcode:
        return payload ?? displayValue ?? '';
      case HistoryToolType.all:
        return '';
    }
  }

  bool matchesSearch(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    final fields = <String?>[
      label,
      expression,
      result,
      subNote,
      category,
      fromUnit,
      toUnit,
      fromValue,
      toValue,
      presetName,
      duration,
      sessionName,
      totalDuration,
      query,
      breakdown,
      title,
      qrType,
      payload,
    ];
    return fields
        .whereType<String>()
        .join(' ')
        .toLowerCase()
        .contains(q);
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

/// Default activity records matching all 6 tools in History.tsx
List<HistoryItem> createDefaultHistoryItems() {
  return const [
    HistoryItem(
      id: 'calc-1',
      type: HistoryToolType.calculator,
      dateGroup: 'Today',
      timestamp: '11:42 AM',
      starred: true,
      label: 'Monthly Freelance Invoice + GST',
      expression: '(48,500 × 1.18) - 2,400',
      result: '54,830',
      subNote: '18% GST included',
    ),
    HistoryItem(
      id: 'conv-1',
      type: HistoryToolType.converter,
      dateGroup: 'Today',
      timestamp: '10:18 AM',
      starred: false,
      category: 'Currency',
      fromValue: '1,250',
      fromUnit: 'USD',
      toValue: '1,05,612.50',
      toUnit: 'INR',
      rateInfo: '1 USD = 84.49 INR',
    ),
    HistoryItem(
      id: 'timer-1',
      type: HistoryToolType.timer,
      dateGroup: 'Today',
      timestamp: '09:05 AM',
      starred: false,
      presetName: 'Deep Focus Pomodoro',
      duration: '25:00',
      status: 'Completed',
    ),
    HistoryItem(
      id: 'stop-1',
      type: HistoryToolType.stopwatch,
      dateGroup: 'Yesterday',
      timestamp: '06:40 PM',
      starred: true,
      sessionName: 'Morning 5K Tempo Run',
      totalDuration: '23:14.82',
      lapsCount: 5,
      bestLap: '04:31.10',
      laps: [
        StopwatchLap(lap: 1, split: '04:42.15', total: '04:42.15'),
        StopwatchLap(lap: 2, split: '04:38.90', total: '09:21.05'),
        StopwatchLap(lap: 3, split: '04:31.10', total: '13:52.15', isBest: true),
        StopwatchLap(lap: 4, split: '04:40.42', total: '18:32.57'),
        StopwatchLap(lap: 5, split: '04:42.25', total: '23:14.82'),
      ],
    ),
    HistoryItem(
      id: 'date-1',
      type: HistoryToolType.datecalc,
      dateGroup: 'Yesterday',
      timestamp: '02:15 PM',
      starred: false,
      mode: 'Date Difference',
      query: 'Dec 4, 2026 → Mar 31, 2027',
      result: '117 Days',
      breakdown: '16 weeks, 5 days • 84 workdays',
    ),
    HistoryItem(
      id: 'qr-1',
      type: HistoryToolType.qrcode,
      dateGroup: 'Earlier this week',
      timestamp: 'Tue, 4:10 PM',
      starred: true,
      qrType: 'Wi-Fi',
      action: 'Generated',
      title: 'Studio_5G_Fiber',
      displayValue: 'WPA2 • Hidden: No',
      payload: 'WIFI:T:WPA;S:Studio_5G_Fiber;P:Sutradhaar2026;;',
    ),
    HistoryItem(
      id: 'qr-2',
      type: HistoryToolType.qrcode,
      dateGroup: 'Earlier this week',
      timestamp: 'Mon, 1:22 PM',
      starred: false,
      qrType: 'URL',
      action: 'Scanned',
      title: 'Project Release Notes',
      displayValue: 'https://sutradhaar.app/v2/changelog',
      payload: 'https://sutradhaar.app/v2/changelog',
    ),
  ];
}
