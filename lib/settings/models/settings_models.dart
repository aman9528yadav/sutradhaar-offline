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
  notifications,
  privacy,
  storage,
  appUpdate,
  hidden,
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

  // Notifications
  final bool pushNotifications;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;

  // Storage & Support
  final double docsStorageGb;
  final double aiCacheGb;
  final double mediaStorageGb;
  final double totalStorageGb;
  final bool autoClearCache50MB;
  final bool hiddenVaultEnabled;
  final bool hiddenVaultStealthMode;

  const SutradhaarSettingsState({
    this.language = 'English',
    this.region = 'India (IST)',
    this.use24HourFormat = true,
    this.startupScreen = 'dashboard',
    this.autoSaveDrafts = true,
    this.hapticFeedback = true,
    this.soundEffects = true,
    this.colorMode = AppColorMode.light,
    this.lightPreset = LightSurfacePreset.crispLight,
    this.darkPreset = DarkSurfacePreset.midnightSlate,
    this.accentPreset = AccentPreset.indigo,
    this.textScale = TextScalePreset.standard,
    this.compactSpacing = false,
    this.pushNotifications = true,
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 0,
    this.quietEndHour = 7,
    this.quietEndMinute = 0,
    this.docsStorageGb = 0.0,
    this.aiCacheGb = 0.0,
    this.mediaStorageGb = 0.0,
    this.totalStorageGb = 5.0,
    this.autoClearCache50MB = false,
    this.hiddenVaultEnabled = false,
    this.hiddenVaultStealthMode = false,
  });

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
    bool? pushNotifications,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    double? docsStorageGb,
    double? aiCacheGb,
    double? mediaStorageGb,
    double? totalStorageGb,
    bool? autoClearCache50MB,
    bool? hiddenVaultEnabled,
    bool? hiddenVaultStealthMode,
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
      pushNotifications: pushNotifications ?? this.pushNotifications,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      docsStorageGb: docsStorageGb ?? this.docsStorageGb,
      aiCacheGb: aiCacheGb ?? this.aiCacheGb,
      mediaStorageGb: mediaStorageGb ?? this.mediaStorageGb,
      totalStorageGb: totalStorageGb ?? this.totalStorageGb,
      autoClearCache50MB: autoClearCache50MB ?? this.autoClearCache50MB,
      hiddenVaultEnabled: hiddenVaultEnabled ?? this.hiddenVaultEnabled,
      hiddenVaultStealthMode:
          hiddenVaultStealthMode ?? this.hiddenVaultStealthMode,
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
        'pushNotifications': pushNotifications,
        'quietHoursEnabled': quietHoursEnabled,
        'quietStartHour': quietStartHour,
        'quietStartMinute': quietStartMinute,
        'quietEndHour': quietEndHour,
        'quietEndMinute': quietEndMinute,
        'docsStorageGb': docsStorageGb,
        'aiCacheGb': aiCacheGb,
        'mediaStorageGb': mediaStorageGb,
        'totalStorageGb': totalStorageGb,
        'autoClearCache50MB': autoClearCache50MB,
        'hiddenVaultEnabled': hiddenVaultEnabled,
        'hiddenVaultStealthMode': hiddenVaultStealthMode,
      };

  String toPrettyExportJson() =>
      const JsonEncoder.withIndent('  ').convert(toJson());

  factory SutradhaarSettingsState.fromJson(Map<String, dynamic> json) {
    return SutradhaarSettingsState(
      language: json['language'] as String? ?? 'English',
      region: json['region'] as String? ?? 'India (IST)',
      use24HourFormat: json['use24HourFormat'] as bool? ?? true,
      startupScreen: switch (json['startupScreen'] as String?) {
        null || '' || 'Hub' || 'Workspace' || 'Last Open' => 'dashboard',
        final String v => v,
      },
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
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? true,
      quietStartHour: json['quietStartHour'] as int? ?? 22,
      quietStartMinute: json['quietStartMinute'] as int? ?? 0,
      quietEndHour: json['quietEndHour'] as int? ?? 7,
      quietEndMinute: json['quietEndMinute'] as int? ?? 0,
      docsStorageGb: (json['docsStorageGb'] as num?)?.toDouble() ?? 1.12,
      aiCacheGb: (json['aiCacheGb'] as num?)?.toDouble() ?? 0.48,
      mediaStorageGb: (json['mediaStorageGb'] as num?)?.toDouble() ?? 0.24,
      totalStorageGb: (json['totalStorageGb'] as num?)?.toDouble() ?? 5.0,
      autoClearCache50MB: json['autoClearCache50MB'] as bool? ?? false,
      hiddenVaultEnabled: json['hiddenVaultEnabled'] as bool? ?? false,
      hiddenVaultStealthMode:
          json['hiddenVaultStealthMode'] as bool? ?? false,
    );
  }
}
