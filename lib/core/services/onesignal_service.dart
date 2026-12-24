import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

/// Centralized OneSignal SDK wrapper.
/// All direct `OneSignal.*` SDK interactions are isolated in this class.
class OneSignalService {
  OneSignalService._internal();
  static final OneSignalService instance = OneSignalService._internal();
  factory OneSignalService() => instance;

  static const String defaultAppId = '5a37aaed-f510-4fae-a78e-449da2048249';

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  final Map<void Function(String?), OnPushSubscriptionChangeObserver>
      _idObservers = {};

  void initialize([String appId = defaultAppId]) {
    if (_isInitialized || kIsWeb) return;
    try {
      OneSignal.Debug.setLogLevel(
        kDebugMode ? OSLogLevel.verbose : OSLogLevel.warn,
      );
      OneSignal.initialize(appId);
      _isInitialized = true;
    } catch (e) {
      debugPrint('OneSignalService.initialize skipped: $e');
    }
  }

  void login(String externalId) {
    if (!_isInitialized || externalId.trim().isEmpty) return;
    try {
      OneSignal.login(externalId.trim());
    } catch (e) {
      debugPrint('OneSignalService.login error: $e');
    }
  }

  void logout() {
    if (!_isInitialized) return;
    try {
      OneSignal.logout();
    } catch (e) {
      debugPrint('OneSignalService.logout error: $e');
    }
  }

  void setEmail(String email) {
    if (!_isInitialized || email.trim().isEmpty) return;
    try {
      OneSignal.User.addEmail(email.trim());
    } catch (e) {
      debugPrint('OneSignalService.setEmail error: $e');
    }
  }

  void setSmsNumber(String number) {
    if (!_isInitialized || number.trim().isEmpty) return;
    try {
      OneSignal.User.addSms(number.trim());
    } catch (e) {
      debugPrint('OneSignalService.setSmsNumber error: $e');
    }
  }

  void setTag(String key, String value) {
    if (!_isInitialized || key.trim().isEmpty) return;
    try {
      OneSignal.User.addTagWithKey(key.trim(), value);
    } catch (e) {
      debugPrint('OneSignalService.setTag error: $e');
    }
  }

  void setTags(Map<String, String> tags) {
    if (!_isInitialized || tags.isEmpty) return;
    try {
      OneSignal.User.addTags(tags);
    } catch (e) {
      debugPrint('OneSignalService.setTags error: $e');
    }
  }

  void setLogLevel(OSLogLevel level) {
    if (kIsWeb) return;
    try {
      OneSignal.Debug.setLogLevel(level);
    } catch (e) {
      debugPrint('OneSignalService.setLogLevel error: $e');
    }
  }

  Future<bool> requestPermission() async {
    if (!_isInitialized) return false;
    try {
      return await OneSignal.Notifications.requestPermission(true);
    } catch (e) {
      debugPrint('OneSignalService.requestPermission error: $e');
      return false;
    }
  }

  void setNotificationClickListener(
    void Function(OSNotificationClickEvent) handler,
  ) {
    if (!_isInitialized) return;
    try {
      OneSignal.Notifications.addClickListener(handler);
    } catch (e) {
      debugPrint('OneSignalService.setNotificationClickListener error: $e');
    }
  }

  void setNotificationTapDataListener(
    void Function(Map<String, dynamic> additionalData) handler,
  ) {
    setNotificationClickListener((event) {
      final raw = event.notification.additionalData;
      final data = raw != null
          ? Map<String, dynamic>.from(raw)
          : const <String, dynamic>{};
      handler(data);
    });
  }

  void setNotificationForegroundListener(
    void Function(OSNotificationWillDisplayEvent) handler,
  ) {
    if (!_isInitialized) return;
    try {
      OneSignal.Notifications.addForegroundWillDisplayListener(handler);
    } catch (e) {
      debugPrint('OneSignalService.setNotificationForegroundListener error: $e');
    }
  }

  String? get currentPushSubscriptionId {
    if (!_isInitialized) return null;
    try {
      return OneSignal.User.pushSubscription.id;
    } catch (_) {
      return null;
    }
  }

  bool isRegisteredSubscriptionId(String? id) {
    return id != null && id.isNotEmpty && !id.startsWith('local-');
  }

  void addPushSubscriptionIdObserver(void Function(String? id) listener) {
    if (!_isInitialized) return;
    try {
      void sdkObserver(OSPushSubscriptionChangedState state) {
        listener(state.current.id);
      }

      _idObservers[listener] = sdkObserver;
      OneSignal.User.pushSubscription.addObserver(sdkObserver);
    } catch (e) {
      debugPrint('OneSignalService.addPushSubscriptionIdObserver error: $e');
    }
  }

  void removePushSubscriptionIdObserver(void Function(String? id) listener) {
    final sdkObserver = _idObservers.remove(listener);
    if (!_isInitialized || sdkObserver == null) return;
    try {
      OneSignal.User.pushSubscription.removeObserver(sdkObserver);
    } catch (e) {
      debugPrint(
        'OneSignalService.removePushSubscriptionIdObserver error: $e',
      );
    }
  }
}
