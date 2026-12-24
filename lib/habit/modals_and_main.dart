import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'calendar_insights_subscreens.dart';
import 'habits_and_details_screens.dart';
import 'models_and_state.dart';
import 'theme_and_primitives.dart';
import 'today_screen.dart';

class HabitFormDialog extends StatefulWidget {
  final HabitItem? editingHabit;
  final HabitHubController controller;

  const HabitFormDialog({
    super.key,
    required this.editingHabit,
    required this.controller,
  });

  @override
  State<HabitFormDialog> createState() => _HabitFormDialogState();
}

class _HabitFormDialogState extends State<HabitFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;
  late final TextEditingController _quickController;
  late final TextEditingController _intervalController;

  late String _category;
  late String _routine;
  late String _icon;
  late String _trackingType;
  late String _scheduleType;
  late List<int> _weekdays;
  late String _reminderMode;
  late List<String> _reminderTimes;
  bool _showIconPicker = false;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    final edit = widget.editingHabit;
    _titleController = TextEditingController(text: edit?.title ?? '');
    _category = edit?.category ?? 'Health';
    _routine = edit?.routine ?? 'morning';
    _icon = edit?.icon ?? 'droplets';
    _trackingType = edit?.trackingType ?? 'counter';
    _targetController = TextEditingController(
      text: edit != null ? formatCompactNumber(edit.targetValue) : '10',
    );
    _unitController = TextEditingController(text: edit?.unit ?? 'glasses');
    _quickController = TextEditingController(
      text: (edit?.quickIncrements ?? const [1.0, 2.0])
          .map(formatCompactNumber)
          .join(', '),
    );
    _scheduleType = edit?.scheduleType ?? 'daily';
    _weekdays = List<int>.from(edit?.weekdays ?? const [0, 1, 2, 3, 4, 5, 6]);
    _intervalController =
        TextEditingController(text: '${edit?.intervalDays ?? 2}');
    _reminderMode = edit?.reminderMode ?? 'off';
    _reminderTimes = (edit != null && edit.reminderMode != 'off')
        ? (edit.reminderTimes.isNotEmpty
            ? List<String>.from(edit.reminderTimes)
            : ['08:00'])
        : <String>[];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    _quickController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  void _handleTrackingChange(String nextType) {
    setState(() {
      _trackingType = nextType;
      if (nextType == 'timer') {
        _targetController.text = '10';
        _unitController.text = 'mins';
        _quickController.text = '5, 10';
      } else if (nextType == 'counter') {
        _targetController.text = '10';
        _unitController.text = 'glasses';
        _quickController.text = '1, 2';
      } else {
        _targetController.text = '1';
        _unitController.text = 'done';
        _quickController.text = '1';
      }
    });
  }

  Future<void> _pickReminderTime(int idx) async {
    final parts = _reminderTimes[idx].split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        _reminderTimes[idx] = '$hh:$mm';
      });
    }
  }

  void _handleSubmit() {
    final cleanTitle = _titleController.text.trim();
    if (cleanTitle.isEmpty) {
      setState(() => _errorMsg = 'Please enter a habit name.');
      return;
    }
    final parsedTarget = _trackingType == 'checkmark'
        ? 1.0
        : math.max(0.1, double.tryParse(_targetController.text.trim()) ?? 1.0);

    final parsedQuick = _quickController.text
        .split(',')
        .map((s) => double.tryParse(s.trim()))
        .whereType<double>()
        .where((n) => !n.isNaN && n > 0)
        .toList();

    final parsedInterval =
        math.max(1, int.tryParse(_intervalController.text.trim()) ?? 2);

    final edit = widget.editingHabit;
    final payload = HabitItem(
      id: edit?.id ?? '',
      title: cleanTitle,
      category: _category,
      routine: _routine,
      icon: _icon,
      trackingType: _trackingType,
      targetValue: parsedTarget,
      unit: _trackingType == 'checkmark'
          ? 'done'
          : (_unitController.text.trim().isNotEmpty
              ? _unitController.text.trim()
              : 'units'),
      quickIncrements: parsedQuick.isNotEmpty ? parsedQuick : const [1.0],
      scheduleType: _scheduleType,
      weekdays: _weekdays.isNotEmpty
          ? List<int>.from(_weekdays)
          : const [0, 1, 2, 3, 4, 5, 6],
      intervalDays: parsedInterval,
      startDate: edit?.startDate ?? widget.controller.todayKey,
      status: edit?.status ?? 'active',
      notes: edit?.notes ?? '',
      subSteps: edit?.subSteps ?? const [],
      reminderMode: _reminderMode,
      reminderTimes: _reminderMode == 'off'
          ? const []
          : _reminderTimes.where((t) => t.isNotEmpty).toList(),
    );

    widget.controller.saveHabit(payload, editingId: edit?.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 12.0 + viewInsetsBottom),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.0, maxHeight: maxHeight),
              child: Container(
                decoration: BoxDecoration(
                  color: accent.cardBg(isDark),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(
                    color: accent.cardBorder(isDark),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 24.0,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.editingHabit != null
                                ? 'Edit Habit'
                                : 'New Habit',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          SpringPressable(
                            onTap: () => Navigator.of(context).pop(),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(
                                LucideIcons.x,
                                size: 18.0,
                                color: textColor.withValues(alpha: 0.70),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_errorMsg.isNotEmpty) ...[
                        const SizedBox(height: 8.0),
                        Text(
                          _errorMsg,
                          style: const TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.rose500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12.0),

                      // Habit Name + Icon Picker Trigger
                      Text(
                        'Habit Name',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.70),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Row(
                        children: [
                          SpringPressable(
                            onTap: () => setState(
                              () => _showIconPicker = !_showIconPicker,
                            ),
                            child: Container(
                              width: 40.0,
                              height: 40.0,
                              decoration: BoxDecoration(
                                color: accent.primary,
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Center(
                                child: HabitIcon(
                                  iconKey: _icon,
                                  size: 18.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 10.0,
                              ),
                              decoration: BoxDecoration(
                                color: accent.subTileBg(isDark),
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: TextField(
                                controller: _titleController,
                                onChanged: (_) {
                                  if (_errorMsg.isNotEmpty) {
                                    setState(() => _errorMsg = '');
                                  }
                                },
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                                decoration: InputDecoration.collapsed(
                                  hintText:
                                      'e.g., Drink Water, 10-Min Yoga, 2000 Steps',
                                  hintStyle: TextStyle(
                                    fontSize: 12.0,
                                    color: textColor.withValues(alpha: 0.45),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (_showIconPicker) ...[
                        const SizedBox(height: 8.0),
                        Container(
                          padding: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            color: accent.subTileBg(isDark),
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'PICK AN ICON',
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                      color: textColor.withValues(alpha: 0.70),
                                    ),
                                  ),
                                  SpringPressable(
                                    onTap: () =>
                                        setState(() => _showIconPicker = false),
                                    child: Text(
                                      'Done',
                                      style: TextStyle(
                                        fontSize: 10.0,
                                        fontWeight: FontWeight.w700,
                                        color: textColor.withValues(alpha: 0.70),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8.0),
                              Wrap(
                                spacing: 6.0,
                                runSpacing: 6.0,
                                children: [
                                  for (final k in HabitIcons.registry.keys)
                                    SpringPressable(
                                      onTap: () => setState(() {
                                        _icon = k;
                                        _showIconPicker = false;
                                      }),
                                      child: Container(
                                        width: 38.0,
                                        height: 36.0,
                                        decoration: BoxDecoration(
                                          color: _icon == k
                                              ? accent.primary
                                              : isDark
                                                  ? Colors.white
                                                      .withValues(alpha: 0.10)
                                                  : Colors.black
                                                      .withValues(alpha: 0.08),
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                        child: Center(
                                          child: HabitIcon(
                                            iconKey: k,
                                            size: 16.0,
                                            color: _icon == k
                                                ? Colors.white
                                                : textColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14.0),

                      // Tracking Mode
                      Text(
                        'Tracking Type',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.70),
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Row(
                        children: [
                          for (final m in const [
                            (id: 'counter', label: 'Counter'),
                            (id: 'timer', label: 'Timer'),
                            (id: 'checkmark', label: 'Checkmark'),
                          ]) ...[
                            if (m.id != 'counter') const SizedBox(width: 6.0),
                            Expanded(
                              child: SpringPressable(
                                onTap: () => _handleTrackingChange(m.id),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: _trackingType == m.id
                                        ? accent.primary
                                        : accent.subTileBg(isDark),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Center(
                                    child: Text(
                                      m.label,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w700,
                                        color: _trackingType == m.id
                                            ? Colors.white
                                            : textColor.withValues(alpha: 0.80),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      if (_trackingType != 'checkmark') ...[
                        const SizedBox(height: 12.0),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Daily Target',
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w600,
                                      color: textColor.withValues(alpha: 0.70),
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0,
                                      vertical: 8.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.subTileBg(isDark),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    child: TextField(
                                      controller: _targetController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                      ),
                                      decoration:
                                          const InputDecoration.collapsed(
                                        hintText: '10',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unit',
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w600,
                                      color: textColor.withValues(alpha: 0.70),
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0,
                                      vertical: 8.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.subTileBg(isDark),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    child: TextField(
                                      controller: _unitController,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                      decoration: InputDecoration.collapsed(
                                        hintText: 'glasses, steps, mins',
                                        hintStyle: TextStyle(
                                          fontSize: 12.0,
                                          color:
                                              textColor.withValues(alpha: 0.45),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12.0),
                        Text(
                          'Quick Chips (comma separated)',
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: textColor.withValues(alpha: 0.70),
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            color: accent.subTileBg(isDark),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: TextField(
                            controller: _quickController,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                            decoration: InputDecoration.collapsed(
                              hintText: '1, 2 or 500, 1000',
                              hintStyle: TextStyle(
                                fontSize: 12.0,
                                color: textColor.withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12.0),

                      // Category & Routine Floating Dropdowns
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Category',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: textColor.withValues(alpha: 0.70),
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                AppFloatingDropdown<String>(
                                  value: _category,
                                  options: [
                                    for (final c in kHabitCategories)
                                      AppDropdownOption(value: c, label: c),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _category = v),
                                  backgroundColor: accent.subTileBg(isDark),
                                  surfaceColor: accent.cardBg(isDark),
                                  borderColor: accent.cardBorder(isDark),
                                  accentColor: accent.primary,
                                  textColor: textColor,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Time of Day',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: textColor.withValues(alpha: 0.70),
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                AppFloatingDropdown<String>(
                                  value: _routine,
                                  options: const [
                                    AppDropdownOption(
                                      value: 'morning',
                                      label: 'Morning',
                                    ),
                                    AppDropdownOption(
                                      value: 'afternoon',
                                      label: 'Afternoon',
                                    ),
                                    AppDropdownOption(
                                      value: 'evening',
                                      label: 'Evening',
                                    ),
                                    AppDropdownOption(
                                      value: 'anytime',
                                      label: 'Anytime',
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _routine = v),
                                  backgroundColor: accent.subTileBg(isDark),
                                  surfaceColor: accent.cardBg(isDark),
                                  borderColor: accent.cardBorder(isDark),
                                  accentColor: accent.primary,
                                  textColor: textColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),

                      // Schedule
                      Text(
                        'Schedule',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.70),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Row(
                        children: [
                          for (final s in const [
                            (id: 'daily', label: 'Every Day'),
                            (id: 'weekdays', label: 'Weekdays'),
                            (id: 'interval', label: 'Every X Days'),
                          ]) ...[
                            if (s.id != 'daily') const SizedBox(width: 6.0),
                            Expanded(
                              child: SpringPressable(
                                onTap: () =>
                                    setState(() => _scheduleType = s.id),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6.0),
                                  decoration: BoxDecoration(
                                    color: _scheduleType == s.id
                                        ? accent.primary
                                        : accent.subTileBg(isDark),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Center(
                                    child: Text(
                                      s.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: _scheduleType == s.id
                                            ? Colors.white
                                            : textColor.withValues(alpha: 0.80),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      if (_scheduleType == 'weekdays') ...[
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            for (int idx = 0; idx < 7; idx++) ...[
                              if (idx > 0) const SizedBox(width: 4.0),
                              Expanded(
                                child: SpringPressable(
                                  onTap: () {
                                    setState(() {
                                      if (_weekdays.contains(idx)) {
                                        _weekdays.remove(idx);
                                      } else {
                                        _weekdays.add(idx);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _weekdays.contains(idx)
                                          ? accent.primary
                                          : accent.subTileBg(isDark),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Center(
                                      child: Text(
                                        const [
                                          'S',
                                          'M',
                                          'T',
                                          'W',
                                          'T',
                                          'F',
                                          'S',
                                        ][idx],
                                        style: TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w700,
                                          color: _weekdays.contains(idx)
                                              ? Colors.white
                                              : textColor.withValues(
                                                  alpha: 0.70,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],

                      if (_scheduleType == 'interval') ...[
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            Text(
                              'Repeat every',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: textColor.withValues(alpha: 0.70),
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Container(
                              width: 64.0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: accent.subTileBg(isDark),
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: TextField(
                                controller: _intervalController,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                                decoration:
                                    const InputDecoration.collapsed(hintText: '2'),
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              'days',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: textColor.withValues(alpha: 0.70),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12.0),

                      // Alert Mode
                      Text(
                        'Alert Mode',
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.70),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Row(
                        children: [
                          for (final rm in const [
                            (id: 'notification', label: 'Notification'),
                            (id: 'alarm', label: 'Alarm'),
                            (id: 'off', label: 'Off'),
                          ]) ...[
                            if (rm.id != 'notification')
                              const SizedBox(width: 6.0),
                            Expanded(
                              child: SpringPressable(
                                onTap: () {
                                  setState(() {
                                    _reminderMode = rm.id;
                                    if (rm.id == 'off') {
                                      _reminderTimes = [];
                                    } else if (_reminderTimes.isEmpty) {
                                      _reminderTimes = ['08:00'];
                                    }
                                  });
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6.0),
                                  decoration: BoxDecoration(
                                    color: _reminderMode == rm.id
                                        ? accent.primary
                                        : accent.subTileBg(isDark),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Center(
                                    child: Text(
                                      rm.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: _reminderMode == rm.id
                                            ? Colors.white
                                            : textColor.withValues(alpha: 0.80),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      if (_reminderMode != 'off') ...[
                        const SizedBox(height: 8.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Alert Times',
                              style: TextStyle(
                                fontSize: 11.0,
                                color: textColor.withValues(alpha: 0.70),
                              ),
                            ),
                            if (_reminderTimes.length < 4)
                              SpringPressable(
                                onTap: () => setState(
                                  () => _reminderTimes.add('13:00'),
                                ),
                                child: Text(
                                  '+ Add Time',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w700,
                                    color: accent.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        Wrap(
                          spacing: 6.0,
                          runSpacing: 6.0,
                          children: [
                            for (int idx = 0;
                                idx < _reminderTimes.length;
                                idx++)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SpringPressable(
                                    onTap: () => _pickReminderTime(idx),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                        vertical: 6.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.subTileBg(isDark),
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                      child: Text(
                                        formatTimeDisplay(
                                          _reminderTimes[idx],
                                          ctrl.settings.use24h,
                                        ),
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_reminderTimes.length > 1)
                                    SpringPressable(
                                      onTap: () => setState(
                                        () => _reminderTimes.removeAt(idx),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4.0),
                                        child: Icon(
                                          LucideIcons.x,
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
                      const SizedBox(height: 14.0),

                      // Submit Button
                      SpringPressable(
                        onTap: _handleSubmit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          decoration: BoxDecoration(
                            color: accent.primary,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Center(
                            child: Text(
                              widget.editingHabit != null
                                  ? 'Save Changes'
                                  : 'Create Habit',
                              style: const TextStyle(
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomLogEntryDialog extends StatefulWidget {
  final HabitItem habit;
  final HabitLogEntry? editingEntry;
  final HabitHubController controller;

  const CustomLogEntryDialog({
    super.key,
    required this.habit,
    required this.editingEntry,
    required this.controller,
  });

  @override
  State<CustomLogEntryDialog> createState() => _CustomLogEntryDialogState();
}

class _CustomLogEntryDialogState extends State<CustomLogEntryDialog> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _time24;

  @override
  void initState() {
    super.initState();
    final edit = widget.editingEntry;
    final defaultAmt = edit != null
        ? edit.amount
        : (widget.habit.quickIncrements.isNotEmpty
            ? widget.habit.quickIncrements.first
            : 1.0);
    _amountController =
        TextEditingController(text: formatCompactNumber(defaultAmt));
    _time24 = edit != null ? edit.time : getCurrentTime24();
    _noteController = TextEditingController(text: edit?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setRelativeTodayTime(int minsAgo) {
    final dt = DateTime.now().subtract(Duration(minutes: minsAgo));
    setState(() {
      if (toDateKey(dt) == widget.controller.todayKey) {
        _time24 = getCurrentTime24(dt);
      } else {
        _time24 = '00:00';
      }
    });
  }

  Future<void> _pickTime() async {
    final parts = _time24.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      setState(() {
        _time24 =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  void _handleSave() {
    final raw = _amountController.text.trim();
    final numVal =
        double.tryParse(raw) ?? SafeMathParser.tryEvaluate(raw);
    if (numVal == null || numVal.isNaN || numVal <= 0) return;

    final safeTime = _time24.isNotEmpty ? _time24 : getCurrentTime24();
    if (widget.editingEntry != null) {
      widget.controller.updateHabitLogEntry(
        widget.habit.id,
        widget.editingEntry!.id,
        numVal,
        safeTime,
        _noteController.text,
      );
    } else {
      widget.controller.addHabitLogEntry(
        widget.habit,
        numVal,
        safeTime,
        _noteController.text,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0 + viewInsetsBottom),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320.0,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: accent.cardBg(isDark),
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(
                  color: accent.cardBorder(isDark),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 24.0,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          widget.editingEntry != null
                              ? 'Edit Entry'
                              : 'Log ${widget.habit.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                      SpringPressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            LucideIcons.x,
                            size: 16.0,
                            color: textColor.withValues(alpha: 0.70),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  Text(
                    'Amount (${widget.habit.unit})',
                    style: TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.70),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: accent.subTileBg(isDark),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9.+\-*/()^]'),
                        ),
                      ],
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                      decoration: const InputDecoration.collapsed(hintText: '1'),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  Text(
                    'Time (Today Only)',
                    style: TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.70),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  SpringPressable(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: accent.subTileBg(isDark),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatTimeDisplay(_time24, ctrl.settings.use24h),
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          Icon(
                            LucideIcons.clock,
                            size: 13.0,
                            color: textColor.withValues(alpha: 0.65),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  Row(
                    children: [
                      for (final p in const [
                        (label: 'Now', mins: 0),
                        (label: '15m ago', mins: 15),
                        (label: '30m ago', mins: 30),
                        (label: '1h ago', mins: 60),
                      ]) ...[
                        if (p.mins != 0) const SizedBox(width: 6.0),
                        Expanded(
                          child: SpringPressable(
                            onTap: () => _setRelativeTodayTime(p.mins),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6.0),
                              decoration: BoxDecoration(
                                color: accent.subTileBg(isDark),
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Center(
                                child: Text(
                                  p.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  Text(
                    'Note',
                    style: TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.70),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: accent.subTileBg(isDark),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: TextField(
                      controller: _noteController,
                      style: TextStyle(fontSize: 12.0, color: textColor),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Optional note${AppSymbols.ellipsis}',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: textColor.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  SpringPressable(
                    onTap: _handleSave,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      decoration: BoxDecoration(
                        color: accent.primary,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(
                        child: Text(
                          widget.editingEntry != null
                              ? 'Update Log'
                              : 'Save Log',
                          style: const TextStyle(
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
            ),
          ),
        ),
      ),
    );
  }
}

class LiveHabitTimerDialog extends StatefulWidget {
  final HabitItem habit;
  final HabitHubController controller;

  const LiveHabitTimerDialog({
    super.key,
    required this.habit,
    required this.controller,
  });

  @override
  State<LiveHabitTimerDialog> createState() => _LiveHabitTimerDialogState();
}

class _LiveHabitTimerDialogState extends State<LiveHabitTimerDialog> {
  late final int _targetSeconds;
  int _elapsedSec = 0;
  bool _running = true;
  bool _countdownMode = false;
  Timer? _ticker;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _targetSeconds =
        math.max(60, (widget.habit.targetValue * 60.0).round());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_running && mounted) {
        setState(() => _elapsedSec += 1);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _closeAndAutoSave() {
    if (_closed) return;
    _closed = true;
    _ticker?.cancel();
    if (_elapsedSec > 0) {
      final minsDecimal =
          double.parse((_elapsedSec / 60.0).toStringAsFixed(4));
      widget.controller.addHabitLogEntry(
        widget.habit,
        minsDecimal,
        getCurrentTime24(),
        '${formatSecondsCompact(_elapsedSec)} timer',
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.controller.accent;
    final isDark = widget.controller.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    final displaySec = _countdownMode
        ? math.max(0, _targetSeconds - _elapsedSec)
        : _elapsedSec;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeAndAutoSave();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _closeAndAutoSave,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: () {},
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 320.0,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: accent.cardBg(isDark),
                      borderRadius: BorderRadius.circular(24.0),
                      border: Border.all(
                        color: accent.cardBorder(isDark),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.30),
                          blurRadius: 24.0,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                widget.habit.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ),
                            SpringPressable(
                              onTap: _closeAndAutoSave,
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(
                                  LucideIcons.x,
                                  size: 16.0,
                                  color: textColor.withValues(alpha: 0.70),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16.0),

                        // Mode Switcher
                        Row(
                          children: [
                            Expanded(
                              child: SpringPressable(
                                onTap: () =>
                                    setState(() => _countdownMode = false),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6.0),
                                  decoration: BoxDecoration(
                                    color: !_countdownMode
                                        ? accent.primary
                                        : accent.subTileBg(isDark),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Stopwatch',
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: !_countdownMode
                                            ? Colors.white
                                            : textColor.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6.0),
                            Expanded(
                              child: SpringPressable(
                                onTap: () =>
                                    setState(() => _countdownMode = true),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6.0),
                                  decoration: BoxDecoration(
                                    color: _countdownMode
                                        ? accent.primary
                                        : accent.subTileBg(isDark),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Countdown (${(_targetSeconds / 60).round()}m)',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w700,
                                        color: _countdownMode
                                            ? Colors.white
                                            : textColor.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16.0),

                        // Clock Readout
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          decoration: BoxDecoration(
                            color: accent.subTileBg(isDark),
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                          child: Column(
                            children: [
                              Text(
                                formatTimerClock(displaySec),
                                style: TextStyle(
                                  fontSize: 30.0,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                'Elapsed: ${formatSecondsCompact(_elapsedSec)}',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: textColor.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16.0),

                        // Controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SpringPressable(
                              onTap: () =>
                                  setState(() => _running = !_running),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 10.0,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.subTileBg(isDark),
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _running
                                          ? LucideIcons.pause
                                          : LucideIcons.play,
                                      size: 14.0,
                                      color: textColor,
                                    ),
                                    const SizedBox(width: 6.0),
                                    Text(
                                      _running ? 'Pause' : 'Resume',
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
                            const SizedBox(width: 8.0),
                            SpringPressable(
                              onTap: () => setState(() {
                                _running = false;
                                _elapsedSec = 0;
                              }),
                              child: Container(
                                padding: const EdgeInsets.all(10.0),
                                decoration: BoxDecoration(
                                  color: accent.subTileBg(isDark),
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Icon(
                                  LucideIcons.rotateCcw,
                                  size: 15.0,
                                  color: textColor.withValues(alpha: 0.80),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16.0),

                        SpringPressable(
                          onTap: _closeAndAutoSave,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            decoration: BoxDecoration(
                              color: accent.primary,
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: Center(
                              child: Text(
                                'Save ${formatSecondsCompact(_elapsedSec)}',
                                style: const TextStyle(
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
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AlarmRingingOverlay extends StatefulWidget {
  final ActiveAlarmInfo alarm;
  final HabitHubController controller;
  final void Function(HabitItem habit) onOpenTimer;

  const AlarmRingingOverlay({
    super.key,
    required this.alarm,
    required this.controller,
    required this.onOpenTimer,
  });

  @override
  State<AlarmRingingOverlay> createState() => _AlarmRingingOverlayState();
}

class _AlarmRingingOverlayState extends State<AlarmRingingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final accent = ctrl.accent;
    final isDark = ctrl.isDark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.70),
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Container(
            width: 320.0,
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: accent.cardBg(isDark),
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(
                color: accent.cardBorder(isDark),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 24.0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _bounceController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -6.0 * _bounceController.value),
                      child: child,
                    );
                  },
                  child: Container(
                    width: 48.0,
                    height: 48.0,
                    decoration: BoxDecoration(
                      color: accent.primary,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.alarmClock,
                        size: 22.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  'HABIT ALARM ${AppSymbols.bullet} ${formatTimeDisplay(widget.alarm.time24, ctrl.settings.use24h)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: textColor.withValues(alpha: 0.60),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  widget.alarm.habit.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16.0),
                Row(
                  children: [
                    for (final m in const [5, 10, 15]) ...[
                      if (m != 5) const SizedBox(width: 8.0),
                      Expanded(
                        child: SpringPressable(
                          onTap: () => ctrl.snoozeAlarm(m),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            decoration: BoxDecoration(
                              color: accent.subTileBg(isDark),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Center(
                              child: Text(
                                '+${m}m',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16.0),
                Row(
                  children: [
                    Expanded(
                      child: SpringPressable(
                        onTap: () {
                          final h = widget.alarm.habit;
                          ctrl.dismissAlarm();
                          if (h.trackingType == 'timer') {
                            widget.onOpenTimer(h);
                          } else {
                            final inc = h.quickIncrements.isNotEmpty
                                ? h.quickIncrements.first
                                : 1.0;
                            ctrl.addHabitLogEntry(h, inc);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          decoration: BoxDecoration(
                            color: accent.primary,
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: const Center(
                            child: Text(
                              'Start / Log',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    SpringPressable(
                      onTap: ctrl.dismissAlarm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                        decoration: BoxDecoration(
                          color: accent.subTileBg(isDark),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          'Dismiss',
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HabitHubApp());
}

class HabitHubApp extends StatefulWidget {
  const HabitHubApp({super.key});

  @override
  State<HabitHubApp> createState() => _HabitHubAppState();
}

class _HabitHubAppState extends State<HabitHubApp> {
  late final HabitHubController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HabitHubController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final isDark = _controller.isDark;
        final accent = _controller.accent;
        return Theme(
          data: ThemeData(
            brightness: isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: accent.shellBg(isDark),
            colorScheme: ColorScheme.fromSeed(
              seedColor: accent.primary,
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
          ),
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (_controller.subScreen != null) {
                _controller.handleTopBack();
              } else if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: HabitHubShell(controller: _controller),
          ),
        );
      },
    );
  }
}

class HabitHubShell extends StatelessWidget {
  final HabitHubController controller;

  const HabitHubShell({
    super.key,
    required this.controller,
  });

  void _openHabitForm(BuildContext context, [HabitItem? editingHabit]) {
    showAppGeneralDialog<void>(
      context: context,
      builder: (ctx) => HabitFormDialog(
        editingHabit: editingHabit,
        controller: controller,
      ),
    );
  }

  void _openCustomLog(
    BuildContext context,
    HabitItem habit, [
    HabitLogEntry? editingEntry,
  ]) {
    showAppGeneralDialog<void>(
      context: context,
      builder: (ctx) => CustomLogEntryDialog(
        habit: habit,
        editingEntry: editingEntry,
        controller: controller,
      ),
    );
  }

  void _openTimerModal(BuildContext context, HabitItem habit) {
    showAppGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierAlpha: 0.70,
      builder: (ctx) => LiveHabitTimerDialog(
        habit: habit,
        controller: controller,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = controller.accent;
    final isDark = controller.isDark;
    final showTodayFab =
        controller.subScreen == null && controller.activeTab == 'today';

    return Scaffold(
      backgroundColor: accent.shellBg(isDark),
      body: Stack(
        children: [
          Column(
            children: [
              AppShellHeader(controller: controller),
              AppToastAndUndoStrip(controller: controller),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 96.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 448.0),
                      child: _buildActiveScreen(context),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Floating Add New Habit Button on Today Dashboard
          if (showTodayFab)
            Positioned(
              right: 20.0,
              bottom: 76.0,
              child: SafeArea(
                top: false,
                bottom: true,
                child: SpringPressable(
                  onTap: () => _openHabitForm(context),
                  child: Container(
                    width: 48.0,
                    height: 48.0,
                    decoration: BoxDecoration(
                      color: accent.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.24),
                          blurRadius: 16.0,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.plus,
                        size: 22.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Bottom 4-Tab Navigation Bar
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: 0.0,
            child: AppBottomNavBar(controller: controller),
          ),

          // Alarm Ringing Overlay
          if (controller.activeAlarm != null)
            AlarmRingingOverlay(
              alarm: controller.activeAlarm!,
              controller: controller,
              onOpenTimer: (h) => _openTimerModal(context, h),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveScreen(BuildContext context) {
    final sub = controller.subScreen;
    final selectedHabit = controller.selectedHabit;

    if (sub == 'settings') {
      return SettingsScreen(controller: controller);
    }
    if (sub == 'journal') {
      return JournalScreen(controller: controller);
    }
    if (sub == 'packs') {
      return RoutinePacksScreen(controller: controller);
    }
    if (sub == 'details' && selectedHabit != null) {
      return HabitDetailsScreen(
        habit: selectedHabit,
        controller: controller,
        onOpenEditHabit: () => _openHabitForm(context, selectedHabit),
        onOpenCustomLog: (entry) =>
            _openCustomLog(context, selectedHabit, entry),
        onOpenTimer: () => _openTimerModal(context, selectedHabit),
      );
    }
    if (controller.activeTab == 'habits') {
      return AllHabitsScreen(
        controller: controller,
        onOpenCreateHabit: () => _openHabitForm(context),
        onOpenEditHabit: (h) => _openHabitForm(context, h),
      );
    }
    if (controller.activeTab == 'calendar') {
      return CalendarScreen(controller: controller);
    }
    if (controller.activeTab == 'insights') {
      return InsightsScreen(controller: controller);
    }
    return TodayDashboardScreen(
      controller: controller,
      onOpenCreateHabit: () => _openHabitForm(context),
      onOpenCustomLog: (habit, entry) => _openCustomLog(context, habit, entry),
      onOpenTimer: (habit) => _openTimerModal(context, habit),
    );
  }
}
