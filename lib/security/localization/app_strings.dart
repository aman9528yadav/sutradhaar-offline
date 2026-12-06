import '../models/security_models.dart';

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isHi => lang == AppLanguage.hi;

  String get brandName => isHi ? 'सूत्रधार' : 'Sutradhaar';
  String get brandTagline =>
      isHi ? 'बायोमेट्रिक और ऐप सुरक्षा' : 'Biometric & App Security';

  // Lock Screen
  String get appLockedBadge => isHi ? 'ऐप सुरक्षित लॉक है' : 'APP LOCKED';
  String get sectionLockedBadge =>
      isHi ? 'अनुभाग सुरक्षा जांच' : 'SECTION GUARD';
  String get unlockPromptTitle =>
      isHi ? 'सूत्रधार अनलॉक करें' : 'Unlock Sutradhaar';
  String get unlockPromptSubtitle => isHi
      ? 'आगे बढ़ने के लिए बायोमेट्रिक या 4-अंकीय पिन का उपयोग करें'
      : 'Verify with biometrics or your 4-digit security PIN';
  String get touchIdLabel => isHi ? 'टच आईडी' : 'Touch ID';
  String get faceIdLabel => isHi ? 'फेस आईडी' : 'Face ID';
  String get pinPadLabel => isHi ? 'पिन पैड' : 'PIN Pad';
  String get holdOrTapFinger => isHi
      ? 'सत्यापित करने के लिए फिंगरप्रिंट सेंसर पर टैप करें'
      : 'Tap fingerprint sensor to authenticate';
  String get scanningFinger =>
      isHi ? 'फिंगरप्रिंट सत्यापित हो रहा है...' : 'Verifying fingerprint...';
  String get tapFaceScan => isHi
      ? 'चेहरा स्कैन शुरू करने के लिए टैप करें'
      : 'Tap frame to start Face ID scan';
  String get scanningFace =>
      isHi ? 'चेहरे की पहचान हो रही है...' : 'Scanning facial geometry...';
  String get enterPinHint =>
      isHi ? '4-अंकीय सुरक्षा पिन दर्ज करें (डिफ़ॉल्ट: 1234)' : 'Enter 4-digit security PIN (Default: 1234)';
  String get wrongPinError =>
      isHi ? 'गलत पिन। पुनः प्रयास करें।' : 'Incorrect PIN. Please try again.';
  String attemptsLeft(int count) => isHi
      ? 'लॉकआउट से पहले $count प्रयास शेष'
      : '$count attempt${count == 1 ? '' : 's'} remaining before lockout';
  String get lockoutTitle =>
      isHi ? 'अधिक गलत प्रयास — अस्थायी लॉकआउट' : 'Too Many Attempts — Locked Out';
  String lockoutWait(int sec) => isHi
      ? 'कृपया ${sec}s प्रतीक्षा करें या नीचे पिन रीसेट करें'
      : 'Please wait ${sec}s or recover your PIN below';
  String get forgotPin => isHi ? 'पिन भूल गए?' : 'Forgot PIN?';
  String get cancelChallenge => isHi ? 'वापस जाएं' : 'Cancel';

  // Dashboard
  String get lockNow => isHi ? 'अभी लॉक करें' : 'Lock Now';
  String get testTimeout => isHi ? 'टाइमआउट जांचें' : 'Test Timeout';
  String get protectionActive =>
      isHi ? 'सक्रिय सुरक्षा कवच' : 'Active Security Shield';
  String get protectionPaused =>
      isHi ? 'ऐप लॉक बंद है' : 'App Lock Disabled';
  String get protectionDescActive => isHi
      ? 'आपका खाता, परिवार वॉल्ट और भुगतान बायोमेट्रिक सुरक्षा में हैं।'
      : 'Your membership, Parivaar vault, and payments are hardware-guarded.';
  String get protectionDescPaused => isHi
      ? 'संवेदनशील अनुभागों की सुरक्षा के लिए मास्टर ऐप लॉक चालू करें।'
      : 'Enable Master App Lock to protect sensitive sections.';

  String get masterLockTitle => isHi ? 'मास्टर ऐप लॉक' : 'Master App Lock';
  String get masterLockSub => isHi
      ? 'ऐप खोलने पर प्रमाणीकरण अनिवार्य करें'
      : 'Require authentication whenever Sutradhaar opens';

  String get authMethodsHeader =>
      isHi ? 'प्रमाणीकरण विधियां' : 'AUTHENTICATION METHODS';
  String get touchIdSub => isHi
      ? 'तेज़ अनलॉक के लिए डिवाइस फिंगरप्रिंट सेंसर'
      : 'Use device fingerprint sensor for instant unlock';
  String get faceIdSub => isHi
      ? '3D चेहरे की पहचान से हैंड्स-फ़्री अनलॉक'
      : 'Hands-free unlock using facial recognition';
  String get pinFallbackSub => isHi
      ? 'बायोमेट्रिक विफल होने पर 4-अंकीय बैकअप पिन'
      : '4-digit backup PIN when biometrics are unavailable';
  String get changePinButton => isHi ? 'ऐप पिन बदलें' : 'Change App PIN';

  String get autoLockHeader => isHi ? 'ऑटो-लॉक टाइमर' : 'AUTO-LOCK TIMER';
  String autoLockCountdownLabel(int sec) =>
      isHi ? 'निष्क्रियता पर ${sec}s में लॉक होगा' : 'Auto-locks in ${sec}s on idle';

  String get sectionGuardHeader =>
      isHi ? 'अनुभाग गोपनीयता गार्ड' : 'SECTION PRIVACY GUARD';
  String get sectionGuardHint => isHi
      ? 'लॉक जांच करने के लिए किसी भी सक्रिय अनुभाग पर टैप करें'
      : 'Tap any guarded section row to test live unlock challenge';
  String get unlockedSessionBadge => isHi ? 'सत्र अनलॉक' : 'Session Unlocked';
  String get guardedBadge => isHi ? 'सुरक्षित' : 'Guarded';

  String get stealthHeader =>
      isHi ? 'स्टेल्थ और घुसपैठ सुरक्षा' : 'STEALTH & INTRUDER PROTECTION';
  String get maskNotifTitle =>
      isHi ? 'नोटिफिकेशन पूर्वावलोकन छुपाएं' : 'Mask Notification Previews';
  String get maskNotifSub => isHi
      ? 'लॉक स्क्रीन पर OTP और भुगतान विवरण छुपाएं'
      : 'Hide OTPs, invoice amounts & alerts on lock screen';
  String get blurRecentTitle =>
      isHi ? 'रीसेंट ऐप्स में स्क्रीन धुंधली करें' : 'Blur Screen in Recent Apps';
  String get blurRecentSub => isHi
      ? 'ऐप स्विचर में संवेदनशील डेटा को छिपाएं'
      : 'Obscure sensitive screens in OS task switcher';
  String get vibrateErrorTitle =>
      isHi ? 'गलत प्रयास पर कंपन' : 'Vibrate on Failed Attempt';
  String get vibrateErrorSub => isHi
      ? 'अमान्य पिन या बायोमेट्रिक त्रुटि पर हैप्टिक चेतावनी'
      : 'Trigger tactile haptic alert on invalid PIN or scan';
  String get intruderTitle =>
      isHi ? 'घुसपैठिया सेल्फी अलर्ट' : 'Intruder Selfie Alert';
  String get intruderSub => isHi
      ? '3 गलत पिन प्रयासों पर फ्रंट कैमरा कैप्चर लॉग करें'
      : 'Log front-camera capture after 3 failed PIN attempts';

  String get activityLogHeader =>
      isHi ? 'सुरक्षा गतिविधि लॉग' : 'SECURITY ACTIVITY LOG';
  String get clearLogs => isHi ? 'साफ़ करें' : 'Clear';

  // Change PIN & Recovery Sheets
  String get changePinTitle => isHi ? '4-अंकीय पिन बदलें' : 'Change 4-Digit PIN';
  String get currentPinStep =>
      isHi ? 'वर्तमान पिन दर्ज करें' : 'Enter Current PIN';
  String get newPinStep => isHi ? 'नया 4-अंकीय पिन चुनें' : 'Create New 4-Digit PIN';
  String get confirmPinStep =>
      isHi ? 'नए पिन की पुष्टि करें' : 'Confirm New 4-Digit PIN';
  String get pinMismatchError =>
      isHi ? 'पिन मेल नहीं खा रहे हैं। पुनः प्रयास करें।' : 'PINs do not match. Try again.';
  String get pinSameError =>
      isHi ? 'नया पिन पुराने पिन से अलग होना चाहिए।' : 'New PIN must differ from current PIN.';

  String get recoverPinTitle =>
      isHi ? 'OTP द्वारा पिन रिकवरी' : 'Recover PIN via OTP';
  String get recoverPinSub => isHi
      ? 'पंजीकृत मोबाइल +91 98••• ••410 पर भेजा गया कोड दर्ज करें (डेमो OTP: 8492)'
      : 'Enter code sent to registered mobile +91 98••• ••410 (Demo OTP: 8492)';
  String get verifyOtpBtn => isHi ? 'OTP सत्यापित करें' : 'Verify OTP';
  String get autoFillOtpBtn => isHi ? 'डेमो OTP भरें (8492)' : 'Auto-Fill Demo OTP (8492)';
  String get invalidOtpError =>
      isHi ? 'अमान्य OTP। 8492 दर्ज करें।' : 'Invalid OTP. Enter 8492.';

  // Real Biometric Auth Messages
  String get biometricReasonTouch => isHi
      ? 'सूत्रधार अनलॉक करने के लिए फिंगरप्रिंट सत्यापित करें'
      : 'Verify your fingerprint to unlock Sutradhaar';
  String get biometricReasonFace => isHi
      ? 'सूत्रधार अनलॉक करने के लिए फेस आईडी सत्यापित करें'
      : 'Verify Face ID to unlock Sutradhaar';
  String get biometricFailed => isHi
      ? 'बायोमेट्रिक पहचान मेल नहीं खाई। पुनः प्रयास करें या पिन चुनें।'
      : 'Biometric did not match. Try again or use your PIN.';
  String get biometricCancelled => isHi
      ? 'बायोमेट्रिक सत्यापन रद्द किया गया। जारी रखने के लिए टैप करें।'
      : 'Verification cancelled. Tap sensor to retry or switch to PIN.';
  String get biometricNotEnrolled => isHi
      ? 'इस डिवाइस पर कोई फिंगरप्रिंट/चेहरा पंजीकृत नहीं है। कृपया पिन का उपयोग करें।'
      : 'No biometrics enrolled on this device. Please use PIN or enroll in Settings.';
  String get biometricUnavailable => isHi
      ? 'इस डिवाइस पर बायोमेट्रिक हार्डवेयर उपलब्ध नहीं है। पिन का उपयोग करें।'
      : 'Biometric hardware unavailable on this device. Use PIN instead.';
  String get biometricLockedOut => isHi
      ? 'बहुत अधिक प्रयास। बायोमेट्रिक अस्थायी रूप से लॉक है — पिन का उपयोग करें।'
      : 'Too many attempts. Biometrics temporarily locked — use your PIN.';
  String get biometricError => isHi
      ? 'बायोमेट्रिक सत्यापन विफल रहा। पुनः प्रयास करें या पिन का उपयोग करें।'
      : 'Biometric verification failed. Try again or switch to PIN.';
  String get usePinButton => isHi ? 'पिन उपयोग करें' : 'Use PIN';
}
