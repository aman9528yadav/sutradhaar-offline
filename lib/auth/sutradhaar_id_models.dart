part of 'sutradhaar_id_screen.dart';

// ----------------------------------------------------------------------------
// 1. MODELS & ENUMS
// ----------------------------------------------------------------------------

enum AppView {
  login,
  register,
  forgot,
  twoFactor,
  welcome,
  goodbye,
  dashboard,
  edit,
}

enum SlideDirection {
  forward,
  back,
}

enum ToastType {
  success,
  info,
  error,
}

enum BiometricStatus {
  prompt,
  scanning,
  verified,
}

enum LegalSheetType {
  terms,
  privacy,
}

@immutable
class AvatarPreset {
  final String id;
  final String label;
  final Color from;
  final Color to;
  final Color ring;

  const AvatarPreset({
    required this.id,
    required this.label,
    required this.from,
    required this.to,
    required this.ring,
  });

  static const List<AvatarPreset> presets = [
    AvatarPreset(
      id: 'emerald',
      label: 'Emerald',
      from: Color(0xFF34D399),
      to: Color(0xFF0D9488),
      ring: Color(0x7334D399),
    ),
    AvatarPreset(
      id: 'indigo',
      label: 'Nexus',
      from: Color(0xFF6366F1),
      to: Color(0xFF06B6D4),
      ring: Color(0x736366F1),
    ),
    AvatarPreset(
      id: 'amber',
      label: 'Gold',
      from: Color(0xFFFBBF24),
      to: Color(0xFFF97316),
      ring: Color(0x73FBBF24),
    ),
    AvatarPreset(
      id: 'mint',
      label: 'Pulse',
      from: Color(0xFF4ADE80),
      to: Color(0xFF059669),
      ring: Color(0x734ADE80),
    ),
    AvatarPreset(
      id: 'sky',
      label: 'Explorer',
      from: Color(0xFF22D3EE),
      to: Color(0xFF10B981),
      ring: Color(0x7322D3EE),
    ),
    AvatarPreset(
      id: 'rose',
      label: 'Ember',
      from: Color(0xFFFB7185),
      to: Color(0xFFF59E0B),
      ring: Color(0x73FB7185),
    ),
  ];

  static AvatarPreset byIndex(int index) {
    if (presets.isEmpty) return presets.first;
    final safeIndex = index % presets.length;
    return presets[safeIndex < 0 ? safeIndex + presets.length : safeIndex];
  }
}

@immutable
class StreakDayEntry {
  final String day;
  final bool done;

  const StreakDayEntry({
    required this.day,
    required this.done,
  });

  StreakDayEntry copyWith({
    String? day,
    bool? done,
  }) {
    return StreakDayEntry(
      day: day ?? this.day,
      done: done ?? this.done,
    );
  }

  static List<StreakDayEntry> emptyWeek() => const [
        StreakDayEntry(day: 'M', done: false),
        StreakDayEntry(day: 'T', done: false),
        StreakDayEntry(day: 'W', done: false),
        StreakDayEntry(day: 'T', done: false),
        StreakDayEntry(day: 'F', done: false),
        StreakDayEntry(day: 'S', done: false),
        StreakDayEntry(day: 'S', done: false),
      ];
}

@immutable
class DeviceTelemetry {
  final String model;
  final String os;
  final String deviceId;
  final String source;

  const DeviceTelemetry({
    required this.model,
    required this.os,
    required this.deviceId,
    required this.source,
  });

  factory DeviceTelemetry.scanning() => const DeviceTelemetry(
        model: 'Detecting device...',
        os: 'Android',
        deviceId: 'scanning',
        source: 'Scanning',
      );
}

@immutable
class UserSessionProfile {
  final String name;
  final String username;
  final String email;
  final String phone;
  final String location;
  final String bio;
  final int avatarIndex;
  final String membershipTier;
  final String memberSince;
  final int currentStreak;
  final int bestStreak;
  final int totalDays;
  final bool checkedInToday;
  final List<StreakDayEntry> weekHistory;
  final bool twoFactor;
  final bool biometricEnabled;
  final String method;
  final String token;
  final String timestamp;
  final String securityLevel;

  const UserSessionProfile({
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.location,
    required this.bio,
    required this.avatarIndex,
    required this.membershipTier,
    required this.memberSince,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalDays,
    required this.checkedInToday,
    required this.weekHistory,
    required this.twoFactor,
    required this.biometricEnabled,
    required this.method,
    required this.token,
    required this.timestamp,
    required this.securityLevel,
  });

  UserSessionProfile copyWith({
    String? name,
    String? username,
    String? email,
    String? phone,
    String? location,
    String? bio,
    int? avatarIndex,
    String? membershipTier,
    String? memberSince,
    int? currentStreak,
    int? bestStreak,
    int? totalDays,
    bool? checkedInToday,
    List<StreakDayEntry>? weekHistory,
    bool? twoFactor,
    bool? biometricEnabled,
    String? method,
    String? token,
    String? timestamp,
    String? securityLevel,
  }) {
    return UserSessionProfile(
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      membershipTier: membershipTier ?? this.membershipTier,
      memberSince: memberSince ?? this.memberSince,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalDays: totalDays ?? this.totalDays,
      checkedInToday: checkedInToday ?? this.checkedInToday,
      weekHistory: weekHistory ?? this.weekHistory,
      twoFactor: twoFactor ?? this.twoFactor,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      method: method ?? this.method,
      token: token ?? this.token,
      timestamp: timestamp ?? this.timestamp,
      securityLevel: securityLevel ?? this.securityLevel,
    );
  }
}

@immutable
class AppToastMessage {
  final String message;
  final ToastType type;
  final int id;

  const AppToastMessage({
    required this.message,
    required this.type,
    required this.id,
  });
}

@immutable
class PasswordStrengthReport {
  final bool hasLength;
  final bool hasUppercase;
  final bool hasNumber;
  final bool hasSpecial;

  const PasswordStrengthReport({
    required this.hasLength,
    required this.hasUppercase,
    required this.hasNumber,
    required this.hasSpecial,
  });

  factory PasswordStrengthReport.evaluate(String password) {
    return PasswordStrengthReport(
      hasLength: password.length >= 8,
      hasUppercase: RegExp(r'[A-Z]').hasMatch(password) &&
          RegExp(r'[a-z]').hasMatch(password),
      hasNumber: RegExp(r'[0-9]').hasMatch(password),
      hasSpecial: RegExp(r'[^A-Za-z0-9]').hasMatch(password),
    );
  }

  int get score {
    int count = 0;
    if (hasLength) count++;
    if (hasUppercase) count++;
    if (hasNumber) count++;
    if (hasSpecial) count++;
    return count;
  }

  String get label {
    switch (score) {
      case 0:
        return 'Very Weak';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Strong';
      default:
        return 'Unbreakable';
    }
  }

  Color color(bool isDark) {
    switch (score) {
      case 0:
        return isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
      case 1:
        return const Color(0xFFF43F5E);
      case 2:
        return const Color(0xFFF59E0B);
      case 3:
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF10B981);
    }
  }

  Color textColor(bool isDark) {
    switch (score) {
      case 0:
        return const Color(0xFF94A3B8);
      case 1:
        return const Color(0xFFF43F5E);
      case 2:
        return const Color(0xFFF59E0B);
      case 3:
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF10B981);
    }
  }
}

// ----------------------------------------------------------------------------
// 2. DESIGN TOKENS (LIGHT & DARK)
// ----------------------------------------------------------------------------

@immutable
class SutradhaarIdTokens {
  final bool isDark;
  final Color scaffoldBg;
  final Color welcomeBg;
  final Color goodbyeBg;
  final Color ambientTopStart;
  final Color ambientTopMid;
  final Color cardBg;
  final List<Color> cardGradient;
  final Color cardBorder;
  final Color emeraldCardBorder;
  final Color subtlePanelBg;
  final Color subtlePanelBorder;
  final Color inputBg;
  final Color inputFocusBg;
  final Color inputBorder;
  final Color inputFocusBorder;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textPlaceholder;
  final Color emeraldPrimary;
  final Color emeraldText;
  final Color emeraldSoftBg;
  final Color emeraldSoftBorder;
  final Color onEmeraldCta;
  final Color indigoAccent;
  final Color cyanAccent;
  final Color amberAccent;
  final Color amberSoftBg;
  final Color amberSoftBorder;
  final Color amberText;
  final Color roseAccent;
  final Color roseSoftBg;
  final Color roseSoftBorder;
  final Color roseText;
  final Color sheetBg;
  final Color sheetBorder;
  final Color snackbarBg;
  final Color snackbarBorder;

  const SutradhaarIdTokens({
    required this.isDark,
    required this.scaffoldBg,
    required this.welcomeBg,
    required this.goodbyeBg,
    required this.ambientTopStart,
    required this.ambientTopMid,
    required this.cardBg,
    required this.cardGradient,
    required this.cardBorder,
    required this.emeraldCardBorder,
    required this.subtlePanelBg,
    required this.subtlePanelBorder,
    required this.inputBg,
    required this.inputFocusBg,
    required this.inputBorder,
    required this.inputFocusBorder,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textPlaceholder,
    required this.emeraldPrimary,
    required this.emeraldText,
    required this.emeraldSoftBg,
    required this.emeraldSoftBorder,
    required this.onEmeraldCta,
    required this.indigoAccent,
    required this.cyanAccent,
    required this.amberAccent,
    required this.amberSoftBg,
    required this.amberSoftBorder,
    required this.amberText,
    required this.roseAccent,
    required this.roseSoftBg,
    required this.roseSoftBorder,
    required this.roseText,
    required this.sheetBg,
    required this.sheetBorder,
    required this.snackbarBg,
    required this.snackbarBorder,
  });

  factory SutradhaarIdTokens.light() => const SutradhaarIdTokens(
        isDark: false,
        scaffoldBg: Color(0xFFF4FBF8),
        welcomeBg: Color(0xFFF4FBF8),
        goodbyeBg: Color(0xFFFFF5F6),
        ambientTopStart: Color(0x2610B981),
        ambientTopMid: Color(0x0D14B8A6),
        cardBg: Color(0xFFFFFFFF),
        cardGradient: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
        cardBorder: Color(0xE6E2E8F0),
        emeraldCardBorder: Color(0xE6A7F3D0),
        subtlePanelBg: Color(0xB3ECFDF5),
        subtlePanelBorder: Color(0xCCA7F3D0),
        inputBg: Color(0xCCF1F5F9),
        inputFocusBg: Color(0xFFFFFFFF),
        inputBorder: Color(0xCCE2E8F0),
        inputFocusBorder: Color(0xFF6366F1),
        dividerColor: Color(0xFFE2E8F0),
        textPrimary: Color(0xFF0F172A),
        textSecondary: Color(0xFF475569),
        textMuted: Color(0xFF64748B),
        textPlaceholder: Color(0xFF94A3B8),
        emeraldPrimary: Color(0xFF10B981),
        emeraldText: Color(0xFF047857),
        emeraldSoftBg: Color(0x2610B981),
        emeraldSoftBorder: Color(0x4D10B981),
        onEmeraldCta: Color(0xFF020617),
        indigoAccent: Color(0xFF4F46E5),
        cyanAccent: Color(0xFF0891B2),
        amberAccent: Color(0xFFF59E0B),
        amberSoftBg: Color(0xFFFFFBEB),
        amberSoftBorder: Color(0xFFFCD34D),
        amberText: Color(0xFFB45309),
        roseAccent: Color(0xFFF43F5E),
        roseSoftBg: Color(0x1AF43F5E),
        roseSoftBorder: Color(0x40F43F5E),
        roseText: Color(0xFFE11D48),
        sheetBg: Color(0xFFFFFFFF),
        sheetBorder: Color(0xFFE2E8F0),
        snackbarBg: Color(0xF20F172A),
        snackbarBorder: Color(0xCC334155),
      );

  factory SutradhaarIdTokens.dark() => const SutradhaarIdTokens(
        isDark: true,
        scaffoldBg: Color(0xFF07110E),
        welcomeBg: Color(0xFF061310),
        goodbyeBg: Color(0xFF1F070A),
        ambientTopStart: Color(0x3310B981),
        ambientTopMid: Color(0x0D14B8A6),
        cardBg: Color(0xFF081A15),
        cardGradient: [
          Color(0xFF081A15),
          Color(0xFF0C261F),
          Color(0xFF071511),
        ],
        cardBorder: Color(0x4010B981),
        emeraldCardBorder: Color(0x4010B981),
        subtlePanelBg: Color(0x4D000000),
        subtlePanelBorder: Color(0x2610B981),
        inputBg: Color(0xB31E293B),
        inputFocusBg: Color(0xFF1E293B),
        inputBorder: Color(0xCC334155),
        inputFocusBorder: Color(0xFF6366F1),
        dividerColor: Color(0xFF1E293B),
        textPrimary: Color(0xFFF8FAFC),
        textSecondary: Color(0xFFCBD5E1),
        textMuted: Color(0xFF94A3B8),
        textPlaceholder: Color(0x66FFFFFF),
        emeraldPrimary: Color(0xFF34D399),
        emeraldText: Color(0xFF6EE7B7),
        emeraldSoftBg: Color(0x2634D399),
        emeraldSoftBorder: Color(0x4D34D399),
        onEmeraldCta: Color(0xFF020617),
        indigoAccent: Color(0xFF818CF8),
        cyanAccent: Color(0xFF22D3EE),
        amberAccent: Color(0xFFFBBF24),
        amberSoftBg: Color(0x33FBBF24),
        amberSoftBorder: Color(0x66FBBF24),
        amberText: Color(0xFFFCD34D),
        roseAccent: Color(0xFFFB7185),
        roseSoftBg: Color(0x1AF43F5E),
        roseSoftBorder: Color(0x40F43F5E),
        roseText: Color(0xFFFDA4AF),
        sheetBg: Color(0xFF0F172A),
        sheetBorder: Color(0xFF1E293B),
        snackbarBg: Color(0xF21E293B),
        snackbarBorder: Color(0xCC334155),
      );
}

// ----------------------------------------------------------------------------
// 3. SERVICES (FEEDBACK & DEVICE TELEMETRY)
// ----------------------------------------------------------------------------

class IdFeedbackService {
  const IdFeedbackService._();

  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> lightImpact() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> mediumImpact() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> success() async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> error() async {
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}

class DeviceTelemetryService {
  DeviceTelemetryService._();

  static Future<DeviceTelemetry> detect() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        return DeviceTelemetry(
          model: webInfo.browserName.name,
          os: webInfo.platform ?? 'Web Browser',
          deviceId: 'web-session',
          source: 'Browser Telemetry',
        );
      }
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        final manufacturer = androidInfo.manufacturer;
        final model = androidInfo.model;
        final brand = androidInfo.brand;
        final name = (manufacturer.isNotEmpty && model.isNotEmpty)
            ? '${manufacturer[0].toUpperCase()}${manufacturer.substring(1)} $model'
            : (model.isNotEmpty ? model : brand);
        final release = androidInfo.version.release;

        return DeviceTelemetry(
          model: name.isNotEmpty ? name : 'Android Handset',
          os: 'Android $release',
          deviceId: androidInfo.id.isNotEmpty ? androidInfo.id : 'keystore-bound',
          source: 'Android Hardware',
        );
      }
      if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return DeviceTelemetry(
          model: iosInfo.localizedModel.isNotEmpty ? iosInfo.localizedModel : 'iPhone',
          os: '${iosInfo.systemName} ${iosInfo.systemVersion}',
          deviceId: iosInfo.identifierForVendor ?? 'ios-keychain',
          source: 'Apple Hardware',
        );
      }
      if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        return DeviceTelemetry(
          model: windowsInfo.computerName.isNotEmpty ? windowsInfo.computerName : 'Windows PC',
          os: 'Windows 11/10',
          deviceId: 'win-client',
          source: 'Windows System',
        );
      }
    } catch (_) {}

    return const DeviceTelemetry(
      model: 'Android Phone',
      os: 'Android',
      deviceId: 'local-session',
      source: 'Hardware Detected',
    );
  }
}

// ----------------------------------------------------------------------------
