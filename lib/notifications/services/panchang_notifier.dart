import 'dart:async';
import '../../calendar/calendar_models.dart';
import '../app_notification_hub.dart';

class PanchangNotifier {
  static const int kDailyPanchangNotifId = 888100;

  /// Calculates today's Panchang details and schedules a daily 8:00 AM notification
  static Future<void> scheduleDailyPanchangNotification() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(
      AppNotificationHub.toggleCalendar,
    );
    if (!enabled) return;

    final today = DateTime.now();
    final panchang = computePanchang(today);

    final String tithiStr = panchang.tithi.isNotEmpty ? panchang.tithi : 'Panchang Tithi';

    final vratStr = panchang.isVrat && panchang.vratLabel.isNotEmpty
        ? ' • व्रत: ${panchang.vratLabel}'
        : '';

    final String title = 'आज का पंचांग • $tithiStr';
    final String body =
        'सूर्योदय: ${panchang.sunrise} | राहुकाल: ${panchang.rahuKaal}$vratStr';

    await AppNotificationHub.instance.scheduleDailyExact(
      id: kDailyPanchangNotifId,
      title: title,
      body: body,
      hour: 8,
      minute: 0,
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Calendar & Panchang',
      payload: 'panchang_daily_alert',
    );
  }
}
