import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'apna_khata/apna_khata_screen.dart' show ApnaKhataScreen;
import 'arthaflow/arthaflow_screen.dart' show ArthaFlowScreen;
import 'auth/sutradhaar_id_screen.dart'
    show SutradhaarIdController, SutradhaarIdScreen;
import 'calculator/calculator_screen.dart' show CalculatorScreen;
import 'calendar_core.dart';
import 'converter/converter_entry.dart' show ConverterToolPage;
import 'dashboard/sutradhaar_part1.dart';
import 'dashboard/sutradhaar_part2.dart';
import 'date_calc/date_calc_screen.dart' show DateCalcScreen;
import 'habit/modals_and_main.dart' show HabitHubApp;
import 'history/models/history_item.dart' show HistoryToolType;
import 'history/screens/history_screen.dart' show HistoryScreen;
import 'history/state/history_controller.dart' show HistoryController;
import 'mandi/main.dart' show MandiScreen;
import 'notes/main.dart' show NotesScreen;
import 'notifications/app_notification_hub.dart';
import 'password_vault/main.dart' show PasswordVaultScreen;
import 'membership/screens/membership_page.dart' show SutradhaarMembershipPage;
import 'membership/state/membership_controller.dart' show MembershipController;
import 'pocket_calc/models/calc_models.dart' show CalcTab;
import 'pocket_calc/pocket_calc_entry.dart' show PocketCalcScreen;
import 'qr_suite/main.dart' show QrSuiteScreen;
import 'flashlight/flashlight_screen.dart' show FlashlightScreen;
import 'security/app_lock_guard.dart';
import 'security/state/security_controller.dart';
import 'security/models/security_models.dart';
import 'settings/screens/sutradhaar_settings_shell.dart'
    show SutradhaarSettingsShell;
import 'settings/state/settings_controller.dart' show SettingsController;
import 'timer_stopwatch/models/timer_models.dart' show AppMode;
import 'timer_stopwatch/timer_stopwatch_entry.dart' show TimerStopwatchScreen;
import 'warranty_vault/main.dart' show WarrantyVaultScreen;

class DashboardScreen extends StatefulWidget {
  final CalendarController controller;
  final Widget Function(CalendarController controller) calendarBuilder;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.calendarBuilder,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late final SutradhaarController _bentoCtrl;
  StreamSubscription<String>? _notifSub;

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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifSub?.cancel();
    _bentoCtrl.dispose();
    super.dispose();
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

  void _openRealTool(String toolId, SutradhaarToolItem tool) {
    final dark = _bentoCtrl.isDark;
    switch (toolId) {
      case 'calculator':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.calculator, title: 'Calculator locked', child: CalculatorScreen(darkMode: dark)));
      case 'calendar':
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
                  case HistoryToolType.timer:
                    _openRealTool('timer', tool);
                  case HistoryToolType.stopwatch:
                    _openRealTool('stopwatch', tool);
                  case HistoryToolType.datecalc:
                    _openRealTool('datecalc', tool);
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
      case 'copilot':
        _openWidget(AppLockGuard(controller: SecurityController.instance, section: GuardedSectionId.habits, title: 'Habit locked', child: const HabitHubApp()));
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
      case 'ticker':
        return FxMandiTickerSection(controller: c);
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
                if (c.navIndex != 2 && c.navIndex != 3 && c.navIndex != 4) _TopHeader(controller: c),
                Expanded(
                  child: c.navIndex == 2 ? _ProTab(controller: c) : c.navIndex == 3
                      ? _ProfileTab(controller: c)
                      : c.navIndex == 4
                          ? _SettingsTab(controller: c)
                          : SingleChildScrollView(
                              controller: _mainScrollCtrl,
                              physics: const BouncingScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(14, 8, 14, 108),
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
                onTap: () => _showComingSoonSheet(
                  context,
                  t,
                  title: 'AI Copilot Chat',
                  subtitle: 'Conversational assistant across all your Sutradhaar tools is coming soon.',
                  icon: LucideIcons.messageSquare,
                  fallbackIcon: Icons.chat_bubble_rounded,
                  accent: t.accentLime,
                ),
                padding: const EdgeInsets.all(12),
                borderRadius: BorderRadius.circular(18),
                child: const SutradhaarGlyph(
                  lucideIcon: LucideIcons.messageSquare,
                  fallbackIcon: Icons.chat_bubble_rounded,
                  size: 20,
                  color: Color(0xFF090B10),
                  semanticLabel: 'Open AI Copilot',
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
        HeroCommandDock(
          controller: c,
          onScrollToCalendar: () => _scrollToSection(_calendarSectionKey),
          onScrollToFocus: () => _scrollToSection(_focusSectionKey),
        ),
        if (c.isCustomizingDashboard) ...[
          const SizedBox(height: 12),
          DashboardCustomizerPanel(controller: c),
        ],
        for (final w in visibleWidgets) ...[
          const SizedBox(height: 12),
          _buildDashboardWidgetById(w.id, c),
        ],
      ],
    );
  }
}

class _TopHeader extends StatelessWidget {
  final SutradhaarController controller;
  const _TopHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final notifCount = c.activeNotifications.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: t.headerBg,
        border: Border(bottom: BorderSide(color: t.cardBorder)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'sutradhaar-icon-light-1024x1024.png',
              width: 36,
              height: 36,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sutradhaar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: t.textPrimary,
                  ),
                ),
                Text(
                  '${c.liveFormattedDate} • ${c.liveFormattedTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9.5,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _HeaderBtn(
            tokens: t,
            active: c.isCustomizingDashboard,
            onTap: c.toggleCustomizingDashboard,
            child: SutradhaarGlyph(
              lucideIcon: LucideIcons.slidersHorizontal,
              fallbackIcon: Icons.tune_rounded,
              size: 16,
              color: c.isCustomizingDashboard ? const Color(0xFF090B10) : t.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          _HeaderBtn(
            tokens: t,
            active: false,
            onTap: c.toggleTheme,
            child: SutradhaarGlyph(
              lucideIcon: t.isDark ? LucideIcons.sun : LucideIcons.moon,
              fallbackIcon: t.isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              size: 16,
              color: t.isDark ? t.accentLime : t.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          _HeaderBtn(
            tokens: t,
            active: false,
            onTap: () => _showComingSoonSheet(
              context,
              t,
              title: 'Smart Notifications',
              subtitle: 'Real-time alerts, reminders & daily digests are coming soon.',
              icon: LucideIcons.bell,
              fallbackIcon: Icons.notifications_rounded,
              accent: t.accentAmber,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SutradhaarGlyph(
                  lucideIcon: LucideIcons.bell,
                  fallbackIcon: Icons.notifications_rounded,
                  size: 16,
                  color: t.textPrimary,
                ),
                if (notifCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFF43F5E),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => c.setNavIndex(3),
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 32,
              height: 32,
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: const LinearGradient(
                  colors: [Color(0xFFA3E635), Color(0xFF38BDF8)],
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9.5),
                  color: t.isDark ? const Color(0xFF090B10) : Colors.white,
                ),
                alignment: Alignment.center,
                child: Text(
                  'AY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: t.accentLime,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final SutradhaarTokens tokens;
  final bool active;
  final VoidCallback onTap;
  final Widget child;

  const _HeaderBtn({
    required this.tokens,
    required this.active,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (active) {
      return KineticLimeButton(
        onTap: onTap,
        padding: const EdgeInsets.all(7),
        borderRadius: BorderRadius.circular(12),
        child: child,
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: tokens.isDark ? tokens.surfaceSubtle : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.cardBorder),
        ),
        child: child,
      ),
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

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final tools = c.visibleTools;

    return Column(
      key: const ValueKey('tab-tools'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'All Tools (${kAllSutradhaarTools.length})',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: t.textPrimary),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.94,
          ),
          itemBuilder: (context, idx) {
            final tool = tools[idx];
            return BentoCard(
              tokens: t,
              padding: const EdgeInsets.all(10),
              radius: 22,
              onTap: () => c.launchToolById(tool.id),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SutradhaarSquircleBadge(tool: tool, size: 48, radius: 17, iconSize: 22),
                  const SizedBox(height: 8),
                  Text(
                    tool.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textPrimary),
                  ),
                ],
              ),
            );
          },
        ),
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

/// Real Sutradhaar Membership page (dummy removed). Fullscreen.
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

  @override
  Widget build(BuildContext context) {
    return SutradhaarMembershipPage(
      key: const ValueKey('tab-pro'),
      controller: _m,
    );
  }
}
class _ProfileTab extends StatefulWidget {
  final SutradhaarController controller;
  const _ProfileTab({required this.controller});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

/// Fullscreen Sutradhaar ID. Dummy profile removed. Back gesture -> back.
class _ProfileTabState extends State<_ProfileTab> {
  late SutradhaarIdController _idCtrl;
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _idCtrl = SutradhaarIdController(
      initialDarkMode: widget.controller.tokens.isDark,
    );
    _resolve();
  }

  Future<void> _resolve() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('sutradhaar_id_session_v1');
      _loggedIn = raw != null && raw.isNotEmpty;
    } catch (_) {
      _loggedIn = false;
    }
    // Only render after session is known -> no 1-sec login flash.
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

    if (!_loggedIn) {
      // Not signed in -> show Sutradhaar ID login (no profile flash first).
      return shell;
    }

    // Logged in -> Sutradhaar ID profile, fullscreen.
    return shell;
  }
}
class _SettingsTab extends StatefulWidget {
  final SutradhaarController controller;
  const _SettingsTab({required this.controller});

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

/// Fullscreen settings, shown directly. Ceramic Light / Phone Frame / Advanced removed.
class _SettingsTabState extends State<_SettingsTab> {
  late final SettingsController _sc;

  @override
  void initState() {
    super.initState();
    _sc = SettingsController();
    // ignore: discarded_futures
    _sc.loadFromStorage();
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SutradhaarSettingsShell(
      key: const ValueKey('tab-settings'),
      controller: _sc,
      onBack: () => widget.controller.setNavIndex(0),
    );
  }
}

void _showComingSoonSheet(
  BuildContext context,
  dynamic t, {
  required String title,
  required String subtitle,
  required IconData icon,
  required IconData fallbackIcon,
  required Color accent,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: _ComingSoonBanner(
        tokens: t,
        title: title,
        subtitle: subtitle,
        icon: icon,
        fallbackIcon: fallbackIcon,
        accent: accent,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class _ComingSoonBanner extends StatelessWidget {
  final dynamic tokens;
  final String title;
  final String subtitle;
  final IconData icon;
  final IconData fallbackIcon;
  final Color accent;
  final VoidCallback? onClose;

  const _ComingSoonBanner({
    required this.tokens,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.fallbackIcon,
    required this.accent,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: t.isDark ? 0.16 : 0.12),
            t.isDark ? const Color(0xFF121620) : Colors.white,
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: SutradhaarGlyph(
                  lucideIcon: icon,
                  fallbackIcon: fallbackIcon,
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'COMING SOON',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  icon: Icon(Icons.close_rounded, size: 18, color: t.textSecondary),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
