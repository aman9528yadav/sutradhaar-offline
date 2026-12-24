import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../security/state/security_controller.dart';
import 'services/notification_history_store.dart';

enum AlertMode {
  notification,
  alarm,
}

class AppNotificationHub {
  AppNotificationHub._();
  static final AppNotificationHub instance = AppNotificationHub._();

  static const String _prefsPermsRequested = 'sutradhaar_startup_perms_requested_v1';

  // Channel IDs
  static const String channelHabit = 'sutradhaar_habit_reminders';
  static const String channelCalendar = 'sutradhaar_calendar_events';
  static const String channelContinuousAlarm = 'sutradhaar_continuous_alarm';
  static const String channelWarranty = 'sutradhaar_warranty_alerts';
  static const String channelNotes = 'sutradhaar_notes_due';
  static const String channelFinance = 'sutradhaar_finance_alerts';
  static const String channelKhata = 'sutradhaar_khata_reminders';

  // Feature toggle keys
  static const String toggleHabit = 'notif_toggle_habit';
  static const String toggleCalendar = 'notif_toggle_calendar';
  static const String toggleWarranty = 'notif_toggle_warranty';
  static const String toggleNotes = 'notif_toggle_notes';
  static const String toggleFinance = 'notif_toggle_finance';
  static const String toggleKhata = 'notif_toggle_khata';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final StreamController<String> _payloadController = StreamController<String>.broadcast();
  bool _initialized = false;

  Stream<String> get onNotificationTap => _payloadController.stream;

  Future<String?> getInitialPayload() async {
    await init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      final String timeZoneName = DateTime.now().timeZoneName;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (_) {}
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null && payload.isNotEmpty) {
          _payloadController.add(payload);
        }
      },
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await _createChannels(androidPlugin);
    }

    _initialized = true;
  }

  Future<void> _createChannels(AndroidFlutterLocalNotificationsPlugin android) async {
    const channels = [
      AndroidNotificationChannel(
        channelHabit,
        'Habit Reminders',
        description: 'Daily exact-time habit reminders and streak nudges',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        channelCalendar,
        'Calendar & Panchang',
        description: 'Event reminders and morning Panchang/festival alerts',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        channelContinuousAlarm,
        'Continuous Alarms',
        description: 'Looping alarm sound for Calendar & Habit alarms until dismissed',
        importance: Importance.max,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      AndroidNotificationChannel(
        channelWarranty,
        'Warranty Alerts',
        description: 'Reminders 30, 7, and 1 day before warranty expiry',
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        channelNotes,
        'Notes Due Reminders',
        description: 'Reminders for notes with due dates',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        channelFinance,
        'ArthaFlow Finance Alerts',
        description: 'Upcoming bill due reminders and daily budget alerts',
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        channelKhata,
        'Apna Khata Reminders',
        description: 'Follow-up reminders for pending Udhaar settlements',
        importance: Importance.defaultImportance,
      ),
    ];

    for (final ch in channels) {
      await android.createNotificationChannel(ch);
    }
  }

  /// Initializes notification channels & exact-alarm capability on startup.
  /// Push notification permission itself is requested via OneSignal's verification dialog.
  Future<void> requestStartupPermissionsIfNeeded() async {
    await init();
    final android =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestExactAlarmsPermission();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsPermsRequested, true);
  }

  Future<bool> isToggleEnabled(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? true;
  }

  Future<void> setToggleEnabled(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  NotificationDetails _buildDetails({
    required String channelId,
    required String channelName,
    required AlertMode mode,
  }) {
    final isAlarm = mode == AlertMode.alarm;
    final effectiveChannelId = isAlarm ? channelContinuousAlarm : channelId;
    final effectiveChannelName = isAlarm ? 'Continuous Alarms' : channelName;
    final maskPreviews = SecurityController.instance.settings.maskNotifications;

    final androidDetails = AndroidNotificationDetails(
      effectiveChannelId,
      effectiveChannelName,
      importance: isAlarm ? Importance.max : Importance.high,
      priority: isAlarm ? Priority.max : Priority.high,
      visibility: maskPreviews
          ? NotificationVisibility.private
          : NotificationVisibility.public,
      audioAttributesUsage: isAlarm ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
      additionalFlags: isAlarm ? Int32List.fromList([4]) : null, // 4 = FLAG_INSISTENT (loops until dismissed)
      category: isAlarm ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
      fullScreenIntent: isAlarm,
      actions: isAlarm
          ? const <AndroidNotificationAction>[
              AndroidNotificationAction(
                'dismiss_alarm',
                'Stop / Dismiss',
                cancelNotification: true,
              ),
            ]
          : null,
    );

    return NotificationDetails(android: androidDetails);
  }

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    AlertMode mode = AlertMode.notification,
    String? payload,
  }) async {
    await init();
    final details = _buildDetails(
      channelId: channelId,
      channelName: channelName,
      mode: mode,
    );
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
    NotificationHistoryStore.instance.addNotification(
      title: title,
      body: body,
      channelName: channelName,
    );
  }

  Future<void> scheduleExact({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    required String channelName,
    AlertMode mode = AlertMode.notification,
    String? payload,
  }) async {
    await init();
    if (scheduledTime.isBefore(DateTime.now())) return;

    final diff = scheduledTime.difference(DateTime.now());
    if (diff.inSeconds <= 10) {
      await showNow(
        id: id,
        title: title,
        body: body,
        channelId: channelId,
        channelName: channelName,
        mode: mode,
        payload: payload,
      );
      return;
    }

    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    final details = _buildDetails(
      channelId: channelId,
      channelName: channelName,
      mode: mode,
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    }
  }

  Future<void> scheduleDailyExact({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    AlertMode mode = AlertMode.notification,
    String? payload,
  }) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final details = _buildDetails(
      channelId: channelId,
      channelName: channelName,
      mode: mode,
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    }
  }

  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }
}
