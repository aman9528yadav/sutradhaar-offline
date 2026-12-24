import '../models/security_models.dart';

class AppStrings {
  final AppLanguage lang;
  const AppStrings([this.lang = AppLanguage.en]);

  bool get isHi => false;

  String get brandName => 'Sutradhaar';
  String get brandTagline => 'Biometric & App Security';

  // Lock Screen
  String get appLockedBadge => 'APP LOCKED';
  String get sectionLockedBadge => 'SECTION GUARD';
  String get unlockPromptTitle => 'Unlock Sutradhaar';
  String get unlockPromptSubtitle =>
      'Verify with biometrics or your 4-digit security PIN';
  String get touchIdLabel => 'Touch ID';
  String get faceIdLabel => 'Face ID';
  String get pinPadLabel => 'PIN Pad';
  String get holdOrTapFinger => 'Tap fingerprint sensor to authenticate';
  String get scanningFinger => 'Verifying fingerprint...';
  String get tapFaceScan => 'Tap frame to start Face ID scan';
  String get scanningFace => 'Scanning facial geometry...';
  String get enterPinHint =>
      'Enter 4-digit security PIN (Default: 1234)';
  String get wrongPinError => 'Incorrect PIN. Please try again.';
  String attemptsLeft(int count) =>
      '$count attempt${count == 1 ? '' : 's'} remaining before lockout';
  String get lockoutTitle => 'Too Many Attempts — Locked Out';
  String lockoutWait(int sec) =>
      'Please wait ${sec}s or recover your PIN below';
  String get forgotPin => 'Forgot PIN?';
  String get cancelChallenge => 'Cancel';

  // Dashboard
  String get lockNow => 'Lock Now';
  String get testTimeout => 'Test Timeout';
  String get protectionActive => 'Active Security Shield';
  String get protectionPaused => 'App Lock Disabled';
  String get protectionDescActive =>
      'Your membership, Parivaar vault, and payments are hardware-guarded.';
  String get protectionDescPaused =>
      'Enable Master App Lock to protect sensitive sections.';

  String get masterLockTitle => 'Master App Lock';
  String get masterLockSub =>
      'Require authentication whenever Sutradhaar opens';

  String get authMethodsHeader => 'AUTHENTICATION METHODS';
  String get touchIdSub =>
      'Use device fingerprint sensor for instant unlock';
  String get faceIdSub =>
      'Hands-free unlock using facial recognition';
  String get pinFallbackSub =>
      '4-digit backup PIN when biometrics are unavailable';
  String get changePinButton => 'Change App PIN';

  String get autoLockHeader => 'AUTO-LOCK TIMER';
  String autoLockCountdownLabel(int sec) => 'Auto-locks in ${sec}s on idle';

  String get sectionGuardHeader => 'SECTION PRIVACY GUARD';
  String get sectionGuardHint =>
      'Tap any guarded section row to test live unlock challenge';
  String get unlockedSessionBadge => 'Session Unlocked';
  String get guardedBadge => 'Guarded';

  String get stealthHeader => 'STEALTH & INTRUDER PROTECTION';
  String get maskNotifTitle => 'Mask Notification Previews';
  String get maskNotifSub =>
      'Hide OTPs, invoice amounts & alerts on lock screen';
  String get blurRecentTitle => 'Blur Screen in Recent Apps';
  String get blurRecentSub =>
      'Obscure sensitive screens in OS task switcher';
  String get vibrateErrorTitle => 'Vibrate on Failed Attempt';
  String get vibrateErrorSub =>
      'Trigger tactile haptic alert on invalid PIN or scan';
  String get intruderTitle => 'Intruder Selfie Alert';
  String get intruderSub =>
      'Log front-camera capture after 3 failed PIN attempts';

  String get activityLogHeader => 'SECURITY ACTIVITY LOG';
  String get clearLogs => 'Clear';
  String get noActivityLogs => 'No security activity recorded yet.';
  String get privacyShieldLabel => 'Sutradhaar Privacy Shield Active';

  // Change PIN & Recovery Sheets
  String get changePinTitle => 'Change 4-Digit PIN';
  String get currentPinStep => 'Enter Current PIN';
  String get newPinStep => 'Create New 4-Digit PIN';
  String get confirmPinStep => 'Confirm New 4-Digit PIN';
  String get pinMismatchError => 'PINs do not match. Try again.';
  String get pinSameError => 'New PIN must differ from current PIN.';

  String get recoverPinTitle => 'Reset PIN via Device Lock';
  String get recoverPinSub =>
      'Verify your identity with your phone’s screen lock (PIN, pattern, password, or biometric) before creating a new 4-digit app PIN.';
  String get recoverPinReason =>
      'Verify your device lock to reset your Sutradhaar PIN';
  String get verifyDeviceLockBtn => 'Verify with Device Lock';
  String get deviceCredentialUnavailable =>
      'No device screen lock is configured on this phone. Set one in Android Settings first.';
  String get pinResetSuccess => 'App PIN reset successfully';

  // Real Biometric Auth Messages
  String get biometricReasonTouch =>
      'Verify your fingerprint to unlock Sutradhaar';
  String get biometricReasonFace =>
      'Verify Face ID to unlock Sutradhaar';
  String get biometricFailed =>
      'Biometric did not match. Try again or use your PIN.';
  String get biometricCancelled =>
      'Verification cancelled. Tap sensor to retry or switch to PIN.';
  String get biometricNotEnrolled =>
      'No biometrics enrolled on this device. Please use PIN or enroll in Settings.';
  String get biometricUnavailable =>
      'Biometric hardware unavailable on this device. Use PIN instead.';
  String get biometricLockedOut =>
      'Too many attempts. Biometrics temporarily locked — use your PIN.';
  String get biometricError =>
      'Biometric verification failed. Try again or switch to PIN.';
  String get usePinButton => 'Use PIN';
}
