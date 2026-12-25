import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/onesignal_service.dart';
import 'tool_id_aliases.dart';

enum RemoteMaintenanceScope { global, partial, degraded }

enum RemoteTimerStyle { flipCard, circularRing, compactPill }

enum RemoteTimerZeroBehavior {
  autoCheckUnlock,
  showFinalizingSpinner,
  hideTimerGeneric,
}

enum RemoteAccentTheme { emerald, amber, crimson }

enum ToolAccessStatus {
  allowed,
  loginRequired,
  tierUpgradeRequired,
  maintenanceBlocked,
  disabledByAdmin,
}

enum RemoteReleaseHighlightTag {
  newFeature,
  improvement,
  bugFix,
  security;

  String get label => switch (this) {
        RemoteReleaseHighlightTag.newFeature => 'New',
        RemoteReleaseHighlightTag.improvement => 'Improved',
        RemoteReleaseHighlightTag.bugFix => 'Fix',
        RemoteReleaseHighlightTag.security => 'Security',
      };

  static RemoteReleaseHighlightTag fromKey(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'new' || 'newfeature' => RemoteReleaseHighlightTag.newFeature,
      'improved' || 'improvement' => RemoteReleaseHighlightTag.improvement,
      'fix' || 'bugfix' => RemoteReleaseHighlightTag.bugFix,
      'security' => RemoteReleaseHighlightTag.security,
      _ => RemoteReleaseHighlightTag.improvement,
    };
  }
}

@immutable
class RemoteReleaseHighlight {
  const RemoteReleaseHighlight({
    required this.tag,
    required this.textEn,
    this.textHi = '',
  });

  final RemoteReleaseHighlightTag tag;
  final String textEn;
  final String textHi;

  String textForLanguage({bool preferHindi = false}) {
    if (preferHindi && textHi.trim().isNotEmpty) return textHi.trim();
    return textEn.trim().isNotEmpty ? textEn.trim() : textHi.trim();
  }

  factory RemoteReleaseHighlight.fromJson(Map<String, dynamic> json) {
    return RemoteReleaseHighlight(
      tag: RemoteReleaseHighlightTag.fromKey(json['tag']?.toString()),
      textEn: json['en']?.toString() ?? json['textEn']?.toString() ?? '',
      textHi: json['hi']?.toString() ?? json['textHi']?.toString() ?? '',
    );
  }
}

@immutable
class RemoteWhatsNew {
  const RemoteWhatsNew({
    this.headlineEn = '',
    this.headlineHi = '',
    this.calloutEn = '',
    this.calloutHi = '',
    this.items = const [],
  });

  final String headlineEn;
  final String headlineHi;
  final String calloutEn;
  final String calloutHi;
  final List<RemoteReleaseHighlight> items;

  bool get isEmpty =>
      headlineEn.trim().isEmpty &&
      headlineHi.trim().isEmpty &&
      calloutEn.trim().isEmpty &&
      calloutHi.trim().isEmpty &&
      items.isEmpty;

  String headline({bool preferHindi = false}) {
    if (preferHindi && headlineHi.trim().isNotEmpty) return headlineHi.trim();
    return headlineEn.trim();
  }

  String callout({bool preferHindi = false}) {
    if (preferHindi && calloutHi.trim().isNotEmpty) return calloutHi.trim();
    return calloutEn.trim();
  }

  factory RemoteWhatsNew.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = <RemoteReleaseHighlight>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          final item = RemoteReleaseHighlight.fromJson(
            Map<String, dynamic>.from(raw),
          );
          if (item.textEn.trim().isNotEmpty || item.textHi.trim().isNotEmpty) {
            parsedItems.add(item);
          }
        }
      }
    }
    return RemoteWhatsNew(
      headlineEn: json['headlineEn']?.toString() ?? '',
      headlineHi: json['headlineHi']?.toString() ?? '',
      calloutEn: json['calloutEn']?.toString() ?? '',
      calloutHi: json['calloutHi']?.toString() ?? '',
      items: parsedItems,
    );
  }
}

@immutable
class ToolAccessDecision {
  const ToolAccessDecision({
    required this.status,
    required this.canonicalToolId,
    required this.requiredTier,
    required this.userTier,
  });

  final ToolAccessStatus status;
  final String canonicalToolId;
  final String requiredTier;
  final String userTier;

  bool get isAllowed => status == ToolAccessStatus.allowed;
}

class RemotePlanOverride {
  const RemotePlanOverride({
    required this.tier,
    required this.tagline,
    required this.monthlyInr,
    required this.annualInr,
    this.lifetimeInr,
    this.aiDailyQuota = 5,
    this.visible = true,
  });

  final String tier;
  final String tagline;
  final int monthlyInr;
  final int annualInr;
  final int? lifetimeInr;
  final int aiDailyQuota;
  final bool visible;

  factory RemotePlanOverride.fromJson(Map<String, dynamic> json) {
    return RemotePlanOverride(
      tier: SutradhaarRemoteControl.normalizeTierString(json['tier']),
      tagline: json['tagline']?.toString() ?? '',
      monthlyInr: (json['monthlyInr'] as num?)?.toInt() ?? 0,
      annualInr: (json['annualInr'] as num?)?.toInt() ?? 0,
      lifetimeInr: (json['lifetimeInr'] as num?)?.toInt(),
      aiDailyQuota: (json['aiDailyQuota'] as num?)?.toInt() ?? 5,
      visible: json['visible'] as bool? ?? true,
    );
  }
}

class RemoteAnnouncement {
  const RemoteAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.channel,
    required this.audience,
    required this.active,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String channel; // 'push' | 'inAppBanner' | 'modal'
  final String audience; // 'allUsers' | 'paidMembers' | 'starterFree' | 'outdatedBuilds'
  final bool active;
  final DateTime? createdAt;

  factory RemoteAnnouncement.fromJson(Map<String, dynamic> json) {
    return RemoteAnnouncement(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      channel: json['channel']?.toString() ?? 'inAppBanner',
      audience: json['audience']?.toString() ?? 'allUsers',
      active: json['active'] as bool? ?? true,
      createdAt: SutradhaarRemoteControl.parseTimestampOrIso(json['createdAt']),
    );
  }
}

class RemoteDirectNotification {
  const RemoteDirectNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final DateTime? createdAt;
}

class RemoteMaintenanceButtons {
  const RemoteMaintenanceButtons({
    this.retry = true,
    this.support = true,
    this.statusPage = false,
    this.statusUrl = 'https://status.sutradhaar.app',
    this.notifyMe = true,
  });

  final bool retry;
  final bool support;
  final bool statusPage;
  final String statusUrl;
  final bool notifyMe;

  factory RemoteMaintenanceButtons.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RemoteMaintenanceButtons();
    return RemoteMaintenanceButtons(
      retry: json['retry'] as bool? ?? true,
      support: json['support'] as bool? ?? true,
      statusPage: json['statusPage'] as bool? ?? false,
      statusUrl:
          json['statusUrl'] as String? ?? 'https://status.sutradhaar.app',
      notifyMe: json['notifyMe'] as bool? ?? true,
    );
  }
}

class RemoteMaintenanceConfig {
  const RemoteMaintenanceConfig({
    this.isEnabled = false,
    this.scope = RemoteMaintenanceScope.global,
    this.status = 'ended',
    this.blockedModules = const [],
    this.startAt,
    this.endAt,
    this.preWarningMinutes = 15,
    this.autoDisableAtEnd = true,
    this.timerZeroBehavior = RemoteTimerZeroBehavior.autoCheckUnlock,
    this.headingEn = 'Scheduled Maintenance',
    this.subtitleEn = 'We are upgrading Sutradhaar services for better speed.',
    this.bodyEn =
        'Your offline tools, notes, and Khata entries remain safe on your device.',
    this.showTimer = true,
    this.timerStyle = RemoteTimerStyle.flipCard,
    this.timerLabelEn = 'Estimated return in',
    this.showEndTime = true,
    this.showProgress = false,
    this.progressPercent = 0,
    this.statusChecklist = const [],
    this.illustrationKey = 'wrench_gear',
    this.accentTheme = RemoteAccentTheme.emerald,
    this.buttons = const RemoteMaintenanceButtons(),
    this.targetPlatforms = const ['android'],
    this.targetTiers = const ['starter', 'pro', 'parivaar', 'founder'],
    this.maxBlockedVersionCode,
    this.bypassUids = const [],
    this.bypassEmails = const [],
    this.bypassDeviceIds = const [],
    this.minBypassVersionCode = 999999,
  });

  final bool isEnabled;
  final RemoteMaintenanceScope scope;
  final String status;
  final List<String> blockedModules;
  final DateTime? startAt;
  final DateTime? endAt;
  final int preWarningMinutes;
  final bool autoDisableAtEnd;
  final RemoteTimerZeroBehavior timerZeroBehavior;
  final String headingEn;
  final String subtitleEn;
  final String bodyEn;
  final bool showTimer;
  final RemoteTimerStyle timerStyle;
  final String timerLabelEn;
  final bool showEndTime;
  final bool showProgress;
  final int progressPercent;
  final List<String> statusChecklist;
  final String illustrationKey;
  final RemoteAccentTheme accentTheme;
  final RemoteMaintenanceButtons buttons;
  final List<String> targetPlatforms;
  final List<String> targetTiers;
  final int? maxBlockedVersionCode;
  final List<String> bypassUids;
  final List<String> bypassEmails;
  final List<String> bypassDeviceIds;
  final int minBypassVersionCode;

  factory RemoteMaintenanceConfig.fromJson(Map<String, dynamic> json) {
    List<String> strList(dynamic v, [List<String> fallback = const []]) =>
        v is List ? v.map((e) => e.toString()).toList() : fallback;

    T enumByName<T extends Enum>(List<T> values, dynamic raw, T fallback) {
      final name = raw?.toString();
      if (name == null) return fallback;
      for (final item in values) {
        if (item.name == name) return item;
      }
      return fallback;
    }

    return RemoteMaintenanceConfig(
      isEnabled: json['isEnabled'] as bool? ?? false,
      scope: enumByName(
        RemoteMaintenanceScope.values,
        json['scope'],
        RemoteMaintenanceScope.global,
      ),
      status: json['status']?.toString() ?? 'ended',
      blockedModules: strList(json['blockedModules']),
      startAt: SutradhaarRemoteControl.parseTimestampOrIso(json['startAt']),
      endAt: SutradhaarRemoteControl.parseTimestampOrIso(json['endAt']),
      preWarningMinutes: (json['preWarningMinutes'] as num?)?.toInt() ?? 15,
      autoDisableAtEnd: json['autoDisableAtEnd'] as bool? ?? true,
      timerZeroBehavior: enumByName(
        RemoteTimerZeroBehavior.values,
        json['timerZeroBehavior'],
        RemoteTimerZeroBehavior.autoCheckUnlock,
      ),
      headingEn: json['headingEn'] as String? ?? 'Scheduled Maintenance',
      subtitleEn: json['subtitleEn'] as String? ??
          'We are upgrading Sutradhaar services for better speed.',
      bodyEn: json['bodyEn'] as String? ??
          'Your offline tools, notes, and Khata entries remain safe on your device.',
      showTimer: json['showTimer'] as bool? ?? true,
      timerStyle: enumByName(
        RemoteTimerStyle.values,
        json['timerStyle'],
        RemoteTimerStyle.flipCard,
      ),
      timerLabelEn: json['timerLabelEn'] as String? ?? 'Estimated return in',
      showEndTime: json['showEndTime'] as bool? ?? true,
      showProgress: json['showProgress'] as bool? ?? false,
      progressPercent: (json['progressPercent'] as num?)?.toInt() ?? 0,
      statusChecklist: strList(json['statusChecklist']),
      illustrationKey: json['illustrationKey'] as String? ?? 'wrench_gear',
      accentTheme: enumByName(
        RemoteAccentTheme.values,
        json['accentTheme'],
        RemoteAccentTheme.emerald,
      ),
      buttons: RemoteMaintenanceButtons.fromJson(
        json['buttons'] is Map
            ? Map<String, dynamic>.from(json['buttons'] as Map)
            : null,
      ),
      targetPlatforms: strList(json['targetPlatforms'], const ['android']),
      targetTiers: strList(
        json['targetTiers'],
        const ['starter', 'pro', 'parivaar', 'founder'],
      ),
      maxBlockedVersionCode:
          (json['maxBlockedVersionCode'] as num?)?.toInt(),
      bypassUids: strList(json['bypassUids']),
      bypassEmails: strList(json['bypassEmails']),
      bypassDeviceIds: strList(json['bypassDeviceIds']),
      minBypassVersionCode:
          (json['minBypassVersionCode'] as num?)?.toInt() ?? 999999,
    );
  }
}

class RemoteToolFlag {
  const RemoteToolFlag({
    required this.toolId,
    this.enabled = true,
    this.minTier = 'starter',
    this.rolloutPercent = 100,
    this.badgeLabel = '',
    this.isBeta = false,
    this.useGlobalSchedule = true,
    this.customStartAt,
    this.customEndAt,
    this.customReason,
  });

  final String toolId;
  final bool enabled;
  final String minTier;
  final int rolloutPercent;
  final String badgeLabel;
  final bool isBeta;
  final bool useGlobalSchedule;
  final DateTime? customStartAt;
  final DateTime? customEndAt;
  final String? customReason;

  factory RemoteToolFlag.fromJson(Map<String, dynamic> json) {
    final rawCustom = json['customWindow'];
    DateTime? cStart;
    DateTime? cEnd;
    String? cReason;
    if (rawCustom is Map) {
      cStart = SutradhaarRemoteControl.parseTimestampOrIso(
        rawCustom['startDateTime'] ??
            rawCustom['startAt'] ??
            rawCustom['startIso'],
      );
      cEnd = SutradhaarRemoteControl.parseTimestampOrIso(
        rawCustom['endDateTime'] ?? rawCustom['endAt'] ?? rawCustom['endIso'],
      );
      final r = rawCustom['reason']?.toString().trim();
      if (r != null && r.isNotEmpty) {
        cReason = r;
      }
    }
    return RemoteToolFlag(
      toolId: json['toolId']?.toString() ?? '',
      enabled: json['enabled'] as bool? ?? true,
      minTier: SutradhaarRemoteControl.normalizeTierString(json['minTier']),
      rolloutPercent: (json['rolloutPercent'] as num?)?.toInt() ?? 100,
      badgeLabel: json['badgeLabel']?.toString() ?? '',
      isBeta: json['isBeta'] as bool? ?? false,
      useGlobalSchedule: json['useGlobalSchedule'] as bool? ?? true,
      customStartAt: cStart,
      customEndAt: cEnd,
      customReason: cReason,
    );
  }
}

class SutradhaarRemoteControl extends ChangeNotifier {
  SutradhaarRemoteControl._();
  static final SutradhaarRemoteControl instance = SutradhaarRemoteControl._();

  static const String _cacheMaintKey = 'remote_cache_maintenance_v1';
  static const String _cacheUpdateKey = 'remote_cache_update_v1';
  static const String _cacheFlagsKey = 'remote_cache_flags_v1';
  static const String _cachePlansKey = 'remote_cache_plans_v1';
  static const String _cacheAnnouncementsKey = 'remote_cache_announcements_v1';
  static const String _dismissedAnnouncementsKey =
      'remote_dismissed_announcements_v1';
  static const String _seenNotificationIdsKey = 'remote_seen_notif_ids_v1';
  static const String _notifyMeKey = 'remote_notify_me_v1';

  RemoteMaintenanceConfig _maintenance = const RemoteMaintenanceConfig();
  int _appBuildNumber = 1;
  String _appVersionName = '2.4.0';
  String _deviceId = 'unknown_device';
  String _deviceModel = 'Android Device';
  bool _qaBypassActive = false;
  bool _notifyMeSubscribed = false;
  bool _wasGlobalMaintActive = false;
  String? _lastScheduledWarningKey;
  final Map<String, DateTime> _lastToolOpenSync = <String, DateTime>{};
  bool _copilotKillSwitch = false;
  Map<String, RemoteToolFlag> _toolFlags = const {};
  Map<String, RemotePlanOverride> _remotePlans = const {};
  List<RemoteAnnouncement> _announcements = const [];
  List<RemoteDirectNotification> _directNotifications = const [];
  Set<String> _dismissedAnnouncementIds = <String>{};
  Set<String> _seenNotifIds = <String>{};

  List<int> _blockedBuildCodes = const [];
  int _minSupportedBuildCode = 1;
  int _latestBuildCode = 1;
  String _latestVersionName = '2.4.0';
  String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.sutradhaar.app';
  String _directApkUrl = '';
  double _apkSizeMb = 0;
  String _apkSha256 = '';
  String _signingCertSha256 = '';
  String _updateMode = 'optional';
  int _updateRolloutPercent = 100;
  bool _updateRolloutPaused = false;
  String _changelogEn = '';
  RemoteWhatsNew _whatsNew = const RemoteWhatsNew();
  String? _rollbackReason;
  int? _rollbackTargetCode;
  int? _dismissedOptionalBuild;

  // Live Auth + Entitlement state (users/{uid})
  bool _isUserLoggedIn = false;
  String _userTier = 'starter';
  String _userStatus = 'active';
  String _banType = 'none';
  String? _banReason;
  DateTime? _banUntil;
  DateTime? _validUntil;
  String? _activeBatchId;
  String? _certificateId;
  String? _activationSource;
  List<Map<String, dynamic>> _familyMembers = const [];
  DateTime? _sessionEstablishedAt;
  bool _remoteForceSignedOut = false;

  /// Callback triggered when a brand-new Admin announcement or direct notification arrives.
  Future<void> Function(String id, String title, String message, String channel)?
      onNewRemoteNotification;

  /// Callback triggered when subscribed user's maintenance turns OFF (`true -> false`).
  Future<void> Function(String title, String body)? onBackOnlineNotify;

  /// Callback triggered when a future scheduled maintenance has pre-warning enabled.
  Future<void> Function(DateTime fireAt, String title, String body)?
      onSchedulePreWarning;

  /// Callback triggered when scheduled pre-warning is cleared/cancelled.
  Future<void> Function()? onCancelPreWarning;

  bool _initialized = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _maintSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _updateSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _flagsSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _plansSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _announcementsSub;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _userNotifSub;
  Timer? _scheduleTicker;

  RemoteMaintenanceConfig get maintenance => _maintenance;
  int get appBuildNumber => _appBuildNumber;
  String get appVersionName => _appVersionName;
  String get deviceId => _deviceId;
  String get deviceModel => _deviceModel;
  bool get qaBypassActive => _qaBypassActive;
  bool get notifyMeSubscribed => _notifyMeSubscribed;
  bool get copilotKillSwitch => _copilotKillSwitch;
  int get latestBuildCode => _latestBuildCode;
  String get latestVersionName => _latestVersionName;
  String get playStoreUrl => _playStoreUrl;
  List<int> get blockedBuildCodes => List.unmodifiable(_blockedBuildCodes);
  int get minSupportedBuildCode => _minSupportedBuildCode;
  String get directApkUrl => _directApkUrl;
  double get apkSizeMb => _apkSizeMb;
  String get apkSha256 => _apkSha256;
  String get signingCertSha256 => _signingCertSha256;
  String get updateMode => _updateMode;
  int get updateRolloutPercent => _updateRolloutPercent;
  bool get updateRolloutPaused => _updateRolloutPaused;
  String get changelogEn => _changelogEn;
  RemoteWhatsNew get whatsNew => _whatsNew;
  String? get rollbackReason => _rollbackReason;
  int? get rollbackTargetCode => _rollbackTargetCode;

  bool get hasValidDirectApkUrl {
    final uri = Uri.tryParse(_directApkUrl.trim());
    return uri != null &&
        uri.scheme.toLowerCase() == 'https' &&
        uri.host.isNotEmpty;
  }

  void dismissOptionalUpdateBanner() {
    if (_dismissedOptionalBuild != _latestBuildCode) {
      _dismissedOptionalBuild = _latestBuildCode;
      notifyListeners();
    }
  }

  bool get isUserLoggedIn => _isUserLoggedIn;
  String get userTier => _userTier;
  String get userStatus => _userStatus;
  bool get isUserSuspended => _userStatus == 'suspended';
  String get banType => _banType;
  String? get banReason => _banReason;
  DateTime? get banUntil => _banUntil;
  DateTime? get validUntil => _validUntil;
  String? get activeBatchId => _activeBatchId;
  String? get certificateId => _certificateId;
  String? get activationSource => _activationSource;
  List<Map<String, dynamic>> get familyMembers => _familyMembers;
  bool get remoteForceSignedOut => _remoteForceSignedOut;
  Map<String, RemotePlanOverride> get remotePlans =>
      Map.unmodifiable(_remotePlans);
  List<RemoteDirectNotification> get directNotifications =>
      List.unmodifiable(_directNotifications);

  static String normalizeTierString(dynamic raw) {
    final s = raw?.toString().trim().toLowerCase() ?? 'starter';
    return switch (s) {
      'pro' => 'pro',
      'parivaar' => 'parivaar',
      'founder' || 'foundercircle' => 'founder',
      _ => 'starter',
    };
  }

  static int tierRank(String rawTier) {
    return switch (normalizeTierString(rawTier)) {
      'pro' => 1,
      'parivaar' => 2,
      'founder' => 3,
      _ => 0,
    };
  }

  static String displayTierLabel(String rawTier) {
    return switch (normalizeTierString(rawTier)) {
      'pro' => 'Pro',
      'parivaar' => 'Parivaar',
      'founder' => 'Founder Circle',
      _ => 'Starter',
    };
  }

  static DateTime? parseTimestampOrIso(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String && raw.trim().isNotEmpty) {
      return DateTime.tryParse(raw.trim());
    }
    return null;
  }

  String get validUntilFormattedLabel {
    if (_userTier == 'starter') return 'Free Forever';
    if (_userTier == 'founder' && _validUntil == null) return 'Lifetime Pass';
    final d = _validUntil;
    if (d == null) return 'Active';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${months[d.month - 1]} ${d.year}';
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final pkg = await PackageInfo.fromPlatform();
      _appVersionName = pkg.version;
      _appBuildNumber = int.tryParse(pkg.buildNumber) ?? 1;
    } catch (_) {}

    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final info = await DeviceInfoPlugin().androidInfo;
        _deviceId = info.id;
        _deviceModel = '${info.manufacturer} ${info.model}'.trim();
      }
    } catch (_) {}

    await _loadCached();
    OneSignalService.instance.setTags({
      'tier': _userTier,
      'build': '$_appBuildNumber',
    });
    _attachFirestoreListeners();
    _attachAuthListener();
    _scheduleTicker?.cancel();
    _scheduleTicker = Timer.periodic(const Duration(seconds: 20), (_) {
      _evaluateMaintTransitions();
      notifyListeners();
    });
  }

  Future<void> _loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _notifyMeSubscribed = prefs.getBool(_notifyMeKey) ?? false;
      final maintRaw = prefs.getString(_cacheMaintKey);
      if (maintRaw != null && maintRaw.isNotEmpty) {
        final decoded = jsonDecode(maintRaw);
        if (decoded is Map<String, dynamic>) {
          _maintenance = RemoteMaintenanceConfig.fromJson(decoded);
        }
      }
      final updRaw = prefs.getString(_cacheUpdateKey);
      if (updRaw != null && updRaw.isNotEmpty) {
        final decoded = jsonDecode(updRaw);
        if (decoded is Map<String, dynamic>) {
          _applyUpdateMap(decoded);
        }
      }
      final flagsRaw = prefs.getString(_cacheFlagsKey);
      if (flagsRaw != null && flagsRaw.isNotEmpty) {
        final decoded = jsonDecode(flagsRaw);
        if (decoded is Map<String, dynamic>) {
          _applyFlagsMap(decoded);
        }
      }
      final plansRaw = prefs.getString(_cachePlansKey);
      if (plansRaw != null && plansRaw.isNotEmpty) {
        final decoded = jsonDecode(plansRaw);
        if (decoded is Map<String, dynamic>) {
          _applyPlansMap(decoded);
        }
      }
      final annRaw = prefs.getString(_cacheAnnouncementsKey);
      if (annRaw != null && annRaw.isNotEmpty) {
        final decoded = jsonDecode(annRaw);
        if (decoded is Map<String, dynamic>) {
          _applyAnnouncementsMap(decoded, notifyAlerts: false);
        }
      }
      _dismissedAnnouncementIds =
          (prefs.getStringList(_dismissedAnnouncementsKey) ?? const [])
              .toSet();
      _seenNotifIds =
          (prefs.getStringList(_seenNotificationIdsKey) ?? const []).toSet();
      _wasGlobalMaintActive = isGlobalMaintenanceActive();
      _syncPreWarningLocalSchedule();
      notifyListeners();
    } catch (_) {}
  }

  void _attachFirestoreListeners() {
    if (Firebase.apps.isEmpty) return;
    try {
      final fs = FirebaseFirestore.instance;
      _maintSub = fs
          .collection('app_config')
          .doc('maintenance')
          .snapshots()
          .listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        _maintenance = RemoteMaintenanceConfig.fromJson(data);
        _evaluateMaintTransitions();
        notifyListeners();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheMaintKey, jsonEncode(data));
        } catch (_) {}
      }, onError: (_) {});

      _updateSub = fs
          .collection('app_config')
          .doc('app_update')
          .snapshots()
          .listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        _applyUpdateMap(data);
        notifyListeners();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheUpdateKey, jsonEncode(data));
        } catch (_) {}
      }, onError: (_) {});

      _flagsSub = fs
          .collection('app_config')
          .doc('feature_flags')
          .snapshots()
          .listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        _applyFlagsMap(data);
        notifyListeners();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheFlagsKey, jsonEncode(data));
        } catch (_) {}
      }, onError: (_) {});

      _plansSub = fs
          .collection('app_config')
          .doc('plans')
          .snapshots()
          .listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        _applyPlansMap(data);
        notifyListeners();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cachePlansKey, jsonEncode(data));
        } catch (_) {}
      }, onError: (_) {});

      _announcementsSub = fs
          .collection('app_config')
          .doc('announcements')
          .snapshots()
          .listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        _applyAnnouncementsMap(data, notifyAlerts: true);
        notifyListeners();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheAnnouncementsKey, jsonEncode(data));
        } catch (_) {}
      }, onError: (_) {});
    } catch (_) {}
  }

  void _attachAuthListener() {
    if (Firebase.apps.isEmpty) return;
    try {
      _handleFirebaseUser(FirebaseAuth.instance.currentUser);
      _authSub =
          FirebaseAuth.instance.authStateChanges().listen(_handleFirebaseUser);
    } catch (_) {}
  }

  static const _secureStorage = FlutterSecureStorage();
  static const _cachedTierKey = 'sutradhaar_cached_tier_v1';
  static const _cachedTierTsKey = 'sutradhaar_cached_tier_ts_v1';
  static const Duration _offlineTierMaxAge = Duration(days: 7);

  Future<void> _saveCachedTier(String tier) async {
    try {
      await _secureStorage.write(key: _cachedTierKey, value: tier);
      await _secureStorage.write(
        key: _cachedTierTsKey,
        value: DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (_) {}
  }

  Future<void> _loadCachedTier() async {
    try {
      final tier = await _secureStorage.read(key: _cachedTierKey);
      final tsRaw = await _secureStorage.read(key: _cachedTierTsKey);
      final tsMs = int.tryParse(tsRaw ?? '');
      if (tier == null || tsMs == null) return;
      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(tsMs),
      );
      if (age <= _offlineTierMaxAge) {
        _userTier = normalizeTierString(tier);
      } else {
        await _clearCachedTier();
      }
    } catch (_) {}
  }

  Future<void> _clearCachedTier() async {
    try {
      await _secureStorage.delete(key: _cachedTierKey);
      await _secureStorage.delete(key: _cachedTierTsKey);
    } catch (_) {}
  }

  Future<void> _handleFirebaseUser(User? user) async {
    _userSub?.cancel();
    _userNotifSub?.cancel();

    if (user == null) {
      _isUserLoggedIn = false;
      _userTier = 'starter';
      unawaited(_clearCachedTier());
      _userStatus = 'active';
      _banType = 'none';
      _banReason = null;
      _banUntil = null;
      _validUntil = null;
      _activeBatchId = null;
      _certificateId = null;
      _activationSource = null;
      _familyMembers = const [];
      _directNotifications = const [];
      OneSignalService.instance.logout();
      OneSignalService.instance.setTags({
        'tier': 'starter',
        'build': '$_appBuildNumber',
      });
      notifyListeners();
      return;
    }

    _isUserLoggedIn = true;
    _remoteForceSignedOut = false;
    await _loadCachedTier();
    _sessionEstablishedAt = DateTime.now();
    OneSignalService.instance.login(user.uid);
    OneSignalService.instance.setTags({
      'tier': _userTier,
      'build': '$_appBuildNumber',
    });
    notifyListeners();

    await ensureUserProfileProvisioned(user);
    if (Firebase.apps.isEmpty) return;

    final fs = FirebaseFirestore.instance;
    _userSub = fs.collection('users').doc(user.uid).snapshots().listen(
      (snap) {
        final data = snap.data();
        if (data == null) return;
        _applyUserDoc(data);
      },
      onError: (_) {},
    );

    _userNotifSub = fs
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .limit(20)
        .snapshots()
        .listen(
      (snap) {
        final items = <RemoteDirectNotification>[];
        for (final doc in snap.docs) {
          final d = doc.data();
          final id = d['id']?.toString() ?? doc.id;
          final title = d['title']?.toString() ?? '';
          final message = d['message']?.toString() ?? '';
          final read = d['read'] as bool? ?? false;
          final createdAt =
              parseTimestampOrIso(d['createdAt'] ?? d['createdAtIso']);
          items.add(RemoteDirectNotification(
            id: id,
            title: title,
            message: message,
            read: read,
            createdAt: createdAt,
          ));
          if (!read && title.isNotEmpty && !_seenNotifIds.contains(id)) {
            _markNotifSeen(id);
            unawaited(
              onNewRemoteNotification?.call(id, title, message, 'directPush') ??
                  Future<void>.value(),
            );
          }
        }
        items.sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
        _directNotifications = items;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  /// Ensures `users/{uid}` is created with `tier: 'starter'` on first login
  /// and sends non-privileged device heartbeat updates on subsequent launches.
  Future<void> ensureUserProfileProvisioned([User? overrideUser]) async {
    if (Firebase.apps.isEmpty) return;
    final user = overrideUser ?? FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snap = await ref.get();
      final nowIso = DateTime.now().toIso8601String();
      final email = user.email?.trim();
      final hasValidEmail = email != null &&
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
              .hasMatch(email);
      final displayName = (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : (hasValidEmail ? email.split('@').first : 'Sutradhaar User');
      final deviceEntry = {
        'id': _deviceId,
        'deviceName': _deviceModel,
        'location': 'India',
        'lastActiveLabel': 'Just now',
        'appVersion': 'v$_appVersionName ($_appBuildNumber)',
      };

      if (!snap.exists) {
        await ref.set({
          'uid': user.uid,
          'displayName': displayName,
          if (hasValidEmail) 'email': email,
          'tier': 'starter',
          'status': 'active',
          'banType': 'none',
          'appVersionCode': _appBuildNumber,
          'appVersionName': _appVersionName,
          'deviceId': _deviceId,
          'platform': 'android',
          'devices': [deviceEntry],
          'createdAt': nowIso,
          'lastActiveAt': nowIso,
          'updatedAt': nowIso,
        });
      } else {
        final existing = snap.data() ?? const <String, dynamic>{};
        await ref.update({
          if (!existing.containsKey('uid')) 'uid': user.uid,
          if (!existing.containsKey('tier')) 'tier': 'starter',
          if (!existing.containsKey('status')) 'status': 'active',
          if (!existing.containsKey('banType')) 'banType': 'none',
          if (!existing.containsKey('createdAt')) 'createdAt': nowIso,
          'displayName': displayName,
          if (hasValidEmail) 'email': email,
          'appVersionCode': _appBuildNumber,
          'appVersionName': _appVersionName,
          'deviceId': _deviceId,
          'platform': 'android',
          'devices': [deviceEntry],
          'lastActiveAt': nowIso,
          'updatedAt': nowIso,
        });
      }
    } catch (e) {
      debugPrint('ensureUserProfileProvisioned warning: $e');
    }
  }

  void _applyUserDoc(Map<String, dynamic> data) {
    _userTier = normalizeTierString(data['tier']);
    unawaited(_saveCachedTier(_userTier));
    OneSignalService.instance.setTag('tier', _userTier);
    _userStatus = data['status']?.toString() ?? 'active';
    _banType = data['banType']?.toString() ?? 'none';
    _banReason = data['banReason']?.toString();
    _banUntil = parseTimestampOrIso(data['banUntil']);
    _validUntil = parseTimestampOrIso(data['validUntil']);
    _activeBatchId = data['activeBatchId']?.toString();
    _certificateId = data['certificateId']?.toString();
    _activationSource = data['activationSource']?.toString();
    final rawFamily = data['familyMembers'];
    if (rawFamily is List) {
      _familyMembers = [
        for (final item in rawFamily)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    }

    final forceAt = parseTimestampOrIso(data['forceSignOutAt']);
    final established = _sessionEstablishedAt;
    if (forceAt != null &&
        established != null &&
        forceAt.isAfter(established.add(const Duration(seconds: 2)))) {
      unawaited(_performRemoteSignOut());
    }

    notifyListeners();
  }

  Future<void> _performRemoteSignOut() async {
    _remoteForceSignedOut = true;
    notifyListeners();
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
  }

  void clearRemoteForceSignOutFlag() {
    if (_remoteForceSignedOut) {
      _remoteForceSignedOut = false;
      notifyListeners();
    }
  }

  void _applyUpdateMap(Map<String, dynamic> data) {
    final rawAndroid = data['android'];
    final map = rawAndroid is Map
        ? Map<String, dynamic>.from(rawAndroid)
        : Map<String, dynamic>.from(data);
    _latestBuildCode = (map['latestVersionCode'] as num?)?.toInt() ?? 1;
    _latestVersionName = map['latestVersionName']?.toString() ?? '2.4.0';
    _minSupportedBuildCode =
        (map['minSupportedVersionCode'] as num?)?.toInt() ?? 1;
    _playStoreUrl = map['playStoreUrl']?.toString() ?? _playStoreUrl;
    _directApkUrl =
        (map['directApkUrl'] ?? map['apkRef'] ?? '').toString().trim();
    _apkSizeMb = (map['apkSizeMb'] as num?)?.toDouble() ?? 0;
    _apkSha256 = (map['sha256'] ?? '').toString().trim();
    _signingCertSha256 = (map['signingCertSha256'] ?? '').toString().trim();
    final rawMode = (map['updateMode'] ?? 'optional').toString().trim();
    _updateMode = rawMode == 'forceUpdate' ? 'forceUpdate' : 'optional';
    _updateRolloutPercent =
        ((map['rolloutPercent'] as num?)?.toInt() ?? 100).clamp(0, 100);
    _updateRolloutPaused = map['rolloutPaused'] as bool? ?? false;
    _changelogEn = (map['changelogEn'] ?? '').toString().trim();

    final rawWhatsNew = map['whatsNew'];
    if (rawWhatsNew is Map) {
      _whatsNew = RemoteWhatsNew.fromJson(
        Map<String, dynamic>.from(rawWhatsNew),
      );
    } else {
      _whatsNew = const RemoteWhatsNew();
    }

    final rawRollbackReason = map['rollbackReason']?.toString().trim();
    _rollbackReason =
        (rawRollbackReason != null && rawRollbackReason.isNotEmpty)
            ? rawRollbackReason
            : null;
    _rollbackTargetCode = (map['rollbackTargetCode'] as num?)?.toInt();

    if (map['blockedCodes'] is List) {
      _blockedBuildCodes = (map['blockedCodes'] as List)
          .map((e) => (e as num).toInt())
          .toList();
    } else {
      _blockedBuildCodes = const [];
    }
  }

  void _applyFlagsMap(Map<String, dynamic> data) {
    _copilotKillSwitch = data['copilotKillSwitch'] as bool? ?? false;
    final list = data['flags'];
    if (list is List) {
      final next = <String, RemoteToolFlag>{};
      for (final raw in list) {
        if (raw is Map) {
          final f = RemoteToolFlag.fromJson(Map<String, dynamic>.from(raw));
          if (f.toolId.isNotEmpty) {
            next[f.toolId] = f;
          }
        }
      }
      _toolFlags = next;
    }
  }

  void _applyPlansMap(Map<String, dynamic> data) {
    final raw = data['tiers'];
    if (raw is! List) return;
    final next = <String, RemotePlanOverride>{};
    for (final item in raw) {
      if (item is Map) {
        final plan =
            RemotePlanOverride.fromJson(Map<String, dynamic>.from(item));
        next[plan.tier] = plan;
      }
    }
    _remotePlans = next;
  }

  void _applyAnnouncementsMap(
    Map<String, dynamic> data, {
    required bool notifyAlerts,
  }) {
    final raw = data['items'];
    if (raw is! List) return;
    final list = <RemoteAnnouncement>[];
    for (final item in raw) {
      if (item is Map) {
        final ann = RemoteAnnouncement.fromJson(Map<String, dynamic>.from(item));
        if (ann.id.isNotEmpty && ann.title.isNotEmpty) {
          list.add(ann);
        }
      }
    }
    _announcements = list;

    if (notifyAlerts) {
      for (final ann in activeAnnouncementsForUser) {
        if (!_seenNotifIds.contains(ann.id)) {
          _markNotifSeen(ann.id);
          unawaited(
            onNewRemoteNotification?.call(
                  ann.id,
                  ann.title,
                  ann.message,
                  ann.channel,
                ) ??
                Future<void>.value(),
          );
        }
      }
    }
  }

  void _markNotifSeen(String id) {
    _seenNotifIds.add(id);
    unawaited(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          _seenNotificationIdsKey,
          _seenNotifIds.take(100).toList(),
        );
      } catch (_) {}
    }());
  }

  bool _matchesAudience(String audience) {
    return switch (audience) {
      'starterFree' => _userTier == 'starter',
      'paidMembers' => _userTier != 'starter',
      'outdatedBuilds' => _appBuildNumber < _latestBuildCode,
      _ => true,
    };
  }

  List<RemoteAnnouncement> get activeAnnouncementsForUser => _announcements
      .where((a) =>
          a.active &&
          !_dismissedAnnouncementIds.contains(a.id) &&
          _matchesAudience(a.audience))
      .toList();

  RemoteAnnouncement? get primaryBannerAnnouncement {
    for (final a in activeAnnouncementsForUser) {
      if (a.channel == 'inAppBanner' || a.channel == 'push') {
        return a;
      }
    }
    return null;
  }

  RemoteAnnouncement? get activeModalAnnouncement {
    for (final a in activeAnnouncementsForUser) {
      if (a.channel == 'modal') return a;
    }
    return null;
  }

  Future<void> dismissAnnouncement(String id) async {
    _dismissedAnnouncementIds.add(id);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _dismissedAnnouncementsKey,
        _dismissedAnnouncementIds.toList(),
      );
    } catch (_) {}
  }

  int get unreadRemoteNotificationCount =>
      _directNotifications.where((n) => !n.read).length +
      activeAnnouncementsForUser.length;

  Future<void> markDirectNotificationRead(String notifId) async {
    var changed = false;
    _directNotifications = [
      for (final item in _directNotifications)
        if (item.id == notifId && !item.read)
          () {
            changed = true;
            return RemoteDirectNotification(
              id: item.id,
              title: item.title,
              message: item.message,
              read: true,
              createdAt: item.createdAt,
            );
          }()
        else
          item,
    ];
    if (changed) notifyListeners();
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(notifId)
          .update({
        'read': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<void> markAllDirectNotificationsRead() async {
    final unreadIds = _directNotifications
        .where((n) => !n.read)
        .map((n) => n.id)
        .toList();
    for (final id in unreadIds) {
      await markDirectNotificationRead(id);
    }
  }

  /// Forces a live server fetch (used by "Retry Connection", app resume, update check & timer auto-check).
  Future<bool> refreshFromServer() async {
    if (Firebase.apps.isEmpty) return false;
    var ok = false;
    try {
      final fs = FirebaseFirestore.instance;
      final maintFuture = fs
          .collection('app_config')
          .doc('maintenance')
          .get(const GetOptions(source: Source.server));
      final updateFuture = fs
          .collection('app_config')
          .doc('app_update')
          .get(const GetOptions(source: Source.server));
      final flagsFuture = fs
          .collection('app_config')
          .doc('feature_flags')
          .get(const GetOptions(source: Source.server));

      final maintSnap = await maintFuture;
      final maintData = maintSnap.data();
      if (maintData != null) {
        _maintenance = RemoteMaintenanceConfig.fromJson(maintData);
        _evaluateMaintTransitions();
        ok = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_cacheMaintKey, jsonEncode(maintData));
      }

      try {
        final updateSnap = await updateFuture;
        final updateData = updateSnap.data();
        if (updateData != null) {
          _applyUpdateMap(updateData);
          ok = true;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheUpdateKey, jsonEncode(updateData));
        }
      } catch (_) {}

      try {
        final flagsSnap = await flagsFuture;
        final flagsData = flagsSnap.data();
        if (flagsData != null) {
          _applyFlagsMap(flagsData);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheFlagsKey, jsonEncode(flagsData));
        }
      } catch (_) {}

      if (ok) {
        notifyListeners();
      }
      return ok;
    } catch (_) {}
    return false;
  }

  bool get isCurrentBuildBlocked =>
      _blockedBuildCodes.contains(_appBuildNumber) ||
      _appBuildNumber < _minSupportedBuildCode;

  bool get isCurrentBuildRecalled =>
      _blockedBuildCodes.contains(_appBuildNumber) &&
      _latestBuildCode > 0 &&
      _latestBuildCode < _appBuildNumber;

  bool get _isUpdateRolloutMatch {
    if (_updateRolloutPercent >= 100) return true;
    if (_updateRolloutPercent <= 0) return false;
    return _fnv1aBucket('${_deviceId}_update_$_latestBuildCode') <
        _updateRolloutPercent;
  }

  bool get isUpdateAvailable =>
      !_updateRolloutPaused &&
      _latestBuildCode > _appBuildNumber &&
      _isUpdateRolloutMatch;

  bool get isForceUpdateRequired =>
      isCurrentBuildBlocked ||
      (isUpdateAvailable && _updateMode == 'forceUpdate');

  bool get isOptionalUpdateAvailable =>
      isUpdateAvailable && !isForceUpdateRequired;

  bool get isOptionalUpdateBannerVisible =>
      isOptionalUpdateAvailable &&
      _dismissedOptionalBuild != _latestBuildCode;

  bool get hasActiveRootGateBlock =>
      isUserSuspended || isForceUpdateRequired || isGlobalMaintenanceActive();

  /// Effective maintenance window `(startAt, endAt, reason)` for global mode or a specific blocked tool.
  ({DateTime? startAt, DateTime? endAt, String? reason})
      effectiveMaintenanceWindow({String? toolId}) {
    if (toolId != null && toolId.trim().isNotEmpty) {
      final flag = flagForTool(toolId);
      if (flag != null &&
          !flag.useGlobalSchedule &&
          (flag.customStartAt != null || flag.customEndAt != null)) {
        return (
          startAt: flag.customStartAt,
          endAt: flag.customEndAt,
          reason: flag.customReason,
        );
      }
    }
    return (
      startAt: _maintenance.startAt,
      endAt: _maintenance.endAt,
      reason: null,
    );
  }

  /// Evaluates whether maintenance is currently active for this device/user.
  bool isMaintenanceActiveNow({String? userTier}) {
    if (_qaBypassActive) return false;
    final effectiveTier = normalizeTierString(userTier ?? _userTier);

    final m = _maintenance;
    final now = DateTime.now();

    final scheduledLive = m.status == 'scheduled' &&
        m.startAt != null &&
        !now.isBefore(m.startAt!) &&
        (m.endAt == null || now.isBefore(m.endAt!));

    var live = m.isEnabled || scheduledLive;
    if (!live) return false;

    if (m.autoDisableAtEnd && m.endAt != null && !now.isBefore(m.endAt!)) {
      return false;
    }

    // Target filters
    if (m.targetPlatforms.isNotEmpty &&
        !m.targetPlatforms.contains('android')) {
      return false;
    }
    if (m.targetTiers.isNotEmpty &&
        !m.targetTiers.contains(effectiveTier)) {
      return false;
    }
    if (m.maxBlockedVersionCode != null &&
        _appBuildNumber > m.maxBlockedVersionCode!) {
      return false;
    }

    // Bypass rules
    if (_appBuildNumber >= m.minBypassVersionCode) return false;
    if (m.bypassDeviceIds.contains(_deviceId)) return false;
    try {
      if (Firebase.apps.isNotEmpty) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          if (m.bypassUids.contains(user.uid)) return false;
          if (user.email != null &&
              m.bypassEmails.any((e) =>
                  e.trim().toLowerCase() == user.email!.trim().toLowerCase())) {
            return false;
          }
        }
      }
    } catch (_) {}

    return true;
  }

  bool isGlobalMaintenanceActive({String? userTier}) {
    return isMaintenanceActiveNow(userTier: userTier) &&
        _maintenance.scope == RemoteMaintenanceScope.global;
  }

  bool isDegradedMaintenanceActive({String? userTier}) {
    return isMaintenanceActiveNow(userTier: userTier) &&
        _maintenance.scope == RemoteMaintenanceScope.degraded;
  }

  bool isToolBlockedByMaintenance(String toolId, {String? userTier}) {
    if (!isMaintenanceActiveNow(userTier: userTier)) return false;
    if (_maintenance.scope != RemoteMaintenanceScope.partial) return false;
    final candidates = ToolIdAliases.candidatesFor(toolId);
    for (final blocked in _maintenance.blockedModules) {
      if (candidates.contains(ToolIdAliases.canonicalize(blocked)) ||
          candidates.contains(blocked.trim().toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  /// Positive minutes remaining before a scheduled window starts.
  int? preWarningMinutesRemaining() {
    final m = _maintenance;
    if (_qaBypassActive) return null;
    if (m.status != 'scheduled') return null;
    if (m.startAt == null) return null;
    final now = DateTime.now();
    if (!now.isBefore(m.startAt!)) return null;
    final diffMin = m.startAt!.difference(now).inMinutes;
    if (diffMin <= m.preWarningMinutes) {
      return diffMin < 1 ? 1 : diffMin;
    }
    return null;
  }

  RemoteToolFlag? flagForTool(String toolId) {
    for (final candidate in ToolIdAliases.candidatesFor(toolId)) {
      final flag = _toolFlags[candidate];
      if (flag != null) return flag;
    }
    for (final entry in _toolFlags.entries) {
      if (ToolIdAliases.canonicalize(entry.key) ==
          ToolIdAliases.canonicalize(toolId)) {
        return entry.value;
      }
    }
    return null;
  }

  String requiredTierForTool(String toolId) {
    return flagForTool(toolId)?.minTier ?? 'starter';
  }

  bool isToolFlagEnabled(String toolId) {
    final canonical = ToolIdAliases.canonicalize(toolId);
    if (canonical == 'ai_copilot' && _copilotKillSwitch) {
      return false;
    }
    final flag = flagForTool(toolId);
    if (flag == null) return true;
    if (!flag.enabled) return false;
    if (flag.rolloutPercent >= 100) return true;
    if (flag.rolloutPercent <= 0) return false;
    return _fnv1aBucket('${_deviceId}_$canonical') < flag.rolloutPercent;
  }

  String badgeForTool(String toolId) {
    final flag = flagForTool(toolId);
    if (flag == null) return '';
    if (flag.isBeta && flag.badgeLabel.trim().isEmpty) return 'BETA';
    return flag.badgeLabel;
  }

  bool isToolBeta(String toolId) {
    return flagForTool(toolId)?.isBeta ?? false;
  }

  int unlockedToolsCountForTier(String rawTier) {
    if (_toolFlags.isEmpty) {
      return switch (normalizeTierString(rawTier)) {
        'starter' => 14,
        'pro' => 25,
        'parivaar' || 'founder' => 26,
        _ => 14,
      };
    }
    final targetRank = tierRank(rawTier);
    var count = 0;
    for (final flag in _toolFlags.values) {
      if (flag.enabled && tierRank(flag.minTier) <= targetRank) {
        count++;
      }
    }
    return count.clamp(1, 26);
  }

  /// Central access gate for all 26 Sutradhaar tools:
  /// - Guest (not logged in) -> Calculator ONLY (`calculator`), other tools require login.
  /// - Signed-in -> automatically provisioned as Starter, checked against Admin `requiredTier`
  ///   + per-tool maintenance + feature flag kill switch.
  ToolAccessDecision evaluateToolAccess(String rawToolId) {
    final canonical = ToolIdAliases.canonicalize(rawToolId);
    final reqTier = requiredTierForTool(canonical);

    if (isToolBlockedByMaintenance(canonical)) {
      return ToolAccessDecision(
        status: ToolAccessStatus.maintenanceBlocked,
        canonicalToolId: canonical,
        requiredTier: reqTier,
        userTier: _userTier,
      );
    }

    if (!isToolFlagEnabled(canonical)) {
      return ToolAccessDecision(
        status: ToolAccessStatus.disabledByAdmin,
        canonicalToolId: canonical,
        requiredTier: reqTier,
        userTier: _userTier,
      );
    }

    if (!_isUserLoggedIn && canonical != 'calculator') {
      return ToolAccessDecision(
        status: ToolAccessStatus.loginRequired,
        canonicalToolId: canonical,
        requiredTier: reqTier,
        userTier: _userTier,
      );
    }

    if (canonical != 'calculator' &&
        tierRank(_userTier) < tierRank(reqTier)) {
      return ToolAccessDecision(
        status: ToolAccessStatus.tierUpgradeRequired,
        canonicalToolId: canonical,
        requiredTier: reqTier,
        userTier: _userTier,
      );
    }

    return ToolAccessDecision(
      status: ToolAccessStatus.allowed,
      canonicalToolId: canonical,
      requiredTier: reqTier,
      userTier: _userTier,
    );
  }

  @visibleForTesting
  void applyMaintenancePayloadForTest(Map<String, dynamic> data) {
    _maintenance = RemoteMaintenanceConfig.fromJson(data);
    _qaBypassActive = false;
    _evaluateMaintTransitions();
    notifyListeners();
  }

  @visibleForTesting
  void applyFlagsPayloadForTest(Map<String, dynamic> data) {
    _applyFlagsMap(data);
    notifyListeners();
  }

  @visibleForTesting
  void setUserStateForTest({
    required bool loggedIn,
    String tier = 'starter',
    String status = 'active',
    String? banReason,
  }) {
    _isUserLoggedIn = loggedIn;
    _userTier = normalizeTierString(tier);
    _userStatus = status;
    _banReason = banReason;
    notifyListeners();
  }

  @visibleForTesting
  void applyPlansPayloadForTest(Map<String, dynamic> data) {
    _applyPlansMap(data);
    notifyListeners();
  }

  @visibleForTesting
  void applyAnnouncementsPayloadForTest(Map<String, dynamic> data) {
    _applyAnnouncementsMap(data, notifyAlerts: false);
    notifyListeners();
  }

  @visibleForTesting
  void setDirectNotificationsForTest(List<RemoteDirectNotification> items) {
    _directNotifications = items;
    notifyListeners();
  }

  @visibleForTesting
  void applyUpdatePayloadForTest(
    Map<String, dynamic> data, {
    int? currentBuildCode,
    String? currentVersionName,
    String? deviceId,
    bool resetDismissed = true,
  }) {
    if (currentBuildCode != null) {
      _appBuildNumber = currentBuildCode;
    }
    if (currentVersionName != null) {
      _appVersionName = currentVersionName;
    }
    if (deviceId != null) {
      _deviceId = deviceId;
    }
    if (resetDismissed) {
      _dismissedOptionalBuild = null;
    }
    _applyUpdateMap(data);
    notifyListeners();
  }

  int _fnv1aBucket(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash % 100;
  }

  bool verifyQaBypassPin(String pin) {
    if (pin.trim() == '9427') {
      _qaBypassActive = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> _persistNotifyMe(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notifyMeKey, value);
    } catch (_) {}
  }

  void toggleNotifyMe() {
    _notifyMeSubscribed = !_notifyMeSubscribed;
    unawaited(_persistNotifyMe(_notifyMeSubscribed));
    notifyListeners();
  }

  void _evaluateMaintTransitions() {
    final nowGlobal = isGlobalMaintenanceActive();
    if (_wasGlobalMaintActive && !nowGlobal && _notifyMeSubscribed) {
      _notifyMeSubscribed = false;
      unawaited(_persistNotifyMe(false));
      unawaited(
        onBackOnlineNotify?.call(
              'Sutradhaar is back online!',
              'Scheduled maintenance has finished. All tools are ready to use.',
            ) ??
            Future<void>.value(),
      );
    }
    _wasGlobalMaintActive = nowGlobal;
    _syncPreWarningLocalSchedule();
  }

  void _syncPreWarningLocalSchedule() {
    final m = _maintenance;
    if (_qaBypassActive || m.status != 'scheduled' || m.startAt == null) {
      if (_lastScheduledWarningKey != null) {
        _lastScheduledWarningKey = null;
        unawaited(onCancelPreWarning?.call() ?? Future<void>.value());
      }
      return;
    }
    final fireAt =
        m.startAt!.subtract(Duration(minutes: m.preWarningMinutes));
    final now = DateTime.now();
    if (!m.startAt!.isAfter(now) || !fireAt.isAfter(now)) {
      return;
    }
    final key = '${m.startAt!.toIso8601String()}_${m.preWarningMinutes}';
    if (key == _lastScheduledWarningKey) return;
    _lastScheduledWarningKey = key;
    final hh = m.startAt!.toLocal().hour.toString().padLeft(2, '0');
    final mm = m.startAt!.toLocal().minute.toString().padLeft(2, '0');
    unawaited(
      onSchedulePreWarning?.call(
            fireAt,
            'Maintenance starting in ${m.preWarningMinutes} mins',
            'Save your notes & Khata entries before $hh:$mm.',
          ) ??
          Future<void>.value(),
    );
  }

  void recordToolOpen(String rawToolId) {
    final canonical = ToolIdAliases.canonicalize(rawToolId);
    if (canonical.isEmpty || !_isUserLoggedIn || Firebase.apps.isEmpty) return;
    final now = DateTime.now();
    final last = _lastToolOpenSync[canonical];
    if (last != null && now.difference(last).inSeconds < 5) return;
    _lastToolOpenSync[canonical] = now;
    unawaited(() async {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) return;
        final nowIso = now.toIso8601String();
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'toolOpens.$canonical': FieldValue.increment(1),
          'lastActiveAt': nowIso,
          'updatedAt': nowIso,
        });
      } catch (_) {}
    }());
  }

  @override
  void dispose() {
    _maintSub?.cancel();
    _updateSub?.cancel();
    _flagsSub?.cancel();
    _plansSub?.cancel();
    _announcementsSub?.cancel();
    _authSub?.cancel();
    _userSub?.cancel();
    _userNotifSub?.cancel();
    _scheduleTicker?.cancel();
    super.dispose();
  }
}
