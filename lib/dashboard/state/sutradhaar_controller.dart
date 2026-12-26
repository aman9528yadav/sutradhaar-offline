import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../calendar_core.dart' as core;
import '../../core/remote/sutradhaar_remote_control.dart';
import '../../core/theme/theme_controller.dart';
import '../../history/state/history_controller.dart' hide ToastMessage;
import '../../settings/models/settings_models.dart';
import '../models/dashboard_models.dart';

enum ToolsSortMode { category, alphabetical, mostUsed }

class SutradhaarController extends ChangeNotifier with WidgetsBindingObserver {
  final void Function(String toolId, SutradhaarToolItem tool)? onLaunchTool;
  final void Function(String dateIso, String title, String time, String category)? onAddCalendarEvent;

  SutradhaarController({this.onLaunchTool, this.onAddCalendarEvent}) {
    WidgetsBinding.instance.addObserver(this);
    _clockTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      refreshClock();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _clockTimer?.cancel();
      _clockTimer = null;
    } else if (state == AppLifecycleState.resumed) {
      _clockTimer?.cancel();
      _clockTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        refreshClock();
      });
      refreshClock();
    }
  }

  void refreshClock() {
    final now = DateTime.now();
    final prevDay =
        '${_nowTime.year}-${_nowTime.month.toString().padLeft(2, '0')}-${_nowTime.day.toString().padLeft(2, '0')}';
    final nextDay =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final minuteChanged =
        _nowTime.minute != now.minute || _nowTime.hour != now.hour || prevDay != nextDay;
    _nowTime = now;
    if (prevDay != nextDay) {
      if (_lastSyncedCalendar != null) {
        syncFromCalendar(_lastSyncedCalendar!);
      } else {
        timelineDays = SutradhaarTimelineBuilder.buildTimeline();
        _selectedDateIso = nextDay;
      }
    }
    if (minuteChanged) {
      notifyListeners();
    }
  }

  Timer? _clockTimer;
  Timer? _toastTimer;
  Timer? _upiResetTimer;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _toastTimer?.cancel();
    _upiResetTimer?.cancel();
    super.dispose();
  }

  bool _isDark = ThemeController.instance.isDark;
  bool get isDark => _isDark;
  SutradhaarTokens get tokens => SutradhaarTokens(_isDark);

  int _navIndex = 0;
  int get navIndex => _navIndex;

  SettingsCategoryId? _targetSettingsCategory;
  SettingsCategoryId? get targetSettingsCategory => _targetSettingsCategory;

  SutradhaarToolItem? _activeTool;
  SutradhaarToolItem? get activeTool => _activeTool;

  ToolCategory _toolCategory = ToolCategory.all;
  ToolCategory get toolCategory => _toolCategory;

  String _toolQuery = '';
  String get toolQuery => _toolQuery;

  String _commandInput = '';
  String get commandInput => _commandInput;

  String _selectedDateIso = SutradhaarTimelineBuilder.todayIso;
  String get selectedDateIso => _selectedDateIso;

  String? _todayScrollDirection;
  String? get todayScrollDirection => _todayScrollDirection;

  bool _upiCopied = false;
  bool get upiCopied => _upiCopied;

  ToastMessage? _toast;
  ToastMessage? get toast => _toast;
  int _toastNonce = 0;

  int _calcLaunchCount = 0;
  int get calcLaunchCount => _calcLaunchCount;

  ToolsSortMode _toolsSortMode = ToolsSortMode.category;
  ToolsSortMode get toolsSortMode => _toolsSortMode;

  Map<String, int> _toolUsageCounts = {};
  Map<String, int> get toolUsageCounts => Map.unmodifiable(_toolUsageCounts);

  // Live synced tool summaries
  double _budgetBalance = 0;
  double get budgetBalance => _budgetBalance;
  double _budgetSpent = 0;
  double get budgetSpent => _budgetSpent;
  double _khataGet = 0;
  double get khataGet => _khataGet;
  double _khataGive = 0;
  double get khataGive => _khataGive;
  int _habitStreak = 0;
  int get habitStreak => _habitStreak;
  int _realDoneCount = 0;
  String _warrantyAlertTitle = 'All warranties safe';
  String get warrantyAlertTitle => _warrantyAlertTitle;
  int _warrantyAlertCount = 0;
  int get warrantyAlertCount => _warrantyAlertCount;
  List<QuickNoteItem> _liveNotes = const [];
  String _userUpiId = '';
  String get userUpiId => _userUpiId;
  String _savedWifiSsid = '';
  String get savedWifiSsid => _savedWifiSsid;
  String _nextEmiSubtitle = 'EMI Calculator';
  String get nextEmiSubtitle => _nextEmiSubtitle;
  String _splitBillSubtitle = 'Split Expenses';
  String get splitBillSubtitle => _splitBillSubtitle;
  String _mandiRateSubtitle = 'Check live rates';
  String get mandiRateSubtitle => _mandiRateSubtitle;
  String _membershipBadgeLabel = '⚡ STARTER FREE';
  String get membershipBadgeLabel => _membershipBadgeLabel;

  String get todayFocusAlertSubtitle {
    final fest = activeTimelineDay.festival;
    if (fest != null && fest.name.trim().isNotEmpty) {
      return '+ ${fest.name}';
    }
    return activeTimelineDay.panchang.tithi;
  }

  Future<void> syncFromStorage({int calendarDoneCount = 0}) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Keep dashboard theme synced with persisted global theme.
      bool resolvedDark = ThemeController.instance.isDark;
      final settingsRaw = prefs.getString('sutradhaar_settings_v1');
      if (settingsRaw != null && settingsRaw.isNotEmpty) {
        try {
          final decodedSettings = jsonDecode(settingsRaw);
          if (decodedSettings is Map && decodedSettings['colorMode'] != null) {
            resolvedDark = decodedSettings['colorMode'].toString() == 'dark';
          }
        } catch (_) {}
      }
      if (_isDark != resolvedDark) {
        _isDark = resolvedDark;
      }
      if (ThemeController.instance.isDark != resolvedDark) {
        unawaited(ThemeController.instance.setDarkMode(resolvedDark));
      }

      final savedPinned = prefs.getStringList('sutradhaar_pinned_quick_apps_v1');
      if (savedPinned != null && savedPinned.isNotEmpty) {
        _pinnedIds = savedPinned;
      }
      final savedSort = prefs.getString('sutradhaar_tools_sort_filter_v1');
      if (savedSort != null) {
        _toolsSortMode = ToolsSortMode.values.firstWhere(
          (e) => e.name == savedSort,
          orElse: () => ToolsSortMode.category,
        );
      }
      final rawCounts = prefs.getString('sutradhaar_tool_usage_counts_v1');
      if (rawCounts != null && rawCounts.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawCounts);
          if (decoded is Map) {
            _toolUsageCounts = Map<String, int>.from(
              decoded.map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
            );
          }
        } catch (_) {}
      }
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final lastOpen = prefs.getString('sutradhaar_last_open_date');
      int streak = prefs.getInt('sutradhaar_app_streak_count') ?? 1;
      if (lastOpen != todayStr) {
        if (lastOpen != null) {
          final lastDt = DateTime.tryParse(lastOpen);
          final todayDt = DateTime(now.year, now.month, now.day);
          if (lastDt != null && todayDt.difference(lastDt).inDays == 1) {
            streak += 1;
          } else {
            streak = 1;
          }
        }
        await prefs.setString('sutradhaar_last_open_date', todayStr);
        await prefs.setInt('sutradhaar_app_streak_count', streak);
      }
      _habitStreak = streak;

      final hc = HistoryController();
      await hc.loadRealHistory();
      _calcLaunchCount = hc.allItems.length;

      double bBal = 0;
      double bSpent = 0;
      String nextEmi = 'EMI Calculator';
      String splitSub = 'Split Expenses';
      final arthaRaw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (arthaRaw != null && arthaRaw.isNotEmpty) {
        final decoded = jsonDecode(arthaRaw);
        if (decoded is Map) {
          for (final a in (decoded['accounts'] as List? ?? const [])) {
            if (a is Map && a['balance'] is num) {
              bBal += (a['balance'] as num).toDouble();
            }
          }
          for (final tx in (decoded['transactions'] as List? ?? const [])) {
            if (tx is Map && tx['type'] == 'expense' && tx['amount'] is num) {
              bSpent += (tx['amount'] as num).toDouble();
            }
          }
          final loans = decoded['loans'] as List? ?? const [];
          if (loans.isNotEmpty && loans.first is Map) {
            final firstLoan = loans.first as Map;
            final emiDue = (firstLoan['nextDue'] ?? firstLoan['dueDate'] ?? '').toString().trim();
            if (emiDue.isNotEmpty) {
              nextEmi = 'Next • $emiDue';
            } else {
              nextEmi = '${loans.length} active loan${loans.length == 1 ? '' : 's'}';
            }
          }
          final splitGroups = decoded['splitGroups'] as List? ?? const [];
          if (splitGroups.isNotEmpty) {
            int unsettledGroups = 0;
            for (final g in splitGroups) {
              if (g is Map) {
                final expenses = g['expenses'] as List? ?? const [];
                if (expenses.isNotEmpty) {
                  unsettledGroups++;
                }
              }
            }
            splitSub = unsettledGroups > 0
                ? '$unsettledGroups active group${unsettledGroups == 1 ? '' : 's'}'
                : '${splitGroups.length} group${splitGroups.length == 1 ? '' : 's'}';
          }
        }
      }
      _budgetBalance = bBal;
      _budgetSpent = bSpent;
      _nextEmiSubtitle = nextEmi;
      _splitBillSubtitle = splitSub;

      double kGet = 0;
      double kGive = 0;
      String foundUpi = '';
      String? khataRaw;
      if (Hive.isBoxOpen('apna_khata_box')) {
        khataRaw = Hive.box('apna_khata_box').get('apna_khata_pro_state_v2') as String?;
      }
      khataRaw ??= prefs.getString('apna_khata_pro_state_v2');
      if (khataRaw != null && khataRaw.isNotEmpty) {
        final decoded = jsonDecode(khataRaw);
        if (decoded is Map) {
          final profile = decoded['profile'];
          if (profile is Map) {
            foundUpi = (profile['upiId'] ?? '').toString().trim();
          }
          final entries = decoded['entries'] as List? ?? const [];
          if (entries.isNotEmpty) {
            final Map<String, double> partyNet = {};
            for (final e in entries) {
              if (e is Map && e['amount'] is num) {
                final pid = (e['partyId'] ?? '').toString();
                final amt = (e['amount'] as num).toDouble();
                final isGave = e['type'] == 'gave';
                partyNet[pid] = (partyNet[pid] ?? 0) + (isGave ? amt : -amt);
              }
            }
            for (final net in partyNet.values) {
              if (net > 0) {
                kGet += net;
              } else if (net < 0) {
                kGive += net.abs();
              }
            }
          } else {
            for (final p in (decoded['parties'] as List? ?? const [])) {
              if (p is Map && p['balance'] is num) {
                final bal = (p['balance'] as num).toDouble();
                if (bal > 0) {
                  kGet += bal;
                } else if (bal < 0) {
                  kGive += bal.abs();
                }
              }
            }
          }
        }
      }
      _khataGet = kGet;
      _khataGive = kGive;

      String foundWifi = '';
      final qrRaw = prefs.getString('qr_suite_history_v1');
      if (qrRaw != null && qrRaw.isNotEmpty) {
        final decoded = jsonDecode(qrRaw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final cat = (item['category'] ?? '').toString();
              final payload = (item['payload'] ?? '').toString();
              if (foundUpi.isEmpty && cat == 'upi' && payload.isNotEmpty) {
                final pa = Uri.tryParse(payload)?.queryParameters['pa'];
                if (pa != null && pa.trim().isNotEmpty) {
                  foundUpi = pa.trim();
                }
              }
              if (foundWifi.isEmpty && cat == 'wifi' && payload.isNotEmpty) {
                final match = RegExp(r'S:([^;]+);').firstMatch(payload);
                if (match != null && (match.group(1) ?? '').trim().isNotEmpty) {
                  foundWifi = match.group(1)!.trim();
                }
              }
            }
          }
        }
      }
      _userUpiId = foundUpi;
      _savedWifiSsid = foundWifi;

      String mandiRate = 'Check live rates';
      final mandiCacheRaw = prefs.getString('mandi_vyapar_cache_hi_v1');
      if (mandiCacheRaw != null && mandiCacheRaw.isNotEmpty) {
        final decoded = jsonDecode(mandiCacheRaw);
        if (decoded is Map) {
          final records = decoded['records'] as List? ?? const [];
          if (records.isNotEmpty && records.first is Map) {
            final first = records.first as Map;
            final modal = first['modal'];
            final crop = (first['crop'] ?? '').toString().trim();
            if (modal != null) {
              mandiRate = crop.isNotEmpty ? '$crop ₹$modal/qtl' : '₹$modal/qtl';
            }
          }
        }
      }
      _mandiRateSubtitle = mandiRate;

      String tierStr = SutradhaarRemoteControl.instance.userTier.toLowerCase();
      if (tierStr == 'starter') {
        final memRaw = prefs.getString('sutradhaar_membership_state_v2');
        if (memRaw != null && memRaw.isNotEmpty) {
          final decoded = jsonDecode(memRaw);
          if (decoded is Map && decoded['activeTier'] != null) {
            tierStr = decoded['activeTier'].toString().toLowerCase();
          }
        }
      }
      _membershipBadgeLabel = switch (tierStr) {
        'pro' => '⚡ PRO',
        'parivaar' => '⚡ PARIVAAR',
        'founder' => '⚡ FOUNDER',
        _ => '⚡ STARTER FREE',
      };

      final actRaw = prefs.getString('sutradhaar_activity_feed_v1');
      if (actRaw != null && actRaw.isNotEmpty) {
        final decoded = jsonDecode(actRaw);
        if (decoded is List) {
          _activityFeed
            ..clear()
            ..addAll(decoded.whereType<Map>().map((m) => ActivityFeedItem(
                  id: (m['id'] ?? '').toString(),
                  toolId: (m['toolId'] ?? 'calc').toString(),
                  label: (m['label'] ?? '').toString(),
                  meta: (m['meta'] ?? '').toString(),
                  time: (m['time'] ?? '').toString(),
                )));
        }
      }

      final habitRaw = prefs.getString('habit_hub_mobile_state_v3');
      if (habitRaw != null && habitRaw.isNotEmpty) {
        final decoded = jsonDecode(habitRaw);
        if (decoded is Map) {
          final rawHabits = decoded['habits'] as List? ?? const [];
          if (rawHabits.isNotEmpty) {
            final now = DateTime.now();
            final todayKey =
                '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
            final logs = decoded['logs'] as Map? ?? const {};
            final todayLogs = logs[todayKey] as Map? ?? const {};
            final loaded = <HabitItem>[];
            const palette = [
              Color(0xFF38BDF8),
              Color(0xFFA3E635),
              Color(0xFFFBBF24),
              Color(0xFFF43F5E),
            ];
            for (var i = 0; i < rawHabits.length && loaded.length < 4; i++) {
              final h = rawHabits[i];
              if (h is Map && (h['status'] ?? 'active') == 'active') {
                final hid = h['id'].toString();
                final target = (h['targetValue'] is num)
                    ? (h['targetValue'] as num).toDouble().clamp(1.0, 9999.0)
                    : 1.0;
                double current = 0;
                for (final entry in (todayLogs[hid] as List? ?? const [])) {
                  if (entry is Map && entry['value'] is num) {
                    current += (entry['value'] as num).toDouble();
                  } else {
                    current += 1;
                  }
                }
                final iconStr = (h['icon'] ?? '').toString().trim();
                final emoji = iconStr.isNotEmpty ? iconStr : '✅';
                final unitStr = (h['unit'] ?? '').toString().trim();
                final curDisp = current == current.roundToDouble()
                    ? current.toInt().toString()
                    : current.toStringAsFixed(1);
                final tgtDisp = target == target.roundToDouble()
                    ? target.toInt().toString()
                    : target.toStringAsFixed(1);
                loaded.add(HabitItem(
                  id: hid,
                  label: (h['title'] ?? 'Habit').toString(),
                  meta: unitStr.isEmpty
                      ? '$curDisp/$tgtDisp'
                      : '$curDisp/$tgtDisp $unitStr',
                  emoji: emoji,
                  done: current >= target,
                  ringColor: palette[i % palette.length],
                  currentValue: current,
                  targetValue: target,
                ));
              }
            }
            _habits = loaded;
          } else {
            _habits = const [];
          }
        }
      } else {
        _habits = const [];
      }

      String? notesRaw = prefs.getString('sutradhaar_notes_v1');
      if ((notesRaw == null || notesRaw.isEmpty) && Hive.isBoxOpen('notes_box')) {
        notesRaw = Hive.box('notes_box').get('sutradhaar_notes_v1') as String?;
      }

      if (notesRaw != null && notesRaw.isNotEmpty) {
        final decoded = jsonDecode(notesRaw);
        if (decoded is List) {
          final allActive = <QuickNoteItem>[];
          for (final n in decoded) {
            if (n is Map && n['trashed'] != true && n['archived'] != true) {
              final body = (n['content'] ?? n['body'] ?? '').toString();
              final words = body.trim().isEmpty
                  ? 0
                  : body.trim().split(RegExp(r'\s+')).length;
              allActive.add(QuickNoteItem(
                id: (n['id'] ?? '').toString(),
                title: (n['title'] ?? 'Untitled').toString(),
                snippet: (n['locked'] == true)
                    ? 'Locked note • Tap to unlock'
                    : (body.isEmpty ? 'Tap to open note...' : body),
                tag: (n['tag'] ?? 'Note').toString(),
                pinned: n['pinned'] == true,
                locked: n['locked'] == true,
                words: words,
                updated: (n['updatedLabel'] ?? 'Today').toString(),
              ));
            }
          }

          final pinnedNotes = allActive.where((n) => n.pinned).toList();
          if (pinnedNotes.isNotEmpty) {
            _liveNotes = pinnedNotes.take(2).toList();
          } else if (allActive.isNotEmpty) {
            _liveNotes = allActive.take(2).toList();
          } else {
            _liveNotes = const [];
          }
        } else {
          _liveNotes = const [];
        }
      } else {
        _liveNotes = const [];
      }

      final wRaw = prefs.getString('warranty_vault_items_v2');
      if (wRaw != null && wRaw.isNotEmpty) {
        final decoded = jsonDecode(wRaw);
        if (decoded is List) {
          final now = DateTime.now();
          int expiring = 0;
          String? soonestName;
          int soonestDays = 9999;
          for (final w in decoded) {
            if (w is Map && w['isClaimed'] != true && w['expirationDate'] != null) {
              final dt = DateTime.tryParse(w['expirationDate'].toString());
              if (dt != null) {
                final diff = dt.difference(now).inDays;
                if (diff >= 0 && diff <= 30) {
                  expiring++;
                  if (diff < soonestDays) {
                    soonestDays = diff;
                    soonestName = (w['name'] ?? 'Warranty').toString();
                  }
                }
              }
            }
          }
          _warrantyAlertCount = expiring;
          _warrantyAlertTitle = soonestName != null
              ? '$soonestName • ${soonestDays}d left'
              : 'All warranties safe';
        }
      }

      _realDoneCount = calendarDoneCount;

      final dynamicNotifs = <NotificationItem>[];
      if (_warrantyAlertCount > 0) {
        dynamicNotifs.add(NotificationItem(
          id: 'notif-warranty',
          title: 'Warranty Expiring Soon',
          desc: '$_warrantyAlertTitle • Tap to view vault',
          tag: 'WARRANTY',
          accentColor: const Color(0xFFFB7185),
          toolId: 'warranty',
        ));
      }
      final fest = activeTimelineDay.festival;
      if (fest != null) {
        dynamicNotifs.add(NotificationItem(
          id: 'notif-panchang',
          title: fest.name,
          desc: fest.note,
          tag: 'PANCHANG',
          accentColor: const Color(0xFFFBBF24),
          toolId: 'calendar',
        ));
      }
      _allNotifications = dynamicNotifs;

      notifyListeners();
    } catch (_) {}
  }

  List<String> _pinnedIds = List<String>.from(kDefaultPinnedToolIds);
  List<String> get pinnedIds => List<String>.unmodifiable(_pinnedIds);

  bool _isCustomizingQuickApps = false;
  bool get isCustomizingQuickApps => _isCustomizingQuickApps;

  bool _panchangExpanded = false;
  bool get panchangExpanded => _panchangExpanded;

  String _eventCategoryFilter = 'All';
  String get eventCategoryFilter => _eventCategoryFilter;

  final Map<String, bool> _completedEventIds = {};
  Map<String, bool> get completedEventIds => Map.unmodifiable(_completedEventIds);

  final Map<String, List<CalendarEventItem>> _extraEvents = {};
  bool _showAddEventInput = false;
  bool get showAddEventInput => _showAddEventInput;

  String _newEventTitle = '';
  String get newEventTitle => _newEventTitle;

  String _newEventTime = '07:00 PM';
  String get newEventTime => _newEventTime;

  String _newEventCategory = 'Personal';
  String get newEventCategory => _newEventCategory;

  DateTime _nowTime = DateTime.now();

  static const List<DashboardWidgetConfig> defaultWidgets = [
    DashboardWidgetConfig(id: 'quickApps', label: 'Quick Apps Launcher', visible: true),
    DashboardWidgetConfig(id: 'calendar', label: 'Calendar, Panchang & Events', visible: true),
    DashboardWidgetConfig(id: 'financeBento', label: 'Budget, Khata, EMI & Split', visible: true),
    DashboardWidgetConfig(id: 'focusRadar', label: 'Daily Focus & Alerts Radar', visible: true),
    DashboardWidgetConfig(id: 'vaultMandi', label: 'Vault & Mandi Bhav Cards', visible: true),
    DashboardWidgetConfig(id: 'pinnedNotes', label: 'Pinned Quick Notes', visible: true),
    DashboardWidgetConfig(id: 'activityFeed', label: 'Recent Tool Activity', visible: true),
  ];

  List<DashboardWidgetConfig> _widgetConfig =
      List<DashboardWidgetConfig>.from(defaultWidgets);
  List<DashboardWidgetConfig> get widgetConfig =>
      List<DashboardWidgetConfig>.unmodifiable(_widgetConfig);

  bool _isCustomizingDashboard = false;
  bool get isCustomizingDashboard => _isCustomizingDashboard;

  bool _isCompactDensity = false;
  bool get isCompactDensity => _isCompactDensity;

  bool _showNotifications = false;
  bool get showNotifications => _showNotifications;

  final Map<String, bool> _dismissedNotifIds = {};

  List<NotificationItem> _allNotifications = const [];

  List<NotificationItem> get activeNotifications => _allNotifications
      .where((n) => _dismissedNotifIds[n.id] != true)
      .toList(growable: false);

  List<QuickNoteItem> get quickNotes => _liveNotes;

  final List<ActivityFeedItem> _activityFeed = [];

  List<ActivityFeedItem> get activityFeed =>
      List<ActivityFeedItem>.unmodifiable(_activityFeed);

  List<HabitItem> _habits = const [];

  List<HabitItem> get habits => List<HabitItem>.unmodifiable(_habits);

  List<TimelineDayItem> timelineDays =
      SutradhaarTimelineBuilder.buildTimeline();

  core.CalendarController? _lastSyncedCalendar;

  void syncFromCalendar(core.CalendarController cal) {
    _lastSyncedCalendar = cal;
    _nowTime = DateTime.now();
    final now = _nowTime;
    final todayIso =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    const dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const fullDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final List<TimelineDayItem> built = [];
    for (int offset = -14; offset <= 30; offset++) {
      final d = DateTime(now.year, now.month, now.day + offset);
      final iso =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final dow = d.weekday % 7;
      final isToday = iso == todayIso;
      final p = core.computePanchang(
        d,
        cityId: cal.cityId,
        customLat: cal.customLat,
        customLng: cal.customLng,
      );
      final dayEvts = cal.events
          .where((e) => e.date == iso)
          .map((e) => CalendarEventItem(
                id: e.id,
                title: e.title,
                time: e.startTime,
                category: e.category,
              ))
          .toList();
      built.add(TimelineDayItem(
        iso: iso,
        date: d,
        label: isToday ? 'TODAY' : dayNames[dow],
        num: d.day,
        month: monthShort[d.month - 1],
        year: d.year,
        isToday: isToday,
        full: '${fullDayNames[dow]}, ${d.day} ${monthShort[d.month - 1]} ${d.year}',
        panchang: PanchangInfo(
          tithi: p.tithi,
          nakshatra: p.nakshatra,
          paksha: p.paksha,
          sunrise: p.sunrise,
          sunset: p.sunset,
          rahuKaal: p.rahuKaal,
          muhurat: p.abhijitMuhurat,
        ),
        festival: p.isVrat
            ? FestivalInfo(
                name: p.vratLabel,
                badge: 'Vrat / Festival',
                note: p.lunarMonth,
              )
            : dayEvts.any((e) => e.category == 'Festival')
                ? FestivalInfo(
                    name: dayEvts.firstWhere((e) => e.category == 'Festival').title,
                    badge: 'Festival',
                    note: p.lunarMonth,
                  )
                : null,
        events: dayEvts,
      ));
    }
    timelineDays = built;
    _selectedDateIso = todayIso;
    notifyListeners();
  }

  TimelineDayItem get activeTimelineDay => timelineDays.firstWhere(
        (d) => d.iso == _selectedDateIso,
        orElse: () => timelineDays[14],
      );

  List<CalendarEventItem> get allDayEvents {
    final base = activeTimelineDay.events;
    final extra = _extraEvents[activeTimelineDay.iso] ?? const [];
    return [...base, ...extra];
  }

  List<CalendarEventItem> get activeDayEvents {
    final all = allDayEvents;
    if (_eventCategoryFilter == 'All') return all;
    return all.where((e) => e.category == _eventCategoryFilter).toList();
  }

  int get completedHabitsCount => _habits.where((h) => h.done).length;
  int get completedEventsCount =>
      _completedEventIds.values.where((v) => v == true).length;
  int get totalDoneCount => completedHabitsCount + completedEventsCount + _realDoneCount;
  double get dailyProgressFraction =>
      _habits.isEmpty ? 0.0 : (completedHabitsCount / _habits.length).clamp(0.0, 1.0);
  int get dailyProgressPct => (dailyProgressFraction * 100).round();

  String get liveFormattedTime {
    final hour24 = _nowTime.hour;
    final minute = _nowTime.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }

  String get liveFormattedDate {
    const fullDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dow = _nowTime.weekday % 7;
    return '${fullDayNames[dow]}, ${_nowTime.day} ${monthShort[_nowTime.month - 1]} ${_nowTime.year}';
  }

  String get heroFormattedDate {
    const monthUpper = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return 'GOOD DAY • ${_nowTime.day} ${monthUpper[_nowTime.month - 1]} ${_nowTime.year}';
  }

  String get todayShortDate {
    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${_nowTime.day} ${monthShort[_nowTime.month - 1]}';
  }

  String get dynamicGreeting {
    final h = _nowTime.hour;
    String userFirstName = 'Guest';

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final displayName = user.displayName;
        if (displayName != null && displayName.trim().isNotEmpty) {
          userFirstName = displayName.trim().split(' ').first;
        } else if (user.email != null && user.email!.isNotEmpty) {
          final emailPart = user.email!.split('@').first;
          if (emailPart.isNotEmpty) {
            userFirstName = '${emailPart[0].toUpperCase()}${emailPart.substring(1)}';
          }
        }
      }
    } catch (_) {}

    if (userFirstName.length > 14) {
      userFirstName = '${userFirstName.substring(0, 14)}…';
    }

    if (h < 12) return 'Good Morning, $userFirstName';
    if (h < 17) return 'Good Afternoon, $userFirstName';
    return 'Good Evening, $userFirstName';
  }

  List<SutradhaarToolItem> get pinnedTools => _pinnedIds
      .map((id) => kAllSutradhaarTools.firstWhere(
            (t) => t.id == id,
            orElse: () => kAllSutradhaarTools.first,
          ))
      .toList();

  List<SutradhaarToolItem> get visibleTools {
    final q = _toolQuery.trim().toLowerCase();
    return kAllSutradhaarTools.where((t) {
      final matchesCat =
          _toolCategory == ToolCategory.all || t.category == _toolCategory;
      final matchesSearch = q.isEmpty || t.name.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  List<SutradhaarToolItem> get commandMatches {
    final q = _commandInput.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return kAllSutradhaarTools
        .where((t) =>
            t.name.toLowerCase().contains(q) || t.id.toLowerCase().contains(q))
        .take(4)
        .toList();
  }

  void toggleTheme() {
    SutradhaarFeedback.selection();
    _isDark = !_isDark;
    notifyListeners();
    unawaited(ThemeController.instance.setDarkMode(_isDark));
    unawaited(_persistGlobalDarkMode(_isDark));
  }

  Future<void> _persistGlobalDarkMode(bool dark) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('sutradhaar_settings_v1');
      final map = raw != null && raw.isNotEmpty
          ? Map<String, dynamic>.from(jsonDecode(raw) as Map)
          : <String, dynamic>{};
      map['colorMode'] = dark ? 'dark' : 'light';
      await prefs.setString('sutradhaar_settings_v1', jsonEncode(map));
    } catch (_) {}
  }

  void setNavIndex(int index) {
    if (_navIndex == index) return;
    SutradhaarFeedback.tap();
    _navIndex = index;
    notifyListeners();
  }

  void openAppearanceSettings() {
    SutradhaarFeedback.tap();
    _targetSettingsCategory = SettingsCategoryId.appearance;
    _navIndex = 4;
    notifyListeners();
  }

  void openAppUpdateSettings() {
    SutradhaarFeedback.tap();
    _targetSettingsCategory = SettingsCategoryId.appUpdate;
    _navIndex = 4;
    notifyListeners();
  }

  void clearTargetSettingsCategory() {
    _targetSettingsCategory = null;
  }

  void setToolCategory(ToolCategory cat) {
    SutradhaarFeedback.selection();
    _toolCategory = cat;
    notifyListeners();
  }

  void setToolQuery(String q) {
    _toolQuery = q;
    notifyListeners();
  }

  void setCommandInput(String val) {
    _commandInput = val;
    notifyListeners();
  }

  void clearCommandInput() {
    SutradhaarFeedback.tap();
    _commandInput = '';
    notifyListeners();
  }

  void triggerToast(String msg, String icon) {
    _toastNonce += 1;
    _toast = ToastMessage(msg: msg, icon: icon, nonce: _toastNonce);
    notifyListeners();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      _toast = null;
      notifyListeners();
    });
  }

  void logActivity(String toolId, String label, String meta) {
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final min = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    _activityFeed.insert(
      0,
      ActivityFeedItem(
        id: 'act-${now.microsecondsSinceEpoch}',
        toolId: toolId,
        label: label,
        meta: meta,
        time: '$hour12:$min $period',
      ),
    );
    if (_activityFeed.length > 7) {
      _activityFeed.removeRange(7, _activityFeed.length);
    }
    unawaited(_saveActivityFeed());
  }

  Future<void> _saveActivityFeed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _activityFeed
          .map((e) => {
                'id': e.id,
                'toolId': e.toolId,
                'label': e.label,
                'meta': e.meta,
                'time': e.time,
              })
          .toList();
      await prefs.setString('sutradhaar_activity_feed_v1', jsonEncode(list));
    } catch (_) {}
  }

  Future<void> setToolsSortMode(ToolsSortMode mode) async {
    _toolsSortMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sutradhaar_tools_sort_filter_v1', mode.name);
    } catch (_) {}
  }

  Future<void> _saveToolUsageCounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sutradhaar_tool_usage_counts_v1', jsonEncode(_toolUsageCounts));
    } catch (_) {}
  }

  int _compareComingSoonThenName(SutradhaarToolItem a, SutradhaarToolItem b) {
    if (a.isComingSoon != b.isComingSoon) return a.isComingSoon ? 1 : -1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  List<SutradhaarToolItem> get toolsAlphabetical {
    final list = List<SutradhaarToolItem>.from(visibleTools);
    list.sort(_compareComingSoonThenName);
    return list;
  }

  List<SutradhaarToolItem> get toolsMostUsed {
    final list = List<SutradhaarToolItem>.from(visibleTools);
    list.sort((a, b) {
      if (a.isComingSoon != b.isComingSoon) return a.isComingSoon ? 1 : -1;
      final byUsage = (_toolUsageCounts[b.id] ?? 0)
          .compareTo(_toolUsageCounts[a.id] ?? 0);
      if (byUsage != 0) return byUsage;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  Map<ToolCategory, List<SutradhaarToolItem>> get toolsByCategory {
    final Map<ToolCategory, List<SutradhaarToolItem>> map = {};
    for (final t in visibleTools) {
      map.putIfAbsent(t.category, () => []).add(t);
    }
    for (final tools in map.values) {
      tools.sort(_compareComingSoonThenName);
    }
    return map;
  }

  void launchToolById(String id, {String? customActionLabel}) {
    SutradhaarToolItem? found;
    for (final t in kAllSutradhaarTools) {
      if (t.id == id) {
        found = t;
        break;
      }
    }
    if (found == null) return;
    if (found.isComingSoon) {
      triggerToast('${found.name} is coming in the next update! 🚀', '✨');
      return;
    }
    _toolUsageCounts[found.id] = (_toolUsageCounts[found.id] ?? 0) + 1;
    unawaited(_saveToolUsageCounts());
    SutradhaarFeedback.medium();
    logActivity(
      found.id,
      customActionLabel ?? 'Launched ${found.name}',
      found.category.label,
    );
    if (onLaunchTool != null) {
      onLaunchTool!(found.id, found);
    } else {
      _activeTool = found;
    }
    notifyListeners();
  }

  void closeActiveTool() {
    SutradhaarFeedback.tap();
    _activeTool = null;
    notifyListeners();
  }

  Future<void> quickAddExpense(double amount, String description,
      {bool isIncome = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('arthaflow_fintech_flutter_v1');
      Map<String, dynamic> map = {};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) map = decoded;
      }
      final txs = List<dynamic>.from(map['transactions'] as List? ?? []);
      final cleanDesc =
          description.trim().isEmpty ? (isIncome ? 'Income' : 'Expense') : description.trim();
      final newTx = {
        'id': 'tx_${DateTime.now().millisecondsSinceEpoch}',
        'type': isIncome ? 'income' : 'expense',
        'amount': amount,
        'description': cleanDesc,
        'category': isIncome ? 'Income' : 'Food & Dining',
        'account': 'UPI',
        'date':
            '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
        'repeat': 'None',
        'tag': 'QuickAdd',
        'balanceAfter': 0.0,
      };
      txs.insert(0, newTx);
      map['transactions'] = txs;
      await prefs.setString('arthaflow_fintech_flutter_v1', jsonEncode(map));
      clearCommandInput();
      triggerToast(
          isIncome
              ? 'Added ₹${amount.toStringAsFixed(0)} income'
              : 'Added ₹${amount.toStringAsFixed(0)} ($cleanDesc) to Budget',
          '💸');
      launchToolById('budget');
    } catch (_) {
      clearCommandInput();
      launchToolById('budget');
    }
  }

  Future<void> quickAddNote(String title) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('sutradhaar_notes_v1');
      List<dynamic> list = [];
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) list = decoded;
      }
      final cleanTitle = title.trim().isEmpty ? 'Quick Note' : title.trim();
      final newNote = {
        'id': 'note_${DateTime.now().millisecondsSinceEpoch}',
        'title': cleanTitle,
        'content': 'Checklist item added via Magic Quick-Add.',
        'tag': 'Tasks',
        'pinned': false,
        'archived': false,
        'trashed': false,
        'locked': false,
        'updatedLabel': 'Just now',
        'checklist': [
          {'text': cleanTitle, 'done': false}
        ],
      };
      list.insert(0, newNote);
      await prefs.setString('sutradhaar_notes_v1', jsonEncode(list));
      await syncFromStorage();
      clearCommandInput();
      triggerToast('Created note "$cleanTitle"', '📝');
      launchToolById('notes');
    } catch (_) {
      clearCommandInput();
      launchToolById('notes');
    }
  }

  void quickAddCalendarEvent(String title) {
    final dateIso =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
    final cleanTitle = title.trim().isEmpty ? 'Quick Event' : title.trim();
    if (onAddCalendarEvent != null) {
      onAddCalendarEvent!(dateIso, cleanTitle, '04:00 PM', 'Work');
    }
    clearCommandInput();
    triggerToast('Scheduled "$cleanTitle" in Calendar', '📅');
    launchToolById('calendar');
  }

  SmartCommandSuggestion? parseSmartCommand() {
    final raw = _commandInput.trim();
    if (raw.length < 2) return null;
    final q = raw.toLowerCase();

    final numMatch =
        RegExp(r'(?:₹|\$|rs\.?|inr)?\s*(\d+(?:\.\d{1,2})?)', caseSensitive: false)
            .firstMatch(raw);
    final isExpenseKeyword = q.contains('spent') ||
        q.contains('paid') ||
        q.contains('buy') ||
        q.contains('bought') ||
        q.contains('expense') ||
        q.contains('cost');
    final isIncomeKeyword = q.contains('salary') ||
        q.contains('got') ||
        q.contains('received') ||
        q.contains('earned') ||
        q.contains('income');

    if (numMatch != null &&
        (isExpenseKeyword || isIncomeKeyword || q.contains('₹') || q.contains('rs'))) {
      final amount = double.tryParse(numMatch.group(1) ?? '') ?? 0.0;
      if (amount > 0) {
        String desc = raw
            .replaceAll(
                RegExp(
                    r'(?:spent|paid|for|on|got|received|earned|₹|\$|rs\.?|inr|\d+(?:\.\d{1,2})?)',
                    caseSensitive: false),
                '')
            .trim();
        if (desc.isEmpty) desc = isIncomeKeyword ? 'Income' : 'Expense';

        final isIncome = isIncomeKeyword && !isExpenseKeyword;
        final actionTitle = isIncome
            ? 'Add Income: ₹${amount.toStringAsFixed(0)} ($desc)'
            : 'Add Expense: ₹${amount.toStringAsFixed(0)} ($desc)';

        return SmartCommandSuggestion(
          title: actionTitle,
          subtitle: 'Save directly to ArthaFlow Budget Tracker',
          lucideIcon: LucideIcons.wallet,
          accentColor:
              isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          onExecute: () => quickAddExpense(amount, desc, isIncome: isIncome),
        );
      }
    }

    final isCalendarKeyword = q.contains('meeting') ||
        q.contains('doctor') ||
        q.contains('appointment') ||
        q.contains('call') ||
        q.contains('schedule') ||
        q.contains('event');
    if (isCalendarKeyword) {
      return SmartCommandSuggestion(
        title: 'Schedule Event: "$raw"',
        subtitle: 'Add to Calendar & Panchang Timeline',
        lucideIcon: LucideIcons.calendarDays,
        accentColor: const Color(0xFF38BDF8),
        onExecute: () => quickAddCalendarEvent(raw),
      );
    }

    final isNoteKeyword = q.startsWith('note') ||
        q.startsWith('todo') ||
        q.contains('buy ') ||
        q.contains('groceries') ||
        q.contains('remember');
    if (isNoteKeyword) {
      final cleanTitle = raw
          .replaceFirst(
              RegExp(r'^(note|todo|remember\s+to):\s*', caseSensitive: false),
              '')
          .trim();
      return SmartCommandSuggestion(
        title: 'Create Task Note: "$cleanTitle"',
        subtitle: 'Save checklist to Quick Notes',
        lucideIcon: LucideIcons.fileText,
        accentColor: const Color(0xFFFBBF24),
        onExecute: () => quickAddNote(cleanTitle),
      );
    }

    return null;
  }

  List<SearchMatchResult> get savedContentMatches {
    final q = _commandInput.trim().toLowerCase();
    if (q.length < 2) return const [];
    final results = <SearchMatchResult>[];

    for (final note in _liveNotes) {
      if (note.title.toLowerCase().contains(q) ||
          note.snippet.toLowerCase().contains(q) ||
          note.tag.toLowerCase().contains(q)) {
        results.add(SearchMatchResult(
          id: note.id,
          name: note.title,
          subtitle: 'Note • ${note.tag} (${note.updated})',
          toolId: 'notes',
          lucideIcon: LucideIcons.fileText,
          fallbackIcon: Icons.description_rounded,
          accentColor: const Color(0xFFFBBF24),
          onTap: () => launchToolById('notes',
              customActionLabel: 'Opened note "${note.title}"'),
        ));
      }
    }

    for (final day in timelineDays) {
      for (final evt in day.events) {
        if (evt.title.toLowerCase().contains(q) ||
            evt.category.toLowerCase().contains(q)) {
          results.add(SearchMatchResult(
            id: evt.id,
            name: evt.title,
            subtitle: 'Calendar • ${evt.category} (${evt.time})',
            toolId: 'calendar',
            lucideIcon: LucideIcons.calendarDays,
            fallbackIcon: Icons.calendar_today_rounded,
            accentColor: const Color(0xFF38BDF8),
            onTap: () => launchToolById('calendar',
                customActionLabel: 'Opened event "${evt.title}"'),
          ));
        }
      }
    }

    return results.take(6).toList();
  }

  void handleCommandRun() {
    final raw = _commandInput.trim();
    if (raw.isEmpty) return;

    final smartAction = parseSmartCommand();
    if (smartAction != null) {
      smartAction.onExecute();
      return;
    }

    final matches = commandMatches;
    if (matches.isNotEmpty) {
      launchToolById(matches.first.id);
      clearCommandInput();
      return;
    }

    final contentMatches = savedContentMatches;
    if (contentMatches.isNotEmpty) {
      contentMatches.first.onTap();
      clearCommandInput();
      return;
    }

    logActivity('copilot', 'Magic Add: "$raw"', 'Routed to AI Copilot');
    triggerToast('Sent "$raw" to AI Copilot', '✨');
    launchToolById('copilot', customActionLabel: 'Magic Add: "$raw"');
    clearCommandInput();
  }

  void toggleCustomizingQuickApps() {
    SutradhaarFeedback.selection();
    _isCustomizingQuickApps = !_isCustomizingQuickApps;
    notifyListeners();
  }

  void togglePinTool(String id) {
    SutradhaarFeedback.tap();
    if (_pinnedIds.contains(id)) {
      if (_pinnedIds.length <= 1) {
        triggerToast('Keep at least 1 Quick App pinned', '📌');
        return;
      }
      _pinnedIds = _pinnedIds.where((item) => item != id).toList();
    } else {
      if (_pinnedIds.length >= 12) {
        triggerToast('Max 12 Quick Apps allowed — unpin one first', '⚠️');
        return;
      }
      _pinnedIds = [..._pinnedIds, id];
    }
    notifyListeners();
    _savePinnedIds();
  }

  Future<void> _savePinnedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('sutradhaar_pinned_quick_apps_v1', _pinnedIds);
    } catch (_) {}
  }

  void movePinnedTool(int index, int direction) {
    final target = index + direction;
    if (target < 0 || target >= _pinnedIds.length) return;
    SutradhaarFeedback.selection();
    final copy = List<String>.from(_pinnedIds);
    final tmp = copy[index];
    copy[index] = copy[target];
    copy[target] = tmp;
    _pinnedIds = copy;
    notifyListeners();
    _savePinnedIds();
  }

  void resetPinnedTools() {
    SutradhaarFeedback.medium();
    _pinnedIds = List<String>.from(kDefaultPinnedToolIds);
    triggerToast('Reset to default Quick Apps', '🔄');
    notifyListeners();
    _savePinnedIds();
  }

  void toggleCustomizingDashboard() {
    SutradhaarFeedback.selection();
    _isCustomizingDashboard = !_isCustomizingDashboard;
    notifyListeners();
  }

  void toggleCompactDensity() {
    SutradhaarFeedback.selection();
    _isCompactDensity = !_isCompactDensity;
    notifyListeners();
  }

  void toggleWidgetVisibility(String widgetId) {
    SutradhaarFeedback.tap();
    _widgetConfig = _widgetConfig
        .map((w) => w.id == widgetId ? w.copyWith(visible: !w.visible) : w)
        .toList();
    notifyListeners();
  }

  void moveWidgetOrder(int index, int direction) {
    final target = index + direction;
    if (target < 0 || target >= _widgetConfig.length) return;
    SutradhaarFeedback.selection();
    final copy = List<DashboardWidgetConfig>.from(_widgetConfig);
    final tmp = copy[index];
    copy[index] = copy[target];
    copy[target] = tmp;
    _widgetConfig = copy;
    notifyListeners();
  }

  void resetDashboardLayout() {
    SutradhaarFeedback.medium();
    _widgetConfig = List<DashboardWidgetConfig>.from(defaultWidgets);
    _isCompactDensity = false;
    triggerToast('Dashboard layout reset', '🔄');
    notifyListeners();
  }

  void selectDateIso(String iso) {
    SutradhaarFeedback.selection();
    _selectedDateIso = iso;
    notifyListeners();
  }

  void setTodayScrollDirection(String? dir) {
    if (_todayScrollDirection == dir) return;
    _todayScrollDirection = dir;
    notifyListeners();
  }

  void togglePanchangExpanded() {
    SutradhaarFeedback.selection();
    _panchangExpanded = !_panchangExpanded;
    notifyListeners();
  }

  void setEventCategoryFilter(String cat) {
    SutradhaarFeedback.selection();
    _eventCategoryFilter = cat;
    notifyListeners();
  }

  void toggleShowAddEventInput() {
    SutradhaarFeedback.tap();
    _showAddEventInput = !_showAddEventInput;
    notifyListeners();
  }

  void setNewEventTitle(String val) {
    _newEventTitle = val;
    notifyListeners();
  }

  void setNewEventTime(String val) {
    _newEventTime = val;
    notifyListeners();
  }

  void setNewEventCategory(String val) {
    _newEventCategory = val;
    notifyListeners();
  }

  void addDummyEvent() {
    final title = _newEventTitle.trim();
    if (title.isEmpty) return;
    SutradhaarFeedback.success();
    final timeStr =
        _newEventTime.trim().isEmpty ? '07:00 PM' : _newEventTime.trim();
    final cat = _newEventCategory;
    final list = List<CalendarEventItem>.from(
      _extraEvents[_selectedDateIso] ?? const [],
    )..add(
        CalendarEventItem(
          id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          time: timeStr,
          category: cat,
        ),
      );
    _extraEvents[_selectedDateIso] = list;
    onAddCalendarEvent?.call(_selectedDateIso, title, timeStr, cat);
    logActivity(
      'calendar',
      'Scheduled "$title"',
      '${activeTimelineDay.full} • $cat',
    );
    _newEventTitle = '';
    _showAddEventInput = false;
    triggerToast('$cat event added', '📅');
    notifyListeners();
  }

  void toggleEventCompleted(CalendarEventItem ev) {
    final next = !(_completedEventIds[ev.id] ?? false);
    _completedEventIds[ev.id] = next;
    if (next) {
      SutradhaarFeedback.success();
      triggerToast('Completed "${ev.title}"', '✅');
    } else {
      SutradhaarFeedback.tap();
    }
    notifyListeners();
  }

  void toggleHabit(String id) {
    SutradhaarFeedback.selection();
    _habits = _habits.map((h) {
      if (h.id != id) return h;
      final nextVal = h.done ? 0.0 : (h.currentValue + 1).clamp(0.0, h.targetValue);
      final nextDone = nextVal >= h.targetValue;
      final curDisp = nextVal.toInt();
      final tgtDisp = h.targetValue.toInt();
      final unitPart = h.meta.contains(' ') ? ' ${h.meta.split(' ').skip(1).join(' ')}' : '';
      return h.copyWith(
        done: nextDone,
        currentValue: nextVal,
        meta: '$curDisp/$tgtDisp$unitPart',
      );
    }).toList();
    notifyListeners();
    _persistHabitStep(id);
  }

  Future<void> _persistHabitStep(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('habit_hub_mobile_state_v3');
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final now = DateTime.now();
      final todayKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final logs = (decoded['logs'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final todayLogs = (logs[todayKey] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final habit = _habits.firstWhere((h) => h.id == id, orElse: () => _habits.first);
      if (habit.currentValue <= 0) {
        todayLogs[id] = <dynamic>[];
      } else {
        final list = List<dynamic>.from(todayLogs[id] as List? ?? const []);
        list.add({
          'id': 'dash-${now.microsecondsSinceEpoch}',
          'value': 1.0,
          'timestamp': now.toIso8601String(),
        });
        todayLogs[id] = list;
      }
      logs[todayKey] = todayLogs;
      decoded['logs'] = logs;
      await prefs.setString('habit_hub_mobile_state_v3', jsonEncode(decoded));
    } catch (_) {}
  }

  Future<void> copyUpiId() async {
    final upi = _userUpiId.trim();
    if (upi.isEmpty) {
      triggerToast('Set your UPI ID in QR Suite or Khata', '💳');
      launchToolById('qr', customActionLabel: 'Configure UPI QR');
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: upi));
    } catch (_) {}
    SutradhaarFeedback.success();
    _upiCopied = true;
    logActivity('qr', 'Copied UPI ID', upi);
    triggerToast('Copied $upi', '💳');
    notifyListeners();
    _upiResetTimer?.cancel();
    _upiResetTimer = Timer(const Duration(seconds: 2), () {
      _upiCopied = false;
      notifyListeners();
    });
  }

  void openNotifications() {
    SutradhaarFeedback.tap();
    _showNotifications = true;
    notifyListeners();
  }

  void closeNotifications() {
    SutradhaarFeedback.tap();
    _showNotifications = false;
    notifyListeners();
  }

  void dismissNotification(String id) {
    SutradhaarFeedback.tap();
    _dismissedNotifIds[id] = true;
    notifyListeners();
  }

  void clearAllNotifications() {
    SutradhaarFeedback.medium();
    for (final n in _allNotifications) {
      _dismissedNotifIds[n.id] = true;
    }
    notifyListeners();
  }
}
