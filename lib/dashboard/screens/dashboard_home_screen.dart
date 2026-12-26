import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/remote/sutradhaar_maintenance_gate.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../../core/services/onesignal_service.dart';
import '../../support/tawk_support_sheet.dart';

import '../../apna_khata/apna_khata_screen.dart' show ApnaKhataScreen;
import '../../arthaflow/arthaflow_screen.dart' show ArthaFlowScreen;
import '../../auth/sutradhaar_id_screen.dart'
    show SutradhaarIdController, SutradhaarIdScreen, AppView;
import '../../calculator/calculator_screen.dart' show CalculatorScreen;
import '../../calendar_core.dart';
import '../../converter/converter_entry.dart' show ConverterToolPage;
import '../../date_calc/date_calc_screen.dart' show DateCalcScreen;
import '../../habit/modals_and_main.dart' show HabitHubApp;
import '../../history/models/history_item.dart' show HistoryToolType;
import '../../history/screens/history_screen.dart' show HistoryScreen;
import '../../history/state/history_controller.dart' show HistoryController;
import '../../mandi/main.dart' show MandiScreen;
import '../../notes/main.dart' show NotesScreen;
import '../../notifications/app_notification_hub.dart';
import '../../settings/state/backup_controller.dart';
import '../../password_vault/main.dart' show PasswordVaultScreen;
import '../../study_tracker/study_tracker_screen.dart' show StudyTrackerScreen;
import '../../membership/screens/membership_page.dart' show SutradhaarMembershipPage;
import '../../membership/state/membership_controller.dart' show MembershipController;
import '../../pocket_calc/models/calc_models.dart' show CalcTab;
import '../../pocket_calc/pocket_calc_entry.dart' show PocketCalcScreen;
import '../../qr_suite/main.dart' show QrSuiteScreen;
import '../../flashlight/flashlight_screen.dart' show FlashlightScreen;
import '../../copilot/copilot_chat_screen.dart' show CopilotChatScreen;
import '../../doc_vault/doc_vault_screen.dart' show DocVaultScreen;
import '../../astrology/astrology_screen.dart' show AstrologyScreen;
import '../../money_counter/money_counter_screen.dart' show MoneyCounterScreen;
import '../../notifications/notification_settings_screen.dart' show NotificationSettingsScreen;
import '../../notifications/notification_center_sheet.dart' show NotificationCenterSheet;
import '../../security/app_lock_guard.dart';
import '../../security/state/security_controller.dart';
import '../../security/models/security_models.dart';
import '../../settings/screens/sutradhaar_settings_shell.dart'
    show SutradhaarSettingsShell;
import '../../settings/models/settings_models.dart' show AppColorMode;
import '../../settings/state/settings_controller.dart' show SettingsController;
import '../../timer_stopwatch/models/timer_models.dart' show AppMode;
import '../../timer_stopwatch/timer_stopwatch_entry.dart' show TimerStopwatchScreen;
import '../../warranty_vault/main.dart' show WarrantyVaultScreen;

import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/hero_command_dock.dart';
import '../widgets/tool_grid_section.dart';
import '../widgets/timeline_strip_section.dart';
import '../widgets/pinned_notes_section.dart';
import '../widgets/magic_search_sheet.dart';

class DashboardHomeScreen extends StatefulWidget {
  final CalendarController controller;
  final Widget Function(CalendarController controller) calendarBuilder;

  const DashboardHomeScreen({
    super.key,
    required this.controller,
    required this.calendarBuilder,
  });

  @override
  State<DashboardHomeScreen> createState() => _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends State<DashboardHomeScreen>
    with WidgetsBindingObserver {
  late final SutradhaarController _bentoCtrl;
  StreamSubscription<String>? _notifSub;
  final Set<String> _shownModalIds = <String>{};
  int? _shownOptionalDialogBuild;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bentoCtrl = SutradhaarController(
      onLaunchTool: _openRealTool,
      onAddCalendarEvent: (dateIso, title, time, cat) {
        widget.controller.saveEvent(
          title: title,
          date: dateIso,
          startTime: time,
          endTime: time,
          category: cat,
          colorId: 'indigo',
          location: '',
          notes: '',
          recurrence: 'none',
          reminder: '15m',
          repeatWeekdays: const [],
        );
        _syncLive();
      },
    );
    _syncLive();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkRestorePromptOnFreshLogin();
    });
    final remote = SutradhaarRemoteControl.instance;
    remote.onNewRemoteNotification = (id, title, message, channel) async {
      await AppNotificationHub.instance.showNow(
        id: id.hashCode.abs() % 900000 + 10000,
        title: title,
        body: message,
        channelId: AppNotificationHub.channelCalendar,
        channelName: 'Sutradhaar Updates',
      );
    };
    remote.addListener(_onRemoteChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRemoteChanged();
      unawaited(_openDefaultStartupScreen());
    });

    OneSignalService.instance.setNotificationTapDataListener((_) {
      unawaited(SutradhaarRemoteControl.instance.refreshFromServer());
    });

    _notifSub = AppNotificationHub.instance.onNotificationTap.listen(_handleNotificationPayload);
    AppNotificationHub.instance.getInitialPayload().then((payload) {
      if (payload != null && payload.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationPayload(payload);
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _bentoCtrl.refreshClock();
      _syncLive();
    }
  }

  Future<void> _openDefaultStartupScreen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('sutradhaar_settings_v1');
      if (raw == null || raw.isEmpty || !mounted) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final vaultEnabled = decoded['hiddenVaultEnabled'] as bool? ?? false;
      final stealthEnabled = decoded['hiddenVaultStealthMode'] as bool? ?? false;
      if (vaultEnabled && stealthEnabled) {
        _openWidget(
          CalculatorScreen(
            darkMode: _bentoCtrl.isDark,
            stealthMode: true,
          ),
        );
        return;
      }
      final startupId = (decoded['startupScreen'] as String?) ?? 'dashboard';
      if (startupId == 'dashboard' ||
          startupId == 'Hub' ||
          startupId == 'Workspace' ||
          startupId == 'Last Open') {
        return;
      }
      final match = kAllSutradhaarTools.where(
        (t) => t.id == startupId && !t.isComingSoon,
      );
      if (match.isEmpty || !mounted) return;
      final tool = match.first;
      await _openRealTool(tool.id, tool);
    } catch (_) {}
  }

  Future<void> _checkRestorePromptOnFreshLogin() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty || !mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final doneKey = 'restore_prompt_done_$uid';
      if (prefs.getBool(doneKey) == true) return;
      await prefs.setBool(doneKey, true);
      final ok = await BackupController().trySilentAutoRestore();
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup restored automatically. Restart the app to reload all screens.'),
          ),
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    SutradhaarRemoteControl.instance.removeListener(_onRemoteChanged);
    WidgetsBinding.instance.removeObserver(this);
    _notifSub?.cancel();
    _bentoCtrl.dispose();
    super.dispose();
  }

  void _onRemoteChanged() {
    if (!mounted) return;
    final remote = SutradhaarRemoteControl.instance;
    if (remote.remoteForceSignedOut) {
      remote.clearRemoteForceSignOutFlag();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your session was signed out remotely by Sutradhaar Admin.'),
        ),
      );
    }
    final modalAnn = remote.activeModalAnnouncement;
    if (modalAnn != null && !_shownModalIds.contains(modalAnn.id)) {
      _shownModalIds.add(modalAnn.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(modalAnn.title),
            content: Text(modalAnn.message),
            actions: [
              FilledButton(
                onPressed: () {
                  remote.dismissAnnouncement(modalAnn.id);
                  Navigator.pop(ctx);
                },
                child: const Text('Got It'),
              ),
            ],
          ),
        );
      });
    }
    if (!remote.hasActiveRootGateBlock &&
        remote.isOptionalUpdateAvailable &&
        _shownOptionalDialogBuild != remote.latestBuildCode) {
      _shownOptionalDialogBuild = remote.latestBuildCode;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final headline = remote.whatsNew.headline();
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (ctx) => _ModernAppUpdateDialog(
            remote: remote,
            onLater: () => Navigator.pop(ctx),
            onDownload: () {
              Navigator.pop(ctx);
              _bentoCtrl.openAppUpdateSettings();
            },
          ),
        );
      });
    }
  }

  void _handleNotificationPayload(String payload) {
    if (!mounted) return;
    final prefix = payload.split(':').first;
    switch (prefix) {
      case 'calendar':
        _bentoCtrl.launchToolById('calendar');
      case 'habit':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.habits, title: 'Habit locked', child: const HabitHubApp()));
      case 'warranty':
        _bentoCtrl.launchToolById('warranty');
      case 'note':
        _bentoCtrl.launchToolById('notes');
    }
  }

  void _syncLive() {
    final doneEvents = widget.controller.events.where((e) => e.completed).length;
    _bentoCtrl.syncFromCalendar(widget.controller);
    _bentoCtrl.syncFromStorage(calendarDoneCount: doneEvents);
  }

  void _openWidget(Widget screen) {
    if (!mounted) return;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => screen))
        .then((_) => _syncLive());
  }

  void _showGuestLoginSheet(SutradhaarToolItem tool) {
    final t = _bentoCtrl.tokens;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.isDark ? const Color(0xFF11141B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      LucideIcons.lock,
                      size: 20,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sign In to Unlock ${tool.name}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                        Text(
                          'Guest mode includes Calculator only.',
                          style: TextStyle(fontSize: 12, color: t.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Log in with your Sutradhaar ID to automatically activate your free Starter plan and unlock tools based on live Admin access.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: t.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _bentoCtrl.setNavIndex(3);
                },
                icon: const Icon(LucideIcons.logIn, size: 17),
                label: const Text(
                  'Sign In / Create Starter Account',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTierUpgradeSheet(SutradhaarToolItem tool, String requiredTier) {
    final t = _bentoCtrl.tokens;
    final tierLabel = SutradhaarRemoteControl.displayTierLabel(requiredTier);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.isDark ? const Color(0xFF11141B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD97706).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      LucideIcons.crown,
                      size: 20,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$tierLabel Plan Required',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                        Text(
                          'Current plan: ${SutradhaarRemoteControl.displayTierLabel(SutradhaarRemoteControl.instance.userTier)}',
                          style: TextStyle(fontSize: 12, color: t.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${tool.name} is assigned to the $tierLabel tier by Admin. Upgrade your plan or redeem a promo/QR key to unlock it.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: t.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _bentoCtrl.setNavIndex(2);
                },
                icon: const Icon(LucideIcons.sparkles, size: 17),
                label: const Text(
                  'Open Membership & Redeem Key',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openRealTool(String toolId, SutradhaarToolItem tool) async {
    final dark = _bentoCtrl.isDark;
    final remote = SutradhaarRemoteControl.instance;
    final decision = remote.evaluateToolAccess(toolId);
    switch (decision.status) {
      case ToolAccessStatus.maintenanceBlocked:
        _openWidget(
          SutradhaarMaintenanceScreen(
            isDark: dark,
            allowBack: true,
            blockedToolName: tool.name,
            blockedToolId: decision.canonicalToolId,
          ),
        );
        return;
      case ToolAccessStatus.disabledByAdmin:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${tool.name} is temporarily disabled by admin.'),
          ),
        );
        return;
      case ToolAccessStatus.loginRequired:
        _showGuestLoginSheet(tool);
        return;
      case ToolAccessStatus.tierUpgradeRequired:
        _showTierUpgradeSheet(tool, decision.requiredTier);
        return;
      case ToolAccessStatus.allowed:
        if (remote.isToolBeta(decision.canonicalToolId)) {
          final t = _bentoCtrl.tokens;
          final proceed = await showDialog<bool>(
            context: context,
            barrierColor: Colors.black.withValues(alpha: dark ? 0.65 : 0.45),
            builder: (ctx) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: t.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? 0.4 : 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.science_rounded,
                            color: Color(0xFFF59E0B),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tool.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Early access preview',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'BETA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.cardBorder),
                      ),
                      child: Text(
                        'This tool is still in beta testing. You may notice minor bugs or layout changes while we improve it.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              side: BorderSide(color: t.cardBorder),
                              foregroundColor: t.textPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: const Color(0xFF1C1917),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Continue',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          if (proceed != true || !mounted) return;
        }
        remote.recordToolOpen(decision.canonicalToolId);
        break;
    }
    switch (toolId) {
      case 'calculator':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.calculator, title: 'Calculator locked', child: CalculatorScreen(darkMode: dark)));
      case 'calendar':
        widget.controller.darkMode = dark;
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.calendar, title: 'Calendar locked', child: widget.calendarBuilder(widget.controller)));
      case 'converter':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.converter, title: 'Converter locked', child: const ConverterToolPage()));
      case 'budget':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.budget, title: 'Budget locked', child: ArthaFlowScreen(darkMode: dark)));
      case 'timer':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.timer, title: 'Timer locked', child: const TimerStopwatchScreen(initialMode: AppMode.timer)));
      case 'stopwatch':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.stopwatch, title: 'Stopwatch locked', child: const TimerStopwatchScreen(initialMode: AppMode.stopwatch)));
      case 'khata':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.khata, title: 'Khata locked', child: ApnaKhataScreen(darkMode: dark)));
      case 'vault':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.vault, title: 'Vault locked', child: PasswordVaultScreen(darkMode: dark)));
      case 'emi':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.emi, title: 'EMI locked', child: const PocketCalcScreen(initialTab: CalcTab.emi)));
      case 'discount':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.discount, title: 'Discount locked', child: const PocketCalcScreen(initialTab: CalcTab.discount)));
      case 'split':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.split, title: 'Split locked', child: const PocketCalcScreen(initialTab: CalcTab.splitBill)));
      case 'warranty':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.warranty, title: 'Warranty locked', child: WarrantyVaultScreen(darkMode: dark)));
      case 'mandi':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.mandi, title: 'Mandi locked', child: MandiScreen(darkMode: dark)));
      case 'qr':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.qr, title: 'QR locked', child: QrSuiteScreen(darkMode: dark)));
      case 'flashlight':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.flashlight, title: 'Flashlight locked', child: FlashlightScreen(darkMode: dark)));
      case 'datecalc':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.datecalc, title: 'DateCalc locked', child: DateCalcScreen(darkMode: dark)));
      case 'history':
        _openWidget(
          AppLockGuard(
            controller: SecurityController.instance,
            section: GuardedSectionId.history,
            title: 'History locked',
            child: HistoryScreen(
              controller: HistoryController(),
              onReuseInTool: (item) {
                final String? targetToolId = switch (item.type) {
                  HistoryToolType.calculator => 'calculator',
                  HistoryToolType.converter => 'converter',
                  HistoryToolType.khata => 'khata',
                  HistoryToolType.budget => 'budget',
                  HistoryToolType.mandi => 'mandi',
                  HistoryToolType.warranty => 'warranty',
                  HistoryToolType.notes => 'notes',
                  HistoryToolType.habits => 'habits',
                  HistoryToolType.doc_vault => 'doc_vault',
                  HistoryToolType.astrology => 'astrology',
                  HistoryToolType.money_counter => 'money_counter',
                  HistoryToolType.vault => 'vault',
                  HistoryToolType.timer => 'timer',
                  HistoryToolType.stopwatch => 'stopwatch',
                  HistoryToolType.datecalc => 'datecalc',
                  HistoryToolType.qrcode => 'qr',
                  HistoryToolType.all => null,
                };
                if (targetToolId != null) {
                  final decision =
                      SutradhaarRemoteControl.instance.evaluateToolAccess(
                    targetToolId,
                  );
                  if (!decision.isAllowed) {
                    Navigator.of(context).pop();
                    final targetTool = kAllSutradhaarTools.firstWhere(
                      (e) => e.id == targetToolId,
                      orElse: () => tool,
                    );
                    _openRealTool(targetToolId, targetTool);
                    return;
                  }
                }
                final copyText = item.expression ?? item.fromValue ?? item.query ?? item.payload ?? item.presetName ?? '';
                if (copyText.isNotEmpty) {
                  Clipboard.setData(ClipboardData(text: copyText));
                }
                Navigator.of(context).pop();
                final dark = _bentoCtrl.isDark;
                switch (item.type) {
                  case HistoryToolType.calculator:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.calculator,
                      title: 'Calculator locked',
                      child: CalculatorScreen(
                        darkMode: dark,
                        initialExpression: item.expression,
                      ),
                    ));
                  case HistoryToolType.converter:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.converter,
                      title: 'Converter locked',
                      child: ConverterToolPage(
                        initialInput: item.fromValue,
                      ),
                    ));
                  case HistoryToolType.khata:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.khata,
                      title: 'Khata locked',
                      child: ApnaKhataScreen(darkMode: dark),
                    ));
                  case HistoryToolType.budget:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.budget,
                      title: 'Budget locked',
                      child: ArthaFlowScreen(darkMode: dark),
                    ));
                  case HistoryToolType.mandi:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.mandi,
                      title: 'Mandi locked',
                      child: MandiScreen(darkMode: dark),
                    ));
                  case HistoryToolType.warranty:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.warranty,
                      title: 'Warranty locked',
                      child: WarrantyVaultScreen(darkMode: dark),
                    ));
                  case HistoryToolType.notes:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.notes,
                      title: 'Notes locked',
                      child: NotesScreen(darkMode: dark),
                    ));
                  case HistoryToolType.habits:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.habits,
                      title: 'Habit locked',
                      child: const HabitHubApp(),
                    ));
                  case HistoryToolType.doc_vault:
                    _openWidget(DocVaultScreen(darkMode: dark));
                  case HistoryToolType.astrology:
                    _openWidget(AstrologyScreen(darkMode: dark));
                  case HistoryToolType.money_counter:
                    _openWidget(MoneyCounterScreen(darkMode: dark));
                  case HistoryToolType.vault:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.vault,
                      title: 'Vault locked',
                      child: PasswordVaultScreen(darkMode: dark),
                    ));
                  case HistoryToolType.timer:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.timer,
                      title: 'Timer locked',
                      child: const TimerStopwatchScreen(initialMode: AppMode.timer),
                    ));
                  case HistoryToolType.stopwatch:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.stopwatch,
                      title: 'Stopwatch locked',
                      child: const TimerStopwatchScreen(initialMode: AppMode.stopwatch),
                    ));
                  case HistoryToolType.datecalc:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.datecalc,
                      title: 'DateCalc locked',
                      child: DateCalcScreen(darkMode: dark),
                    ));
                  case HistoryToolType.qrcode:
                    _openWidget(AppLockGuard(
                      controller: SecurityController.instance,
                      section: GuardedSectionId.qr,
                      title: 'QR locked',
                      child: QrSuiteScreen(
                        darkMode: dark,
                        initialPayload: item.payload,
                      ),
                    ));
                  case HistoryToolType.all:
                    break;
                }
              },
            ),
          ),
        );
      case 'notes':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.notes, title: 'Notes locked', child: NotesScreen(darkMode: dark)));
      case 'habits':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.habits, title: 'Habit locked', child: const HabitHubApp()));
      case 'copilot':
        _openWidget(CopilotChatScreen(darkMode: dark));
      case 'doc_vault':
        _openWidget(DocVaultScreen(darkMode: dark));
      case 'astrology':
        _openWidget(AstrologyScreen(darkMode: dark));
      case 'money_counter':
        _openWidget(MoneyCounterScreen(darkMode: dark));
      case 'study_tracker':
        _openWidget(StudyTrackerScreen(darkMode: dark));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bentoCtrl,
      builder: (context, _) {
        final t = _bentoCtrl.tokens;
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: t.isDark ? Brightness.dark : Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF84CC16),
              brightness: t.isDark ? Brightness.dark : Brightness.light,
              surface: t.chassisBg,
            ),
            scaffoldBackgroundColor: t.outerBackdropTop,
          ),
          child: _SutradhaarShellView(controller: _bentoCtrl),
        );
      },
    );
  }
}

class _SutradhaarShellView extends StatefulWidget {
  final SutradhaarController controller;
  const _SutradhaarShellView({required this.controller});

  @override
  State<_SutradhaarShellView> createState() => _SutradhaarShellViewState();
}

class _SutradhaarShellViewState extends State<_SutradhaarShellView> {
  final ScrollController _mainScrollCtrl = ScrollController();
  final GlobalKey _calendarSectionKey = GlobalKey();
  final GlobalKey _focusSectionKey = GlobalKey();

  @override
  void dispose() {
    _mainScrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: reduced ? Duration.zero : const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  Widget _buildDashboardWidgetById(String widgetId, SutradhaarController c) {
    switch (widgetId) {
      case 'quickApps':
        return QuickAppsSection(controller: c);
      case 'calendar':
        return Container(
          key: _calendarSectionKey,
          child: CalendarPanchangEventsSection(controller: c),
        );
      case 'financeBento':
        return FinanceBentoSection(controller: c);
      case 'focusRadar':
        return Container(
          key: _focusSectionKey,
          child: FocusRadarSection(controller: c),
        );
      case 'vaultMandi':
        return VaultMandiSection(controller: c);
      case 'pinnedNotes':
        return PinnedNotesSection(controller: c);
      case 'activityFeed':
        return ActivityFeedSection(controller: c);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: t.chassisBg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                if (c.navIndex != 2 && c.navIndex != 3 && c.navIndex != 4)
                  DashboardHeader(
                    controller: c,
                    onOpenSearch: () => showMagicSearchSheet(context, c),
                    onOpenNotifications: () => NotificationCenterSheet.show(
                      context,
                      darkMode: c.isDark,
                    ),
                  ),
                MaintenanceStatusBanner(isDark: c.isDark),
                if (c.navIndex != 2 && c.navIndex != 3 && c.navIndex != 4)
                  OptionalUpdateBanner(
                    isDark: c.isDark,
                    onTapDownload: c.openAppUpdateSettings,
                  ),
                if (c.navIndex != 2 && c.navIndex != 3 && c.navIndex != 4)
                  RemoteAnnouncementBanner(
                    isDark: c.isDark,
                    onTapBanner: () => NotificationCenterSheet.show(
                      context,
                      darkMode: c.isDark,
                    ),
                  ),
                Expanded(
                  child: c.navIndex == 2
                      ? _ProTab(controller: c)
                      : c.navIndex == 3
                          ? _ProfileTab(controller: c)
                          : c.navIndex == 4
                              ? _SettingsTab(controller: c)
                              : SingleChildScrollView(
                                  controller: _mainScrollCtrl,
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 108),
                                  child: AnimatedSwitcher(
                                    duration: reduced
                                        ? Duration.zero
                                        : const Duration(milliseconds: 220),
                                    transitionBuilder: (child, anim) =>
                                        FadeTransition(
                                      opacity: anim,
                                      child: child,
                                    ),
                                    child: c.navIndex == 0
                                        ? _buildHomeTab(c)
                                        : _AllToolsDeck(controller: c),
                                  ),
                                ),
                ),
              ],
            ),
            Positioned(
              top: 56,
              left: 0,
              right: 0,
              child: Center(
                child: ToastOverlayBanner(toast: c.toast, tokens: t),
              ),
            ),
            Positioned(
              bottom: 84,
              right: 14,
              child: KineticLimeButton(
                onTap: () {
                  TawkSupportSheet.show(context, darkMode: t.isDark);
                },
                padding: const EdgeInsets.all(12),
                borderRadius: BorderRadius.circular(18),
                child: const SutradhaarGlyph(
                  lucideIcon: LucideIcons.messageSquare,
                  fallbackIcon: Icons.chat_bubble_rounded,
                  size: 20,
                  color: Color(0xFF090B10),
                  semanticLabel: 'Open Sutradhaar Live Assist',
                ),
              ),
            ),
            if (c.navIndex != 2 && c.navIndex != 3 && c.navIndex != 4)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _BottomDock(controller: c),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(SutradhaarController c) {
    final visibleWidgets = c.widgetConfig.where((w) => w.visible).toList();
    return Column(
      key: const ValueKey('tab-home'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.isCustomizingDashboard) ...[
          DashboardCustomizerPanel(controller: c),
          const SizedBox(height: 12),
        ],
        HeroCommandDock(
          controller: c,
          onScrollToCalendar: () => _scrollToSection(_calendarSectionKey),
          onScrollToFocus: () => _scrollToSection(_focusSectionKey),
        ),
        for (final w in visibleWidgets) ...[
          const SizedBox(height: 12),
          _buildDashboardWidgetById(w.id, c),
        ],
      ],
    );
  }
}

class _BottomDock extends StatelessWidget {
  final SutradhaarController controller;
  const _BottomDock({required this.controller});

  static const _navItems = [
    (index: 0, label: 'Home', lucide: LucideIcons.house, fallback: Icons.home_rounded, isPro: false),
    (index: 1, label: 'Tools', lucide: LucideIcons.layoutGrid, fallback: Icons.grid_view_rounded, isPro: false),
    (index: 2, label: 'Pro', lucide: LucideIcons.crown, fallback: Icons.workspace_premium_rounded, isPro: true),
    (index: 3, label: 'Profile', lucide: LucideIcons.user, fallback: Icons.person_rounded, isPro: false),
    (index: 4, label: 'Settings', lucide: LucideIcons.settings, fallback: Icons.settings_rounded, isPro: false),
  ];

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      decoration: BoxDecoration(
        color: t.isDark
            ? const Color(0xFF090B10).withValues(alpha: 0.94)
            : Colors.white.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: t.cardBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final item in _navItems)
                Expanded(
                  child: Builder(builder: (context) {
                    final selected = c.navIndex == item.index;
                    final activeColor = item.isPro ? t.accentAmber : t.accentLime;
                    final color = selected ? activeColor : t.textSecondary;

                    return InkWell(
                      onTap: () => c.setNavIndex(item.index),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 3.5,
                              width: selected ? 26 : 0,
                              margin: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: selected ? activeColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? activeColor.withValues(alpha: 0.14)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: SutradhaarGlyph(
                                lucideIcon: item.lucide,
                                fallbackIcon: item.fallback,
                                size: 17,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: 108,
            height: 4,
            decoration: BoxDecoration(
              color: t.textMuted.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllToolsDeck extends StatelessWidget {
  final SutradhaarController controller;
  const _AllToolsDeck({required this.controller});

  Widget _buildSortChip({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required SutradhaarTokens t,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? t.accentLime : t.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? t.accentLime : t.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? Colors.black : t.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.black : t.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard(
    SutradhaarToolItem tool,
    SutradhaarTokens t,
    SutradhaarController c, {
    int? usageCount,
  }) {
    return BentoCard(
      tokens: t,
      padding: const EdgeInsets.all(8),
      radius: 20,
      onTap: () => c.launchToolById(tool.id),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ToolAccessBadgedIcon(
                  toolId: tool.id,
                  child: SutradhaarSquircleBadge(
                    tool: tool,
                    size: 44,
                    radius: 15,
                    iconSize: 20,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tool.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tool.isComingSoon ? t.textMuted : t.textPrimary,
                  ),
                ),
                if (usageCount != null && c.toolsSortMode == ToolsSortMode.mostUsed && !tool.isComingSoon) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: t.accentLime.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      usageCount > 0 ? '$usageCount×' : 'New',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (tool.isComingSoon)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEC4899).withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Text(
                  'SOON',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            )
          else if (SutradhaarRemoteControl.instance.isToolBeta(tool.id))
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Text(
                  'BETA',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return Column(
      key: const ValueKey('tab-tools'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All Tools (${kAllSutradhaarTools.length})',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: t.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 3-Option Filter Chips Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildSortChip(
                context: context,
                label: 'Category',
                icon: LucideIcons.folder,
                isSelected: c.toolsSortMode == ToolsSortMode.category,
                onTap: () => c.setToolsSortMode(ToolsSortMode.category),
                t: t,
              ),
              const SizedBox(width: 8),
              _buildSortChip(
                context: context,
                label: 'A–Z Alphabetical',
                icon: LucideIcons.arrowDownAZ,
                isSelected: c.toolsSortMode == ToolsSortMode.alphabetical,
                onTap: () => c.setToolsSortMode(ToolsSortMode.alphabetical),
                t: t,
              ),
              const SizedBox(width: 8),
              _buildSortChip(
                context: context,
                label: 'Most Used',
                icon: LucideIcons.flame,
                isSelected: c.toolsSortMode == ToolsSortMode.mostUsed,
                onTap: () => c.setToolsSortMode(ToolsSortMode.mostUsed),
                t: t,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Render views based on active sort filter
        if (c.toolsSortMode == ToolsSortMode.category) ...[
          ...c.toolsByCategory.entries.map((entry) {
            final cat = entry.key;
            final catTools = entry.value.where((tool) => !tool.isComingSoon).toList();
            if (catTools.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 3,
                        height: 12,
                        decoration: BoxDecoration(
                          color: t.accentLime,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${cat.label.toUpperCase()} (${catTools.length})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: t.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: catTools.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.94,
                    ),
                    itemBuilder: (ctx, idx) => _buildToolCard(catTools[idx], t, c),
                  ),
                ],
              ),
            );
          }),
          if (c.visibleTools.any((tool) => tool.isComingSoon))
            Builder(
              builder: (context) {
                final comingSoonTools = c.visibleTools
                    .where((tool) => tool.isComingSoon)
                    .toList()
                  ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF8B5CF6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'COMING SOON (${comingSoonTools.length})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: t.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: comingSoonTools.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.94,
                        ),
                        itemBuilder: (ctx, idx) =>
                            _buildToolCard(comingSoonTools[idx], t, c),
                      ),
                    ],
                  ),
                );
              },
            ),
        ] else if (c.toolsSortMode == ToolsSortMode.alphabetical) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: c.toolsAlphabetical.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.94,
            ),
            itemBuilder: (ctx, idx) => _buildToolCard(c.toolsAlphabetical[idx], t, c),
          ),
        ] else if (c.toolsSortMode == ToolsSortMode.mostUsed) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: c.toolsMostUsed.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.94,
            ),
            itemBuilder: (ctx, idx) {
              final tool = c.toolsMostUsed[idx];
              final count = c.toolUsageCounts[tool.id] ?? 0;
              return _buildToolCard(tool, t, c, usageCount: count);
            },
          ),
        ],
      ],
    );
  }
}

class _ProTab extends StatefulWidget {
  final SutradhaarController controller;
  const _ProTab({required this.controller});

  @override
  State<_ProTab> createState() => _ProTabState();
}

class _ProTabState extends State<_ProTab> {
  late final MembershipController _m;

  @override
  void initState() {
    super.initState();
    _m = MembershipController();
    // ignore: discarded_futures
    _m.loadFromStorage();
  }

  @override
  void dispose() {
    _m.dispose();
    super.dispose();
  }

  void _back() {
    widget.controller.setNavIndex(0);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _back();
      },
      child: SutradhaarMembershipPage(
        key: const ValueKey('tab-pro'),
        controller: _m,
        isDark: widget.controller.isDark,
        onBack: _back,
        onOpenLogin: () => widget.controller.setNavIndex(3),
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final SutradhaarController controller;
  const _ProfileTab({required this.controller});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late SutradhaarIdController _idCtrl;
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    final bool loggedIn = FirebaseAuth.instance.currentUser != null;
    _idCtrl = SutradhaarIdController(
      initialDarkMode: widget.controller.tokens.isDark,
      initialView: loggedIn ? AppView.dashboard : AppView.login,
    );
    _resolve();
  }

  Future<void> _resolve() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('sutradhaar_id_session_v1');
      _loggedIn = (FirebaseAuth.instance.currentUser != null) ||
          (raw != null && raw.isNotEmpty);
    } catch (_) {
      _loggedIn = FirebaseAuth.instance.currentUser != null;
    }
    if (mounted) setState(() => _checking = false);
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    super.dispose();
  }

  void _back() {
    widget.controller.setNavIndex(0);
  }

  @override
  Widget build(BuildContext context) {
    final SutradhaarTokens t = widget.controller.tokens;
    final Widget shell = PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _back();
      },
      child: SutradhaarIdScreen(
        key: const ValueKey('tab-profile'),
        controller: _idCtrl,
        showBackButton: false,
        onBack: _back,
      ),
    );

    if (_checking) {
      return Center(child: CircularProgressIndicator(color: t.accentLime));
    }

    return shell;
  }
}

class _SettingsTab extends StatefulWidget {
  final SutradhaarController controller;
  const _SettingsTab({required this.controller});

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late final SettingsController _sc;

  @override
  void initState() {
    super.initState();
    _sc = SettingsController();
    // ignore: discarded_futures
    _sc.loadFromStorage();
    widget.controller.addListener(_syncThemeFromDashboard);
  }

  void _syncThemeFromDashboard() {
    final targetMode =
        widget.controller.isDark ? AppColorMode.dark : AppColorMode.light;
    if (_sc.state.colorMode != targetMode) {
      _sc.updateState(_sc.state.copyWith(colorMode: targetMode));
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncThemeFromDashboard);
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetCategory = widget.controller.targetSettingsCategory;
    return SutradhaarSettingsShell(
      key: ValueKey('tab-settings-${targetCategory?.name ?? 'main'}'),
      controller: _sc,
      sutradhaarController: widget.controller,
      initialCategory: targetCategory,
      onBack: () {
        widget.controller.clearTargetSettingsCategory();
        widget.controller.setNavIndex(0);
      },
    );
  }
}

class _ModernAppUpdateDialog extends StatelessWidget {
  final SutradhaarRemoteControl remote;
  final VoidCallback onDownload;
  final VoidCallback onLater;

  const _ModernAppUpdateDialog({
    required this.remote,
    required this.onDownload,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final cardBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentLime = Color(0xFF84CC16);

    final headline = remote.whatsNew.headline();
    final items = remote.whatsNew.items;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: accentLime.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accentLime.withValues(alpha: 0.15),
              blurRadius: 24,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Squircle Icon Badge + "NEW UPDATE" Pill Badge
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF84CC16), Color(0xFF10B981)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF84CC16).withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      LucideIcons.arrowUpCircle,
                      color: Colors.black,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accentLime.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentLime.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Text(
                              'NEW UPDATE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                                color: accentLime,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'v${remote.appVersionName} → v${remote.latestVersionName}',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Update v${remote.latestVersionName} Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Feature Title & Highlights Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (headline.isNotEmpty) ...[
                    Text(
                      headline,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (items.isNotEmpty) ...[
                    ...items.take(3).map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 3, right: 8),
                                child: Icon(
                                  LucideIcons.sparkles,
                                  size: 13,
                                  color: accentLime,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item.textForLanguage(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: textMuted,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ] else ...[
                    Text(
                      'Includes performance improvements, updated offline data engines, and bug fixes.',
                      style: TextStyle(fontSize: 12, color: textMuted, height: 1.35),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Data Safety Guarantee Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(LucideIcons.shieldCheck, size: 16, color: Color(0xFF10B981)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your local data stays 100% safe during update.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons Bar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onLater,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textMuted,
                      side: BorderSide(color: borderColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Later',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: onDownload,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentLime,
                      foregroundColor: Colors.black,
                      elevation: 4,
                      shadowColor: accentLime.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(LucideIcons.download, size: 18, color: Colors.black),
                    label: const Text(
                      'Download & Install',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
