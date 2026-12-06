import 'dart:convert';

enum AppLanguage { en, hi }

enum GuardedSectionId {
  app,
  calculator, calendar, converter, budget, timer, stopwatch, khata, vault, emi, discount, split, warranty, mandi, qr, datecalc, history, notes, habits,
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
    AutoLockOption(seconds: 0, labelEn: 'Immediately', labelHi: 'तुरंत'),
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
      id: GuardedSectionId.membership,
      titleEn: 'Membership & Billing',
      titleHi: 'सदस्यता और बिलिंग',
      subtitleEn: 'Pro/Parivaar plan, GST invoices & redemption codes',
      subtitleHi: 'प्रो/परिवार प्लान, GST चालान और रिडेम्पशन कोड',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.parivaarVault,
      titleEn: 'Parivaar Family Vault',
      titleHi: 'परिवार फैमिली वॉल्ट',
      subtitleEn: '5-member shared access keys & family records',
      subtitleHi: '5-सदस्य साझा एक्सेस कुंजी और पारिवारिक रिकॉर्ड',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.documents,
      titleEn: 'Saved Certificates & Docs',
      titleHi: 'सहेजे गए प्रमाण पत्र और दस्तावेज़',
      subtitleEn: 'Activation certificates & encrypted exports',
      subtitleHi: 'सक्रियण प्रमाण पत्र और एन्क्रिप्टेड निर्यात',
    ),
    GuardedSectionInfo(
      id: GuardedSectionId.payments,
      titleEn: 'UPI AutoPay & Cards',
      titleHi: 'UPI ऑटोपे और कार्ड',
      subtitleEn: 'Mandate handles, saved cards & billing preferences',
      subtitleHi: 'मैंडेट हैंडल, सहेजे गए कार्ड और बिलिंग प्राथमिकताएं',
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
  final String pinCode;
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
    required this.pinCode,
    required this.autoLockSeconds,
    required this.sectionLocks,
    required this.maskNotifications,
    required this.blurRecentApps,
    required this.vibrateOnError,
    required this.intruderSelfieAlert,
    required this.logs,
  });

  factory SecuritySettingsState.initial() {
    final now = DateTime.now();
    return SecuritySettingsState(
      language: AppLanguage.en,
      appLockEnabled: true,
      touchIdEnabled: true,
      faceIdEnabled: true,
      pinFallbackEnabled: true,
      pinCode: '1234',
      autoLockSeconds: 60,
      sectionLocks: const {
        GuardedSectionId.membership: true,
        GuardedSectionId.parivaarVault: true,
        GuardedSectionId.documents: true,
        GuardedSectionId.payments: true,
      },
      maskNotifications: true,
      blurRecentApps: true,
      vibrateOnError: true,
      intruderSelfieAlert: true,
      logs: [
        SecurityLogEntry(
          id: 'seed-1',
          kind: SecurityLogKind.unlockSuccess,
          titleEn: 'App Unlocked via Touch ID',
          titleHi: 'Touch ID द्वारा ऐप अनलॉक किया गया',
          detailEn: 'Biometric hardware signature verified',
          detailHi: 'बायोमेट्रिक हार्डवेयर हस्ताक्षर सत्यापित',
          timestamp: now.subtract(const Duration(minutes: 14)),
        ),
        SecurityLogEntry(
          id: 'seed-2',
          kind: SecurityLogKind.settingsUpdated,
          titleEn: 'Parivaar Vault Guard Enabled',
          titleHi: 'परिवार वॉल्ट सुरक्षा सक्रिय की गई',
          detailEn: 'Requires biometric or 4-digit PIN',
          detailHi: 'बायोमेट्रिक या 4-अंकीय पिन आवश्यक है',
          timestamp: now.subtract(const Duration(hours: 3)),
        ),
      ],
    );
  }

  SecuritySettingsState copyWith({
    AppLanguage? language,
    bool? appLockEnabled,
    bool? touchIdEnabled,
    bool? faceIdEnabled,
    bool? pinFallbackEnabled,
    String? pinCode,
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
      pinCode: pinCode ?? this.pinCode,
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
      'pinCode': pinCode,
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

  factory SecuritySettingsState.decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final defaults = SecuritySettingsState.initial();
    final rawSections = map['sectionLocks'] as Map<String, dynamic>? ?? {};
    final parsedSections = <GuardedSectionId, bool>{};
    for (final id in GuardedSectionId.values) {
      parsedSections[id] =
          rawSections[id.name] as bool? ?? defaults.sectionLocks[id]!;
    }
    final rawLogs = map['logs'] as List<dynamic>? ?? [];
    final parsedLogs = rawLogs
        .whereType<Map<String, dynamic>>()
        .map(SecurityLogEntry.fromJson)
        .toList();

    return SecuritySettingsState(
      language: map['language'] == 'hi' ? AppLanguage.hi : AppLanguage.en,
      appLockEnabled: map['appLockEnabled'] as bool? ?? true,
      touchIdEnabled: map['touchIdEnabled'] as bool? ?? true,
      faceIdEnabled: map['faceIdEnabled'] as bool? ?? true,
      pinFallbackEnabled: map['pinFallbackEnabled'] as bool? ?? true,
      pinCode: (map['pinCode'] as String?)?.length == 4
          ? map['pinCode'] as String
          : '1234',
      autoLockSeconds: map['autoLockSeconds'] as int? ?? 60,
      sectionLocks: parsedSections,
      maskNotifications: map['maskNotifications'] as bool? ?? true,
      blurRecentApps: map['blurRecentApps'] as bool? ?? true,
      vibrateOnError: map['vibrateOnError'] as bool? ?? true,
      intruderSelfieAlert: map['intruderSelfieAlert'] as bool? ?? true,
      logs: parsedLogs.isEmpty ? defaults.logs : parsedLogs,
    );
  }
}
