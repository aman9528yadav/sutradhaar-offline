import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models_and_state.dart';
import 'theme_and_primitives.dart';

class AllHabitsScreen extends StatefulWidget {
  final HabitHubController controller;
  final VoidCallback onOpenCreateHabit;
  final void Function(HabitItem habit) onOpenEditHabit;

  const AllHabitsScreen({
    super.key,
    required this.controller,
    required this.onOpenCreateHabit,
    required this.onOpenEditHabit,
  });

  @override
  State<AllHabitsScreen> createState() => _AllHabitsScreenState();
}

class _AllHabitsScreenState extends State<AllHabitsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = 'active';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final filtered = ctrl.habits.where((h) {
      final matchesStatus =
          _statusFilter == 'all' ? true : h.status == _statusFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          h.title.toLowerCase().contains(q) ||
          h.category.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'All Habits (${ctrl.habits.length})',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            SpringPressable(
              onTap: widget.onOpenCreateHabit,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: accent.primary,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.plus, size: 14.0, color: Colors.white),
                    SizedBox(width: 4.0),
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14.0),

        // Search Input Container
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.search,
                size: 14.0,
                color: textColor.withValues(alpha: 0.60),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  style: TextStyle(fontSize: 12.0, color: textColor),
                  decoration: InputDecoration.collapsed(
                    hintText: 'Search habits or category${AppSymbols.ellipsis}',
                    hintStyle: TextStyle(
                      fontSize: 12.0,
                      color: textColor.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Status Filter Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final st in const ['active', 'paused', 'archived', 'all']) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: SpringPressable(
                    onTap: () => setState(() => _statusFilter = st),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 5.0,
                      ),
                      decoration: BoxDecoration(
                        color: _statusFilter == st
                            ? accent.primary
                            : accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(999.0),
                      ),
                      child: Text(
                        st[0].toUpperCase() + st.substring(1),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: _statusFilter == st
                              ? Colors.white
                              : textColor.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: accent.cardBg(isDark),
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
            ),
            child: Column(
              children: [
                Text(
                  'No habits match your current filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.0,
                    color: textColor.withValues(alpha: 0.70),
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SpringPressable(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _statusFilter = 'active';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          'Reset Filter',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    SpringPressable(
                      onTap: widget.onOpenCreateHabit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.primary,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: const Text(
                          'New Habit',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < filtered.length; i++) ...[
                if (i > 0) const SizedBox(height: 10.0),
                _AllHabitListCard(
                  habit: filtered[i],
                  controller: ctrl,
                  onEdit: () => widget.onOpenEditHabit(filtered[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _AllHabitListCard extends StatelessWidget {
  final HabitItem habit;
  final HabitHubController controller;
  final VoidCallback onEdit;

  const _AllHabitListCard({
    required this.habit,
    required this.controller,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final streak = computeHabitStreak(
      habit,
      controller.logs,
      controller.restDays,
      controller.todayKey,
    ).currentStreak;

    final metaBuffer = StringBuffer(habit.category)
      ..write(' ${AppSymbols.bullet} ')
      ..write(
        habit.trackingType == 'checkmark'
            ? 'Checkmark'
            : '${formatHabitValue(habit, habit.targetValue)}/day',
      );
    if (streak > 0) {
      metaBuffer.write(' ${AppSymbols.bullet} ${streak}d');
    }

    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: accent.cardBg(isDark),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
      ),
      child: Row(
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
                        size: 17.0,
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
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          metaBuffer.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.0,
                            color: textColor.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniActionTile(
                icon: LucideIcons.pencil,
                bgColor: accent.subTileBg(isDark),
                iconColor: textColor.withValues(alpha: 0.85),
                onTap: onEdit,
              ),
              const SizedBox(width: 4.0),
              _MiniActionTile(
                icon: LucideIcons.copy,
                bgColor: accent.subTileBg(isDark),
                iconColor: textColor.withValues(alpha: 0.85),
                onTap: () => controller.duplicateHabit(habit),
              ),
              const SizedBox(width: 4.0),
              _MiniActionTile(
                icon: habit.status == 'active'
                    ? LucideIcons.pause
                    : LucideIcons.play,
                bgColor: accent.subTileBg(isDark),
                iconColor: textColor.withValues(alpha: 0.85),
                onTap: () => controller.toggleHabitStatus(
                  habit.id,
                  habit.status == 'active' ? 'paused' : 'active',
                ),
              ),
              const SizedBox(width: 4.0),
              _MiniActionTile(
                icon: LucideIcons.archive,
                bgColor: accent.subTileBg(isDark),
                iconColor: textColor.withValues(alpha: 0.85),
                onTap: () => controller.toggleHabitStatus(habit.id, 'archived'),
              ),
              const SizedBox(width: 4.0),
              _MiniActionTile(
                icon: LucideIcons.trash2,
                bgColor: accent.subTileBg(isDark),
                iconColor: AppColors.rose500,
                onTap: () => controller.deleteHabit(habit.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniActionTile extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _MiniActionTile({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Icon(icon, size: 13.0, color: iconColor),
      ),
    );
  }
}

class HabitDetailsScreen extends StatefulWidget {
  final HabitItem habit;
  final HabitHubController controller;
  final VoidCallback onOpenEditHabit;
  final void Function(HabitLogEntry? entry) onOpenCustomLog;
  final VoidCallback onOpenTimer;

  const HabitDetailsScreen({
    super.key,
    required this.habit,
    required this.controller,
    required this.onOpenEditHabit,
    required this.onOpenCustomLog,
    required this.onOpenTimer,
  });

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  final TextEditingController _stepController = TextEditingController();
  late final TextEditingController _notesController;
  int? _selectedBarIndex;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.habit.notes);
  }

  @override
  void didUpdateWidget(covariant HabitDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.habit.id != widget.habit.id) {
      _notesController.text = widget.habit.notes;
      _selectedBarIndex = null;
    }
  }

  @override
  void dispose() {
    _stepController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final ctrl = widget.controller;
    final todayKey = ctrl.todayKey;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final streaks = computeHabitStreak(
      habit,
      ctrl.logs,
      ctrl.restDays,
      todayKey,
    );

    final last14Data = List.generate(14, (idx) {
      final k = addDaysToKey(todayKey, idx - 13);
      final val = getHabitDayAmount(ctrl.logs, k, habit.id);
      final target =
          habit.trackingType == 'checkmark' ? 1.0 : habit.targetValue;
      return (
        day: k.substring(5),
        value: double.parse(val.toStringAsFixed(2)),
        done: val >= target,
      );
    });

    final grid28Days = List.generate(28, (idx) {
      final k = addDaysToKey(todayKey, idx - 27);
      final ratio = getHabitDayCompletionRatio(habit, ctrl.logs, k);
      final isRest = ctrl.restDays[k]?[habit.id] == true;
      return (
        key: k,
        dayNum: parseDateKey(k).day,
        ratio: ratio,
        isRest: isRest,
      );
    });

    final todayLogs = ctrl.logs[todayKey]?[habit.id] ?? const [];
    final todayTotal = getHabitDayAmount(ctrl.logs, todayKey, habit.id);
    final checkedTodaySteps =
        ctrl.checkedSubSteps[todayKey]?[habit.id] ?? const [];
    final isTodayRest = ctrl.restDays[todayKey]?[habit.id] == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header & Streak Summary Card
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 44.0,
                          height: 44.0,
                          decoration: BoxDecoration(
                            color: accent.subTileBg(isDark),
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Center(
                            child: HabitIcon(
                              iconKey: habit.icon,
                              size: 20.0,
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
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                '${habit.category} ${AppSymbols.bullet} ${habit.trackingType == 'checkmark' ? 'Checkmark' : 'Target ${formatHabitValue(habit, habit.targetValue)}'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  color: textColor.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniActionTile(
                        icon: LucideIcons.pencil,
                        bgColor: accent.subTileBg(isDark),
                        iconColor: textColor,
                        onTap: widget.onOpenEditHabit,
                      ),
                      const SizedBox(width: 4.0),
                      _MiniActionTile(
                        icon: LucideIcons.copy,
                        bgColor: accent.subTileBg(isDark),
                        iconColor: textColor,
                        onTap: () => ctrl.duplicateHabit(habit),
                      ),
                      const SizedBox(width: 4.0),
                      _MiniActionTile(
                        icon: habit.status == 'active'
                            ? LucideIcons.pause
                            : LucideIcons.play,
                        bgColor: accent.subTileBg(isDark),
                        iconColor: textColor,
                        onTap: () => ctrl.toggleHabitStatus(
                          habit.id,
                          habit.status == 'active' ? 'paused' : 'active',
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      _MiniActionTile(
                        icon: LucideIcons.trash2,
                        bgColor: accent.subTileBg(isDark),
                        iconColor: AppColors.rose500,
                        onTap: () => ctrl.deleteHabit(habit.id),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // 3-Column Metrics
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      value: '${streaks.currentStreak}d',
                      label: 'Current Streak',
                      bgColor: accent.subTileBg(isDark),
                      textColor: textColor,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _StatBox(
                      value: '${streaks.longestStreak}d',
                      label: 'Best Streak',
                      bgColor: accent.subTileBg(isDark),
                      textColor: textColor,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: _StatBox(
                      value: formatHabitValue(habit, todayTotal),
                      label: 'Today Logged',
                      bgColor: accent.subTileBg(isDark),
                      textColor: textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // Today-Only Quick Actions
              Wrap(
                spacing: 6.0,
                runSpacing: 6.0,
                children: [
                  if (habit.trackingType == 'timer')
                    SpringPressable(
                      onTap: widget.onOpenTimer,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.primary,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.play,
                              size: 12.0,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4.0),
                            Text(
                              'Open Timer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  for (final inc in habit.quickIncrements)
                    SpringPressable(
                      onTap: () => ctrl.addHabitLogEntry(habit, inc),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          '+${formatHabitValue(habit, inc)}',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  SpringPressable(
                    onTap: () => widget.onOpenCustomLog(null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        '+ Custom Time',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                  SpringPressable(
                    onTap: () => ctrl.toggleRestDayToday(habit.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: isTodayRest
                            ? accent.primary
                            : accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        isTodayRest ? 'Rest Day Active' : 'Mark Rest Today',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: isTodayRest ? Colors.white : textColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Today's Timestamped Logs
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today Log Timeline',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    'Today Only',
                    style: TextStyle(
                      fontSize: 10.0,
                      color: textColor.withValues(alpha: 0.60),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              if (todayLogs.isEmpty)
                Text(
                  'No entries logged today yet.',
                  style: TextStyle(
                    fontSize: 12.0,
                    color: textColor.withValues(alpha: 0.60),
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = todayLogs.length - 1; i >= 0; i--) ...[
                      if (i < todayLogs.length - 1) const SizedBox(height: 6.0),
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6.0,
                                    children: [
                                      Text(
                                        '+${formatHabitValue(habit, todayLogs[i].amount)}',
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                        ),
                                      ),
                                      Text(
                                        formatTimeDisplay(
                                          todayLogs[i].time,
                                          ctrl.settings.use24h,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          color:
                                              textColor.withValues(alpha: 0.65),
                                        ),
                                      ),
                                      Text(
                                        '(${formatRelativeTime(todayKey, todayLogs[i].time, todayKey)})',
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w600,
                                          color: accent.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (todayLogs[i].note.isNotEmpty) ...[
                                    const SizedBox(height: 2.0),
                                    Text(
                                      todayLogs[i].note,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        color:
                                            textColor.withValues(alpha: 0.70),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SpringPressable(
                                  onTap: () =>
                                      widget.onOpenCustomLog(todayLogs[i]),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Icon(
                                      LucideIcons.pencil,
                                      size: 13.0,
                                      color: textColor.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                                SpringPressable(
                                  onTap: () => ctrl.deleteHabitLogEntry(
                                    habit.id,
                                    todayLogs[i].id,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(
                                      LucideIcons.trash2,
                                      size: 13.0,
                                      color: AppColors.rose500,
                                    ),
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
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Last 14 Days Volume Bar Chart
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Last 14 Days',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  if (_selectedBarIndex != null &&
                      _selectedBarIndex! < last14Data.length)
                    Text(
                      '${last14Data[_selectedBarIndex!].day}: ${formatHabitValue(habit, last14Data[_selectedBarIndex!].value)}',
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        color: accent.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10.0),
              SizedBox(
                height: 144.0,
                child: GestureDetector(
                  onTapDown: (details) {
                    final box = context.findRenderObject() as RenderBox?;
                    if (box == null) return;
                    final chartWidth = box.size.width - 32.0;
                    if (chartWidth <= 0) return;
                    final idx = ((details.localPosition.dx / chartWidth) * 14)
                        .floor()
                        .clamp(0, 13);
                    setState(() => _selectedBarIndex = idx);
                  },
                  child: CustomPaint(
                    painter: _VolumeBarChartPainter(
                      data: last14Data,
                      primaryColor: accent.primary,
                      inactiveColor: isDark
                          ? AppColors.partialDarkFallback
                          : AppColors.slate300,
                      labelColor:
                          isDark ? AppColors.zinc400 : AppColors.zinc600,
                      targetValue: habit.trackingType == 'checkmark'
                          ? null
                          : habit.targetValue,
                      selectedIndex: _selectedBarIndex,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // 28-Day Read-Only History Grid
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '28-Day History',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    'Past days read-only',
                    style: TextStyle(
                      fontSize: 10.0,
                      color: textColor.withValues(alpha: 0.60),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              for (int row = 0; row < 4; row++) ...[
                if (row > 0) const SizedBox(height: 6.0),
                Row(
                  children: [
                    for (int col = 0; col < 7; col++) ...[
                      if (col > 0) const SizedBox(width: 6.0),
                      Expanded(
                        child: _HistoryDayTile(
                          cell: grid28Days[row * 7 + col],
                          accent: accent,
                          isDark: isDark,
                          textColor: textColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Routine Sub-Steps & Note
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Routine Steps & Note',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10.0),
              for (int idx = 0; idx < habit.subSteps.length; idx++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: SpringPressable(
                    pressedScale: 0.98,
                    onTap: () => ctrl.toggleSubStep(habit.id, idx),
                    child: Container(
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
                          Expanded(
                            child: Text(
                              habit.subSteps[idx],
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: checkedTodaySteps.contains(idx)
                                    ? FontWeight.w400
                                    : FontWeight.w500,
                                decoration: checkedTodaySteps.contains(idx)
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: textColor.withValues(
                                  alpha: checkedTodaySteps.contains(idx)
                                      ? 0.60
                                      : 1.0,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Container(
                            width: 20.0,
                            height: 20.0,
                            decoration: BoxDecoration(
                              color: checkedTodaySteps.contains(idx)
                                  ? accent.primary
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: checkedTodaySteps.contains(idx)
                                    ? Colors.transparent
                                    : textColor.withValues(alpha: 0.30),
                                width: 1.0,
                              ),
                            ),
                            child: checkedTodaySteps.contains(idx)
                                ? const Center(
                                    child: Icon(
                                      LucideIcons.check,
                                      size: 12.0,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: TextField(
                        controller: _stepController,
                        style: TextStyle(fontSize: 12.0, color: textColor),
                        decoration: InputDecoration.collapsed(
                          hintText:
                              'Add routine step${AppSymbols.ellipsis}',
                          hintStyle: TextStyle(
                            fontSize: 12.0,
                            color: textColor.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  SpringPressable(
                    onTap: () {
                      final txt = _stepController.text.trim();
                      if (txt.isEmpty) return;
                      ctrl.addSubStep(habit.id, txt);
                      _stepController.clear();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: accent.primary,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: const Text(
                        'Add',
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
              const SizedBox(height: 10.0),
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: accent.subTileBg(isDark),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: TextField(
                  controller: _notesController,
                  maxLines: 2,
                  onChanged: (txt) => ctrl.updateHabitNotes(habit.id, txt),
                  style: TextStyle(fontSize: 12.0, color: textColor),
                  decoration: InputDecoration.collapsed(
                    hintText: 'Habit note${AppSymbols.ellipsis}',
                    hintStyle: TextStyle(
                      fontSize: 12.0,
                      color: textColor.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color bgColor;
  final Color textColor;

  const _StatBox({
    required this.value,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.0,
              color: textColor.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryDayTile extends StatelessWidget {
  final ({String key, int dayNum, double ratio, bool isRest}) cell;
  final AppThemeSpec accent;
  final bool isDark;
  final Color textColor;

  const _HistoryDayTile({
    required this.cell,
    required this.accent,
    required this.isDark,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final done = cell.ratio >= 1.0;
    final partial = !done && cell.ratio > 0;
    final bgColor = done
        ? accent.primary
        : partial
            ? accent.darkSubTileBg
            : accent.subTileBg(isDark);

    return Container(
      height: 32.0,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Center(
        child: Text(
          '${cell.dayNum}',
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.w700,
            color: done
                ? Colors.white
                : partial
                    ? AppColors.darkTextPrimary
                    : textColor.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

class _VolumeBarChartPainter extends CustomPainter {
  final List<({String day, double value, bool done})> data;
  final Color primaryColor;
  final Color inactiveColor;
  final Color labelColor;
  final double? targetValue;
  final int? selectedIndex;

  _VolumeBarChartPainter({
    required this.data,
    required this.primaryColor,
    required this.inactiveColor,
    required this.labelColor,
    required this.targetValue,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const bottomLabelSpace = 18.0;
    final plotHeight = math.max(10.0, size.height - bottomLabelSpace);

    var maxVal = targetValue ?? 1.0;
    for (final d in data) {
      if (d.value > maxVal) maxVal = d.value;
    }
    if (maxVal <= 0) maxVal = 1.0;

    final slotWidth = size.width / data.length;
    final barWidth = math.max(4.0, slotWidth * 0.56);

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final barHeight = item.value > 0
          ? math.max(4.0, (item.value / maxVal) * (plotHeight - 8.0))
          : 2.0;
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final top = plotHeight - barHeight;

      final paint = Paint()
        ..color = item.done ? primaryColor : inactiveColor
        ..style = PaintingStyle.fill;

      if (selectedIndex == i) {
        paint.color = primaryColor;
      }

      final rrect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(6.0),
        topRight: const Radius.circular(6.0),
      );
      canvas.drawRRect(rrect, paint);

      if (i % 3 == 0 || i == data.length - 1) {
        final tp = TextPainter(
          text: TextSpan(
            text: item.day,
            style: TextStyle(fontSize: 9.5, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            (i * slotWidth + (slotWidth - tp.width) / 2)
                .clamp(0.0, size.width - tp.width),
            plotHeight + 4.0,
          ),
        );
      }
    }

    if (targetValue != null && targetValue! > 0) {
      final targetY =
          plotHeight - ((targetValue! / maxVal) * (plotHeight - 8.0));
      final dashPaint = Paint()
        ..color = primaryColor
        ..strokeWidth = 1.2;
      for (double x = 0; x < size.width; x += 6.0) {
        canvas.drawLine(
          Offset(x, targetY),
          Offset(math.min(x + 3.0, size.width), targetY),
          dashPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VolumeBarChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
