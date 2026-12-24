import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models_and_state.dart';
import 'theme_and_primitives.dart';

class CalendarScreen extends StatefulWidget {
  final HabitHubController controller;

  const CalendarScreen({
    super.key,
    required this.controller,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _monthOffset = 0;
  late String _selectedKey;

  @override
  void initState() {
    super.initState();
    _selectedKey = widget.controller.todayKey;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final todayKey = ctrl.todayKey;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final baseToday = parseDateKey(todayKey);
    final baseMonthDate = DateTime(
      baseToday.year,
      baseToday.month + _monthOffset,
      1,
    );
    final year = baseMonthDate.year;
    final month = baseMonthDate.month;
    final firstWeekday = weekdaySunZero(DateTime(year, month, 1));
    final daysInMonth = DateTime(year, month + 1, 0).day;

    final monthCells = <({
      String key,
      int day,
      double ratio,
      int doneCount,
      int dueCount,
    })?>[];
    for (int i = 0; i < firstWeekday; i++) {
      monthCells.add(null);
    }
    for (int d = 1; d <= daysInMonth; d++) {
      final k = toDateKey(DateTime(year, month, d));
      final due = ctrl.habits
          .where((h) => h.status == 'active' && isHabitScheduledOnDate(h, k))
          .toList();
      final doneCount = due
          .where((h) => getHabitDayCompletionRatio(h, ctrl.logs, k) >= 1.0)
          .length;
      final anyLog = (ctrl.logs[k]?.values ?? const [])
          .any((entries) => entries.isNotEmpty);
      final ratio = due.isNotEmpty
          ? doneCount / due.length
          : anyLog
              ? 0.5
              : 0.0;
      monthCells.add((
        key: k,
        day: d,
        ratio: ratio,
        doneCount: doneCount,
        dueCount: due.length,
      ));
    }
    while (monthCells.length % 7 != 0) {
      monthCells.add(null);
    }

    var fullDays = 0;
    var partialDays = 0;
    for (final c in monthCells) {
      if (c == null) continue;
      if (c.ratio >= 1.0) {
        fullDays += 1;
      } else if (c.ratio > 0.0) {
        partialDays += 1;
      }
    }

    final dueSelected = ctrl.habits
        .where(
          (h) => h.status == 'active' && isHabitScheduledOnDate(h, _selectedKey),
        )
        .toList();

    final rowCount = monthCells.length ~/ 7;
    final monthLabel = DateFormat('MMMM yyyy').format(baseMonthDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Month Calendar Card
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
                  SpringPressable(
                    onTap: () => setState(() => _monthOffset -= 1),
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Icon(
                        LucideIcons.chevronLeft,
                        size: 16.0,
                        color: textColor,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        monthLabel,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      if (_monthOffset != 0) ...[
                        const SizedBox(height: 2.0),
                        SpringPressable(
                          onTap: () => setState(() {
                            _monthOffset = 0;
                            _selectedKey = todayKey;
                          }),
                          child: Text(
                            'Jump to Today',
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w700,
                              color: accent.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SpringPressable(
                    onTap: () => setState(() => _monthOffset += 1),
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Icon(
                        LucideIcons.chevronRight,
                        size: 16.0,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // Monthly Summary Strip
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$fullDays',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w800,
                              color: accent.primary,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            '100% Days',
                            style: TextStyle(
                              fontSize: 10.0,
                              color: textColor.withValues(alpha: 0.70),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$partialDays',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            'Partial Days',
                            style: TextStyle(
                              fontSize: 10.0,
                              color: textColor.withValues(alpha: 0.70),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),

              // Weekday Headers
              Row(
                children: [
                  for (final w in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                    Expanded(
                      child: Center(
                        child: Text(
                          w,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w700,
                            color: textColor.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8.0),

              // Theme-Clear Calendar Date Grid
              for (int r = 0; r < rowCount; r++) ...[
                if (r > 0) const SizedBox(height: 6.0),
                Row(
                  children: [
                    for (int c = 0; c < 7; c++) ...[
                      if (c > 0) const SizedBox(width: 6.0),
                      Expanded(
                        child: _CalendarDateCell(
                          cell: monthCells[r * 7 + c],
                          selectedKey: _selectedKey,
                          todayKey: todayKey,
                          accent: accent,
                          isDark: isDark,
                          textColor: textColor,
                          onSelect: (k) => setState(() => _selectedKey = k),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 12.0),

              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(
                    dotColor: accent.primary,
                    isOutline: false,
                    label: 'Complete',
                    textColor: textColor,
                  ),
                  const SizedBox(width: 16.0),
                  _LegendItem(
                    dotColor: accent.primary,
                    isOutline: true,
                    label: 'Partial',
                    textColor: textColor,
                  ),
                  const SizedBox(width: 16.0),
                  _LegendItem(
                    dotColor: accent.subTileBg(isDark),
                    isOutline: false,
                    label: 'Scheduled',
                    textColor: textColor.withValues(alpha: 0.70),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Selected Date Breakdown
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
                    _selectedKey == todayKey ? 'Today' : _selectedKey,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    _selectedKey == todayKey ? 'Live' : 'Read-only history',
                    style: TextStyle(
                      fontSize: 10.0,
                      color: textColor.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              if (dueSelected.isEmpty)
                Text(
                  'No habits scheduled on this date.',
                  style: TextStyle(
                    fontSize: 12.0,
                    color: textColor.withValues(alpha: 0.65),
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < dueSelected.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8.0),
                      _SelectedDayHabitTile(
                        habit: dueSelected[i],
                        entries:
                            ctrl.logs[_selectedKey]?[dueSelected[i].id] ??
                                const [],
                        total: getHabitDayAmount(
                          ctrl.logs,
                          _selectedKey,
                          dueSelected[i].id,
                        ),
                        done: getHabitDayCompletionRatio(
                              dueSelected[i],
                              ctrl.logs,
                              _selectedKey,
                            ) >=
                            1.0,
                        use24h: ctrl.settings.use24h,
                        accent: accent,
                        isDark: isDark,
                        textColor: textColor,
                        onOpenDetails: () =>
                            ctrl.openHabitDetails(dueSelected[i].id),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CalendarDateCell extends StatelessWidget {
  final ({
    String key,
    int day,
    double ratio,
    int doneCount,
    int dueCount,
  })? cell;
  final String selectedKey;
  final String todayKey;
  final AppThemeSpec accent;
  final bool isDark;
  final Color textColor;
  final ValueChanged<String> onSelect;

  const _CalendarDateCell({
    required this.cell,
    required this.selectedKey,
    required this.todayKey,
    required this.accent,
    required this.isDark,
    required this.textColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final c = cell;
    if (c == null) return const SizedBox(height: 36.0);

    final isFull = c.ratio >= 1.0;
    final isPartial = !isFull && c.ratio > 0.0;
    final isSelected = c.key == selectedKey;
    final isToday = c.key == todayKey;

    final borderColor = isSelected
        ? (isDark ? Colors.white : AppColors.lightTextPrimary)
        : isPartial
            ? accent.primary
            : accent.cardBorder(isDark);

    return SpringPressable(
      onTap: () => onSelect(c.key),
      child: Container(
        height: 36.0,
        decoration: BoxDecoration(
          color: isFull ? accent.primary : accent.subTileBg(isDark),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: borderColor,
            width: isSelected || isPartial ? 1.5 : 1.0,
          ),
          boxShadow: isToday
              ? [
                  BoxShadow(
                    color: accent.primary.withValues(alpha: 0.35),
                    blurRadius: 4.0,
                    spreadRadius: 0.5,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            '${c.day}',
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w700,
              color: isFull ? Colors.white : textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color dotColor;
  final bool isOutline;
  final String label;
  final Color textColor;

  const _LegendItem({
    required this.dotColor,
    required this.isOutline,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.0,
          height: 10.0,
          decoration: BoxDecoration(
            color: isOutline ? Colors.transparent : dotColor,
            shape: BoxShape.circle,
            border: isOutline
                ? Border.all(color: dotColor, width: 2.0)
                : null,
          ),
        ),
        const SizedBox(width: 6.0),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _SelectedDayHabitTile extends StatelessWidget {
  final HabitItem habit;
  final List<HabitLogEntry> entries;
  final double total;
  final bool done;
  final bool use24h;
  final AppThemeSpec accent;
  final bool isDark;
  final Color textColor;
  final VoidCallback onOpenDetails;

  const _SelectedDayHabitTile({
    required this.habit,
    required this.entries,
    required this.total,
    required this.done,
    required this.use24h,
    required this.accent,
    required this.isDark,
    required this.textColor,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    final valueLabel = habit.trackingType == 'checkmark'
        ? (done ? 'Done' : 'Pending')
        : '${formatHabitValue(habit, total)} / ${formatHabitValue(habit, habit.targetValue)}';

    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: accent.subTileBg(isDark),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: SpringPressable(
                  onTap: onOpenDetails,
                  child: Text(
                    habit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                valueLabel,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  color: done ? accent.primary : textColor,
                ),
              ),
            ],
          ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 6.0),
            Wrap(
              spacing: 4.0,
              runSpacing: 4.0,
              children: [
                for (final e in entries)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 2.0,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.black.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      '${formatTimeDisplay(e.time, use24h)} (+${formatHabitValue(habit, e.amount)})',
                      style: TextStyle(fontSize: 10.0, color: textColor),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class InsightsScreen extends StatefulWidget {
  final HabitHubController controller;

  const InsightsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _rangeDays = 14;
  int? _selectedPointIndex;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final todayKey = ctrl.todayKey;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final trendData = List.generate(_rangeDays, (idx) {
      final k = addDaysToKey(todayKey, idx - (_rangeDays - 1));
      final due = ctrl.habits
          .where((h) => h.status == 'active' && isHabitScheduledOnDate(h, k))
          .toList();
      final avgRatio = due.isNotEmpty
          ? due.fold<double>(
                0.0,
                (sum, h) => sum + getHabitDayCompletionRatio(h, ctrl.logs, k),
              ) /
              due.length
          : 0.0;
      return (label: k.substring(5), pct: (avgRatio * 100).round());
    });

    final avgCompletion = trendData.isNotEmpty
        ? (trendData.fold<int>(0, (s, d) => s + d.pct) / trendData.length)
            .round()
        : 0;

    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final sumBuckets = List.filled(7, 0.0);
    final countBuckets = List.filled(7, 0);

    for (int offset = -27; offset <= 0; offset++) {
      final k = addDaysToKey(todayKey, offset);
      final dow = weekdaySunZero(parseDateKey(k));
      final due = ctrl.habits
          .where((h) => h.status == 'active' && isHabitScheduledOnDate(h, k))
          .toList();
      if (due.isNotEmpty) {
        final dayAvg = due.fold<double>(
              0.0,
              (s, h) => s + getHabitDayCompletionRatio(h, ctrl.logs, k),
            ) /
            due.length;
        sumBuckets[dow] += dayAvg * 100.0;
        countBuckets[dow] += 1;
      }
    }

    final weekdayStats = List.generate(7, (i) {
      final pct =
          countBuckets[i] > 0 ? (sumBuckets[i] / countBuckets[i]).round() : 0;
      return (day: dayNames[i], pct: pct);
    });

    final activeHabits =
        ctrl.habits.where((h) => h.status == 'active').toList();
    final habitRankings = activeHabits.map((h) {
      var totalRatio = 0.0;
      var daysCount = 0;
      for (int offset = -13; offset <= 0; offset++) {
        final k = addDaysToKey(todayKey, offset);
        if (isHabitScheduledOnDate(h, k)) {
          totalRatio += getHabitDayCompletionRatio(h, ctrl.logs, k);
          daysCount += 1;
        }
      }
      final rate =
          daysCount > 0 ? ((totalRatio / daysCount) * 100).round() : 0;
      return (habit: h, rate: rate);
    }).toList()
      ..sort((a, b) => b.rate.compareTo(a.rate));

    final bestHabit = habitRankings.isNotEmpty ? habitRankings.first : null;
    final focusHabit = habitRankings.length > 1 ? habitRankings.last : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Consistency Rate & Area Chart Card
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consistency Rate',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Row(
                        children: [
                          Text(
                            '$avgCompletion%',
                            style: TextStyle(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w800,
                              color: accent.primary,
                            ),
                          ),
                          if (_selectedPointIndex != null &&
                              _selectedPointIndex! < trendData.length) ...[
                            const SizedBox(width: 8.0),
                            Text(
                              '(${trendData[_selectedPointIndex!].label}: ${trendData[_selectedPointIndex!].pct}%)',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: textColor.withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final d in const [7, 14, 30]) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: SpringPressable(
                            onTap: () => setState(() {
                              _rangeDays = d;
                              _selectedPointIndex = null;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: _rangeDays == d
                                    ? accent.primary
                                    : accent.subTileBg(isDark),
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Text(
                                '${d}D',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: _rangeDays == d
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
                ],
              ),
              const SizedBox(height: 12.0),
              SizedBox(
                height: 160.0,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      onTapDown: (details) {
                        if (constraints.maxWidth <= 0 || trendData.isEmpty) {
                          return;
                        }
                        final idx = ((details.localPosition.dx /
                                    constraints.maxWidth) *
                                trendData.length)
                            .floor()
                            .clamp(0, trendData.length - 1);
                        setState(() => _selectedPointIndex = idx);
                      },
                      child: CustomPaint(
                        size: Size(constraints.maxWidth, 160.0),
                        painter: _ConsistencyAreaChartPainter(
                          data: trendData,
                          primaryColor: accent.primary,
                          labelColor:
                              isDark ? AppColors.zinc400 : AppColors.zinc600,
                          selectedIndex: _selectedPointIndex,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Weekday Consistency (28d)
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
                'Weekday Consistency (28d)',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10.0),
              SizedBox(
                height: 96.0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < weekdayStats.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6.0),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${weekdayStats[i].pct}%',
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Container(
                              height: math.max(
                                8.0,
                                (weekdayStats[i].pct / 100.0) * 56.0,
                              ),
                              decoration: BoxDecoration(
                                color: weekdayStats[i].pct >= 75
                                    ? accent.primary
                                    : accent.subTileBg(isDark),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8.0),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              weekdayStats[i].day,
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w600,
                                color: textColor.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // Top & Needs Focus Habits
        if (bestHabit != null || focusHabit != null) ...[
          const SizedBox(height: 14.0),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bestHabit != null)
                  Expanded(
                    child: SpringPressable(
                      onTap: () => ctrl.openHabitDetails(bestHabit.habit.id),
                      child: Container(
                        padding: const EdgeInsets.all(14.0),
                        decoration: BoxDecoration(
                          color: accent.cardBg(isDark),
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(
                            color: accent.cardBorder(isDark),
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.trendingUp,
                                  size: 11.0,
                                  color: accent.primary,
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  'TOP HABIT',
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w700,
                                    color: textColor.withValues(alpha: 0.60),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              bestHabit.habit.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '${bestHabit.rate}%',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w800,
                                color: accent.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (bestHabit != null && focusHabit != null)
                  const SizedBox(width: 10.0),
                if (focusHabit != null)
                  Expanded(
                    child: SpringPressable(
                      onTap: () => ctrl.openHabitDetails(focusHabit.habit.id),
                      child: Container(
                        padding: const EdgeInsets.all(14.0),
                        decoration: BoxDecoration(
                          color: accent.cardBg(isDark),
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(
                            color: accent.cardBorder(isDark),
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEEDS FOCUS',
                              style: TextStyle(
                                fontSize: 10.0,
                                fontWeight: FontWeight.w700,
                                color: textColor.withValues(alpha: 0.60),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              focusHabit.habit.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              '${focusHabit.rate}%',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w800,
                                color: textColor.withValues(alpha: 0.80),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ConsistencyAreaChartPainter extends CustomPainter {
  final List<({String label, int pct})> data;
  final Color primaryColor;
  final Color labelColor;
  final int? selectedIndex;

  _ConsistencyAreaChartPainter({
    required this.data,
    required this.primaryColor,
    required this.labelColor,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const bottomLabelSpace = 18.0;
    const topPad = 8.0;
    final plotHeight = math.max(12.0, size.height - bottomLabelSpace - topPad);

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? size.width / 2
          : (i / (data.length - 1)) * size.width;
      final y = topPad + plotHeight * (1.0 - (data[i].pct / 100.0));
      points.add(Offset(x, y));
    }

    final areaPath = Path()..moveTo(points.first.dx, topPad + plotHeight);
    for (final pt in points) {
      areaPath.lineTo(pt.dx, pt.dy);
    }
    areaPath.lineTo(points.last.dx, topPad + plotHeight);
    areaPath.close();

    final fillPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, fillPaint);

    final strokePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      strokePath.lineTo(points[i].dx, points[i].dy);
    }
    final linePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(strokePath, linePaint);

    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < points.length) {
      final selPt = points[selectedIndex!];
      canvas.drawCircle(
        selPt,
        4.5,
        Paint()..color = primaryColor,
      );
      canvas.drawCircle(
        selPt,
        2.0,
        Paint()..color = Colors.white,
      );
    }

    final step = math.max(1, (data.length / 5).floor());
    for (int i = 0; i < data.length; i += step) {
      final tp = TextPainter(
        text: TextSpan(
          text: data[i].label,
          style: TextStyle(fontSize: 9.5, color: labelColor),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          (points[i].dx - tp.width / 2).clamp(0.0, size.width - tp.width),
          topPad + plotHeight + 4.0,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConsistencyAreaChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

class RoutinePacksScreen extends StatelessWidget {
  final HabitHubController controller;

  const RoutinePacksScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(LucideIcons.sparkles, size: 16.0, color: accent.primary),
            const SizedBox(width: 8.0),
            Text(
              'Routine Packs',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        for (int i = 0; i < kRoutinePacks.length; i++) ...[
          if (i > 0) const SizedBox(height: 12.0),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kRoutinePacks[i].title,
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            kRoutinePacks[i].subtitle,
                            style: TextStyle(
                              fontSize: 12.0,
                              color: textColor.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    SpringPressable(
                      onTap: () => controller.addPackHabits(kRoutinePacks[i]),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.primary,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: const Text(
                          'Use Pack',
                          maxLines: 1,
                          softWrap: false,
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
                Wrap(
                  spacing: 6.0,
                  runSpacing: 6.0,
                  children: [
                    for (final h in kRoutinePacks[i].habits)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          '${h.title} (${h.trackingType == 'checkmark' ? 'Done' : '${formatCompactNumber(h.targetValue)} ${h.unit}'})',
                          style: TextStyle(fontSize: 11.0, color: textColor),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class JournalScreen extends StatefulWidget {
  final HabitHubController controller;

  const JournalScreen({
    super.key,
    required this.controller,
  });

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late String _mood;
  late final TextEditingController _reflectionController;

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.journals[widget.controller.todayKey];
    _mood = existing?.mood ?? 'Focused';
    _reflectionController =
        TextEditingController(text: existing?.reflection ?? '');
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Container(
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
                'Today Journal',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              Text(
                ctrl.todayKey,
                style: TextStyle(
                  fontSize: 11.0,
                  color: textColor.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Wrap(
            spacing: 6.0,
            runSpacing: 6.0,
            children: [
              for (final m in const ['Focused', 'Energized', 'Calm', 'Tired'])
                SpringPressable(
                  onTap: () => setState(() => _mood = m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    decoration: BoxDecoration(
                      color: _mood == m
                          ? accent.primary
                          : accent.subTileBg(isDark),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Text(
                      m,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: _mood == m
                            ? Colors.white
                            : textColor.withValues(alpha: 0.80),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: accent.subTileBg(isDark),
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: TextField(
              controller: _reflectionController,
              maxLines: 5,
              style: TextStyle(fontSize: 12.0, color: textColor),
              decoration: InputDecoration.collapsed(
                hintText: 'How did today go? (Today only)',
                hintStyle: TextStyle(
                  fontSize: 12.0,
                  color: textColor.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12.0),
          SpringPressable(
            onTap: () =>
                ctrl.saveTodayJournal(_mood, _reflectionController.text),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              decoration: BoxDecoration(
                color: accent.primary,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: const Center(
                child: Text(
                  'Save Today Entry',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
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

class SettingsScreen extends StatelessWidget {
  final HabitHubController controller;

  const SettingsScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final prefItems = [
      (
        label: 'Dark Mode',
        value: controller.settings.darkMode,
        onToggle: (bool v) => controller.updateSettings(darkMode: v),
      ),
      (
        label: 'Notifications & Alarms',
        value: controller.settings.notificationsEnabled,
        onToggle: (bool v) =>
            controller.updateSettings(notificationsEnabled: v),
      ),
      (
        label: 'Sound Effects',
        value: controller.settings.soundEnabled,
        onToggle: (bool v) => controller.updateSettings(soundEnabled: v),
      ),
      (
        label: 'Haptic Vibration',
        value: controller.settings.hapticsEnabled,
        onToggle: (bool v) => controller.updateSettings(hapticsEnabled: v),
      ),
      (
        label: '24-Hour Time Format',
        value: controller.settings.use24h,
        onToggle: (bool v) => controller.updateSettings(use24h: v),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Theme Palette Selector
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
                'Theme Palette',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  for (int i = 0; i < AppThemes.order.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8.0),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final id = AppThemes.order[i];
                          final spec = AppThemes.byId(id);
                          final active = accent.id == id;
                          return SpringPressable(
                            onTap: () =>
                                controller.updateSettings(themeId: id),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10.0),
                              decoration: BoxDecoration(
                                color: accent.subTileBg(isDark),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: active
                                      ? textColor
                                      : Colors.transparent,
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 20.0,
                                    height: 20.0,
                                    decoration: BoxDecoration(
                                      color: spec.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    spec.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: textColor.withValues(
                                        alpha: active ? 1.0 : 0.80,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Preferences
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
                'Preferences',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12.0),
              for (int i = 0; i < prefItems.length; i++) ...[
                if (i > 0) const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      prefItems[i].label,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    SpringPressable(
                      onTap: () => prefItems[i].onToggle(!prefItems[i].value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44.0,
                        height: 24.0,
                        padding: const EdgeInsets.all(2.0),
                        decoration: BoxDecoration(
                          color: prefItems[i].value
                              ? accent.primary
                              : isDark
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : Colors.black.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999.0),
                        ),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 180),
                          alignment: prefItems[i].value
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 20.0,
                            height: 20.0,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14.0),

        // Quick Tools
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
                'Tools',
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: SpringPressable(
                      onTap: () => controller.setSubScreen('packs'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.layers,
                              size: 14.0,
                              color: accent.primary,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              'Routine Packs',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: SpringPressable(
                      onTap: () => controller.setSubScreen('journal'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.bookOpen,
                              size: 14.0,
                              color: accent.primary,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              'Daily Journal',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ],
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

        // Reset Data
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: accent.cardBg(isDark),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: accent.cardBorder(isDark), width: 1.0),
          ),
          child: SpringPressable(
            onTap: controller.resetAllData,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              decoration: BoxDecoration(
                color: AppColors.rose500.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: const Center(
                child: Text(
                  'Reset Habit Hub Data',
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.rose500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
