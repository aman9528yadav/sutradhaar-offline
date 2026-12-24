import 'dart:convert';

enum AppLanguage { en, hi }

enum GuardedSectionId {
  app,
  calculator, calendar, converter, budget, timer, stopwatch, khata, vault, emi, discount, split, warranty, mandi, qr, flashlight, datecalc, history, notes, habits,
  membership,
  parivaarVault,
  documents,
  payments,
}

enum AuthMethodType {
  touchId,
  faceId,
  pin,
}

enum SecurityLogKind {
  unlockSuccess,
  unlockFailed,
  lockoutTriggered,
  intruderAlert,
  pinChanged,
  sectionUnlocked,
  settingsUpdated,
}

class AutoLockOption {
  final int seconds;
  final String labelEn;
  final String labelHi;

  const AutoLockOption({
    required this.seconds,
    required this.labelEn,
    required this.labelHi,
  });

  String label(AppLanguage lang) => lang == AppLanguage.hi ? labelHi : labelEn;

  static const List<AutoLockOption> presets = [
    AutoLockOption(seconds: 0, labelEn: 'Immediately (On Background)', labelHi: 'तुरंत (बैकग्राउंड पर)'),
    AutoLockOption(seconds: 30, labelEn: '30 Seconds', labelHi: '30 सेकंड'),
    AutoLockOption(seconds: 60, labelEn: '1 Minute', labelHi: '1 मिनट'),
    AutoLockOption(seconds: 300, labelEn: '5 Minutes', labelHi: '5 मिनट'),
    AutoLockOption(seconds: 900, labelEn: '15 Minutes', labelHi: '15 मिनट'),
  ];
}

class GuardedSectionInfo {
  final GuardedSectionId id;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;

  const GuardedSectionInfo({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
  });

  String title(AppLanguage lang) => lang == AppLanguage.hi ? titleHi : titleEn;
  String subtitle(AppLanguage lang) =>
      lang == AppLanguage.hi ? subtitleHi : subtitleEn;

  static const List<GuardedSectionInfo> all = [
    GuardedSectionInfo(
      id: GuardedSectionId.calculator,
      titleEn: 'Calculator',
      titleHi: 'कैलकुलेटर',
      subtitleEn: 'Standard & advanced calculations',
      subtitleHi: 'मानक और उन्नत गणनाएं',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.calendar,
      titleEn: 'Calendar',
      titleHi: 'कैलेंडर',
      subtitleEn: 'Events, reminders & schedule',
      subtitleHi: 'इवेंट, रिमाइंडर और शेड्यूल',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.converter,
      titleEn: 'Unit Converter',
      titleHi: 'यूनिट कन्वर्टर',
      subtitleEn: 'Measurement & currency conversions',
      subtitleHi: 'माप और मुद्रा रूपांतरण',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.budget,
      titleEn: 'ArthaFlow Budget',
      titleHi: 'अर्थफ्लो बजट',
      subtitleEn: 'Financial tracking & expenses',
      subtitleHi: 'वित्तीय ट्रैकिंग और खर्च',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.timer,
      titleEn: 'Timer',
      titleHi: 'टाइमर',
      subtitleEn: 'Countdown timer utility',
      subtitleHi: 'काउंटडाउन टाइमर उपयोगिता',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.stopwatch,
      titleEn: 'Stopwatch',
      titleHi: 'स्टॉपवॉच',
      subtitleEn: 'Lap time & interval tracking',
      subtitleHi: 'लैप टाइम और अंतराल ट्रैकिंग',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.khata,
      titleEn: 'Apna Khata',
      titleHi: 'अपना खाता',
      subtitleEn: 'Ledger & transaction records',
      subtitleHi: 'खाता बही और लेनदेन रिकॉर्ड',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.vault,
      titleEn: 'Password Vault',
      titleHi: 'पासवर्ड वॉल्ट',
      subtitleEn: 'Encrypted credential storage',
      subtitleHi: 'एन्क्रिप्टेड क्रेडेंशियल स्टोरेज',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.emi,
      titleEn: 'EMI Calculator',
      titleHi: 'EMI कैलकुलेटर',
      subtitleEn: 'Loan & installment calculations',
      subtitleHi: 'ऋण और किस्त गणना',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.discount,
      titleEn: 'Discount Calculator',
      titleHi: 'डिस्काउंट कैलकुलेटर',
      subtitleEn: 'Savings & markdown calculations',
      subtitleHi: 'बचत और मार्कडाउन गणना',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.split,
      titleEn: 'Bill Splitter',
      titleHi: 'बिल स्प्लिटर',
      subtitleEn: 'Share expenses among friends',
      subtitleHi: 'मित्रों के बीच खर्च साझा करें',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.warranty,
      titleEn: 'Warranty Tracker',
      titleHi: 'वारंटी ट्रैकर',
      subtitleEn: 'Product warranties & receipts',
      subtitleHi: 'उत्पाद वारंटी और रसीदें',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.mandi,
      titleEn: 'Mandi Prices',
      titleHi: 'मंडी भाव',
      subtitleEn: 'Agricultural commodity rates',
      subtitleHi: 'कृषि जिंस दरें',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.qr,
      titleEn: 'QR Suite',
      titleHi: 'क्यूआर सूट',
      subtitleEn: 'QR scanner & generator',
      subtitleHi: 'क्यूआर स्कैनर और जनरेटर',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.flashlight,
      titleEn: 'Flashlight',
      titleHi: 'टॉर्च',
      subtitleEn: 'Torch & SOS strobe utility',
      subtitleHi: 'टॉर्च और एसओएस स्ट्रोब उपयोगिता',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.datecalc,
      titleEn: 'Date Calculator',
      titleHi: 'दिनांक कैलकुलेटर',
      subtitleEn: 'Date difference & intervals',
      subtitleHi: 'दिनांक अंतर और अंतराल',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.history,
      titleEn: 'History',
      titleHi: 'इतिहास',
      subtitleEn: 'Activity and calculation history',
      subtitleHi: 'गतिविधि और गणना इतिहास',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.notes,
      titleEn: 'Notes',
      titleHi: 'नोट्स',
      subtitleEn: 'Secure notes & memos',
      subtitleHi: 'सुरक्षित नोट्स और मेमो',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.habits,
      titleEn: 'Habit Hub',
      titleHi: 'आदत हब',
      subtitleEn: 'Daily habits & streak tracking',
      subtitleHi: 'दैनिक आदतें और स्ट्रीक ट्रैकिंग',
    ),
  ];
}

class SecurityLogEntry {
  final String id;
  final SecurityLogKind kind;
  final String titleEn;
  final String titleHi;
  final String detailEn;
  final String detailHi;
  final DateTime timestamp;

  const SecurityLogEntry({
    required this.id,
    required this.kind,
    required this.titleEn,
    required this.titleHi,
    required this.detailEn,
    required this.detailHi,
    required this.timestamp,
  });

  String title(AppLanguage lang) => lang == AppLanguage.hi ? titleHi : titleEn;
  String detail(AppLanguage lang) =>
      lang == AppLanguage.hi ? detailHi : detailEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'titleEn': titleEn,
        'titleHi': titleHi,
        'detailEn': detailEn,
        'detailHi': detailHi,
        'timestamp': timestamp.toIso8601String(),
      };

  factory SecurityLogEntry.fromJson(Map<String, dynamic> json) {
    return SecurityLogEntry(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      kind: SecurityLogKind.values.firstWhere(
        (e) => e.name == json['kind'],
        orElse: () => SecurityLogKind.settingsUpdated,
      ),
      titleEn: json['titleEn'] as String? ?? '',
      titleHi: json['titleHi'] as String? ?? '',
      detailEn: json['detailEn'] as String? ?? '',
      detailHi: json['detailHi'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class SecuritySettingsState {
  final AppLanguage language;
  final bool appLockEnabled;
  final bool touchIdEnabled;
  final bool faceIdEnabled;
  final bool pinFallbackEnabled;
  final bool pinIsSet;
  final int autoLockSeconds;
  final Map<GuardedSectionId, bool> sectionLocks;
  final bool maskNotifications;
  final bool blurRecentApps;
  final bool vibrateOnError;
  final bool intruderSelfieAlert;
  final List<SecurityLogEntry> logs;

  const SecuritySettingsState({
    required this.language,
    required this.appLockEnabled,
    required this.touchIdEnabled,
    required this.faceIdEnabled,
    required this.pinFallbackEnabled,
    required this.pinIsSet,
    required this.autoLockSeconds,
    required this.sectionLocks,
    required this.maskNotifications,
    required this.blurRecentApps,
    required this.vibrateOnError,
    required this.intruderSelfieAlert,
    required this.logs,
  });

  factory SecuritySettingsState.initial() {
    return const SecuritySettingsState(
      language: AppLanguage.en,
      appLockEnabled: false,
      touchIdEnabled: false,
      faceIdEnabled: false,
      pinFallbackEnabled: true,
      pinIsSet: false,
      autoLockSeconds: 60,
      sectionLocks: {},
      maskNotifications: true,
      blurRecentApps: false,
      vibrateOnError: true,
      intruderSelfieAlert: true,
      logs: [],
    );
  }

  SecuritySettingsState copyWith({
    AppLanguage? language,
    bool? appLockEnabled,
    bool? touchIdEnabled,
    bool? faceIdEnabled,
    bool? pinFallbackEnabled,
    bool? pinIsSet,
    int? autoLockSeconds,
    Map<GuardedSectionId, bool>? sectionLocks,
    bool? maskNotifications,
    bool? blurRecentApps,
    bool? vibrateOnError,
    bool? intruderSelfieAlert,
    List<SecurityLogEntry>? logs,
  }) {
    return SecuritySettingsState(
      language: language ?? this.language,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      touchIdEnabled: touchIdEnabled ?? this.touchIdEnabled,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      pinFallbackEnabled: pinFallbackEnabled ?? this.pinFallbackEnabled,
      pinIsSet: pinIsSet ?? this.pinIsSet,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      sectionLocks: sectionLocks ?? this.sectionLocks,
      maskNotifications: maskNotifications ?? this.maskNotifications,
      blurRecentApps: blurRecentApps ?? this.blurRecentApps,
      vibrateOnError: vibrateOnError ?? this.vibrateOnError,
      intruderSelfieAlert: intruderSelfieAlert ?? this.intruderSelfieAlert,
      logs: logs ?? this.logs,
    );
  }

  String encode() {
    final map = {
      'language': language.name,
      'appLockEnabled': appLockEnabled,
      'touchIdEnabled': touchIdEnabled,
      'faceIdEnabled': faceIdEnabled,
      'pinFallbackEnabled': pinFallbackEnabled,
      'pinIsSet': pinIsSet,
      'autoLockSeconds': autoLockSeconds,
      'sectionLocks': sectionLocks.map((k, v) => MapEntry(k.name, v)),
      'maskNotifications': maskNotifications,
      'blurRecentApps': blurRecentApps,
      'vibrateOnError': vibrateOnError,
      'intruderSelfieAlert': intruderSelfieAlert,
      'logs': logs.map((e) => e.toJson()).toList(),
    };
    return jsonEncode(map);
  }

  static String? extractLegacyPin(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final legacy = map['pinCode'] as String?;
      if (legacy != null && legacy.length == 4) {
        return legacy;
      }
    } catch (_) {}
    return null;
  }

  factory SecuritySettingsState.decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final rawSections = map['sectionLocks'] as Map<String, dynamic>? ?? {};
    final parsedSections = <GuardedSectionId, bool>{};
    for (final id in GuardedSectionId.values) {
      parsedSections[id] = rawSections[id.name] as bool? ?? false;
    }
    final rawLogs = map['logs'] as List<dynamic>? ?? [];
    final parsedLogs = rawLogs
        .whereType<Map<String, dynamic>>()
        .map(SecurityLogEntry.fromJson)
        .toList();
    final legacyPin = (map['pinCode'] as String?) ?? '';

    return SecuritySettingsState(
      language: map['language'] == 'hi' ? AppLanguage.hi : AppLanguage.en,
      appLockEnabled: map['appLockEnabled'] == true,
      touchIdEnabled: map['touchIdEnabled'] == true,
      faceIdEnabled: map['faceIdEnabled'] == true,
      pinFallbackEnabled: map['pinFallbackEnabled'] != false,
      pinIsSet: map['pinIsSet'] == true || legacyPin.length == 4,
      autoLockSeconds: map['autoLockSeconds'] as int? ?? 60,
      sectionLocks: parsedSections,
      maskNotifications: map['maskNotifications'] as bool? ?? true,
      blurRecentApps: map['blurRecentApps'] as bool? ?? false,
      vibrateOnError: map['vibrateOnError'] as bool? ?? true,
      intruderSelfieAlert: map['intruderSelfieAlert'] as bool? ?? true,
      logs: parsedLogs,
    );
  }
}
