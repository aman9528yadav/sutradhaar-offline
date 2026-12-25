import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notifications/app_notification_hub.dart';
import '../core/events/sutradhaar_event_bus.dart';
import 'calendar_theme.dart';
import 'calendar_models.dart';

// ============================================================================
// 6. Complete State & Business Logic Controller (ChangeNotifier + Persistence)
// ============================================================================
class CalendarController extends ChangeNotifier {
  static const String _storageKey = 'mobile_calendar_state_v2';

  final DateTime today = DateTime.now();
  late final String todayKey = toDateKey(today);

  bool darkMode = false;
  String themeId = 'emerald';
  String cityId = 'delhi';
  String customLat = '28.6139';
  String customLng = '77.2090';

  String viewMode = 'day'; // 'day' | 'month'
  String activeTab = 'day'; // 'day' | 'month' | 'timeline' | 'panchang' | 'search'
  late String selectedDateKey = todayKey;
  late DateTime monthCursor = DateTime(today.year, today.month, 1, 12, 0, 0);

  List<CalendarEvent> events = [];
  String selectedCategory = 'All';
  String searchQuery = '';

  bool panchangExpanded = false;
  bool showPanchang = true;
  bool bilingualPanchang = false;
  bool hideCompleted = false;
  String defaultCategory = 'Work';
  bool monthPickerOpen = false;

  int scrollToSelectedToken = 0;
  StreamSubscription? _warrantySub;
  StreamSubscription? _habitSub;

  CalendarController() {
    events = generateIndianFestivals2020To2050();
    _loadSavedState();
    _setupEventBusSubscriptions();
  }

  void _setupEventBusSubscriptions() {
    _warrantySub?.cancel();
    _warrantySub = SutradhaarEventBus.instance.on<WarrantyAddedEvent>().listen((evt) {
      final dateKey = "${evt.expiryDate.year}-${evt.expiryDate.month.toString().padLeft(2, '0')}-${evt.expiryDate.day.toString().padLeft(2, '0')}";
      final newEvt = CalendarEvent(
        id: 'evt-warranty-${evt.itemId}',
        title: 'Warranty Expiry: ${evt.title}',
        date: dateKey,
        startTime: '09:00',
        endTime: '10:00',
        category: 'Reminder',
        colorId: 'red',
        recurrence: 'none',
        repeatWeekdays: const [],
        reminder: '1d',
        location: evt.brand ?? 'Warranty Vault',
        notes: 'Auto-added from Warranty Vault for ${evt.title}',
        completed: false,
      );
      events = [...events, newEvt];
      _persistState();
      rescheduleUpcomingEvents();
      notifyListeners();
    });

    _habitSub?.cancel();
    _habitSub = SutradhaarEventBus.instance.on<HabitCompletedEvent>().listen((evt) {
      final dateKey = "${evt.date.year}-${evt.date.month.toString().padLeft(2, '0')}-${evt.date.day.toString().padLeft(2, '0')}";
      final newEvt = CalendarEvent(
        id: 'evt-habit-${evt.habitId}-${evt.date.millisecondsSinceEpoch}',
        title: 'Habit Done: ${evt.habitTitle}',
        date: dateKey,
        startTime: '20:00',
        endTime: '20:30',
        category: 'Personal',
        colorId: 'green',
        recurrence: 'none',
        repeatWeekdays: const [],
        reminder: 'none',
        location: 'Habits Hub',
        notes: 'Auto-recorded daily habit progress.',
        completed: true,
      );
      events = [...events, newEvt];
      _persistState();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _warrantySub?.cancel();
    _habitSub?.cancel();
    super.dispose();
  }

  AppThemeConfig get activeTheme => getAppTheme(themeId);
  String get activeThemeKey =>
      darkMode ? activeTheme.darkKey : activeTheme.lightKey;
  DateTime get selectedDateObj => parseDateKey(selectedDateKey);

  PanchangData get panchang => computePanchang(
        selectedDateObj,
        cityId: cityId,
        customLat: customLat,
        customLng: customLng,
      );

  CalendarEvent? get nextFestival {
    final upcoming = events
        .where((e) => e.category == 'Festival' && e.date.compareTo(selectedDateKey) >= 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  List<CalendarEvent> get categoryAndSearchFiltered {
    final q = searchQuery.trim().toLowerCase();
    return events.where((evt) {
      if (selectedCategory != 'All' && evt.category != selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return evt.title.toLowerCase().contains(q) ||
          evt.location.toLowerCase().contains(q) ||
          evt.notes.toLowerCase().contains(q) ||
          evt.category.toLowerCase().contains(q);
    }).toList();
  }

  Map<String, List<CalendarEvent>> get eventsByDate {
    final Map<String, List<CalendarEvent>> map = {};
    for (final evt in categoryAndSearchFiltered) {
      map.putIfAbsent(evt.date, () => []).add(evt);
    }
    return map;
  }

  List<CalendarEvent> get selectedDayEvents {
    final list = (eventsByDate[selectedDateKey] ?? [])
        .where((evt) => !hideCompleted || !evt.completed)
        .toList()
      ..sort((a, b) => timeToMinutes(a.startTime).compareTo(timeToMinutes(b.startTime)));
    return list;
  }

  List<CalendarEvent> get dayFestivals {
    return (eventsByDate[selectedDateKey] ?? [])
        .where((evt) => evt.category == 'Festival')
        .toList();
  }

  String get headerTitle {
    if (activeTab == 'search') return 'Search Calendar';
    if (activeTab == 'timeline') return 'Day Timeline';
    if (activeTab == 'panchang') {
      return 'भारतीय पंचांग ${AppSymbols.midDot} Panchang';
    }
    final target = viewMode == 'month' ? monthCursor : selectedDateObj;
    return DateFormat('MMMM yyyy').format(target);
  }

  String get selectedDateHeading {
    final label = DateFormat('EEEE, MMM d').format(selectedDateObj);
    if (selectedDateKey == todayKey) {
      return 'Today ${AppSymbols.midDot} $label';
    }
    final tomorrowKey = toDateKey(addDaysSafe(today, 1));
    if (selectedDateKey == tomorrowKey) {
      return 'Tomorrow ${AppSymbols.midDot} $label';
    }
    return label;
  }

  Future<void> reloadFromStorage() => _loadSavedState();

  Future<void> _loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final globalRaw = prefs.getString('sutradhaar_settings_v1');
          if (globalRaw != null && globalRaw.isNotEmpty) {
            final g = jsonDecode(globalRaw);
            if (g is Map && g['colorMode'] != null) {
              darkMode = g['colorMode'] == 'dark';
            }
          } else if (decoded['darkMode'] is bool) {
            darkMode = decoded['darkMode'] as bool;
          }
          final key = decoded['themeKey']?.toString();
          if (key != null) {
            for (final t in kAppThemes.values) {
              if (t.lightKey == key || t.darkKey == key) {
                themeId = t.id;
                break;
              }
            }
          } else if (decoded['themeId'] != null &&
              kAppThemes.containsKey(decoded['themeId'])) {
            themeId = decoded['themeId'].toString();
          }

          if (decoded['cityId'] != null &&
              kCities.any((c) => c.id == decoded['cityId'])) {
            cityId = decoded['cityId'].toString();
          }
          if (decoded['customCoords'] is Map) {
            final cc = decoded['customCoords'] as Map;
            customLat = cc['lat']?.toString() ?? '28.6139';
            customLng = cc['lng']?.toString() ?? '77.2090';
          }
          if (decoded['showPanchang'] is bool) {
            showPanchang = decoded['showPanchang'] as bool;
          }
          if (decoded['bilingualPanchang'] is bool) {
            bilingualPanchang = decoded['bilingualPanchang'] as bool;
          }
          if (decoded['hideCompleted'] is bool) {
            hideCompleted = decoded['hideCompleted'] as bool;
          }
          if (decoded['defaultCategory'] != null &&
              kCategories.containsKey(decoded['defaultCategory'])) {
            defaultCategory = decoded['defaultCategory'].toString();
          }
          if (decoded['customEvents'] is List) {
            final custom = (decoded['customEvents'] as List)
                .whereType<Map>()
                .map((m) => CalendarEvent.fromJson(Map<String, dynamic>.from(m)))
                .where((evt) => !evt.id.startsWith('fest-'))
                .toList();
            events = [...generateIndianFestivals2020To2050(), ...custom];
          }
          notifyListeners();
        }
      }
    } catch (_) {
      // Ignore storage read errors
    } finally {
      unawaited(rescheduleUpcomingEvents());
    }
  }

  Future<void> _persistState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customEvents = events
          .where((evt) => !evt.id.startsWith('fest-'))
          .map((e) => e.toJson())
          .toList();
      await prefs.setString(
        _storageKey,
        jsonEncode({
          'darkMode': darkMode,
          'themeId': themeId,
          'themeKey': activeThemeKey,
          'cityId': cityId,
          'customCoords': {'lat': customLat, 'lng': customLng},
          'showPanchang': showPanchang,
          'bilingualPanchang': bilingualPanchang,
          'hideCompleted': hideCompleted,
          'defaultCategory': defaultCategory,
          'customEvents': customEvents,
        }),
      );
    } catch (_) {
      // Ignore storage write errors
    }
  }

  void setDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
    _persistState();
  }

  void setThemeId(String value) {
    if (!kAppThemes.containsKey(value)) return;
    themeId = value;
    notifyListeners();
    _persistState();
  }

  void setCityId(String value) {
    if (!kCities.any((c) => c.id == value)) return;
    cityId = value;
    notifyListeners();
    _persistState();
  }

  void setCustomCoords({String? lat, String? lng}) {
    if (lat != null) customLat = lat;
    if (lng != null) customLng = lng;
    notifyListeners();
    _persistState();
  }

  void setShowPanchang(bool value) {
    showPanchang = value;
    notifyListeners();
    _persistState();
  }

  void setBilingualPanchang(bool value) {
    bilingualPanchang = value;
    notifyListeners();
    _persistState();
  }

  void toggleBilingualPanchang() {
    setBilingualPanchang(!bilingualPanchang);
  }

  void togglePanchangExpanded() {
    panchangExpanded = !panchangExpanded;
    notifyListeners();
  }

  void setHideCompleted(bool value) {
    hideCompleted = value;
    notifyListeners();
    _persistState();
  }

  void setDefaultCategory(String value) {
    if (!kCategories.containsKey(value)) return;
    defaultCategory = value;
    notifyListeners();
    _persistState();
  }

  void setSelectedCategory(String value) {
    selectedCategory = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    if (value.trim().isNotEmpty && activeTab != 'search') {
      activeTab = 'search';
    }
    notifyListeners();
  }

  void setViewAndTab(String mode, String tab) {
    viewMode = mode;
    activeTab = tab;
    notifyListeners();
  }

  void setActiveTabOnly(String tab) {
    activeTab = tab;
    notifyListeners();
  }

  void toggleMonthPicker() {
    monthPickerOpen = !monthPickerOpen;
    notifyListeners();
  }

  void closeMonthPicker() {
    if (!monthPickerOpen) return;
    monthPickerOpen = false;
    notifyListeners();
  }

  void selectDate(String key, {bool shouldCenter = false}) {
    selectedDateKey = key;
    final d = parseDateKey(key);
    monthCursor = DateTime(d.year, d.month, 1, 12, 0, 0);
    if (shouldCenter) {
      scrollToSelectedToken++;
    }
    notifyListeners();
  }

  void jumpToYearMonth(int targetYear, int targetMonth) {
    final clampedYear = targetYear.clamp(2020, 2050);
    final clampedMonth = targetMonth.clamp(1, 12);
    monthCursor = DateTime(clampedYear, clampedMonth, 1, 12, 0, 0);
    final maxDay = DateTime(clampedYear, clampedMonth + 1, 0).day;
    final dayToPick = math.min(selectedDateObj.day, maxDay);
    selectedDateKey =
        toDateKey(DateTime(clampedYear, clampedMonth, dayToPick, 12, 0, 0));
    scrollToSelectedToken++;
    notifyListeners();
  }

  void stepMonth(int delta) {
    final totalMonths =
        (monthCursor.year * 12 + (monthCursor.month - 1)) + delta;
    final nextYear = (totalMonths ~/ 12).clamp(2020, 2050);
    final nextMonth = (totalMonths % 12) + 1;
    jumpToYearMonth(nextYear, nextMonth);
  }

  void jumpToToday() {
    selectedDateKey = todayKey;
    monthCursor = DateTime(today.year, today.month, 1, 12, 0, 0);
    viewMode = 'day';
    activeTab = 'day';
    scrollToSelectedToken++;
    notifyListeners();
  }

  void handleBackButton() {
    if (activeTab == 'search' ||
        activeTab == 'timeline' ||
        activeTab == 'panchang') {
      searchQuery = '';
      activeTab = viewMode == 'month' ? 'month' : 'day';
      notifyListeners();
      return;
    }
    if (viewMode == 'month') {
      viewMode = 'day';
      activeTab = 'day';
      notifyListeners();
      return;
    }
    if (selectedDateKey != todayKey) {
      jumpToToday();
    }
  }

  void saveEvent({
    String? editingId,
    required String title,
    required String date,
    required String startTime,
    required String endTime,
    required String category,
    required String colorId,
    required String recurrence,
    required List<int> repeatWeekdays,
    required String reminder,
    required String location,
    required String notes,
  }) {
    final baseDate = parseDateKey(date);
    final resolvedWeekdays = (recurrence == 'weekly')
        ? (repeatWeekdays.isNotEmpty
            ? repeatWeekdays
            : [jsWeekday(baseDate)])
        : repeatWeekdays;

    if (editingId != null) {
      events = events.map((item) {
        if (item.id != editingId) return item;
        return item.copyWith(
          title: title,
          date: date,
          startTime: startTime,
          endTime: endTime,
          category: category,
          colorId: colorId,
          recurrence: recurrence,
          repeatWeekdays: resolvedWeekdays,
          reminder: reminder,
          location: location,
          notes: notes,
        );
      }).toList();
    } else {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final List<CalendarEvent> instances = [
        CalendarEvent(
          id: 'evt-$stamp',
          title: title,
          date: date,
          startTime: startTime,
          endTime: endTime,
          category: category,
          colorId: colorId,
          recurrence: recurrence,
          repeatWeekdays: resolvedWeekdays,
          reminder: reminder,
          location: location,
          notes: notes,
          completed: false,
        ),
      ];

      if (recurrence != 'none') {
        final activeWeekdays = repeatWeekdays.isNotEmpty
            ? repeatWeekdays
            : [jsWeekday(baseDate)];
        final seenDates = <String>{date};

        if (recurrence == 'weekly') {
          for (int dayOffset = 1; dayOffset <= 28; dayOffset++) {
            final candidate = addDaysSafe(baseDate, dayOffset);
            if (candidate.year > 2050) break;
            final nextKey = toDateKey(candidate);
            if (activeWeekdays.contains(jsWeekday(candidate)) &&
                !seenDates.contains(nextKey)) {
              seenDates.add(nextKey);
              instances.add(
                CalendarEvent(
                  id: 'evt-$stamp-wk-$dayOffset',
                  title: title,
                  date: nextKey,
                  startTime: startTime,
                  endTime: endTime,
                  category: category,
                  colorId: colorId,
                  recurrence: recurrence,
                  repeatWeekdays: resolvedWeekdays,
                  reminder: reminder,
                  location: location,
                  notes: notes,
                  completed: false,
                ),
              );
            }
          }
        } else {
          final count = recurrence == 'daily' ? 7 : 4;
          for (int step = 1; step <= count; step++) {
            DateTime nextD = baseDate;
            if (recurrence == 'daily') {
              nextD = addDaysSafe(baseDate, step);
            } else if (recurrence == 'weekdays') {
              int offset = step;
              DateTime cursor = baseDate;
              while (offset > 0) {
                cursor = addDaysSafe(cursor, 1);
                final dow = jsWeekday(cursor);
                if (dow != 0 && dow != 6) {
                  offset -= 1;
                }
              }
              nextD = cursor;
            } else if (recurrence == 'monthly') {
              nextD = DateTime(
                baseDate.year,
                baseDate.month + step,
                baseDate.day,
                12,
                0,
                0,
              );
            } else if (recurrence == 'yearly') {
              nextD = DateTime(
                math.min(2050, baseDate.year + step),
                baseDate.month,
                baseDate.day,
                12,
                0,
                0,
              );
            }
            final nextKey = toDateKey(nextD);
            if (nextD.year <= 2050 && !seenDates.contains(nextKey)) {
              seenDates.add(nextKey);
              instances.add(
                CalendarEvent(
                  id: 'evt-$stamp-$step',
                  title: title,
                  date: nextKey,
                  startTime: startTime,
                  endTime: endTime,
                  category: category,
                  colorId: colorId,
                  recurrence: recurrence,
                  repeatWeekdays: resolvedWeekdays,
                  reminder: reminder,
                  location: location,
                  notes: notes,
                  completed: false,
                ),
              );
            }
          }
        }
      }

      events = [...events, ...instances];
    }

    if (selectedCategory != 'All' && selectedCategory != category) {
      selectedCategory = 'All';
    }
    selectDate(date, shouldCenter: true);
    _persistState();
    rescheduleUpcomingEvents();
  }

  int _notifIdForEvent(String id) => 100000 + (id.hashCode.abs() % 300000);

  int _reminderOffsetMinutes(String reminder) {
    switch (reminder) {
      case '0m':
      case 'at_time':
        return 0;
      case '1m':
        return 1;
      case '5m':
        return 5;
      case '10m':
        return 10;
      case '15m':
        return 15;
      case '30m':
        return 30;
      case '1h':
      case '60m':
        return 60;
      case '1d':
        return 1440;
      default:
        return -1; // 'none'
    }
  }

  Future<void> rescheduleUpcomingEvents() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleCalendar);
    if (!enabled) return;
    final now = DateTime.now();

    final List<_UpcomingScheduleItem> upcoming = [];

    for (final evt in events) {
      final nid = _notifIdForEvent(evt.id);
      final offsetMin = _reminderOffsetMinutes(evt.reminder);
      if (evt.completed || offsetMin < 0) {
        await AppNotificationHub.instance.cancel(nid);
        continue;
      }
      final dateParts = evt.date.split('-');
      final timeParts = evt.startTime.split(':');
      if (dateParts.length != 3 || timeParts.length < 2) continue;
      final y = int.tryParse(dateParts[0]);
      final m = int.tryParse(dateParts[1]);
      final d = int.tryParse(dateParts[2]);
      final hh = int.tryParse(timeParts[0]);
      final mm = int.tryParse(timeParts[1]);
      if (y == null || m == null || d == null || hh == null || mm == null) continue;
      final startDt = DateTime(y, m, d, hh, mm);
      final triggerDt = startDt.subtract(Duration(minutes: offsetMin));
      if (triggerDt.isAfter(now)) {
        upcoming.add(_UpcomingScheduleItem(
          event: evt,
          triggerDt: triggerDt,
          offsetMin: offsetMin,
          nid: nid,
        ));
      }
    }

    upcoming.sort((a, b) => a.triggerDt.compareTo(b.triggerDt));

    final toSchedule = upcoming.take(150);

    for (final item in toSchedule) {
      final evt = item.event;
      final isFestival = evt.category == 'Festival';
      String bodyText;
      if (isFestival) {
        if (item.offsetMin == 0) {
          bodyText = evt.notes.isNotEmpty ? 'Today is ${evt.title}! (${evt.notes})' : 'Today is ${evt.title}!';
        } else {
          bodyText = 'Festival starts in ${item.offsetMin} min (${evt.startTime})';
        }
      } else {
        if (item.offsetMin == 0) {
          bodyText = 'Starting now (${evt.startTime})';
        } else {
          bodyText = 'Starts in ${item.offsetMin} min (${evt.startTime})';
        }
      }

      await AppNotificationHub.instance.scheduleExact(
        id: item.nid,
        title: evt.title,
        body: bodyText,
        scheduledTime: item.triggerDt,
        channelId: AppNotificationHub.channelCalendar,
        channelName: 'Calendar & Panchang',
        mode: evt.alertMode == 'alarm' ? AlertMode.alarm : AlertMode.notification,
        payload: 'calendar:${evt.id}',
      );
    }
  }

  void deleteEvent(String id) {
    events = events.where((item) => item.id != id).toList();
    AppNotificationHub.instance.cancel(_notifIdForEvent(id));
    notifyListeners();
    _persistState();
    rescheduleUpcomingEvents();
  }

  void duplicateEvent(CalendarEvent evt) {
    final copy = evt.copyWith(
      id: 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: '${evt.title} (Copy)',
      completed: false,
    );
    events = [...events, copy];
    notifyListeners();
    _persistState();
    rescheduleUpcomingEvents();
  }

  void toggleComplete(String id) {
    events = events
        .map((item) =>
            item.id == id ? item.copyWith(completed: !item.completed) : item)
        .toList();
    notifyListeners();
    _persistState();
    rescheduleUpcomingEvents();
  }

  void resetPreferences() {
    darkMode = false;
    themeId = 'emerald';
    cityId = 'delhi';
    customLat = '28.6139';
    customLng = '77.2090';
    showPanchang = true;
    bilingualPanchang = false;
    panchangExpanded = false;
    hideCompleted = false;
    defaultCategory = 'Work';
    selectedCategory = 'All';
    searchQuery = '';
    notifyListeners();
    _persistState();
  }
}

class _UpcomingScheduleItem {
  final CalendarEvent event;
  final DateTime triggerDt;
  final int offsetMin;
  final int nid;

  _UpcomingScheduleItem({
    required this.event,
    required this.triggerDt,
    required this.offsetMin,
    required this.nid,
  });
}
