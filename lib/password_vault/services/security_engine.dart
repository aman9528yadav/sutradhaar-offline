import 'dart:math';
import '../models/credential.dart';

class SecurityEngine {
  const SecurityEngine._();

  static const List<String> _passphraseWords = [
    'amber', 'anchor', 'atlas', 'autumn', 'bamboo', 'beacon', 'breeze', 'canyon',
    'cedar', 'cipher', 'cobalt', 'comet', 'coral', 'cosmos', 'crystal', 'ember',
    'falcon', 'fjord', 'forest', 'glacier', 'harbor', 'horizon', 'indigo', 'island',
    'jasper', 'lagoon', 'lantern', 'meadow', 'meteor', 'nebula', 'oasis', 'olive',
    'onyx', 'orbit', 'pebble', 'phoenix', 'prism', 'quartz', 'ripple', 'rocket',
    'saffron', 'solstice', 'spruce', 'summit', 'timber', 'velvet', 'voyage', 'zenith',
  ];

  static final Random _secureRandom = _createSecureRandom();

  static Random _createSecureRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random();
    }
  }

  static String? computeTotpCode(String secret, int timeStep) {
    final clean = secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (clean.isEmpty) return null;

    int hash = 0x811c9dc5;
    final seed = '$clean:$timeStep';
    for (int i = 0; i < seed.length; i++) {
      hash ^= seed.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }

    final int signed32 = hash.toSigned(32);
    final int codeNum = signed32.abs() % 1000000;
    return codeNum.toString().padLeft(6, '0');
  }

  static PasswordStrengthResult evaluatePasswordStrength(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        score: 0,
        label: 'Empty',
        tier: StrengthTier.weak,
        bars: 0,
        isShortOrPin: false,
      );
    }

    final bool isNumericOnly = RegExp(r'^[0-9]+$').hasMatch(password);
    final bool isShortOrPin =
        password.length < 8 || (isNumericOnly && password.length <= 6);

    if (isNumericOnly && password.length <= 6) {
      return PasswordStrengthResult(
        score: password.length >= 6 ? 34 : 22,
        label: password.length == 4 ? '4-Digit PIN' : 'Short PIN',
        tier: StrengthTier.fair,
        bars: 2,
        isShortOrPin: true,
      );
    }

    int score = 0;
    if (password.length >= 4) score += 8;
    if (password.length >= 8) score += 18;
    if (password.length >= 12) score += 20;
    if (password.length >= 16) score += 14;
    if (RegExp(r'[a-z]').hasMatch(password)) score += 10;
    if (RegExp(r'[A-Z]').hasMatch(password)) score += 10;
    if (RegExp(r'[0-9]').hasMatch(password)) score += 10;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score += 10;

    final String lower = password.toLowerCase();
    const List<String> commonPatterns = [
      'password',
      '1234',
      '123456',
      'qwerty',
      'admin',
    ];
    if (commonPatterns.any(lower.contains)) {
      score = min(score, 25);
    }
    if (password.length < 8) {
      score = min(score, 42);
    } else if (password.length < 10) {
      score = min(score, 62);
    }

    score = min(100, max(8, score));

    if (score >= 78) {
      return PasswordStrengthResult(
        score: score,
        label: 'Strong',
        tier: StrengthTier.strong,
        bars: 4,
        isShortOrPin: isShortOrPin,
      );
    }
    if (score >= 48) {
      return PasswordStrengthResult(
        score: score,
        label: 'Fair',
        tier: StrengthTier.fair,
        bars: 2,
        isShortOrPin: isShortOrPin,
      );
    }
    return PasswordStrengthResult(
      score: score,
      label: password.length < 8 ? 'Short' : 'Weak',
      tier: StrengthTier.weak,
      bars: 1,
      isShortOrPin: isShortOrPin,
    );
  }

  static String generateSecurePassword({
    int length = 16,
    bool uppercase = true,
    bool lowercase = true,
    bool numbers = true,
    bool symbols = true,
  }) {
    final int safeLength = length.clamp(4, 32);
    const String upperSet = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const String lowerSet = 'abcdefghijkmnpqrstuvwxyz';
    const String numberSet = '0123456789';
    const String symbolSet = '!@#\$%^&*()-_=+[]{};:,.?';

    final List<String> activePools = [];
    if (uppercase) activePools.add(upperSet);
    if (lowercase) activePools.add(lowerSet);
    if (numbers) activePools.add(numberSet);
    if (symbols) activePools.add(symbolSet);

    if (activePools.isEmpty) {
      activePools.add(numberSet);
    }

    final String combined = activePools.join();
    final List<String> chars = [];

    for (final pool in activePools) {
      if (chars.length < safeLength) {
        chars.add(pool[_secureRandom.nextInt(pool.length)]);
      }
    }

    while (chars.length < safeLength) {
      chars.add(combined[_secureRandom.nextInt(combined.length)]);
    }

    for (int i = chars.length - 1; i > 0; i--) {
      final int j = _secureRandom.nextInt(i + 1);
      final String tmp = chars[i];
      chars[i] = chars[j];
      chars[j] = tmp;
    }

    return chars.join();
  }

  static String generatePassphrase({
    int wordCount = 4,
    bool includeNumber = true,
  }) {
    final int safeWords = wordCount.clamp(3, 6);
    final List<String> chosen = [];
    for (int i = 0; i < safeWords; i++) {
      final String raw =
          _passphraseWords[_secureRandom.nextInt(_passphraseWords.length)];
      chosen.add(raw[0].toUpperCase() + raw.substring(1));
    }

    if (includeNumber) {
      final int num = 10 + _secureRandom.nextInt(90);
      return '${chosen.join('-')}-$num';
    }
    return chosen.join('-');
  }
}
