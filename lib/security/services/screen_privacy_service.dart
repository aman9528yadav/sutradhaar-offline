import 'package:flutter/services.dart';

abstract class ScreenPrivacyService {
  Future<void> setSecureFlag(bool enabled);
}

class MethodChannelScreenPrivacyService implements ScreenPrivacyService {
  static const MethodChannel _channel =
      MethodChannel('sutradhaar/security_privacy');

  @override
  Future<void> setSecureFlag(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(
        'setScreenPrivacy',
        <String, Object>{'enabled': enabled},
      );
    } on MissingPluginException {
      // Ignored in tests and unsupported platforms.
    } on PlatformException {
      // Non-fatal if window flag update fails.
    }
  }
}

class NoOpScreenPrivacyService implements ScreenPrivacyService {
  bool? lastEnabled;

  @override
  Future<void> setSecureFlag(bool enabled) async {
    lastEnabled = enabled;
  }
}
