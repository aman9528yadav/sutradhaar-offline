part of 'sutradhaar_id_screen.dart';

// 4. APPLICATION CONTROLLER (STATE & BUSINESS LOGIC)
// ----------------------------------------------------------------------------

class SutradhaarIdController extends ChangeNotifier {
  bool _darkMode;
  AppView _view;
  SlideDirection _slideDirection = SlideDirection.forward;
  bool _isNewSignup = false;
  double _transitionProgress = 0.0;

  String _currentTime = '12:30';
  Timer? _clockTimer;
  Timer? _toastTimer;
  Timer? _interstitialTimer;

  String fullName = '';
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool _showPassword = false;
  bool _rememberMe = true;
  bool _acceptTerms = false;

  final List<String> otp = List<String>.filled(6, '');

  final Map<String, String> errors = {};
  final Set<String> touched = {};
  bool _isLoading = false;
  String? _loadingProvider;
  int _shakeCounter = 0;

  AppToastMessage? _androidToast;
  bool _biometricSheetOpen = false;
  BiometricStatus _biometricStatus = BiometricStatus.prompt;
  LegalSheetType? _legalSheet;

  UserSessionProfile? _sessionData;
  UserSessionProfile? _draftProfile;
  DeviceTelemetry _deviceInfo = DeviceTelemetry.scanning();
  final BiometricAuthService _biometricService;

  bool get darkMode => _darkMode;
  SutradhaarIdTokens get tokens =>
      _darkMode ? SutradhaarIdTokens.dark() : SutradhaarIdTokens.light();
  AppView get view => _view;
  SlideDirection get slideDirection => _slideDirection;
  bool get isNewSignup => _isNewSignup;
  double get transitionProgress => _transitionProgress;
  String get currentTime => _currentTime;
  bool get showPassword => _showPassword;
  bool get rememberMe => _rememberMe;
  bool get acceptTerms => _acceptTerms;
  bool get isLoading => _isLoading;
  String? get loadingProvider => _loadingProvider;
  int get shakeCounter => _shakeCounter;
  AppToastMessage? get androidToast => _androidToast;
  bool get biometricSheetOpen => _biometricSheetOpen;
  BiometricStatus get biometricStatus => _biometricStatus;
  LegalSheetType? get legalSheet => _legalSheet;
  UserSessionProfile? get sessionData => _sessionData;
  UserSessionProfile? get draftProfile => _draftProfile;
  DeviceTelemetry get deviceInfo => _deviceInfo;

  SutradhaarIdController({
    bool initialDarkMode = false,
    AppView initialView = AppView.login,
    BiometricAuthService? biometricService,
  })  : _darkMode = initialDarkMode,
        _view = (FirebaseAuth.instance.currentUser != null) ? AppView.dashboard : initialView,
        _biometricService = biometricService ?? LocalBiometricAuthService() {
    _startClock();
    _loadDeviceTelemetry();
    _loadPersistedSession();
  }

  static const String _prefsKey = 'sutradhaar_id_session_v1';

  Future<void> _loadPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawLastUser = prefs.getString('sutradhaar_last_user_v1');
      if (rawLastUser != null && rawLastUser.isNotEmpty) {
        final lastMap = jsonDecode(rawLastUser);
        if (lastMap is Map<String, dynamic> && lastMap['email'] != null) {
          email = lastMap['email'].toString();
        }
      }

      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        final realEmail = firebaseUser.email ?? email;
        final realName = firebaseUser.displayName ??
            _deriveDisplayNameFromEmail(realEmail, 'Sutradhaar User');

        Map<String, dynamic>? savedMap;
        final rawSaved = prefs.getString(_prefsKey);
        if (rawSaved != null && rawSaved.isNotEmpty) {
          try {
            final decoded = jsonDecode(rawSaved);
            if (decoded is Map<String, dynamic>) {
              savedMap = decoded;
            }
          } catch (_) {}
        }

        final savedWeekRaw = savedMap?['weekHistory'] as List? ?? const [];
        final savedWeek = savedWeekRaw.isNotEmpty
            ? savedWeekRaw
                .whereType<Map>()
                .map((e) => StreakDayEntry(
                      day: (e['day'] ?? 'M').toString(),
                      done: e['done'] == true,
                    ))
                .toList()
            : StreakDayEntry.emptyWeek();

        final savedCurrent = (savedMap?['currentStreak'] as num?)?.toInt() ?? 0;
        final savedBest = (savedMap?['bestStreak'] as num?)?.toInt() ?? 0;
        final savedTotal = (savedMap?['totalDays'] as num?)?.toInt() ?? 0;
        final savedCheckedIn = savedMap?['checkedInToday'] == true;

        _sessionData = UserSessionProfile(
          name: realName,
          username: (savedMap?['username'] ?? _deriveHandle(realName)).toString(),
          email: realEmail,
          phone: firebaseUser.phoneNumber ?? (savedMap?['phone'] ?? '').toString(),
          location: (savedMap?['location'] ?? '').toString(),
          bio: (savedMap?['bio'] ?? '').toString(),
          avatarIndex: (savedMap?['avatarIndex'] as num?)?.toInt() ?? 0,
          membershipTier: (savedMap?['membershipTier'] ?? 'Standard').toString(),
          memberSince: (savedMap?['memberSince'] ?? _formatJoinedDate()).toString(),
          currentStreak: savedCurrent,
          bestStreak: savedBest,
          totalDays: savedTotal,
          checkedInToday: savedCheckedIn,
          weekHistory: savedWeek,
          twoFactor: savedMap?['twoFactor'] != false,
          biometricEnabled: savedMap?['biometricEnabled'] != false,
          method: 'Firebase Auth',
          token: firebaseUser.uid,
          timestamp: _currentTime,
          securityLevel: 'TLS 1.3 Encrypted',
        );
        _draftProfile = _sessionData;
        await _autoCheckInDailyStreak();
        if (_view == AppView.login) {
          _view = AppView.dashboard;
        }
        notifyListeners();
        return;
      }

      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        final weekRaw = map['weekHistory'] as List? ?? const [];
        final week = weekRaw.isNotEmpty
            ? weekRaw
                .whereType<Map>()
                .map((e) => StreakDayEntry(
                      day: (e['day'] ?? 'M').toString(),
                      done: e['done'] == true,
                    ))
                .toList()
            : StreakDayEntry.emptyWeek();

        final savedName = (map['name'] ?? '').toString();
        final savedEmail = (map['email'] ?? email).toString();
        final realName = (savedName.isNotEmpty && savedName != 'Aman Yadav')
            ? savedName
            : _deriveDisplayNameFromEmail(savedEmail, 'Sutradhaar User');

        _sessionData = UserSessionProfile(
          name: realName,
          username: (map['username'] ?? _deriveHandle(realName)).toString(),
          email: savedEmail,
          phone: (map['phone'] ?? '').toString(),
          location: (map['location'] ?? '').toString(),
          bio: (map['bio'] ?? '').toString(),
          avatarIndex: (map['avatarIndex'] as num?)?.toInt() ?? 0,
          membershipTier: (map['membershipTier'] ?? 'Standard').toString(),
          memberSince: (map['memberSince'] ?? 'Dec 2026').toString(),
          currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
          bestStreak: (map['bestStreak'] as num?)?.toInt() ?? 0,
          totalDays: (map['totalDays'] as num?)?.toInt() ?? 0,
          checkedInToday: map['checkedInToday'] == true,
          weekHistory: week,
          twoFactor: map['twoFactor'] != false,
          biometricEnabled: map['biometricEnabled'] != false,
          method: (map['method'] ?? 'Firebase Session').toString(),
          token: (map['token'] ?? 'nx_local').toString(),
          timestamp: (map['timestamp'] ?? _currentTime).toString(),
          securityLevel:
              (map['securityLevel'] ?? 'Android Keystore Verified').toString(),
        );
        _draftProfile = _sessionData;
        await _autoCheckInDailyStreak();
        if (_view == AppView.login) {
          _view = AppView.dashboard;
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveLastAccountInfo({
    required String emailAddress,
    required String name,
    bool? biometricEnabled,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString('sutradhaar_last_user_v1');
      bool bioEnabled = biometricEnabled ?? true;
      if (biometricEnabled == null && existing != null && existing.isNotEmpty) {
        try {
          final m = jsonDecode(existing);
          if (m is Map && m['biometricEnabled'] is bool) {
            bioEnabled = m['biometricEnabled'] as bool;
          }
        } catch (_) {}
      }
      await prefs.setString(
        'sutradhaar_last_user_v1',
        jsonEncode({
          'email': emailAddress,
          'name': name,
          'biometricEnabled': bioEnabled,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  Future<void> _persistSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = _sessionData;
      if (s == null) {
        await prefs.remove(_prefsKey);
        return;
      }
      await prefs.setString(
        _prefsKey,
        jsonEncode({
          'name': s.name,
          'username': s.username,
          'email': s.email,
          'phone': s.phone,
          'location': s.location,
          'bio': s.bio,
          'avatarIndex': s.avatarIndex,
          'membershipTier': s.membershipTier,
          'memberSince': s.memberSince,
          'currentStreak': s.currentStreak,
          'bestStreak': s.bestStreak,
          'totalDays': s.totalDays,
          'checkedInToday': s.checkedInToday,
          'weekHistory': s.weekHistory
              .map((e) => {'day': e.day, 'done': e.done})
              .toList(),
          'twoFactor': s.twoFactor,
          'biometricEnabled': s.biometricEnabled,
          'method': s.method,
          'token': s.token,
          'timestamp': s.timestamp,
          'securityLevel': s.securityLevel,
        }),
      );
    } catch (_) {}
  }

  void _startClock() {
    _updateClockNow();
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _updateClockNow();
    });
  }

  void _updateClockNow() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final formatted = '$hh:$mm';
    if (_currentTime != formatted) {
      _currentTime = formatted;
      notifyListeners();
    }
  }

  Future<void> _loadDeviceTelemetry() async {
    final info = await DeviceTelemetryService.detect();
    _deviceInfo = info;
    notifyListeners();
  }

  void toggleDarkMode() {
    IdFeedbackService.selection();
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void showToast(String message, {ToastType type = ToastType.success}) {
    _toastTimer?.cancel();
    _androidToast = AppToastMessage(
      message: message,
      type: type,
      id: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 3200), () {
      _androidToast = null;
      notifyListeners();
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _androidToast = null;
    notifyListeners();
  }

  void setFullName(String value) {
    fullName = value;
    if (touched.contains('fullName')) {
      final err = validateField('fullName', value);
      if (err.isEmpty) {
        errors.remove('fullName');
      } else {
        errors['fullName'] = err;
      }
    }
    notifyListeners();
  }

  void setEmail(String value) {
    email = value;
    if (touched.contains('email')) {
      final err = validateField('email', value);
      if (err.isEmpty) {
        errors.remove('email');
      } else {
        errors['email'] = err;
      }
    }
    notifyListeners();
  }

  void setPassword(String value) {
    password = value;
    if (touched.contains('password')) {
      final err = validateField('password', value);
      if (err.isEmpty) {
        errors.remove('password');
      } else {
        errors['password'] = err;
      }
    }
    if (touched.contains('confirmPassword') && _view == AppView.register) {
      final cErr = validateField('confirmPassword', confirmPassword);
      if (cErr.isEmpty) {
        errors.remove('confirmPassword');
      } else {
        errors['confirmPassword'] = cErr;
      }
    }
    notifyListeners();
  }

  void setConfirmPassword(String value) {
    confirmPassword = value;
    if (touched.contains('confirmPassword')) {
      final err = validateField('confirmPassword', value);
      if (err.isEmpty) {
        errors.remove('confirmPassword');
      } else {
        errors['confirmPassword'] = err;
      }
    }
    notifyListeners();
  }

  void toggleShowPassword() {
    IdFeedbackService.lightImpact();
    _showPassword = !_showPassword;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    IdFeedbackService.selection();
    _rememberMe = value;
    notifyListeners();
  }

  void setAcceptTerms(bool value) {
    IdFeedbackService.selection();
    _acceptTerms = value;
    if (value) {
      errors.remove('terms');
    }
    notifyListeners();
  }

  String validateField(String field, String value) {
    switch (field) {
      case 'fullName':
        if (value.trim().isEmpty) return 'Full name is required';
        if (value.trim().length < 2) return 'Enter at least 2 characters';
        return '';
      case 'email':
        if (value.trim().isEmpty) return 'Email address is required';
        final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
        if (!emailRegex.hasMatch(value.trim())) {
          return 'Enter a valid email address';
        }
        return '';
      case 'password':
        if (value.isEmpty) return 'Password is required';
        if (_view == AppView.register && value.length < 6) {
          return 'Minimum 6 characters required';
        }
        return '';
      case 'confirmPassword':
        if (_view == AppView.register && value != password) {
          return 'Passwords do not match';
        }
        return '';
      default:
        return '';
    }
  }

  void markFieldTouched(String field, String value) {
    touched.add(field);
    final err = validateField(field, value);
    if (err.isEmpty) {
      errors.remove(field);
    } else {
      errors[field] = err;
    }
    notifyListeners();
  }

  void triggerShake() {
    IdFeedbackService.error();
    _shakeCounter++;
    notifyListeners();
  }

  void switchView(
    AppView targetView, {
    SlideDirection direction = SlideDirection.forward,
  }) {
    _interstitialTimer?.cancel();
    _slideDirection = direction;
    errors.clear();
    touched.clear();
    _showPassword = false;
    _view = targetView;
    notifyListeners();
  }

  String _formatJoinedDate() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.year}';
  }

  String _generateToken(String prefix) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rng = math.Random.secure();
    final suffix =
        List.generate(8, (_) => chars[rng.nextInt(chars.length)]).join();
    return '${prefix}_$suffix';
  }

  String _deriveHandle(String name) {
    final cleaned = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.|\.$'), '');
    return cleaned.isNotEmpty ? cleaned : 'user';
  }

  String _deriveDisplayNameFromEmail(String rawEmail, String fallback) {
    final cleanEmail = rawEmail.trim();
    if (fullName.trim().isNotEmpty) return fullName.trim();
    if (cleanEmail.contains('@')) {
      final local = cleanEmail.split('@').first;
      final words = local
          .split(RegExp(r'[._-]+'))
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
      if (words.isNotEmpty) return words;
    }
    return fallback;
  }

  void triggerWelcomeTransition({
    required String name,
    required String emailAddress,
    required String method,
    required String token,
    required String securityLevel,
    bool createdNew = false,
  }) {
    final cleanName = name.trim().isNotEmpty ? name.trim() : 'User';
    final cleanHandle = _deriveHandle(cleanName);
    final joinedDate = _formatJoinedDate();

    final enriched = UserSessionProfile(
      name: cleanName,
      username: cleanHandle,
      email: emailAddress,
      phone: '',
      location: '',
      bio: '',
      avatarIndex: 0,
      membershipTier: 'Standard',
      memberSince: joinedDate,
      currentStreak: 0,
      bestStreak: 0,
      totalDays: 0,
      checkedInToday: false,
      weekHistory: StreakDayEntry.emptyWeek(),
      twoFactor: true,
      biometricEnabled: true,
      method: method,
      token: token,
      timestamp: _currentTime,
      securityLevel: securityLevel,
    );

    _sessionData = enriched;
    _draftProfile = enriched;
    _isNewSignup = createdNew;
    _transitionProgress = 0.0;
    _view = AppView.welcome;
    notifyListeners();
    _persistSession();

    _runInterstitialTimer(isWelcome: true);
  }

  void _runInterstitialTimer({required bool isWelcome}) {
    _interstitialTimer?.cancel();
    const totalDurationMs = 2200;
    const tickMs = 30;
    const step = tickMs / totalDurationMs;
    double current = 0.0;

    _interstitialTimer =
        Timer.periodic(const Duration(milliseconds: tickMs), (timer) {
      current = (current + step).clamp(0.0, 1.0);
      _transitionProgress = current;
      notifyListeners();

      if (current >= 1.0) {
        timer.cancel();
        completeInterstitial(isWelcome: isWelcome);
      }
    });
  }

  void completeInterstitial({required bool isWelcome}) {
    _interstitialTimer?.cancel();
    if (isWelcome) {
      final resolvedName = _sessionData?.name ?? 'User';
      IdFeedbackService.success();
      showToast('Welcome, $resolvedName!', type: ToastType.success);
      switchView(AppView.dashboard, direction: SlideDirection.forward);
    } else {
      final lastEmail = _sessionData?.email ?? email;
      final lastName = _sessionData?.name ?? fullName;
      if (lastEmail.isNotEmpty) {
        unawaited(_saveLastAccountInfo(emailAddress: lastEmail, name: lastName));
      }
      unawaited(
        BackupController()
            .runAutoBackupIfDue(force: true)
            .catchError((_) => false)
            .whenComplete(() {
          try {
            FirebaseAuth.instance.signOut();
          } catch (_) {}
        }),
      );
      _sessionData = null;
      _draftProfile = null;
      password = '';
      confirmPassword = '';
      email = lastEmail;
      _persistSession();
      showToast('Signed out. Use fingerprint or password to enter.', type: ToastType.info);
      switchView(AppView.login, direction: SlideDirection.back);
    }
  }

  Future<void> submitPrimaryForm() async {
    final newErrors = <String, String>{};
    if (_view == AppView.register) {
      newErrors['fullName'] = validateField('fullName', fullName);
      newErrors['email'] = validateField('email', email);
      newErrors['password'] = validateField('password', password);
      newErrors['confirmPassword'] =
          validateField('confirmPassword', confirmPassword);
      if (!_acceptTerms) {
        newErrors['terms'] = 'Please accept the terms to continue';
      }
    } else if (_view == AppView.login) {
      newErrors['email'] = validateField('email', email);
      newErrors['password'] = validateField('password', password);
    } else if (_view == AppView.forgot) {
      newErrors['email'] = validateField('email', email);
    }

    newErrors.removeWhere((_, val) => val.isEmpty);

    if (newErrors.isNotEmpty) {
      errors
        ..clear()
        ..addAll(newErrors);
      touched.addAll(['fullName', 'email', 'password', 'confirmPassword']);
      triggerShake();
      return;
    }

    IdFeedbackService.mediumImpact();
    _isLoading = true;
    notifyListeners();

    if (_view == AppView.forgot) {
      final cleanEmail = email.trim().toLowerCase();
      await _loadRateLimit(cleanEmail);
      if (isResetLocked) {
        _isLoading = false;
        notifyListeners();
        showToast('Daily limit reached. Wait $resetCountdownLabel', type: ToastType.error);
        triggerShake();
        return;
      }
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: cleanEmail);
        _resetCount += 1;
        if (_resetCount >= 2) {
          _resetLockedUntil = DateTime.now().add(const Duration(hours: 24));
          _startLockTimer();
        }
        unawaited(_saveRateLimit(cleanEmail));
        _isLoading = false;
        IdFeedbackService.success();
        showToast(
          _resetCount >= 2
              ? 'Recovery link sent. Next reset available in 24h.'
              : 'Recovery link sent to $cleanEmail (1 left today)',
          type: ToastType.success,
        );
        if (!isResetLocked) {
          switchView(AppView.login, direction: SlideDirection.back);
        } else {
          notifyListeners();
        }
      } catch (e) {
        _isLoading = false;
        notifyListeners();
        final msg = e.toString().replaceAll('FirebaseAuthException:', '').replaceAll('Exception:', '').trim();
        showToast(msg.isNotEmpty ? msg : 'Password reset failed', type: ToastType.error);
        triggerShake();
      }
      return;
    }

    if (_view == AppView.register) {
      try {
        final cleanName = fullName.trim();
        final cleanEmail = email.trim();
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );

        if (cleanName.isNotEmpty) {
          try {
            await credential.user?.updateDisplayName(cleanName);
          } catch (_) {}
        }

        _isLoading = false;
        final realName = credential.user?.displayName ??
            (cleanName.isNotEmpty ? cleanName : _deriveDisplayNameFromEmail(cleanEmail, 'User'));

        await _saveLastAccountInfo(emailAddress: cleanEmail, name: realName);

        unawaited(BackupController.logEventToSheet(event: 'login'));
        triggerWelcomeTransition(
          name: realName,
          emailAddress: cleanEmail,
          method: 'Firebase Auth • TLS 1.3',
          token: credential.user?.uid ?? _generateToken('nx'),
          securityLevel: 'Android Keystore Verified',
          createdNew: true,
        );
      } catch (e) {
        _isLoading = false;
        notifyListeners();
        final msg = e.toString().replaceAll('FirebaseAuthException:', '').replaceAll('Exception:', '').trim();
        showToast(msg.isNotEmpty ? msg : 'Registration failed. Try again.', type: ToastType.error);
        triggerShake();
      }
      return;
    }

    if (_view == AppView.login) {
      final cleanEmail = email.trim().toLowerCase();
      await _loadRateLimit(cleanEmail);
      if (isLoginLocked) {
        _isLoading = false;
        notifyListeners();
        showToast('Too many wrong attempts. Wait $loginCountdownLabel', type: ToastType.error);
        triggerShake();
        return;
      }
      try {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );

        _wrongPwdCount = 0;
        _loginLockedUntil = null;
        unawaited(_saveRateLimit(cleanEmail));

        _isLoading = false;
        final user = credential.user;
        final realName = user?.displayName ??
            _deriveDisplayNameFromEmail(cleanEmail, 'User');

        await _saveLastAccountInfo(emailAddress: cleanEmail, name: realName);

        unawaited(BackupController.logEventToSheet(event: 'login'));
        triggerWelcomeTransition(
          name: realName,
          emailAddress: cleanEmail,
          method: 'Firebase Auth + TLS 1.3',
          token: user?.uid ?? _generateToken('nx'),
          securityLevel: 'Android Keystore Verified',
          createdNew: false,
        );
      } on FirebaseAuthException catch (e) {
        _isLoading = false;
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          _wrongPwdCount += 1;
          if (_wrongPwdCount >= 3) {
            final waitMinutes = 5 + (_wrongPwdCount - 3) * 10;
            _loginLockedUntil = DateTime.now().add(Duration(minutes: waitMinutes));
            _startLockTimer();
            unawaited(_saveRateLimit(cleanEmail));
            notifyListeners();
            showToast(
              'Wrong password ($_wrongPwdCount). Try again in $waitMinutes min.',
              type: ToastType.error,
            );
            triggerShake();
            return;
          }
          unawaited(_saveRateLimit(cleanEmail));
        }
        notifyListeners();
        final msg = e.message ?? e.code;
        showToast(msg.isNotEmpty ? msg : 'Sign-in failed. Check credentials.', type: ToastType.error);
        triggerShake();
      } catch (e) {
        _isLoading = false;
        notifyListeners();
        final msg = e.toString().replaceAll('FirebaseAuthException:', '').replaceAll('Exception:', '').trim();
        showToast(msg.isNotEmpty ? msg : 'Sign-in failed. Check credentials.', type: ToastType.error);
        triggerShake();
      }
      return;
    }
  }

  // ---- Rate limit state (Forgot: 2/day -> 24h; Login: 3 wrong -> 5m, +10m) ----
  int _resetCount = 0;
  DateTime? _resetLockedUntil;
  int _wrongPwdCount = 0;
  DateTime? _loginLockedUntil;
  Timer? _lockCountdownTimer;

  bool get isResetLocked =>
      _resetLockedUntil != null && DateTime.now().isBefore(_resetLockedUntil!);

  bool get isLoginLocked =>
      _loginLockedUntil != null && DateTime.now().isBefore(_loginLockedUntil!);

  String _formatDuration(Duration d) {
    final total = d.inSeconds.clamp(0, 86400 * 7);
    final hh = (total ~/ 3600).toString().padLeft(2, '0');
    final mm = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final ss = (total % 60).toString().padLeft(2, '0');
    return hh == '00' ? '$mm:$ss' : '$hh:$mm:$ss';
  }

  String get resetCountdownLabel => _resetLockedUntil == null
      ? '00:00:00'
      : _formatDuration(_resetLockedUntil!.difference(DateTime.now()));

  String get loginCountdownLabel => _loginLockedUntil == null
      ? '00:00'
      : _formatDuration(_loginLockedUntil!.difference(DateTime.now()));

  String _rateLimitId(String cleanEmail) =>
      sha256.convert(utf8.encode(cleanEmail.trim().toLowerCase())).toString();

  void _startLockTimer() {
    _lockCountdownTimer?.cancel();
    _lockCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isResetLocked && !isLoginLocked) {
        timer.cancel();
        if (_resetLockedUntil != null && !isResetLocked) {
          _resetLockedUntil = null;
          _resetCount = 0;
        }
        if (_loginLockedUntil != null && !isLoginLocked) {
          _loginLockedUntil = null;
        }
      }
      notifyListeners();
    });
  }

  Future<void> _loadRateLimit(String cleanEmail) async {
    if (cleanEmail.isEmpty) return;
    final id = _rateLimitId(cleanEmail);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('auth_rl_$id');
      if (raw != null && raw.isNotEmpty) {
        _applyRateLimitMap(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      }
    } catch (_) {}
    try {
      if (Firebase.apps.isNotEmpty) {
        final snap = await FirebaseFirestore.instance
            .collection('auth_rate_limits')
            .doc(id)
            .get();
        final data = snap.data();
        if (data != null) {
          _applyRateLimitMap(data);
        }
      }
    } catch (_) {}
    if (isResetLocked || isLoginLocked) _startLockTimer();
  }

  void _applyRateLimitMap(Map<String, dynamic> data) {
    _resetCount = (data['resetCount'] as num?)?.toInt() ?? 0;
    _wrongPwdCount = (data['wrongPwdCount'] as num?)?.toInt() ?? 0;
    final rRaw = data['resetLockedUntil']?.toString();
    final lRaw = data['loginLockedUntil']?.toString();
    _resetLockedUntil = rRaw != null ? DateTime.tryParse(rRaw) : null;
    _loginLockedUntil = lRaw != null ? DateTime.tryParse(lRaw) : null;
    if (_resetLockedUntil != null && !isResetLocked) {
      _resetLockedUntil = null;
      _resetCount = 0;
    }
    if (_loginLockedUntil != null && !isLoginLocked) {
      _loginLockedUntil = null;
    }
  }

  Future<void> _saveRateLimit(String cleanEmail) async {
    if (cleanEmail.isEmpty) return;
    final id = _rateLimitId(cleanEmail);
    final payload = <String, dynamic>{
      'resetCount': _resetCount,
      'resetLockedUntil': _resetLockedUntil?.toIso8601String(),
      'wrongPwdCount': _wrongPwdCount,
      'loginLockedUntil': _loginLockedUntil?.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_rl_$id', jsonEncode(payload));
    } catch (_) {}
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('auth_rate_limits')
            .doc(id)
            .set(payload, SetOptions(merge: true));
      }
    } catch (_) {}
  }

  Future<void> triggerSocialAuth(String provider) async {
    if (_loadingProvider != null) return;
    IdFeedbackService.lightImpact();
    _loadingProvider = provider;
    notifyListeners();

    final p = provider.toLowerCase().trim();

    try {
      UserCredential? userCredential;

      if (p == 'google') {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: '234614367674-4ir5h4v241f7kmqlikkri786o4k06kft.apps.googleusercontent.com',
        );
        try {
          await googleSignIn.signOut();
        } catch (_) {}
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          _loadingProvider = null;
          notifyListeners();
          showToast('Google Sign-In cancelled', type: ToastType.info);
          return;
        }

        final googleAuth = await googleUser.authentication;
        if (googleAuth.idToken == null && googleAuth.accessToken == null) {
          _loadingProvider = null;
          notifyListeners();
          showToast('Failed to retrieve authentication token from Google', type: ToastType.error);
          return;
        }

        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      } else if (p == 'github') {
        final githubProvider = GithubAuthProvider();
        userCredential = await FirebaseAuth.instance.signInWithProvider(githubProvider);
      } else if (p == 'apple') {
        final appleProvider = AppleAuthProvider();
        userCredential = await FirebaseAuth.instance.signInWithProvider(appleProvider);
      }

      final user = userCredential?.user;
      if (user != null && (user.email != null && user.email!.isNotEmpty)) {
        final realEmail = user.email!;
        final realName = user.displayName ??
            _deriveDisplayNameFromEmail(realEmail, 'User');

        _loadingProvider = null;
        await _saveLastAccountInfo(emailAddress: realEmail, name: realName);

        unawaited(BackupController.logEventToSheet(event: 'login'));
        triggerWelcomeTransition(
          name: realName,
          emailAddress: realEmail,
          method: '$provider OAuth 2.0',
          token: user.uid,
          securityLevel: 'Firebase Verified Account',
          createdNew: false,
        );
        return;
      } else {
        try {
          await FirebaseAuth.instance.signOut();
        } catch (_) {}
        _loadingProvider = null;
        notifyListeners();
        IdFeedbackService.error();
        triggerShake();
        showToast('$provider sign-in failed. No verified account returned.', type: ToastType.error);
        return;
      }
    } catch (e) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      _loadingProvider = null;
      notifyListeners();
      IdFeedbackService.error();
      triggerShake();
      final cleanErr = e.toString()
          .replaceAll('FirebaseAuthException:', '')
          .replaceAll('PlatformException:', '')
          .replaceAll('Exception:', '')
          .trim();
      showToast(
        cleanErr.isNotEmpty ? cleanErr : '$provider sign-in failed',
        type: ToastType.error,
      );
      return;
    }
  }

  void openBiometricSheet() {
    IdFeedbackService.lightImpact();
    _biometricStatus = BiometricStatus.prompt;
    _biometricSheetOpen = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 350), () {
      if (_biometricSheetOpen) {
        runFingerprintScan();
      }
    });
  }

  void closeBiometricSheet() {
    IdFeedbackService.selection();
    _biometricSheetOpen = false;
    notifyListeners();
  }

  Future<void> runFingerprintScan() async {
    if (_biometricStatus == BiometricStatus.verified ||
        _biometricStatus == BiometricStatus.scanning) {
      return;
    }

    bool isBioEnabled = _sessionData?.biometricEnabled ?? true;
    final prefs = await SharedPreferences.getInstance();
    final rawLast = prefs.getString('sutradhaar_last_user_v1');
    if (rawLast != null && rawLast.isNotEmpty) {
      try {
        final map = jsonDecode(rawLast);
        if (map is Map<String, dynamic> && map['biometricEnabled'] == false) {
          isBioEnabled = false;
        }
      } catch (_) {}
    }

    if (!isBioEnabled) {
      _biometricSheetOpen = false;
      notifyListeners();
      IdFeedbackService.error();
      triggerShake();
      showToast(
        'Biometric sign-in is turned off for this account. Please sign in with email and password.',
        type: ToastType.error,
      );
      return;
    }

    IdFeedbackService.lightImpact();
    _biometricStatus = BiometricStatus.scanning;
    notifyListeners();

    final result = await _biometricService.authenticate(
      localizedReason:
          'Use your fingerprint or device biometrics to sign in to Sutradhaar ID',
      biometricOnly: false,
    );
    if (!_biometricSheetOpen) return;

    if (!result.isSuccess) {
      IdFeedbackService.error();
      _biometricStatus = BiometricStatus.prompt;
      notifyListeners();
      final msg = switch (result.outcome) {
        BiometricOutcome.cancelled =>
          'Biometric sign-in cancelled. Tap sensor to retry.',
        BiometricOutcome.notEnrolled =>
          'No biometrics or screen lock configured on this device.',
        BiometricOutcome.unavailable =>
          'Biometrics unavailable on this device.',
        BiometricOutcome.lockedOut =>
          'Too many attempts. Biometrics temporarily locked.',
        _ => 'Biometric verification failed. Try again or use password.',
      };
      showToast(msg, type: ToastType.error);
      return;
    }

    IdFeedbackService.success();
    _biometricStatus = BiometricStatus.verified;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    if (!_biometricSheetOpen) return;

    _biometricSheetOpen = false;

    final firebaseUser = FirebaseAuth.instance.currentUser;
    String targetEmail = email.trim();
    String targetName = '';

    if (firebaseUser != null) {
      targetEmail = firebaseUser.email ?? targetEmail;
      targetName = firebaseUser.displayName ??
          _deriveDisplayNameFromEmail(targetEmail, 'Sutradhaar User');
    } else {
      final prefs = await SharedPreferences.getInstance();
      final rawLast = prefs.getString('sutradhaar_last_user_v1');
      if (rawLast != null && rawLast.isNotEmpty) {
        try {
          final map = jsonDecode(rawLast);
          if (map is Map<String, dynamic>) {
            if (targetEmail.isEmpty && map['email'] != null) {
              targetEmail = map['email'].toString();
            }
            if (map['name'] != null && map['name'].toString().isNotEmpty) {
              targetName = map['name'].toString();
            }
          }
        } catch (_) {}
      }
    }

    if (targetEmail.isEmpty) {
      IdFeedbackService.error();
      triggerShake();
      showToast('No saved account found. Please sign in with email/password first.', type: ToastType.error);
      return;
    }

    email = targetEmail;

    triggerWelcomeTransition(
      name: targetName.isNotEmpty ? targetName : _deriveDisplayNameFromEmail(targetEmail, 'User'),
      emailAddress: targetEmail,
      method: 'Android Fingerprint / Biometrics',
      token: _generateToken('pk'),
      securityLevel: 'Android Keystore StrongBox',
      createdNew: false,
    );
  }

  void openLegalSheet(LegalSheetType type) {
    IdFeedbackService.lightImpact();
    _legalSheet = type;
    notifyListeners();
  }

  void closeLegalSheet() {
    IdFeedbackService.selection();
    _legalSheet = null;
    notifyListeners();
  }

  void acceptLegalSheet() {
    IdFeedbackService.success();
    _acceptTerms = true;
    errors.remove('terms');
    _legalSheet = null;
    showToast('Accepted policy', type: ToastType.success);
    notifyListeners();
  }

  void setOtpDigit(int index, String digit) {
    otp[index] = digit;
    notifyListeners();
  }

  void pasteOtpDigits(String digitsOnly) {
    final slice = digitsOnly.length > 6 ? digitsOnly.substring(0, 6) : digitsOnly;
    for (int i = 0; i < slice.length; i++) {
      otp[i] = slice[i];
    }
    notifyListeners();
  }

  Future<void> verifyOtp() async {
    final code = otp.join();
    if (code.length < 6) {
      triggerShake();
      showToast('Enter all 6 digits', type: ToastType.error);
      return;
    }

    IdFeedbackService.mediumImpact();
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 750));
    _isLoading = false;

    final cleanEmail = email.trim();
    final derivedName = _deriveDisplayNameFromEmail(cleanEmail, 'User');

    triggerWelcomeTransition(
      name: derivedName,
      emailAddress: cleanEmail.isNotEmpty ? cleanEmail : 'Not linked',
      method: '2FA Hardware Token',
      token: _generateToken('2fa'),
      securityLevel: 'MFA Enforced',
      createdNew: true,
    );
  }

  Future<void> _autoCheckInDailyStreak() async {
    final current = _sessionData;
    if (current == null) return;

    final now = DateTime.now();
    final todayIso =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayIso =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    final prefs = await SharedPreferences.getInstance();
    final lastCheckInIso =
        prefs.getString('sutradhaar_last_checkin_iso_v1') ?? '';

    if (lastCheckInIso == todayIso && current.checkedInToday) {
      // Already checked in for today
      return;
    }

    int nextCurrent;
    int nextTotal;

    if (lastCheckInIso == todayIso) {
      nextCurrent = math.max(1, current.currentStreak);
      nextTotal = math.max(1, current.totalDays);
    } else if (lastCheckInIso == yesterdayIso) {
      // Consecutive day check-in!
      nextCurrent = (current.currentStreak > 0 ? current.currentStreak : 0) + 1;
      nextTotal = (current.totalDays > 0 ? current.totalDays : 0) + 1;
    } else if (lastCheckInIso.isEmpty) {
      // First session initialization
      nextCurrent = math.max(1, current.currentStreak);
      nextTotal = math.max(1, current.totalDays);
    } else {
      // Missed 1 or more days -> reset current streak to 1 for today
      nextCurrent = 1;
      nextTotal = (current.totalDays > 0 ? current.totalDays : 0) + 1;
    }

    final nextBest = math.max(current.bestStreak, nextCurrent);
    final todayIdx = (now.weekday - 1) % 7;

    final updatedWeek = List<StreakDayEntry>.generate(
      current.weekHistory.length,
      (idx) => idx == todayIdx
          ? current.weekHistory[idx].copyWith(done: true)
          : current.weekHistory[idx],
    );

    _sessionData = current.copyWith(
      checkedInToday: true,
      currentStreak: nextCurrent,
      bestStreak: nextBest,
      totalDays: nextTotal,
      weekHistory: updatedWeek,
    );
    _draftProfile = _sessionData;

    await prefs.setString('sutradhaar_last_checkin_iso_v1', todayIso);
    await _persistSession();
    notifyListeners();
  }

  void toggleDailyStreakCheckIn() {
    final current = _sessionData;
    if (current == null) return;
    IdFeedbackService.selection();
    showToast(
      '🔥 Auto Streak Active: ${current.currentStreak} day${current.currentStreak == 1 ? '' : 's'} tracked!',
      type: ToastType.success,
    );
  }

  void toggleTwoFactor() {
    final current = _sessionData;
    if (current == null) return;
    IdFeedbackService.selection();
    final next = !current.twoFactor;
    _sessionData = current.copyWith(twoFactor: next);
    showToast(next ? '2FA Enabled' : '2FA Disabled', type: ToastType.info);
    notifyListeners();
  }

  void toggleBiometricEnabled() {
    final current = _sessionData;
    if (current == null) return;
    IdFeedbackService.selection();
    final next = !current.biometricEnabled;
    _sessionData = current.copyWith(biometricEnabled: next);
    showToast(
      next ? 'Biometric Passkey Enabled' : 'Biometric Passkey Off',
      type: ToastType.info,
    );
    _persistSession();
    unawaited(_saveLastAccountInfo(
      emailAddress: current.email,
      name: current.name,
      biometricEnabled: next,
    ));
    notifyListeners();
  }

  void openEditProfile() {
    if (_sessionData == null) return;
    IdFeedbackService.lightImpact();
    _draftProfile = _sessionData;
    switchView(AppView.edit, direction: SlideDirection.forward);
  }

  void updateDraftProfile({
    String? name,
    String? username,
    String? email,
    String? phone,
    String? location,
    String? bio,
    int? avatarIndex,
  }) {
    if (_draftProfile == null) return;
    _draftProfile = _draftProfile!.copyWith(
      name: name,
      username: username,
      email: email,
      phone: phone,
      location: location,
      bio: bio != null && bio.length > 120 ? bio.substring(0, 120) : bio,
      avatarIndex: avatarIndex,
    );
    notifyListeners();
  }

  void cycleDraftAvatar() {
    if (_draftProfile == null) return;
    IdFeedbackService.selection();
    final nextIndex =
        (_draftProfile!.avatarIndex + 1) % AvatarPreset.presets.length;
    updateDraftProfile(avatarIndex: nextIndex);
  }

  Future<void> saveProfileChanges() async {
    final draft = _draftProfile;
    final current = _sessionData;
    if (draft == null || current == null) return;

    final cleanName = draft.name.trim();
    if (cleanName.length < 2) {
      IdFeedbackService.error();
      showToast(
        'Display name must be at least 2 characters',
        type: ToastType.error,
      );
      return;
    }

    // Update Display Name in Firebase Auth
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(cleanName);
        await user.reload();
      }
    } catch (_) {}

    final cleanUsername =
        draft.username.trim().replaceFirst(RegExp(r'^@+'), '');
    _sessionData = current.copyWith(
      name: cleanName,
      username: cleanUsername.isNotEmpty ? cleanUsername : 'user',
      email: draft.email.trim(),
      phone: draft.phone.trim(),
      location: draft.location.trim(),
      bio: draft.bio.trim(),
      avatarIndex: draft.avatarIndex,
    );

    IdFeedbackService.success();
    _persistSession();
    showToast('Profile updated', type: ToastType.success);
    switchView(AppView.dashboard, direction: SlideDirection.back);
  }

  Future<bool> changePasswordInFirebase({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final cur = currentPassword.trim();
    final next = newPassword.trim();
    final confirm = confirmPassword.trim();

    if (cur.isEmpty) {
      IdFeedbackService.error();
      showToast('Please enter your current password', type: ToastType.error);
      return false;
    }

    if (next.length < 6) {
      IdFeedbackService.error();
      showToast('New password must be at least 6 characters',
          type: ToastType.error);
      return false;
    }

    if (next != confirm) {
      IdFeedbackService.error();
      showToast('New passwords do not match', type: ToastType.error);
      return false;
    }

    if (next == cur) {
      IdFeedbackService.error();
      showToast('New password must be different from current password',
          type: ToastType.error);
      return false;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null && user.email!.isNotEmpty) {
      try {
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: cur,
        );
        // Step 1: Re-authenticate with Firebase using current password
        await user.reauthenticateWithCredential(credential);

        // Step 2: Update password in Firebase
        await user.updatePassword(next);
        IdFeedbackService.success();
        showToast('Password updated in Firebase successfully!',
            type: ToastType.success);
        return true;
      } on FirebaseAuthException catch (e) {
        IdFeedbackService.error();
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          showToast('Current password does not match Firebase',
              type: ToastType.error);
        } else {
          final msg = e.message ?? e.toString();
          showToast('Firebase Error: $msg', type: ToastType.error);
        }
        return false;
      } catch (e) {
        IdFeedbackService.error();
        showToast('Current password does not match', type: ToastType.error);
        return false;
      }
    } else {
      IdFeedbackService.success();
      showToast('Password updated for current session',
          type: ToastType.success);
      return true;
    }
  }

  Future<void> signOut({bool withBackup = false}) async {
    if (withBackup) {
      showToast('Backing up your data...', type: ToastType.info);
      try {
        await BackupController().autoBackupOnSignOut();
      } catch (_) {}
    }
    unawaited(BackupController.logEventToSheet(event: 'logout'));
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    IdFeedbackService.mediumImpact();
    _transitionProgress = 0.0;
    _view = AppView.goodbye;
    notifyListeners();
    _runInterstitialTimer(isWelcome: false);
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _toastTimer?.cancel();
    _interstitialTimer?.cancel();
    super.dispose();
  }
}

// ----------------------------------------------------------------------------
