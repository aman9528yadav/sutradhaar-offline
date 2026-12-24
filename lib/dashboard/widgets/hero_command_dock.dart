import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import 'dashboard_header.dart';

class HeroCommandDock extends StatefulWidget {
  final SutradhaarController controller;
  final VoidCallback onScrollToCalendar;
  final VoidCallback onScrollToFocus;

  const HeroCommandDock({
    super.key,
    required this.controller,
    required this.onScrollToCalendar,
    required this.onScrollToFocus,
  });

  @override
  State<HeroCommandDock> createState() => _HeroCommandDockState();
}

class _HeroCommandDockState extends State<HeroCommandDock> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  bool _isTilting = false;

  void _updateTilt(Offset localPos, Size size, bool reduced) {
    if (reduced || size.width <= 0 || size.height <= 0) return;
    setState(() {
      _isTilting = true;
      _tiltX = -((localPos.dy / size.height) - 0.5) * 0.08;
      _tiltY = ((localPos.dx / size.width) - 0.5) * 0.08;
    });
  }

  void _resetTilt() {
    setState(() {
      _isTilting = false;
      _tiltX = 0.0;
      _tiltY = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final activeDay = c.activeTimelineDay;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = Size(constraints.maxWidth, 260);
        return GestureDetector(
          onPanStart: (d) => _updateTilt(d.localPosition, boxSize, reduced),
          onPanUpdate: (d) => _updateTilt(d.localPosition, boxSize, reduced),
          onPanEnd: (_) => _resetTilt(),
          onPanCancel: _resetTilt,
          child: MouseRegion(
            onHover: (e) => _updateTilt(e.localPosition, boxSize, reduced),
            onExit: (_) => _resetTilt(),
            child: AnimatedContainer(
              duration: reduced
                  ? Duration.zero
                  : Duration(milliseconds: _isTilting ? 70 : 480),
              curve: _isTilting ? Curves.easeOut : Curves.easeOutCubic,
              transformAlignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(reduced ? 0.0 : _tiltX)
                ..rotateY(reduced ? 0.0 : _tiltY),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: t.heroGradient,
                ),
                border: Border.all(
                  color: t.heroBorder,
                  width: t.isDark ? 1.0 : 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: t.isDark
                        ? Colors.black.withValues(alpha: 0.72)
                        : const Color(0xFF0F172A).withValues(alpha: 0.10),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c.heroFormattedDate,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: t.accentLime,
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => c.setNavIndex(2),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: t.accentAmber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: t.accentAmber.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                c.membershipBadgeLabel,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentAmber,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: widget.onScrollToCalendar,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (activeDay.festival != null
                                    ? t.accentOrange
                                    : t.accentCyan)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: (activeDay.festival != null
                                      ? t.accentOrange
                                      : t.accentCyan)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                activeDay.festival != null ? '🪔 ' : '📅 ',
                                style: const TextStyle(fontSize: 10),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 145),
                                child: Text(
                                  '${activeDay.festival != null ? activeDay.festival!.name : activeDay.label} • ${c.allDayEvents.length} Ev',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: activeDay.festival != null
                                        ? t.accentOrange
                                        : t.accentCyan,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.dynamicGreeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              "Let's crush today's goals!",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            ' • ${c.liveFormattedTime}',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentLime,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DAILY GOAL • ${c.completedHabitsCount}/${c.habits.length} HABITS',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: t.textSecondary,
                        ),
                      ),
                      Text(
                        '${c.dailyProgressPct}%',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: t.accentLime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 6,
                      color: t.isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFE2E8F0),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: c.dailyProgressFraction),
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, frac, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: frac,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFA3E635),
                                  Color(0xFF34D399),
                                  Color(0xFF38BDF8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentAmber,
                          lucideIcon: LucideIcons.flame,
                          fallbackIcon: Icons.local_fire_department_rounded,
                          valueText: '${c.habitStreak}',
                          labelText: 'Day Streak',
                          onTap: widget.onScrollToCalendar,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentCyan,
                          lucideIcon: LucideIcons.calculator,
                          fallbackIcon: Icons.calculate_rounded,
                          valueText: '${c.calcLaunchCount}',
                          labelText: 'Calculations',
                          onTap: () => c.launchToolById('calculator'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroStatPill(
                          tokens: t,
                          accentColor: t.accentLime,
                          lucideIcon: LucideIcons.circleCheck,
                          fallbackIcon: Icons.check_circle_rounded,
                          valueText: '${c.totalDoneCount}',
                          labelText: 'Done',
                          onTap: widget.onScrollToFocus,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final SutradhaarTokens tokens;
  final Color accentColor;
  final IconData lucideIcon;
  final IconData fallbackIcon;
  final String valueText;
  final String labelText;
  final VoidCallback onTap;

  const _HeroStatPill({
    required this.tokens,
    required this.accentColor,
    required this.lucideIcon,
    required this.fallbackIcon,
    required this.valueText,
    required this.labelText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: tokens.isDark ? 0.09 : 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: accentColor.withValues(alpha: tokens.isDark ? 0.25 : 0.45),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SutradhaarGlyph(
                  lucideIcon: lucideIcon,
                  fallbackIcon: fallbackIcon,
                  size: 13,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  valueText,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              labelText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
