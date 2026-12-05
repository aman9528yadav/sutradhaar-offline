import 'dart:convert';
import 'package:flutter/material.dart';

enum AppColorMode { light, dark }

enum LightSurfacePreset { crispLight, warmPaper, pureWhite }

enum DarkSurfacePreset { midnightSlate, pureOled, deepIndigo }

enum AccentPreset { indigo, terracotta, emerald, slate }

enum TextScalePreset { small, standard, large }

enum SettingsCategoryId {
  general,
  appearance,
  account,
  notifications,
  privacy,
  ai,
  storage,
}

class ActiveSession {
  final String id;
  final String deviceName;
  final String location;
  final String lastActive;
  final String deviceType; // 'laptop' | 'phone' | 'tablet'
  final bool isCurrent;

  const ActiveSession({
    required this.id,
    required this.deviceName,
    required this.location,
    required this.lastActive,
    required this.deviceType,
    this.isCurrent = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'deviceName': deviceName,
        'location': location,
        'lastActive': lastActive,
        'deviceType': deviceType,
        'isCurrent': isCurrent,
      };

  factory ActiveSession.fromJson(Map<String, dynamic> json) => ActiveSession(
        id: json['id'] as String? ?? '',
        deviceName: json['deviceName'] as String? ?? 'Unknown Device',
        location: json['location'] as String? ?? 'Unknown',
        lastActive: json['lastActive'] as String? ?? 'Recently',
        deviceType: json['deviceType'] as String? ?? 'phone',
        isCurrent: json['isCurrent'] as bool? ?? false,
      );
}

class SutradhaarSettingsState {
  // General
  final String language;
  final String region;
  final bool use24HourFormat;
  final String startupScreen;
  final bool autoSaveDrafts;
  final bool hapticFeedback;
  final bool soundEffects;

  // Appearance
  final AppColorMode colorMode;
  final LightSurfacePreset lightPreset;
  final DarkSurfacePreset darkPreset;
  final AccentPreset accentPreset;
  final TextScalePreset textScale;
  final bool compactSpacing;

  // Account & Profile
  final String fullName;
  final String email;
  final String role;
  final String workspace;

  // Notifications
  final bool pushNotifications;
  final bool emailDigest;
  final bool mentionsReplies;
  final bool aiCompletionAlerts;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;

  // Privacy & Security
  final bool twoFactorEnabled;
  final bool biometricLock;
  final bool shareDiagnostics;
  final List<ActiveSession> activeSessions;

  // AI & Workspace
  final String aiEngine;
  final String responseStyle;
  final bool liveWebGrounding;
  final bool contextMemory;
  final bool autoCiteSources;

  // Storage & Support
  final bool cloudAutoBackup;
  final double docsStorageGb;
  final double aiCacheGb;
  final double mediaStorageGb;
  final double totalStorageGb;
  final bool isFavorite;
  final bool usePhoneFrame;

  const SutradhaarSettingsState({
    this.language = 'English',
    this.region = 'India (IST)',
    this.use24HourFormat = true,
    this.startupScreen = 'Hub',
    this.autoSaveDrafts = true,
    this.hapticFeedback = true,
    this.soundEffects = true,
    this.colorMode = AppColorMode.light,
    this.lightPreset = LightSurfacePreset.crispLight,
    this.darkPreset = DarkSurfacePreset.midnightSlate,
    this.accentPreset = AccentPreset.indigo,
    this.textScale = TextScalePreset.standard,
    this.compactSpacing = false,
    this.fullName = 'Aarav Sharma',
    this.email = 'aarav.sharma@sutradhaar.in',
    this.role = 'Lead Product Architect',
    this.workspace = 'Sutradhaar Core',
    this.pushNotifications = true,
    this.emailDigest = true,
    this.mentionsReplies = true,
    this.aiCompletionAlerts = true,
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 0,
    this.quietEndHour = 7,
    this.quietEndMinute = 0,
    this.twoFactorEnabled = true,
    this.biometricLock = true,
    this.shareDiagnostics = false,
    this.activeSessions = defaultSessions,
    this.aiEngine = 'Auto',
    this.responseStyle = 'Balanced',
    this.liveWebGrounding = true,
    this.contextMemory = true,
    this.autoCiteSources = true,
    this.cloudAutoBackup = true,
    this.docsStorageGb = 1.12,
    this.aiCacheGb = 0.48,
    this.mediaStorageGb = 0.24,
    this.totalStorageGb = 5.0,
    this.isFavorite = false,
    this.usePhoneFrame = true,
  });

  static const List<ActiveSession> defaultSessions = [
    ActiveSession(
      id: 'sess-1',
      deviceName: 'MacBook Pro 16"',
      location: 'Bengaluru, IN',
      lastActive: 'Active now',
      deviceType: 'laptop',
      isCurrent: true,
    ),
    ActiveSession(
      id: 'sess-2',
      deviceName: 'iPhone 16 Pro',
      location: 'Mumbai, IN',
      lastActive: '2 hours ago',
      deviceType: 'phone',
    ),
    ActiveSession(
      id: 'sess-3',
      deviceName: 'iPad Air M2',
      location: 'New Delhi, IN',
      lastActive: 'Yesterday',
      deviceType: 'tablet',
    ),
  ];

  double get usedStorageGb =>
      double.parse((docsStorageGb + aiCacheGb + mediaStorageGb).toStringAsFixed(2));

  double get storageRatio => (usedStorageGb / totalStorageGb).clamp(0.0, 1.0);

  TimeOfDay get quietStartTime =>
      TimeOfDay(hour: quietStartHour, minute: quietStartMinute);

  TimeOfDay get quietEndTime =>
      TimeOfDay(hour: quietEndHour, minute: quietEndMinute);

  String formatTime(int hour, int minute) {
    final String mm = minute.toString().padLeft(2, '0');
    if (use24HourFormat) {
      return '${hour.toString().padLeft(2, '0')}:$mm';
    }
    final String period = hour >= 12 ? 'PM' : 'AM';
    final int h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12:$mm $period';
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'AS';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  SutradhaarSettingsState copyWith({
    String? language,
    String? region,
    bool? use24HourFormat,
    String? startupScreen,
    bool? autoSaveDrafts,
    bool? hapticFeedback,
    bool? soundEffects,
    AppColorMode? colorMode,
    LightSurfacePreset? lightPreset,
    DarkSurfacePreset? darkPreset,
    AccentPreset? accentPreset,
    TextScalePreset? textScale,
    bool? compactSpacing,
    String? fullName,
    String? email,
    String? role,
    String? workspace,
    bool? pushNotifications,
    bool? emailDigest,
    bool? mentionsReplies,
    bool? aiCompletionAlerts,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    bool? twoFactorEnabled,
    bool? biometricLock,
    bool? shareDiagnostics,
    List<ActiveSession>? activeSessions,
    String? aiEngine,
    String? responseStyle,
    bool? liveWebGrounding,
    bool? contextMemory,
    bool? autoCiteSources,
    bool? cloudAutoBackup,
    double? docsStorageGb,
    double? aiCacheGb,
    double? mediaStorageGb,
    double? totalStorageGb,
    bool? isFavorite,
    bool? usePhoneFrame,
  }) {
    return SutradhaarSettingsState(
      language: language ?? this.language,
      region: region ?? this.region,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      startupScreen: startupScreen ?? this.startupScreen,
      autoSaveDrafts: autoSaveDrafts ?? this.autoSaveDrafts,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      soundEffects: soundEffects ?? this.soundEffects,
      colorMode: colorMode ?? this.colorMode,
      lightPreset: lightPreset ?? this.lightPreset,
      darkPreset: darkPreset ?? this.darkPreset,
      accentPreset: accentPreset ?? this.accentPreset,
      textScale: textScale ?? this.textScale,
      compactSpacing: compactSpacing ?? this.compactSpacing,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      workspace: workspace ?? this.workspace,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailDigest: emailDigest ?? this.emailDigest,
      mentionsReplies: mentionsReplies ?? this.mentionsReplies,
      aiCompletionAlerts: aiCompletionAlerts ?? this.aiCompletionAlerts,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      biometricLock: biometricLock ?? this.biometricLock,
      shareDiagnostics: shareDiagnostics ?? this.shareDiagnostics,
      activeSessions: activeSessions ?? this.activeSessions,
      aiEngine: aiEngine ?? this.aiEngine,
      responseStyle: responseStyle ?? this.responseStyle,
      liveWebGrounding: liveWebGrounding ?? this.liveWebGrounding,
      contextMemory: contextMemory ?? this.contextMemory,
      autoCiteSources: autoCiteSources ?? this.autoCiteSources,
      cloudAutoBackup: cloudAutoBackup ?? this.cloudAutoBackup,
      docsStorageGb: docsStorageGb ?? this.docsStorageGb,
      aiCacheGb: aiCacheGb ?? this.aiCacheGb,
      mediaStorageGb: mediaStorageGb ?? this.mediaStorageGb,
      totalStorageGb: totalStorageGb ?? this.totalStorageGb,
      isFavorite: isFavorite ?? this.isFavorite,
      usePhoneFrame: usePhoneFrame ?? this.usePhoneFrame,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language,
        'region': region,
        'use24HourFormat': use24HourFormat,
        'startupScreen': startupScreen,
        'autoSaveDrafts': autoSaveDrafts,
        'hapticFeedback': hapticFeedback,
        'soundEffects': soundEffects,
        'colorMode': colorMode.name,
        'lightPreset': lightPreset.name,
        'darkPreset': darkPreset.name,
        'accentPreset': accentPreset.name,
        'textScale': textScale.name,
        'compactSpacing': compactSpacing,
        'fullName': fullName,
        'email': email,
        'role': role,
        'workspace': workspace,
        'pushNotifications': pushNotifications,
        'emailDigest': emailDigest,
        'mentionsReplies': mentionsReplies,
        'aiCompletionAlerts': aiCompletionAlerts,
        'quietHoursEnabled': quietHoursEnabled,
        'quietStartHour': quietStartHour,
        'quietStartMinute': quietStartMinute,
        'quietEndHour': quietEndHour,
        'quietEndMinute': quietEndMinute,
        'twoFactorEnabled': twoFactorEnabled,
        'biometricLock': biometricLock,
        'shareDiagnostics': shareDiagnostics,
        'activeSessions': activeSessions.map((e) => e.toJson()).toList(),
        'aiEngine': aiEngine,
        'responseStyle': responseStyle,
        'liveWebGrounding': liveWebGrounding,
        'contextMemory': contextMemory,
        'autoCiteSources': autoCiteSources,
        'cloudAutoBackup': cloudAutoBackup,
        'docsStorageGb': docsStorageGb,
        'aiCacheGb': aiCacheGb,
        'mediaStorageGb': mediaStorageGb,
        'totalStorageGb': totalStorageGb,
        'isFavorite': isFavorite,
        'usePhoneFrame': usePhoneFrame,
      };

  String toPrettyExportJson() =>
      const JsonEncoder.withIndent('  ').convert(toJson());

  factory SutradhaarSettingsState.fromJson(Map<String, dynamic> json) {
    return SutradhaarSettingsState(
      language: json['language'] as String? ?? 'English',
      region: json['region'] as String? ?? 'India (IST)',
      use24HourFormat: json['use24HourFormat'] as bool? ?? true,
      startupScreen: json['startupScreen'] as String? ?? 'Hub',
      autoSaveDrafts: json['autoSaveDrafts'] as bool? ?? true,
      hapticFeedback: json['hapticFeedback'] as bool? ?? true,
      soundEffects: json['soundEffects'] as bool? ?? true,
      colorMode: AppColorMode.values.firstWhere(
        (e) => e.name == json['colorMode'],
        orElse: () => AppColorMode.light,
      ),
      lightPreset: LightSurfacePreset.values.firstWhere(
        (e) => e.name == json['lightPreset'],
        orElse: () => LightSurfacePreset.crispLight,
      ),
      darkPreset: DarkSurfacePreset.values.firstWhere(
        (e) => e.name == json['darkPreset'],
        orElse: () => DarkSurfacePreset.midnightSlate,
      ),
      accentPreset: AccentPreset.values.firstWhere(
        (e) => e.name == json['accentPreset'],
        orElse: () => AccentPreset.indigo,
      ),
      textScale: TextScalePreset.values.firstWhere(
        (e) => e.name == json['textScale'],
        orElse: () => TextScalePreset.standard,
      ),
      compactSpacing: json['compactSpacing'] as bool? ?? false,
      fullName: json['fullName'] as String? ?? 'Aarav Sharma',
      email: json['email'] as String? ?? 'aarav.sharma@sutradhaar.in',
      role: json['role'] as String? ?? 'Lead Product Architect',
      workspace: json['workspace'] as String? ?? 'Sutradhaar Core',
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      emailDigest: json['emailDigest'] as bool? ?? true,
      mentionsReplies: json['mentionsReplies'] as bool? ?? true,
      aiCompletionAlerts: json['aiCompletionAlerts'] as bool? ?? true,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? true,
      quietStartHour: json['quietStartHour'] as int? ?? 22,
      quietStartMinute: json['quietStartMinute'] as int? ?? 0,
      quietEndHour: json['quietEndHour'] as int? ?? 7,
      quietEndMinute: json['quietEndMinute'] as int? ?? 0,
      twoFactorEnabled: json['twoFactorEnabled'] as bool? ?? true,
      biometricLock: json['biometricLock'] as bool? ?? true,
      shareDiagnostics: json['shareDiagnostics'] as bool? ?? false,
      activeSessions: (json['activeSessions'] as List<dynamic>?)
              ?.map((e) => ActiveSession.fromJson(e as Map<String, dynamic>))
              .toList() ??
          defaultSessions,
      aiEngine: json['aiEngine'] as String? ?? 'Auto',
      responseStyle: json['responseStyle'] as String? ?? 'Balanced',
      liveWebGrounding: json['liveWebGrounding'] as bool? ?? true,
      contextMemory: json['contextMemory'] as bool? ?? true,
      autoCiteSources: json['autoCiteSources'] as bool? ?? true,
      cloudAutoBackup: json['cloudAutoBackup'] as bool? ?? true,
      docsStorageGb: (json['docsStorageGb'] as num?)?.toDouble() ?? 1.12,
      aiCacheGb: (json['aiCacheGb'] as num?)?.toDouble() ?? 0.48,
      mediaStorageGb: (json['mediaStorageGb'] as num?)?.toDouble() ?? 0.24,
      totalStorageGb: (json['totalStorageGb'] as num?)?.toDouble() ?? 5.0,
      isFavorite: json['isFavorite'] as bool? ?? false,
      usePhoneFrame: json['usePhoneFrame'] as bool? ?? true,
    );
  }
}
