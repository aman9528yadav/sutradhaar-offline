import 'package:flutter/material.dart';
import '../engine/date_calc_engine.dart';
import '../models/date_calc_models.dart';
import '../state/date_calc_controller.dart';
import '../utils/date_calc_utils.dart';
import 'date_calc_widgets.dart';

class DateCalcSchedulesWidget extends StatelessWidget {
  final DateCalcController c;
  final DateCalcColorTokens t;
  final bool disableAnim;
  final TextEditingController milestoneTitleController;
  final TextEditingController milestoneOffsetController;
  final TextEditingController eventTitleController;
  final Future<void> Function(String text, String toastMessage) onCopyText;
  final Future<void> Function({
    required String label,
    required String currentIso,
    required ValueChanged<String> onPicked,
  }) pickDateField;
  final Widget Function({
    required String label,
    required bool active,
    required DateCalcColorTokens tokens,
    required VoidCallback onTap,
  }) buildSegmentOption;
  final Widget Function({
    required bool value,
    required ValueChanged<bool> onChanged,
    required DateCalcColorTokens tokens,
    required bool disableAnim,
  }) buildSwitch;

  const DateCalcSchedulesWidget({
    super.key,
    required this.c,
    required this.t,
    required this.disableAnim,
    required this.milestoneTitleController,
    required this.milestoneOffsetController,
    required this.eventTitleController,
    required this.onCopyText,
    required this.pickDateField,
    required this.buildSegmentOption,
    required this.buildSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('mode-schedules'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSoft),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.milestones),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Milestone Plan',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.milestones ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => c.setSchedulesSubTab(SchedulesSubTab.recurring),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Events & Series',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.schedulesSubTab == SchedulesSubTab.recurring ? t.surface : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (c.schedulesSubTab == SchedulesSubTab.milestones)
          _buildMilestonesCard(context, t, disableAnim)
        else
          _buildEventsAndSeriesCard(context, t),
      ],
    );
  }

  Widget _buildMilestonesCard(BuildContext context, DateCalcColorTokens t, bool disableAnim) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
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
                  Text('MILESTONE SCHEDULE', style: TextStyle(fontSize: 12, color: t.textPrimary, letterSpacing: 0.6)),
                  Text('Auto-computed dates from anchor', style: TextStyle(fontSize: 11, color: t.textMuted)),
                ],
              ),
              InkWell(
                onTap: () => onCopyText(c.buildMilestonesChecklistText(), 'Copied milestone checklist'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const AppIcon(name: AppIconName.copy, size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      Text('COPY LIST', style: TextStyle(fontSize: 11, color: t.surface)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                Text('TEMPLATES', style: TextStyle(fontSize: 9, color: t.textMuted)),
                const SizedBox(width: 6),
                ...DateCalcEngine.milestoneTemplates.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => c.applyMilestoneTemplate(entry.key),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: t.border),
                        ),
                        child: Text(entry.value.label, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrecisionDateField(
            label: 'Anchor / Kickoff Date',
            value: c.projectStart,
            onChange: c.setProjectStart,
            onToday: () => c.setProjectStart(DateCalcController.todayIso),
            dateFormat: c.dateFormat,
            tokens: t,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Count working days only', style: TextStyle(fontSize: 12, color: t.textPrimary)),
                buildSwitch(
                  value: c.milestonesUseBizDays,
                  onChanged: (_) => c.toggleMilestonesUseBizDays(),
                  tokens: t,
                  disableAnim: disableAnim,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...c.computedMilestones.map((cm) {
            final item = cm.item;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.appBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSoft),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => c.toggleMilestoneCompleted(item.id),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: item.completed ? t.accent : t.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: item.completed ? t.accent : t.border),
                            ),
                            child: item.completed
                                ? const Center(child: AppIcon(name: AppIconName.check, size: 13, color: Colors.white))
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: item.completed ? t.textMuted : t.textPrimary,
                                    decoration:
                                        item.completed ? TextDecoration.lineThrough : TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  '+${item.offsetDays} ${c.milestonesUseBizDays ? 'work' : 'cal'} days',
                                  style: TextStyle(fontSize: 10, color: t.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(cm.formatted, style: TextStyle(fontSize: 11, color: t.accentText)),
                          Text(cm.weekdayShort, style: TextStyle(fontSize: 9, color: t.textMuted)),
                        ],
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => c.deleteMilestone(item),
                        borderRadius: BorderRadius.circular(8),
                        child: const SizedBox(
                          width: 32,
                          height: 32,
                          child: Center(
                            child: AppIcon(name: AppIconName.trash, size: 15, color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Divider(color: t.borderSoft, height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.border),
                  ),
                  child: TextField(
                    controller: milestoneTitleController,
                    onChanged: c.setNewMilestoneTitle,
                    onSubmitted: (_) => c.addMilestone(),
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Milestone label...',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: t.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border),
                ),
                child: Row(
                  children: [
                    Text('+', style: TextStyle(fontSize: 11, color: t.textMuted)),
                    SizedBox(
                      width: 36,
                      child: TextField(
                        controller: milestoneOffsetController,
                        onChanged: c.setNewMilestoneOffset,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: TextStyle(fontSize: 12, color: t.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    Text('d', style: TextStyle(fontSize: 10, color: t.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: c.addMilestone,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text('Add', style: TextStyle(fontSize: 12, color: t.surface)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventsAndSeriesCard(BuildContext context, DateCalcColorTokens t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              children: [
                buildSegmentOption(
                  label: 'RECURRING SERIES',
                  active: c.recurSubTab == RecurSubTab.recurring,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.recurring),
                ),
                buildSegmentOption(
                  label: 'COUNTDOWNS (${c.pinnedEvents.length})',
                  active: c.recurSubTab == RecurSubTab.countdown,
                  tokens: t,
                  onTap: () => c.setRecurSubTab(RecurSubTab.countdown),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (c.recurSubTab == RecurSubTab.recurring) ...[
            PrecisionDateField(
              label: 'Series Start Date',
              value: c.recurStart,
              onChange: c.setRecurStart,
              onToday: () => c.setRecurStart(DateCalcController.todayIso),
              dateFormat: c.dateFormat,
              tokens: t,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('INTERVAL RULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<RecurringRuleType>(
                            value: c.recurRule,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurRule(val);
                            },
                            items: const [
                              DropdownMenuItem(value: RecurringRuleType.weekly, child: Text('Every Week')),
                              DropdownMenuItem(value: RecurringRuleType.biweekly, child: Text('Every 2 Weeks (Sprint)')),
                              DropdownMenuItem(value: RecurringRuleType.monthly, child: Text('Monthly (Same Date)')),
                              DropdownMenuItem(value: RecurringRuleType.monthEnd, child: Text('Last Day of Month')),
                              DropdownMenuItem(value: RecurringRuleType.firstMonday, child: Text('1st Monday of Month')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('COUNT', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                      const SizedBox(height: 4),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: c.recurCount,
                            isExpanded: true,
                            dropdownColor: t.surface,
                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                            onChanged: (val) {
                              if (val != null) c.setRecurCount(val);
                            },
                            items: [4, 5, 6, 8, 10, 12]
                                .map((n) => DropdownMenuItem<int>(value: n, child: Text('${n}x')))
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GENERATED SCHEDULE', style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.7)),
                InkWell(
                  onTap: () {
                    final txt = c.recurringSchedule
                        .map((r) => '#${r.index}: ${r.numeric} (${r.weekday})')
                        .join('\n');
                    onCopyText(txt, 'Copied recurring schedule');
                  },
                  child: Text('COPY ALL', style: TextStyle(fontSize: 10, color: t.accentText)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...c.recurringSchedule.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: t.appBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSoft),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: t.accentSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('${item.index}', style: TextStyle(fontSize: 10, color: t.accentText)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(item.numeric, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                      ],
                    ),
                    Row(
                      children: [
                        Text(item.weekday, style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: t.borderSoft),
                          ),
                          child: Text(item.isoWeek, style: TextStyle(fontSize: 10, color: t.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            ...c.pinnedEvents.map((ev) {
              final diff = DateCalcEngine.getCalendarDiff(
                DateCalcEngine.parseIsoDate(DateCalcController.todayIso),
                DateCalcEngine.parseIsoDate(ev.date),
                inclusive: false,
              );
              final isPast = diff.isReverse && diff.totalDays > 0;
              final daysLabel = diff.totalDays == 0 ? 'TODAY' : '${diff.totalDays}D';
              final subLabel = diff.totalDays == 0
                  ? 'NOW'
                  : isPast
                      ? 'AGO'
                      : 'LEFT';
              final evDate = DateCalcEngine.parseIsoDate(ev.date);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [t.resultFrom, t.resultTo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.resultBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: t.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            '${DateCalcEngine.formatDateByPref(ev.date, c.dateFormat)} · ${DateCalcEngine.weekdayShort(evDate).toUpperCase()}',
                            style: TextStyle(fontSize: 10, color: t.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(daysLabel, style: TextStyle(fontSize: 16, color: t.accentText)),
                            Text(subLabel, style: TextStyle(fontSize: 9, color: t.textMuted)),
                          ],
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => c.deletePinnedEvent(ev.id),
                          borderRadius: BorderRadius.circular(8),
                          child: const SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: AppIcon(name: AppIconName.trash, size: 15, color: Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            Divider(color: t.borderSoft, height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: TextField(
                      controller: eventTitleController,
                      onChanged: c.setNewEventTitle,
                      onSubmitted: (_) => c.addPinnedEvent(),
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Target event label...',
                        hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => pickDateField(
                    label: 'Countdown Event Date',
                    currentIso: c.newEventDate,
                    onPicked: c.setNewEventDate,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: Center(
                      child: Text(
                        DateCalcEngine.formatDateByPref(c.newEventDate, c.dateFormat),
                        style: TextStyle(fontSize: 11, color: t.textPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: c.addPinnedEvent,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('Pin Countdown Event', style: TextStyle(fontSize: 12, color: t.surface)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
