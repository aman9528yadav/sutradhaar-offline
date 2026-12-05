/// App-lock security models (adapted from sutradhaar_security_flutter, trimmed).
/// No dummy data; PIN stored locally (shared_preferences); no fake OTP.
library;

/// Per-tool / section ids that can be individually locked.
enum GuardedSectionId {
  app, // whole app main lock
  calculator,
  vault, // password vault
  habit,
  warranty,
  khata, // apna khata
  arthaflow, // budget
  notes,
  qr,
  mandi,
  timer,
  converter,
  dateCalc,
  pocketCalc,
  history,
  profile,
  settings,
  membership,
  warrantyVault,
}

/// Auth methods.
enum AuthMethodType { pin, touchId, faceId }

class SecuritySettingsState {
  final bool appLockEnabled;
  final bool pinEnabled;
  final bool touchIdEnabled;
  final bool faceIdEnabled;
  final bool pinFallbackEnabled;
  final String pinCode; // 4-digit, stored locally; '' = not set
  final int autoLockSeconds; // 0 = never / on background only
  final Map<String, bool> guardedSections; // per-tool lock toggles
  final bool stealthMode;
  final bool intruderSelfie;

  const SecuritySettingsState({
    this.appLockEnabled = false,
    this.pinEnabled = true,
    this.touchIdEnabled = false,
    this.faceIdEnabled = false,
    this.pinFallbackEnabled = true,
    this.pinCode = '', // no default 1234
    this.autoLockSeconds = 0,
    this.guardedSections = const {},
    this.stealthMode = false,
    this.intruderSelfie = false,
  });

  bool isGuarded(GuardedSectionId id) =>
      appLockEnabled && (guardedSections[id.name] ?? false);

  bool get pinIsSet => pinCode.length == 4;

  SecuritySettingsState copyWith({
    bool? appLockEnabled,
    bool? pinEnabled,
    bool? touchIdEnabled,
    bool? faceIdEnabled,
    bool? pinFallbackEnabled,
    String? pinCode,
    int? autoLockSeconds,
    Map<String, bool>? guardedSections,
    bool? stealthMode,
    bool? intruderSelfie,
  }) {
    return SecuritySettingsState(
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      touchIdEnabled: touchIdEnabled ?? this.touchIdEnabled,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      pinFallbackEnabled: pinFallbackEnabled ?? this.pinFallbackEnabled,
      pinCode: pinCode ?? this.pinCode,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      guardedSections: guardedSections ?? this.guardedSections,
      stealthMode: stealthMode ?? this.stealthMode,
      intruderSelfie: intruderSelfie ?? this.intruderSelfie,
    );
  }

  Map<String, dynamic> toJson() => {
        'appLockEnabled': appLockEnabled,
        'pinEnabled': pinEnabled,
        'touchIdEnabled': touchIdEnabled,
        'faceIdEnabled': faceIdEnabled,
        'pinFallbackEnabled': pinFallbackEnabled,
        'pinCode': pinCode,
        'autoLockSeconds': autoLockSeconds,
        'guardedSections': guardedSections,
        'stealthMode': stealthMode,
        'intruderSelfie': intruderSelfie,
      };

  factory SecuritySettingsState.fromJson(Map<String, dynamic> json) {
    final rawGuarded = json['guardedSections'];
    final guarded = <String, bool>{};
    if (rawGuarded is Map) {
      rawGuarded.forEach((k, v) {
        if (v == true) guarded[k.toString()] = true;
      });
    }
    return SecuritySettingsState(
      appLockEnabled: json['appLockEnabled'] == true,
      pinEnabled: json['pinEnabled'] != false,
      touchIdEnabled: json['touchIdEnabled'] == true,
      faceIdEnabled: json['faceIdEnabled'] == true,
      pinFallbackEnabled: json['pinFallbackEnabled'] != false,
      pinCode: (json['pinCode'] ?? '').toString(),
      autoLockSeconds: (json['autoLockSeconds'] as num?)?.toInt() ?? 0,
      guardedSections: guarded,
      stealthMode: json['stealthMode'] == true,
      intruderSelfie: json['intruderSelfie'] == true,
    );
  }
}
