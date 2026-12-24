import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import 'dashboard_header.dart';
import 'tool_grid_section.dart';

class CalendarPanchangEventsSection extends StatefulWidget {
  final SutradhaarController controller;

  const CalendarPanchangEventsSection({super.key, required this.controller});

  @override
  State<CalendarPanchangEventsSection> createState() =>
      _CalendarPanchangEventsSectionState();
}

class _CalendarPanchangEventsSectionState
    extends State<CalendarPanchangEventsSection> {
  final ScrollController _stripScrollCtrl = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};
  bool _programmaticScroll = false;

  @override
  void initState() {
    super.initState();
    _stripScrollCtrl.addListener(_onStripScrolled);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerOnIso(SutradhaarTimelineBuilder.todayIso, animate: false);
    });
  }

  @override
  void dispose() {
    _stripScrollCtrl.removeListener(_onStripScrolled);
    _stripScrollCtrl.dispose();
    super.dispose();
  }

  void _onStripScrolled() {
    if (_programmaticScroll || !_stripScrollCtrl.hasClients) return;
    final todayKey = _itemKeys[SutradhaarTimelineBuilder.todayIso];
    final ctx = todayKey?.currentContext;
    if (ctx == null) {
      final todayIdx = widget.controller.timelineDays
          .indexWhere((d) => d.iso == SutradhaarTimelineBuilder.todayIso);
      final selIdx = widget.controller.timelineDays
          .indexWhere((d) => d.iso == widget.controller.selectedDateIso);
      if (todayIdx >= 0 && selIdx >= 0) {
        widget.controller.setTodayScrollDirection(
          todayIdx < selIdx ? 'left' : 'right',
        );
      }
      return;
    }
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final dx = box.localToGlobal(Offset.zero).dx;
    if (dx < 24) {
      widget.controller.setTodayScrollDirection('left');
    } else if (dx > 340) {
      widget.controller.setTodayScrollDirection('right');
    } else {
      widget.controller.setTodayScrollDirection(null);
    }
  }

  void _centerOnIso(String iso, {bool animate = true}) {
    final idx = widget.controller.timelineDays.indexWhere((d) => d.iso == iso);
    if (idx < 0 || !_stripScrollCtrl.hasClients) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    const itemExtent = 66.0;
    final target = (idx * itemExtent - 130.0).clamp(
      0.0,
      _stripScrollCtrl.position.maxScrollExtent,
    );
    _programmaticScroll = true;
    if (animate && !reduced) {
      _stripScrollCtrl
          .animateTo(
            target,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
        _programmaticScroll = false;
        _onStripScrolled();
      });
    } else {
      _stripScrollCtrl.jumpTo(target);
      _programmaticScroll = false;
      _onStripScrolled();
    }
  }

  void _scrollBy(double delta) {
    if (!_stripScrollCtrl.hasClients) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final next = (_stripScrollCtrl.offset + delta).clamp(
      0.0,
      _stripScrollCtrl.position.maxScrollExtent,
    );
    if (reduced) {
      _stripScrollCtrl.jumpTo(next);
    } else {
      _stripScrollCtrl.animateTo(
        next,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _pickEventTime(BuildContext context) async {
    final c = widget.controller;
    final t = c.tokens;
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF84CC16),
            brightness: t.isDark ? Brightness.dark : Brightness.light,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && context.mounted) {
      final formatted = picked.format(context);
      c.setNewEventTime(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final day = c.activeTimelineDay;
    final isAwayFromToday =
        c.selectedDateIso != SutradhaarTimelineBuilder.todayIso ||
            c.todayScrollDirection != null;

    return BentoCard(
      tokens: t,
      padding: EdgeInsets.all(c.isCompactDensity ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => c.launchToolById('calendar'),
                  child: Row(
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.calendar,
                        fallbackIcon: Icons.calendar_today_rounded,
                        size: 15,
                        color: t.accentCyan,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          day.full,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  c.selectDateIso(SutradhaarTimelineBuilder.todayIso);
                  _centerOnIso(SutradhaarTimelineBuilder.todayIso, animate: true);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: isAwayFromToday
                        ? const LinearGradient(
                            colors: [Color(0xFFBEF264), Color(0xFF84CC16)],
                          )
                        : null,
                    color: isAwayFromToday
                        ? null
                        : t.accentLime.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isAwayFromToday
                          ? const Color(0xFF84CC16)
                          : t.accentLime.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${c.todayScrollDirection == 'left' ? '← ' : ''}Today • ${c.todayShortDate}${c.todayScrollDirection == 'right' ? ' →' : ''}',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: isAwayFromToday ? const Color(0xFF090B10) : t.accentLime,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => _scrollBy(-210),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: t.isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.chevron_left_rounded, size: 12, color: t.textPrimary),
                ),
              ),
              const SizedBox(width: 3),
              InkWell(
                onTap: () => _scrollBy(210),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: t.isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.chevron_right_rounded, size: 12, color: t.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 82,
                child: ListView.separated(
                  controller: _stripScrollCtrl,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: c.timelineDays.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final item = c.timelineDays[index];
                    final active = item.iso == c.selectedDateIso;
                    final hasFest = item.festival != null;
                    final evCount = item.events.length;
                    final key = _itemKeys.putIfAbsent(item.iso, () => GlobalKey());

                    return InkWell(
                      key: key,
                      onTap: () {
                        c.selectDateIso(item.iso);
                        _centerOnIso(item.iso, animate: true);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 60,
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: active
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFFBEF264), Color(0xFF84CC16)],
                                )
                              : null,
                          color: active
                              ? null
                              : item.isToday
                                  ? t.accentLime.withValues(alpha: 0.12)
                                  : t.surfaceSubtle,
                          border: Border.all(
                            color: active
                                ? const Color(0xFF84CC16)
                                : item.isToday
                                    ? t.accentLime.withValues(alpha: 0.5)
                                    : t.cardBorder,
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (hasFest)
                              Positioned(
                                top: 0,
                                right: 2,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: active
                                        ? const Color(0xFF090B10)
                                        : const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.78)
                                        : t.textSecondary,
                                  ),
                                ),
                                Text(
                                  '${item.num}',
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? const Color(0xFF090B10)
                                        : t.textPrimary,
                                  ),
                                ),
                                Text(
                                  item.month.toUpperCase(),
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 7.5,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.8)
                                        : t.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? const Color(0xFF090B10).withValues(alpha: 0.15)
                                        : t.accentCyan.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$evCount ev',
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 7,
                                      fontWeight: FontWeight.w800,
                                      color: active
                                          ? const Color(0xFF090B10)
                                          : t.accentCyan,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: t.cardBorder),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.accentAmber.withValues(alpha: t.isDark ? 0.08 : 0.11),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: t.accentAmber.withValues(alpha: t.isDark ? 0.25 : 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('🕉️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day.panchang.tithi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: t.accentAmber,
                            ),
                          ),
                          Text(
                            'Nakshatra: ${day.panchang.nakshatra}',
                            style: TextStyle(
                              fontSize: 10,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: c.togglePanchangExpanded,
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: t.accentAmber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'PANCHANG',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: t.accentAmber,
                              ),
                            ),
                            Icon(
                              c.panchangExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 13,
                              color: t.accentAmber,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: t.accentAmber.withValues(alpha: 0.2)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ABHIJIT MUHURAT',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8,
                              color: t.textSecondary,
                            ),
                          ),
                          Text(
                            day.panchang.muhurat,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RAHU KAAL',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8,
                              color: t.textSecondary,
                            ),
                          ),
                          Text(
                            day.panchang.rahuKaal,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentRose,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: !c.panchangExpanded
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: [
                              Divider(
                                height: 1,
                                color: t.accentAmber.withValues(alpha: 0.2),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'PAKSHA',
                                      value: day.panchang.paksha,
                                      valueColor: t.accentAmber,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'SUNRISE',
                                      value: day.panchang.sunrise,
                                      valueColor: t.textPrimary,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                  Expanded(
                                    child: _SmallMetaPair(
                                      label: 'SUNSET',
                                      value: day.panchang.sunset,
                                      valueColor: t.textPrimary,
                                      mutedColor: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (day.festival != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.accentOrange.withValues(alpha: t.isDark ? 0.12 : 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: t.accentOrange.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🪔', style: TextStyle(fontSize: 15)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                day.festival!.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentOrange,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: t.accentOrange.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                day.festival!.badge,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.festival!.note,
                          style: TextStyle(
                            fontSize: 10,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '🪔 No major festival on ${day.full}',
                    style: TextStyle(fontSize: 10, color: t.textSecondary),
                  ),
                  Text(
                    'Regular Tithi',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      color: t.accentAmber,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EVENTS (${c.activeDayEvents.length}/${c.allDayEvents.length})',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: t.textSecondary,
                ),
              ),
              InkWell(
                onTap: c.toggleShowAddEventInput,
                child: Text(
                  c.showAddEventInput ? 'Cancel' : '+ Add Event',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: t.accentCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in ['All', 'Work', 'Personal', 'Festival', 'Reminder'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => c.setEventCategoryFilter(cat),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.eventCategoryFilter == cat
                              ? t.accentCyan.withValues(alpha: 0.18)
                              : t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: c.eventCategoryFilter == cat
                                ? t.accentCyan.withValues(alpha: 0.45)
                                : t.cardBorder,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: c.eventCategoryFilter == cat
                                ? t.accentCyan
                                : t.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (c.showAddEventInput) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.surfaceInput,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.cardBorder),
              ),
              child: Column(
                children: [
                  TextField(
                    onChanged: c.setNewEventTitle,
                    onSubmitted: (_) => c.addDummyEvent(),
                    style: TextStyle(fontSize: 11, color: t.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Event title on ${day.num} ${day.month}...',
                      hintStyle: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => _pickEventTime(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: t.cardBorder),
                          ),
                          child: Text(
                            c.newEventTime,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: c.newEventCategory,
                          isDense: true,
                          dropdownColor: t.sheetBg,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.cardBorder),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                            DropdownMenuItem(value: 'Work', child: Text('Work')),
                            DropdownMenuItem(value: 'Festival', child: Text('Festival')),
                            DropdownMenuItem(value: 'Reminder', child: Text('Reminder')),
                          ],
                          onChanged: (v) {
                            if (v != null) c.setNewEventCategory(v);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      KineticLimeButton(
                        onTap: c.addDummyEvent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF090B10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          if (c.activeDayEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'No ${c.eventCategoryFilter != 'All' ? c.eventCategoryFilter : ''} events on this date.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: t.textSecondary),
              ),
            )
          else
            for (final ev in c.activeDayEvents) ...[
              Builder(builder: (context) {
                final done = c.completedEventIds[ev.id] == true;
                final badgeColor = switch (ev.category) {
                  'Work' => t.accentCyan,
                  'Festival' => t.accentOrange,
                  'Reminder' => t.accentRose,
                  _ => t.accentLime,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    onTap: () => c.toggleEventCompleted(ev),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: done
                                  ? const Color(0xFF84CC16)
                                  : Colors.transparent,
                              border: Border.all(
                                color: done
                                    ? const Color(0xFF84CC16)
                                    : t.textMuted,
                              ),
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 11,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: done ? t.textMuted : t.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            ev.time,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9,
                              color: t.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              ev.category,
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
        ],
      ),
    );
  }
}

class _SmallMetaPair extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color mutedColor;

  const _SmallMetaPair({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 8,
            color: mutedColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
