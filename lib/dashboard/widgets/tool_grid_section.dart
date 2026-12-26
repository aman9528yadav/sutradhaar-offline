import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/remote/sutradhaar_maintenance_gate.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import 'dashboard_header.dart';

class BentoCard extends StatefulWidget {
  final SutradhaarTokens tokens;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final List<Color>? customGradient;
  final Color? customBorder;

  const BentoCard({
    super.key,
    required this.tokens,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = 24,
    this.customGradient,
    this.customBorder,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final t = widget.tokens;
    return GestureDetector(
      onTapDown: widget.onTap == null
          ? null
          : (_) {
              if (!reduced) setState(() => _pressed = true);
            },
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: reduced ? Duration.zero : const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.customGradient ?? t.cardGradient,
            ),
            border: Border.all(
              color: widget.customBorder ?? t.cardBorder,
              width: t.isDark ? 1.0 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: t.isDark
                    ? Colors.black.withValues(alpha: 0.55)
                    : const Color(0xFF0F172A).withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class HabitRingBadge extends StatelessWidget {
  final HabitItem habit;
  final SutradhaarTokens tokens;

  const HabitRingBadge({
    super.key,
    required this.habit,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final targetFraction = habit.targetValue > 0
        ? (habit.currentValue / habit.targetValue).clamp(0.0, 1.0)
        : (habit.done ? 1.0 : 0.32);
    final activeColor = habit.done ? const Color(0xFFA3E635) : habit.ringColor;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: targetFraction),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(38, 38),
                painter: _HabitRingPainter(
                  fraction: value,
                  color: activeColor,
                  trackColor: tokens.isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : const Color(0xFF94A3B8).withValues(alpha: 0.25),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: habit.done
          ? const Icon(LucideIcons.check, size: 15, color: Color(0xFFA3E635))
          : _buildHabitCenterIcon(habit.emoji, activeColor),
    );
  }

  Widget _buildHabitCenterIcon(String iconKey, Color color) {
    final IconData? mapped = switch (iconKey.toLowerCase()) {
      'award' || 'trophy' => LucideIcons.award,
      'yoga' || 'sparkles' || 'meditation' => LucideIcons.sparkles,
      'droplets' || 'water' || 'hydrate' => LucideIcons.droplets,
      'book' || 'read' || 'bookopen' => LucideIcons.bookOpen,
      'dumbbell' || 'workout' || 'fitness' => LucideIcons.dumbbell,
      'flame' || 'streak' => LucideIcons.flame,
      'heart' || 'health' => LucideIcons.heart,
      'sun' || 'morning' => LucideIcons.sun,
      'moon' || 'sleep' => LucideIcons.moon,
      'brain' || 'study' => LucideIcons.brain,
      'target' || 'goal' => LucideIcons.target,
      'timer' || 'clock' => LucideIcons.timer,
      'footprints' || 'walk' || 'run' => LucideIcons.footprints,
      _ => null,
    };
    if (mapped != null) {
      return Icon(mapped, size: 15, color: color);
    }
    return Text(iconKey, style: const TextStyle(fontSize: 13));
  }
}

class _HabitRingPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color trackColor;

  const _HabitRingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 15.0;
    const strokeWidth = 3.3;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final sweep = 2 * math.pi * fraction.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HabitRingPainter old) =>
      old.fraction != fraction || old.color != color || old.trackColor != trackColor;
}

class DashboardCustomizerPanel extends StatelessWidget {
  final SutradhaarController controller;

  const DashboardCustomizerPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return BentoCard(
      tokens: t,
      customBorder: t.accentLime.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: LucideIcons.slidersHorizontal,
                fallbackIcon: Icons.tune_rounded,
                size: 15,
                color: t.accentLime,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Customize Dashboard',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: t.textPrimary,
                  ),
                ),
              ),
              InkWell(
                onTap: c.toggleCompactDensity,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.isCompactDensity
                        ? t.accentCyan.withValues(alpha: 0.16)
                        : t.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: c.isCompactDensity
                          ? t.accentCyan.withValues(alpha: 0.4)
                          : t.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: c.isCompactDensity
                            ? LucideIcons.rows3
                            : LucideIcons.columns2,
                        fallbackIcon: c.isCompactDensity
                            ? Icons.view_agenda_rounded
                            : Icons.dashboard_rounded,
                        size: 11,
                        color: c.isCompactDensity ? t.accentCyan : t.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        c.isCompactDensity ? 'Compact' : 'Comfy',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: c.isCompactDensity ? t.accentCyan : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: c.resetDashboardLayout,
                child: Text(
                  'Reset',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: t.accentAmber,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              KineticLimeButton(
                onTap: c.toggleCustomizingDashboard,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                borderRadius: BorderRadius.circular(8),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF090B10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < c.widgetConfig.length; i++) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => c.toggleWidgetVisibility(c.widgetConfig[i].id),
                      child: Row(
                        children: [
                          SutradhaarGlyph(
                            lucideIcon: c.widgetConfig[i].visible
                                ? LucideIcons.eye
                                : LucideIcons.eyeOff,
                            fallbackIcon: c.widgetConfig[i].visible
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 14,
                            color: c.widgetConfig[i].visible
                                ? t.accentLime
                                : t.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              c.widgetConfig[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: c.widgetConfig[i].visible
                                    ? TextDecoration.none
                                    : TextDecoration.lineThrough,
                                color: c.widgetConfig[i].visible
                                    ? t.textPrimary
                                    : t.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniArrowButton(
                        enabled: i > 0,
                        tokens: t,
                        icon: Icons.arrow_upward_rounded,
                        onTap: () => c.moveWidgetOrder(i, -1),
                      ),
                      const SizedBox(width: 4),
                      _MiniArrowButton(
                        enabled: i < c.widgetConfig.length - 1,
                        tokens: t,
                        icon: Icons.arrow_downward_rounded,
                        onTap: () => c.moveWidgetOrder(i, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniArrowButton extends StatelessWidget {
  final bool enabled;
  final SutradhaarTokens tokens;
  final IconData icon;
  final VoidCallback onTap;

  const _MiniArrowButton({
    required this.enabled,
    required this.tokens,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.25,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.isDark
                ? Colors.white.withValues(alpha: 0.1)
                : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 12, color: tokens.textPrimary),
        ),
      ),
    );
  }
}

class QuickAppsSection extends StatelessWidget {
  final SutradhaarController controller;

  const QuickAppsSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final pinned = c.pinnedTools;
    final compact = c.isCompactDensity;

    return BentoCard(
      tokens: t,
      padding: EdgeInsets.all(compact ? 10 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: LucideIcons.zap,
                fallbackIcon: Icons.bolt_rounded,
                size: 15,
                color: t.accentLime,
              ),
              const SizedBox(width: 6),
              Text(
                'Quick Apps',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '(${pinned.length}/12)',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: t.textSecondary,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: c.toggleCustomizingQuickApps,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: c.isCustomizingQuickApps
                        ? const Color(0xFFA3E635)
                        : t.surfaceSubtle,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: c.isCustomizingQuickApps
                          ? const Color(0xFFA3E635)
                          : t.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.slidersHorizontal,
                        fallbackIcon: Icons.tune_rounded,
                        size: 10.5,
                        color: c.isCustomizingQuickApps
                            ? const Color(0xFF090B10)
                            : t.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        c.isCustomizingQuickApps ? 'Done' : 'Customize',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: c.isCustomizingQuickApps
                              ? const Color(0xFF090B10)
                              : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => c.setNavIndex(1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'All ${kAllSutradhaarTools.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 15, color: t.accentLime),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pinned.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 10,
              mainAxisExtent: c.isCustomizingQuickApps ? 106 : (compact ? 74 : 84),
            ),
            itemBuilder: (context, idx) {
              final tool = pinned[idx];
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => c.isCustomizingQuickApps
                        ? c.togglePinTool(tool.id)
                        : c.launchToolById(tool.id),
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      children: [
                        ToolAccessBadgedIcon(
                          toolId: tool.id,
                          child: SutradhaarSquircleBadge(
                            tool: tool,
                            size: compact ? 38 : 48,
                            radius: compact ? 13 : 17,
                            iconSize: compact ? 18 : 22,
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
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (c.isCustomizingQuickApps) ...[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniArrowButton(
                          enabled: idx > 0,
                          tokens: t,
                          icon: Icons.arrow_back_rounded,
                          onTap: () => c.movePinnedTool(idx, -1),
                        ),
                        const SizedBox(width: 3),
                        InkWell(
                          onTap: () => c.togglePinTool(tool.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentRose.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '×',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: t.accentRose,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        _MiniArrowButton(
                          enabled: idx < pinned.length - 1,
                          tokens: t,
                          icon: Icons.arrow_forward_rounded,
                          onTap: () => c.movePinnedTool(idx, 1),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          if (c.isCustomizingQuickApps) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: t.cardBorder),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TAP TO PIN / UNPIN (MAX 12)',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: t.textSecondary,
                  ),
                ),
                InkWell(
                  onTap: c.resetPinnedTools,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SutradhaarGlyph(
                        lucideIcon: LucideIcons.rotateCcw,
                        fallbackIcon: Icons.refresh_rounded,
                        size: 10,
                        color: t.accentCyan,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: t.accentCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tool in kAllSutradhaarTools)
                  Builder(builder: (context) {
                    final isPinned = c.pinnedIds.contains(tool.id);
                    return InkWell(
                      onTap: () => c.togglePinTool(tool.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPinned
                              ? t.accentLime.withValues(alpha: 0.16)
                              : t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isPinned
                                ? t.accentLime.withValues(alpha: 0.45)
                                : t.cardBorder,
                          ),
                        ),
                        child: Text(
                          '${isPinned ? '✓ ' : '+ '}${tool.name}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isPinned ? t.accentLime : t.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class FinanceBentoSection extends StatelessWidget {
  final SutradhaarController controller;

  const FinanceBentoSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final compact = c.isCompactDensity;
    final budgetTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'budget');
    final khataTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'khata');
    final emiTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'emi');
    final splitTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'split');

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: EdgeInsets.all(compact ? 10 : 14),
                radius: 22,
                onTap: () => c.launchToolById('budget'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SutradhaarSquircleBadge(
                          tool: budgetTool,
                          size: 32,
                          radius: 11,
                          iconSize: 16,
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Budget Tracker',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.textSecondary,
                      ),
                    ),
                    Text(
                      '₹${c.budgetBalance.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                    if (!compact)
                      Text(
                        '₹${c.budgetSpent.toStringAsFixed(0)} Spent • Tap to open',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: EdgeInsets.all(compact ? 10 : 14),
                radius: 22,
                onTap: () => c.launchToolById('khata'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SutradhaarSquircleBadge(
                          tool: khataTool,
                          size: 32,
                          radius: 11,
                          iconSize: 16,
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Khata Ledger',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.textSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '+₹${c.khataGet.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: t.accentEmerald,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '-₹${c.khataGive.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentRose,
                          ),
                        ),
                      ],
                    ),
                    if (!compact)
                      Text(
                        'Get / Give • Tap to open',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: const EdgeInsets.all(12),
                radius: 22,
                onTap: () => c.launchToolById(
                  'emi',
                  customActionLabel: 'Opened Loan EMI Calculator',
                ),
                child: Row(
                  children: [
                    SutradhaarSquircleBadge(
                      tool: emiTool,
                      size: 36,
                      radius: 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Loan EMI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            c.nextEmiSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentCyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BentoCard(
                tokens: t,
                padding: const EdgeInsets.all(12),
                radius: 22,
                onTap: () => c.launchToolById(
                  'split',
                  customActionLabel: 'Opened Split Bill',
                ),
                child: Row(
                  children: [
                    SutradhaarSquircleBadge(
                      tool: splitTool,
                      size: 36,
                      radius: 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Split Bill',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            c.splitBillSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.accentTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class FocusRadarSection extends StatelessWidget {
  final SutradhaarController controller;

  const FocusRadarSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 7,
          child: BentoCard(
            tokens: t,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Focus',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      '${c.completedHabitsCount}/${c.habits.length}',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: t.accentLime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (c.habits.isEmpty)
                  InkWell(
                    onTap: () => c.launchToolById('habits'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: t.cardBorder),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SutradhaarGlyph(
                            lucideIcon: LucideIcons.plus,
                            fallbackIcon: Icons.add_circle_outline_rounded,
                            size: 20,
                            color: t.accentLime,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No habits yet',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            'Tap to add daily habits',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9.5,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: c.habits.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      mainAxisExtent: 96,
                    ),
                    itemBuilder: (context, idx) {
                      final h = c.habits[idx];
                      return InkWell(
                        onTap: () => c.toggleHabit(h.id),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: t.cardBorder),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              HabitRingBadge(habit: h, tokens: t),
                              const SizedBox(height: 4),
                              Text(
                                h.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                h.meta,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 8.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 10),
                Divider(height: 1, color: t.cardBorder),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => c.launchToolById('timer'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.accentRose.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.timer,
                                fallbackIcon: Icons.timer_rounded,
                                size: 12,
                                color: t.accentRose,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Timer',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentRose,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: () => c.launchToolById('stopwatch'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.accentViolet.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.watch,
                                fallbackIcon: Icons.watch_later_rounded,
                                size: 12,
                                color: t.accentViolet,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Watch',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentViolet,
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
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              BentoCard(
                tokens: t,
                radius: 22,
                onTap: () => c.launchToolById(
                  'warranty',
                  customActionLabel: 'Checked Smart Warranty & Reminders',
                ),
                customGradient: [
                  const Color(0xFFF59E0B).withValues(alpha: t.isDark ? 0.16 : 0.14),
                  const Color(0xFFF43F5E).withValues(alpha: t.isDark ? 0.10 : 0.10),
                ],
                customBorder: t.accentAmber.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: t.accentAmber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SutradhaarGlyph(
                            lucideIcon: LucideIcons.triangleAlert,
                            fallbackIcon: Icons.warning_amber_rounded,
                            size: 14,
                            color: t.accentAmber,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: t.accentRose.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${c.warrantyAlertCount} ALERTS',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: t.accentRose,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      c.warrantyAlertTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      c.todayFocusAlertSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 9.5, color: t.textSecondary),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          'Open Radar',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: t.accentAmber,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 13,
                          color: t.accentAmber,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              BentoCard(
                tokens: t,
                radius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'QUICK PAY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: t.textSecondary,
                          ),
                        ),
                        InkWell(
                          onTap: () => c.launchToolById('qr'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SutradhaarGlyph(
                                lucideIcon: LucideIcons.qrCode,
                                fallbackIcon: Icons.qr_code_2_rounded,
                                size: 12,
                                color: t.accentCyan,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'QR',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: t.accentCyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: c.copyUpiId,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.userUpiId.isEmpty
                                        ? 'Setup UPI'
                                        : (c.upiCopied ? 'Copied!' : 'Copy UPI'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    c.userUpiId.isNotEmpty
                                        ? c.userUpiId
                                        : 'Tap to configure',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 8.5,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SutradhaarGlyph(
                              lucideIcon: LucideIcons.copy,
                              fallbackIcon: Icons.copy_rounded,
                              size: 12,
                              color: t.accentLime,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => c.launchToolById(
                        'qr',
                        customActionLabel: c.savedWifiSsid.isNotEmpty
                            ? 'Opened ${c.savedWifiSsid} Wi-Fi QR'
                            : 'Opened Wi-Fi QR',
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SutradhaarGlyph(
                                  lucideIcon: LucideIcons.wifi,
                                  fallbackIcon: Icons.wifi_rounded,
                                  size: 12,
                                  color: t.accentCyan,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    c.savedWifiSsid.isNotEmpty
                                        ? c.savedWifiSsid
                                        : 'Wi-Fi QR',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 13,
                            color: t.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class VaultMandiSection extends StatelessWidget {
  final SutradhaarController controller;

  const VaultMandiSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final vaultTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'vault');
    final mandiTool = kAllSutradhaarTools.firstWhere((e) => e.id == 'mandi');

    return Row(
      children: [
        Expanded(
          child: BentoCard(
            tokens: t,
            padding: const EdgeInsets.all(12),
            radius: 22,
            onTap: () => c.launchToolById('vault'),
            child: Row(
              children: [
                SutradhaarSquircleBadge(
                  tool: vaultTool,
                  size: 36,
                  radius: 12,
                  iconSize: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vault',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        'PIN & Passwords',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: t.accentAmber,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BentoCard(
            tokens: t,
            padding: const EdgeInsets.all(12),
            radius: 22,
            onTap: () => c.launchToolById('mandi'),
            child: Row(
              children: [
                SutradhaarSquircleBadge(
                  tool: mandiTool,
                  size: 36,
                  radius: 12,
                  iconSize: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mandi Bhav',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        c.mandiRateSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: t.accentLime,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ActivityFeedSection extends StatelessWidget {
  final SutradhaarController controller;

  const ActivityFeedSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final items = c.activityFeed.take(c.isCompactDensity ? 2 : 4).toList();

    return BentoCard(
      tokens: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SutradhaarGlyph(
                    lucideIcon: LucideIcons.activity,
                    fallbackIcon: Icons.show_chart_rounded,
                    size: 15,
                    color: t.accentLime,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Recent Tool Activity',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => c.launchToolById(
                  'history',
                  customActionLabel: 'Opened Unified History',
                ),
                child: Text(
                  'History →',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: t.accentLime,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'No recent activity yet • Launch any tool to see history here.',
                style: TextStyle(
                  fontSize: 10.5,
                  color: t.textSecondary,
                ),
              ),
            ),
          for (final item in items) ...[
            Builder(builder: (context) {
              final tool = kAllSutradhaarTools.firstWhere(
                (e) => e.id == item.toolId,
                orElse: () => kAllSutradhaarTools.first,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: () => c.launchToolById(tool.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        SutradhaarSquircleBadge(
                          tool: tool,
                          size: 28,
                          radius: 9,
                          iconSize: 14,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                item.meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          item.time,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 8.5,
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: t.textSecondary,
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
