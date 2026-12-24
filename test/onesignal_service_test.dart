import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_calendar_panchang/core/services/onesignal_service.dart';

void main() {
  test('OneSignalService validates server-assigned vs local- placeholder IDs', () {
    final svc = OneSignalService.instance;
    expect(svc.isRegisteredSubscriptionId(null), isFalse);
    expect(svc.isRegisteredSubscriptionId(''), isFalse);
    expect(svc.isRegisteredSubscriptionId('local-abc-123'), isFalse);
    expect(svc.isRegisteredSubscriptionId('5a37aaed-sub-999'), isTrue);
  });

  test('OneSignalService uses the configured Sutradhaar App ID', () {
    expect(
      OneSignalService.defaultAppId,
      '5a37aaed-f510-4fae-a78e-449da2048249',
    );
  });
}
