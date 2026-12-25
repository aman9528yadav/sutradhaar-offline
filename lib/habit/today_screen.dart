import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models_and_state.dart';
import 'theme_and_primitives.dart';

class AppShellHeader extends StatelessWidget {
  final HabitHubController controller;

  const AppShellHeader({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final borderColor = accent.cardBorder(isDark);
    final subTileColor = accent.subTileBg(isDark);
    final btnBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.10);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF061A14).withValues(alpha: 0.85)
            : const Color(0xFFFFFFFF).withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: borderColor, width: 1.0)),
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SpringPressable(
                onTap: () {
                  if (controller.subScreen != null) {
                    controller.handleTopBack();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    controller.handleTopBack();
                  }
                },
                child: Container(
                  width: 36.0,
                  height: 36.0,
                  decoration: BoxDecoration(
                    color: subTileColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: btnBorderColor, width: 1.0),
                  ),
                  child: Center(
                    child: Icon(
                      LucideIcons.arrowLeft,
                      size: 16.0,
                      color: isDark
                          ? const Color(0xFFE4E4E7)
                          : const Color(0xFF27272A),
                    ),
                  ),
                ),
              ),
              SpringPressable(
                onTap: () => controller.setActiveTab('today'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10.0,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color: accent.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      'Habit Hub',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeaderIconButton(
                    icon: controller.settings.soundEnabled
                        ? LucideIcons.volume2
                        : LucideIcons.volumeX,
                    bgColor: subTileColor,
                    borderColor: btnBorderColor,
                    iconColor: textColor,
                    onTap: () => controller.updateSettings(
                      soundEnabled: !controller.settings.soundEnabled,
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  _HeaderIconButton(
                    icon: LucideIcons.palette,
                    bgColor: subTileColor,
                    borderColor: btnBorderColor,
                    iconColor: accent.primary,
                    onTap: controller.cycleTheme,
                  ),
                  const SizedBox(width: 6.0),
                  if (false)
                    _HeaderIconButton(
                      icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                    bgColor: subTileColor,
                    borderColor: btnBorderColor,
                    iconColor: textColor,
                    onTap: () => controller.updateSettings(darkMode: !isDark),
                  ),
                  const SizedBox(width: 6.0),
                  _HeaderIconButton(
                    icon: LucideIcons.slidersHorizontal,
                    bgColor: subTileColor,
                    borderColor: btnBorderColor,
                    iconColor: textColor,
                    onTap: () => controller.setSubScreen(
                      controller.subScreen == 'settings' ? null : 'settings',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringPressable(
      onTap: onTap,
      child: Container(
        width: 32.0,
        height: 32.0,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 1.0),
        ),
        child: Center(
          child: Icon(icon, size: 14.0, color: iconColor),
        ),
      ),
    );
  }
}

class AppToastAndUndoStrip extends StatelessWidget {
  final HabitHubController controller;

  const AppToastAndUndoStrip({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final hasToast = controller.toastMsg.isNotEmpty;
    final hasUndo = controller.undoSnapshot != null;
    if (!hasToast && !hasUndo) return const SizedBox.shrink();

    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (hasToast)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: accent.primary,
                  borderRadius: BorderRadius.circular(999.0),
                ),
                child: Text(
                  controller.toastMsg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          if (hasUndo) ...[
            const SizedBox(width: 8.0),
            SpringPressable(
              onTap: controller.undoLastLog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: accent.subTileBg(isDark),
                  borderRadius: BorderRadius.circular(999.0),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.undo2, size: 12.0, color: textColor),
                    const SizedBox(width: 4.0),
                    Text(
                      'Undo',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AppBottomNavBar extends StatelessWidget {
  final HabitHubController controller;

  const AppBottomNavBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final tabs = [
      (id: 'today', label: 'Today', icon: LucideIcons.circleCheck),
      (id: 'habits', label: 'Habits', icon: LucideIcons.listChecks),
      (id: 'calendar', label: 'Calendar', icon: LucideIcons.calendar),
      (id: 'insights', label: 'Insights', icon: LucideIcons.chartColumn),
    ];

    return Container(
      decoration: BoxDecoration(
        color: accent.cardBg(isDark),
        border: Border(
          top: BorderSide(color: accent.cardBorder(isDark), width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: tabs.map((tab) {
              final active =
                  controller.subScreen == null && controller.activeTab == tab.id;
              return SpringPressable(
                pressedScale: 0.94,
                onTap: () => controller.setActiveTab(tab.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? accent.subTileBg(isDark)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tab.icon,
                        size: 18.0,
                        color: active
                            ? accent.primary
                            : textColor.withValues(alpha: 0.65),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        tab.label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? accent.primary
                              : textColor.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class TodayDashboardScreen extends StatefulWidget {
  final HabitHubController controller;
  final VoidCallback onOpenCreateHabit;
  final void Function(HabitItem habit, HabitLogEntry? entry) onOpenCustomLog;
  final void Function(HabitItem habit) onOpenTimer;

  const TodayDashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenCreateHabit,
    required this.onOpenCustomLog,
    required this.onOpenTimer,
  });

  @override
  State<TodayDashboardScreen> createState() => _TodayDashboardScreenState();
}

class _TodayDashboardScreenState extends State<TodayDashboardScreen> {
  String _routineFilter = 'all';
  String? _expandedHabitId;
  bool _showAddMenu = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final todayKey = ctrl.todayKey;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final scheduledToday = ctrl.habits
        .where(
          (h) => h.status == 'active' && isHabitScheduledOnDate(h, todayKey),
        )
        .toList();

    final visibleHabits = _routineFilter == 'all'
        ? scheduledToday
        : scheduledToday.where((h) => h.routine == _routineFilter).toList();

    final completedCount = scheduledToday
        .where((h) => getHabitDayCompletionRatio(h, ctrl.logs, todayKey) >= 1.0)
        .length;

    final completionPct = scheduledToday.isNotEmpty
        ? ((completedCount / scheduledToday.length) * 100).round()
        : 0;

    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final last7Days = List.generate(7, (idx) {
      final k = addDaysToKey(todayKey, idx - 6);
      final dt = parseDateKey(k);
      final due = ctrl.habits
          .where((h) => h.status == 'active' && isHabitScheduledOnDate(h, k))
          .toList();
      final done = due
          .where((h) => getHabitDayCompletionRatio(h, ctrl.logs, k) >= 1.0)
          .length;
      final pct = due.isNotEmpty ? ((done / due.length) * 100).round() : 0;
      return (
        key: k,
        label: dayNames[weekdaySunZero(dt)],
        pct: pct,
        isToday: k == todayKey,
      );
    });

    final nowTime = getCurrentTime24();
    final upcomingAlerts = <({
      String id,
      HabitItem habit,
      String time24,
      String mode,
      bool isPast,
    })>[];
    for (final h in scheduledToday) {
      if (h.reminderMode == 'off' || h.reminderMode.isEmpty) continue;
      for (final rt in h.reminderTimes) {
        upcomingAlerts.add((
          id: '${h.id}-$rt',
          habit: h,
          time24: rt,
          mode: h.reminderMode,
          isPast: rt.compareTo(nowTime) < 0,
        ));
      }
    }
    upcomingAlerts.sort((a, b) => a.time24.compareTo(b.time24));
    final topAlerts = upcomingAlerts.take(3).toList();

    final formattedDate =
        DateFormat('EEEE, MMM d').format(parseDateKey(todayKey));
    final todayJournal = ctrl.journals[todayKey];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Daily Progress Summary Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: accent.cardBg(isDark),
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: textColor.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          '$completedCount of ${scheduledToday.length} completed',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6.0),
                        Row(
                          children: [
                            SpringPressable(
                              onTap: () => ctrl.setSubScreen('journal'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0,
                                  vertical: 4.0,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.subTileBg(isDark),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      LucideIcons.bookOpen,
                                      size: 12.0,
                                      color: accent.primary,
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      'Journal',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (todayJournal != null &&
                                todayJournal.mood.isNotEmpty) ...[
                              const SizedBox(width: 8.0),
                              Flexible(
                                child: Text(
                                  'Mood: ${todayJournal.mood}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: textColor.withValues(alpha: 0.70),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  SizedBox(
                    width: 64.0,
                    height: 64.0,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0.0,
                            end: completionPct / 100.0,
                          ),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, progress, _) {
                            return CustomPaint(
                              size: const Size(64.0, 64.0),
                              painter: _ProgressRingPainter(
                                progress: progress,
                                primaryColor: accent.primary,
                                trackColor: isDark
                                    ? Colors.white.withValues(alpha: 0.10)
                                    : Colors.black.withValues(alpha: 0.08),
                              ),
                            );
                          },
                        ),
                        Text(
                          '$completionPct%',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 7-Day Consistency Strip
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: accent.cardBg(isDark),
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
              ),
              child: Row(
                children: [
                  for (int i = 0; i < last7Days.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6.0),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        decoration: BoxDecoration(
                          color: last7Days[i].isToday
                              ? accent.subTileBg(isDark)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16.0),
                          border: last7Days[i].isToday
                              ? Border.all(
                                  color: textColor.withValues(alpha: 0.45),
                                  width: 1.0,
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              last7Days[i].label,
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w500,
                                color: textColor.withValues(alpha: 0.70),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Container(
                              width: 24.0,
                              height: 24.0,
                              decoration: BoxDecoration(
                                color: last7Days[i].pct == 100
                                    ? accent.primary
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: last7Days[i].pct == 100
                                    ? const Icon(
                                        LucideIcons.check,
                                        size: 12.0,
                                        color: Colors.white,
                                      )
                                    : Text(
                                        '${last7Days[i].pct}%',
                                        style: TextStyle(
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w700,
                                          color: textColor.withValues(
                                            alpha: last7Days[i].pct > 0
                                                ? 0.90
                                                : 0.45,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // Routine Filter Pills & Single '+' Action Button
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: Row(
                      children: [
                        for (final tab in const [
                          (id: 'all', label: 'All'),
                          (id: 'morning', label: 'Morning'),
                          (id: 'afternoon', label: 'Afternoon'),
                          (id: 'evening', label: 'Evening'),
                        ]) ...[
                          Padding(
                            padding: const EdgeInsets.only(right: 6.0),
                            child: SpringPressable(
                              onTap: () =>
                                  setState(() => _routineFilter = tab.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 5.0,
                                ),
                                decoration: BoxDecoration(
                                  color: _routineFilter == tab.id
                                      ? accent.primary
                                      : accent.subTileBg(isDark),
                                  borderRadius: BorderRadius.circular(999.0),
                                ),
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: _routineFilter == tab.id
                                        ? Colors.white
                                        : textColor.withValues(alpha: 0.80),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                SpringPressable(
                  onTap: () => setState(() => _showAddMenu = !_showAddMenu),
                  child: Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: accent.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 6.0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.plus,
                        size: 16.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // Today's Habit Cards
            if (visibleHabits.isEmpty)
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: accent.cardBg(isDark),
                  borderRadius: BorderRadius.circular(24.0),
                  border:
                      Border.all(color: accent.cardBorder(isDark), width: 1.0),
                ),
                child: Column(
                  children: [
                    Text(
                      'No habits scheduled in this view today.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.0,
                        color: textColor.withValues(alpha: 0.70),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    SpringPressable(
                      onTap: widget.onOpenCreateHabit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.primary,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: const Text(
                          'Add Habit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  for (int i = 0; i < visibleHabits.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10.0),
                    _TodayHabitCard(
                      habit: visibleHabits[i],
                      controller: ctrl,
                      isExpanded: _expandedHabitId == visibleHabits[i].id,
                      onToggleExpand: () => setState(() {
                        _expandedHabitId =
                            _expandedHabitId == visibleHabits[i].id
                                ? null
                                : visibleHabits[i].id;
                      }),
                      onOpenCustomLog: (entry) =>
                          widget.onOpenCustomLog(visibleHabits[i], entry),
                      onOpenTimer: () => widget.onOpenTimer(visibleHabits[i]),
                    ),
                  ],
                ],
              ),

            // Upcoming Alerts Today
            if (topAlerts.isNotEmpty) ...[
              const SizedBox(height: 16.0),
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: accent.cardBg(isDark),
                  borderRadius: BorderRadius.circular(24.0),
                  border:
                      Border.all(color: accent.cardBorder(isDark), width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today Alerts',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        Text(
                          'Notifications & Alarms',
                          style: TextStyle(
                            fontSize: 10.0,
                            color: textColor.withValues(alpha: 0.60),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    for (int i = 0; i < topAlerts.length; i++) ...[
                      if (i > 0) const SizedBox(height: 6.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    topAlerts[i].mode == 'alarm'
                                        ? LucideIcons.alarmClock
                                        : LucideIcons.bell,
                                    size: 13.0,
                                    color: accent.primary,
                                  ),
                                  const SizedBox(width: 8.0),
                                  Flexible(
                                    child: Text(
                                      topAlerts[i].habit.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatTimeDisplay(
                                    topAlerts[i].time24,
                                    ctrl.settings.use24h,
                                  ),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(width: 8.0),
                                Text(
                                  formatRelativeTime(
                                    todayKey,
                                    topAlerts[i].time24,
                                    todayKey,
                                  ),
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: textColor.withValues(alpha: 0.65),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),

        // Floating Add Popover Menu anchored below the '+' icon
        if (_showAddMenu) ...[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => setState(() => _showAddMenu = false),
            ),
          ),
          Positioned(
            right: 0.0,
            top: 214.0,
            child: Container(
              width: 176.0,
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: accent.cardBg(isDark),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 18.0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpringPressable(
                    onTap: () {
                      setState(() => _showAddMenu = false);
                      widget.onOpenCreateHabit();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.plus,
                            size: 14.0,
                            color: accent.primary,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            'New Habit',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  SpringPressable(
                    onTap: () {
                      setState(() => _showAddMenu = false);
                      ctrl.setSubScreen('packs');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.layers,
                            size: 14.0,
                            color: accent.primary,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            'Routine Packs',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TodayHabitCard extends StatelessWidget {
  final HabitItem habit;
  final HabitHubController controller;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final void Function(HabitLogEntry? entry) onOpenCustomLog;
  final VoidCallback onOpenTimer;

  const _TodayHabitCard({
    required this.habit,
    required this.controller,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onOpenCustomLog,
    required this.onOpenTimer,
  });

  @override
  Widget build(BuildContext context) {
    final todayKey = controller.todayKey;
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final logsToday = controller.logs[todayKey]?[habit.id] ?? const [];
    final totalToday = getHabitDayAmount(controller.logs, todayKey, habit.id);
    final target = math.max(0.01, habit.targetValue);
    final ratio = getHabitDayCompletionRatio(habit, controller.logs, todayKey);
    final isDone = ratio >= 1.0;
    final streak = computeHabitStreak(
      habit,
      controller.logs,
      controller.restDays,
      todayKey,
    ).currentStreak;
    final remaining =
        math.max(0.0, double.parse((target - totalToday).toStringAsFixed(4)));

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: accent.cardBg(isDark),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Icon, Title, Meta & Primary Action
          Row(
            children: [
              Expanded(
                child: SpringPressable(
                  pressedScale: 0.98,
                  onTap: () => controller.openHabitDetails(habit.id),
                  child: Row(
                    children: [
                      Container(
                        width: 40.0,
                        height: 40.0,
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Center(
                          child: HabitIcon(
                            iconKey: habit.icon,
                            size: 18.0,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                decoration:
                                    isDone ? TextDecoration.lineThrough : null,
                                color: textColor.withValues(
                                  alpha: isDone ? 0.65 : 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    habit.category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      color: textColor.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ),
                                if (streak > 0) ...[
                                  const SizedBox(width: 6.0),
                                  Icon(
                                    LucideIcons.flame,
                                    size: 11.0,
                                    color: accent.primary,
                                  ),
                                  const SizedBox(width: 2.0),
                                  Text(
                                    '${streak}d',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w700,
                                      color: accent.primary,
                                    ),
                                  ),
                                ],
                                if (habit.reminderTimes.isNotEmpty) ...[
                                  const SizedBox(width: 6.0),
                                  Text(
                                    '${AppSymbols.bullet} ${formatTimeDisplay(habit.reminderTimes.first, controller.settings.use24h)}',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      color: textColor.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              if (habit.trackingType == 'checkmark')
                SpringPressable(
                  onTap: () => controller.toggleCheckmark(habit),
                  child: Container(
                    width: 36.0,
                    height: 36.0,
                    decoration: BoxDecoration(
                      color: isDone ? accent.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: isDone
                            ? Colors.transparent
                            : textColor.withValues(alpha: 0.20),
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.check,
                        size: 17.0,
                        color: isDone ? Colors.white : textColor,
                      ),
                    ),
                  ),
                )
              else if (habit.trackingType == 'timer')
                SpringPressable(
                  onTap: onOpenTimer,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: accent.primary,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.play,
                          size: 13.0,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.0),
                        Text(
                          'Timer',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  '${(ratio * 100).round()}%',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w800,
                    color: isDone ? accent.primary : textColor,
                  ),
                ),
            ],
          ),

          // Quantifiable Progress Bar & Quick Chips
          if (habit.trackingType != 'checkmark') ...[
            const SizedBox(height: 10.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatHabitValue(habit, totalToday)} / ${formatHabitValue(habit, target)}',
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Text(
                  '${(ratio * 100).round()}%',
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    color: accent.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Container(
              height: 8.0,
              decoration: BoxDecoration(
                color: accent.subTileBg(isDark),
                borderRadius: BorderRadius.circular(999.0),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: accent.primary,
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10.0),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6.0,
                    runSpacing: 6.0,
                    children: [
                      for (final inc in habit.quickIncrements)
                        SpringPressable(
                          onTap: () => controller.addHabitLogEntry(habit, inc),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 4.0,
                            ),
                            decoration: BoxDecoration(
                              color: accent.subTileBg(isDark),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Text(
                              '+${formatHabitValue(habit, inc)}',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      if (totalToday > 0 && !isDone && remaining > 0)
                        SpringPressable(
                          onTap: () =>
                              controller.addHabitLogEntry(habit, remaining),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 4.0,
                            ),
                            decoration: BoxDecoration(
                              color: accent.primary,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: const Text(
                              'Finish',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      SpringPressable(
                        onTap: () => onOpenCustomLog(null),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 4.0,
                          ),
                          decoration: BoxDecoration(
                            color: accent.subTileBg(isDark),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Text(
                            'Custom',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: textColor.withValues(alpha: 0.80),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (logsToday.isNotEmpty) ...[
                  const SizedBox(width: 8.0),
                  SpringPressable(
                    onTap: onToggleExpand,
                    child: Text(
                      '${logsToday.length} ${logsToday.length == 1 ? 'log' : 'logs'}',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w600,
                        color: textColor.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],

          // Expandable Timestamped Log Timeline
          if (isExpanded && logsToday.isNotEmpty) ...[
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: accent.subTileBg(isDark),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  for (int i = logsToday.length - 1; i >= 0; i--) ...[
                    if (i < logsToday.length - 1) const SizedBox(height: 6.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '+${formatHabitValue(habit, logsToday[i].amount)}',
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              Flexible(
                                child: Text(
                                  '${AppSymbols.bullet} ${formatTimeDisplay(logsToday[i].time, controller.settings.use24h)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: textColor.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                '(${formatRelativeTime(todayKey, logsToday[i].time, todayKey)})',
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w600,
                                  color: accent.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SpringPressable(
                              onTap: () => onOpenCustomLog(logsToday[i]),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(
                                  LucideIcons.pencil,
                                  size: 12.0,
                                  color: textColor.withValues(alpha: 0.75),
                                ),
                              ),
                            ),
                            SpringPressable(
                              onTap: () => controller.deleteHabitLogEntry(
                                habit.id,
                                logsToday[i].id,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Icon(
                                  LucideIcons.trash2,
                                  size: 12.0,
                                  color: AppColors.rose500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color trackColor;

  _ProgressRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 26.0;
    const strokeWidth = 5.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.trackColor != trackColor;
  }
}
