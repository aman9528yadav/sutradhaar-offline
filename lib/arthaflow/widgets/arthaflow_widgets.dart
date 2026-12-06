import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/arthaflow_models.dart';
import '../utils/arthaflow_utils.dart';
import '../state/arthaflow_controller.dart';

// ============================================================================
// 6. LUCIDE ICON REGISTRY + MATERIAL FALLBACK
// ============================================================================

class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const AppIcon(
    this.name, {
    super.key,
    this.size = 18,
    required this.color,
  });

  static IconData _resolveLucide(String name) {
    switch (name) {
      case 'Home':
        return LucideIcons.house;
      case 'ArrowLeftRight':
        return LucideIcons.arrowLeftRight;
      case 'PieChart':
        return LucideIcons.chartPie;
      case 'BarChart3':
        return LucideIcons.chartBar;
      case 'Layers':
        return LucideIcons.layers;
      case 'Search':
        return LucideIcons.search;
      case 'Bell':
        return LucideIcons.bell;
      case 'Sun':
        return LucideIcons.sun;
      case 'Moon':
        return LucideIcons.moon;
      case 'Plus':
        return LucideIcons.plus;
      case 'X':
        return LucideIcons.x;
      case 'ChevronRight':
        return LucideIcons.chevronRight;
      case 'ChevronLeft':
        return LucideIcons.chevronLeft;
      case 'SlidersHorizontal':
        return LucideIcons.slidersHorizontal;
      case 'ArrowUpRight':
        return LucideIcons.arrowUpRight;
      case 'ArrowDownLeft':
        return LucideIcons.arrowDownLeft;
      case 'CheckCircle2':
        return LucideIcons.circleCheck;
      case 'AlertTriangle':
        return LucideIcons.triangleAlert;
      case 'AlertCircle':
        return LucideIcons.circleAlert;
      case 'Sparkles':
        return LucideIcons.sparkles;
      case 'Download':
        return LucideIcons.download;
      case 'Trash2':
        return LucideIcons.trash2;
      case 'Edit3':
        return LucideIcons.penLine;
      case 'Copy':
        return LucideIcons.copy;
      case 'Eye':
        return LucideIcons.eye;
      case 'EyeOff':
        return LucideIcons.eyeOff;
      case 'Repeat':
        return LucideIcons.repeat;
      case 'Tag':
        return LucideIcons.tag;
      case 'Image':
      case 'ImageIcon':
        return LucideIcons.image;
      case 'Award':
        return LucideIcons.award;
      case 'CheckSquare':
        return LucideIcons.squareCheck;
      case 'Square':
        return LucideIcons.square;
      case 'RefreshCw':
        return LucideIcons.refreshCw;
      case 'Wallet':
        return LucideIcons.wallet;
      case 'CreditCard':
        return LucideIcons.creditCard;
      case 'Smartphone':
        return LucideIcons.smartphone;
      case 'Landmark':
        return LucideIcons.landmark;
      case 'Banknote':
        return LucideIcons.banknote;
      case 'TrendingUp':
        return LucideIcons.trendingUp;
      case 'Target':
        return LucideIcons.target;
      case 'Receipt':
        return LucideIcons.receipt;
      case 'Calendar':
        return LucideIcons.calendar;
      case 'Calculator':
        return LucideIcons.calculator;
      case 'Users':
        return LucideIcons.users;
      case 'ShieldCheck':
        return LucideIcons.shieldCheck;
      case 'Building2':
        return LucideIcons.building2;
      case 'Percent':
        return LucideIcons.percent;
      case 'Briefcase':
        return LucideIcons.briefcase;
      case 'HeartPulse':
        return LucideIcons.heartPulse;
      case 'ShoppingBag':
        return LucideIcons.shoppingBag;
      case 'Utensils':
        return LucideIcons.utensils;
      case 'Car':
        return LucideIcons.car;
      case 'GraduationCap':
        return LucideIcons.graduationCap;
      case 'Film':
        return LucideIcons.film;
      case 'Plane':
        return LucideIcons.plane;
      case 'Tv':
        return LucideIcons.tv;
      case 'User':
        return LucideIcons.user;
      case 'Zap':
        return LucideIcons.zap;
      default:
        return LucideIcons.tag;
    }
  }

  static IconData resolveFallbackMaterial(String name) {
    switch (name) {
      case 'Home':
        return Icons.home_rounded;
      case 'ArrowLeftRight':
        return Icons.swap_horiz_rounded;
      case 'PieChart':
        return Icons.pie_chart_rounded;
      case 'BarChart3':
        return Icons.bar_chart_rounded;
      case 'Layers':
        return Icons.layers_rounded;
      case 'Search':
        return Icons.search_rounded;
      case 'Bell':
        return Icons.notifications_rounded;
      case 'Sun':
        return Icons.light_mode_rounded;
      case 'Moon':
        return Icons.dark_mode_rounded;
      case 'Plus':
        return Icons.add_rounded;
      case 'X':
        return Icons.close_rounded;
      case 'ChevronRight':
        return Icons.chevron_right_rounded;
      case 'ChevronLeft':
        return Icons.chevron_left_rounded;
      case 'SlidersHorizontal':
        return Icons.tune_rounded;
      case 'ArrowUpRight':
        return Icons.north_east_rounded;
      case 'ArrowDownLeft':
        return Icons.south_west_rounded;
      case 'CheckCircle2':
        return Icons.check_circle_rounded;
      case 'AlertTriangle':
      case 'AlertCircle':
        return Icons.warning_amber_rounded;
      case 'Sparkles':
        return Icons.auto_awesome_rounded;
      case 'Download':
        return Icons.download_rounded;
      case 'Trash2':
        return Icons.delete_outline_rounded;
      case 'Edit3':
        return Icons.edit_rounded;
      case 'Copy':
        return Icons.copy_rounded;
      case 'Eye':
        return Icons.visibility_rounded;
      case 'EyeOff':
        return Icons.visibility_off_rounded;
      case 'Repeat':
        return Icons.repeat_rounded;
      case 'Image':
      case 'ImageIcon':
        return Icons.image_rounded;
      case 'Award':
        return Icons.emoji_events_rounded;
      case 'CheckSquare':
        return Icons.check_box_rounded;
      case 'Square':
        return Icons.check_box_outline_blank_rounded;
      case 'RefreshCw':
        return Icons.refresh_rounded;
      case 'Wallet':
        return Icons.account_balance_wallet_rounded;
      case 'CreditCard':
        return Icons.credit_card_rounded;
      case 'Smartphone':
        return Icons.smartphone_rounded;
      case 'Landmark':
        return Icons.account_balance_rounded;
      case 'Banknote':
        return Icons.payments_rounded;
      case 'TrendingUp':
        return Icons.trending_up_rounded;
      case 'Target':
        return Icons.track_changes_rounded;
      case 'Receipt':
        return Icons.receipt_long_rounded;
      case 'Calendar':
        return Icons.calendar_today_rounded;
      case 'Calculator':
        return Icons.calculate_rounded;
      case 'Users':
        return Icons.groups_rounded;
      case 'ShieldCheck':
        return Icons.verified_user_rounded;
      case 'Building2':
        return Icons.business_rounded;
      case 'Percent':
        return Icons.percent_rounded;
      case 'Briefcase':
        return Icons.work_rounded;
      case 'HeartPulse':
        return Icons.favorite_rounded;
      case 'ShoppingBag':
        return Icons.shopping_bag_rounded;
      case 'Utensils':
        return Icons.restaurant_rounded;
      case 'Car':
        return Icons.directions_car_rounded;
      case 'GraduationCap':
        return Icons.school_rounded;
      case 'Film':
        return Icons.movie_rounded;
      case 'Plane':
        return Icons.flight_rounded;
      case 'Tv':
        return Icons.tv_rounded;
      case 'User':
        return Icons.person_rounded;
      case 'Zap':
        return Icons.bolt_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      final iconData = _resolveLucide(name);
      return Icon(iconData, size: size, color: color);
    } catch (_) {
      return Icon(resolveFallbackMaterial(name), size: size, color: color);
    }
  }
}

// ============================================================================
// 7. PICKERS, ANIMATED OVERLAYS, SHEETS & CONFIRMATION DIALOGS
// ============================================================================

Future<String?> pickAppDate(
  BuildContext context, {
  required String currentDateStr,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  FeedbackService.selection();
  final tokens = context.tokens;
  final initial = parseDateSafe(currentDateStr);
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: firstDate ?? DateTime(2015, 1, 1),
    lastDate: lastDate ?? DateTime(2040, 12, 31),
    builder: (ctx, child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: tokens.accent,
                onPrimary: tokens.onAccent,
                surface: tokens.cardBg,
                onSurface: tokens.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );
  if (picked == null) return null;
  FeedbackService.tapLight();
  return DateFormat('yyyy-MM-dd').format(picked);
}

Future<String?> pickAppTime(
  BuildContext context, {
  required String currentTimeStr,
}) async {
  FeedbackService.selection();
  final tokens = context.tokens;
  int hour = 12;
  int minute = 0;
  final parts = currentTimeStr.split(':');
  if (parts.length == 2) {
    hour = int.tryParse(parts[0]) ?? 12;
    minute = int.tryParse(parts[1]) ?? 0;
  }

  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59)),
    builder: (ctx, child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: tokens.accent,
                onPrimary: tokens.onAccent,
                surface: tokens.cardBg,
                onSurface: tokens.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );
  if (picked == null) return null;
  FeedbackService.tapLight();
  return '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
}

class PressScaleCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const PressScaleCard({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.98,
  });

  @override
  State<PressScaleCard> createState() => _PressScaleCardState();
}

class _PressScaleCardState extends State<PressScaleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class ToastOverlay extends StatelessWidget {
  final List<ToastMessage> toasts;
  final ValueChanged<String> onDismiss;

  const ToastOverlay({
    super.key,
    required this.toasts,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (toasts.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.of(context).padding.top + 54,
      left: 16,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: toasts.map((t) {
          final isError = t.type == 'error';
          final isWarn = t.type == 'warning';
          final bgColor = isError
              ? tokens.expenseSoft
              : isWarn
                  ? tokens.warningSoft
                  : tokens.cardBg;
          final borderColor = isError
              ? tokens.expense
              : isWarn
                  ? tokens.warning
                  : tokens.accent;
          final textColor = isError
              ? tokens.expense
              : isWarn
                  ? tokens.warning
                  : tokens.textPrimary;

          return TweenAnimationBuilder<double>(
            key: ValueKey(t.id),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Opacity(
                opacity: val,
                child: Transform.translate(
                  offset: Offset(0, (1 - val) * -12),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  AppIcon(
                    isError
                        ? 'AlertCircle'
                        : isWarn
                            ? 'AlertTriangle'
                            : 'CheckCircle2',
                    size: 18,
                    color: borderColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t.message,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => onDismiss(t.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: AppIcon('X', size: 15, color: tokens.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
}) {
  FeedbackService.tapLight();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99020617),
    builder: (ctx) {
      final tokens = ctx.tokens;
      final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
      final safeBottom = MediaQuery.of(ctx).padding.bottom;

      return Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 430,
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: tokens.border),
                left: BorderSide(color: tokens.border),
                right: BorderSide(color: tokens.border),
              ),
            ),
            padding: EdgeInsets.only(bottom: bottomInset > 0 ? bottomInset : safeBottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: tokens.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: tokens.textPrimary,
                              ),
                            ),
                            if (subtitle != null && subtitle.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          FeedbackService.tapLight();
                          Navigator.of(ctx).pop();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.elevatedCardBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon('X', size: 16, color: tokens.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: tokens.border),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    child: builder(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<bool> showConfirmDeleteDialog({
  required BuildContext context,
  String title = 'Confirm Permanent Deletion',
  required String message,
  String confirmLabel = 'Delete Permanently',
}) async {
  FeedbackService.warningOrDelete();
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: const Color(0x99020617),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, anim, secondaryAnim) {
      final tokens = ctx.tokens;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Material(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(26),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tokens.cardBg,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: tokens.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tokens.expenseSoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: AppIcon('AlertTriangle', size: 22, color: tokens.expense),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: tokens.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                message,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            FeedbackService.tapLight();
                            Navigator.of(ctx).pop(false);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            FeedbackService.warningOrDelete();
                            Navigator.of(ctx).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tokens.expense,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            confirmLabel,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? false;
}

// ============================================================================
// 8. INTERACTIVE BAR & DONUT CHARTS
// ============================================================================

class IncomeExpenseBarChart extends StatefulWidget {
  final List<MonthlyBarPoint> data;
  final String currency;

  const IncomeExpenseBarChart({
    super.key,
    required this.data,
    required this.currency,
  });

  @override
  State<IncomeExpenseBarChart> createState() => _IncomeExpenseBarChartState();
}

class _IncomeExpenseBarChartState extends State<IncomeExpenseBarChart> {
  int? _selectedIdx;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final maxVal = math.max(
      1000.0,
      widget.data.fold<double>(0, (m, d) => math.max(m, math.max(d.income, d.expense))),
    );

    final activePoint = (_selectedIdx != null && _selectedIdx! < widget.data.length)
        ? widget.data[_selectedIdx!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _LegendDot(color: tokens.income, label: 'Income'),
                const SizedBox(width: 14),
                _LegendDot(color: tokens.expense, label: 'Expense'),
              ],
            ),
            if (activePoint != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.elevatedCardBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${activePoint.label}: +${formatMoney(activePoint.income, widget.currency, true)} / -${formatMoney(activePoint.expense, widget.currency, true)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          height: 164,
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: tokens.border)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(widget.data.length, (idx) {
              final item = widget.data[idx];
              final incFrac = item.income == 0 ? 0.03 : math.max(0.05, item.income / maxVal);
              final expFrac = item.expense == 0 ? 0.03 : math.max(0.05, item.expense / maxVal);
              final isSelected = _selectedIdx == idx;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    FeedbackService.selection();
                    setState(() => _selectedIdx = idx);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _AnimatedBar(
                                fraction: incFrac,
                                colors: const [Color(0xFF10B981), Color(0xFF2DD4BF)],
                                highlighted: isSelected,
                              ),
                              const SizedBox(width: 4),
                              _AnimatedBar(
                                fraction: expFrac,
                                colors: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
                                highlighted: isSelected,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                          color: isSelected ? tokens.accent : tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double fraction;
  final List<Color> colors;
  final bool highlighted;

  const _AnimatedBar({
    required this.fraction,
    required this.colors,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: fraction.clamp(0.03, 1.0)),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return FractionallySizedBox(
          heightFactor: val,
          child: Container(
            width: highlighted ? 14 : 12,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: colors,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: tokens.textSecondary,
          ),
        ),
      ],
    );
  }
}

class CategoryDonutChart extends StatefulWidget {
  final List<CategorySlice> items;
  final String currency;

  const CategoryDonutChart({
    super.key,
    required this.items,
    required this.currency,
  });

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final total = widget.items.fold<double>(0, (s, item) => s + item.amount);

    if (total <= 0 || widget.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            'No expense data available for this period.',
            style: TextStyle(fontSize: 13, color: tokens.textMuted),
          ),
        ),
      );
    }

    final safeIdx = _selectedIdx.clamp(0, widget.items.length - 1);
    final activeItem = widget.items[safeIdx];
    final activePct = ((activeItem.amount / total) * 100).round();

    return Column(
      children: [
        SizedBox(
          width: 148,
          height: 148,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTapDown: (details) {
                  final center = const Offset(74, 74);
                  final dx = details.localPosition.dx - center.dx;
                  final dy = details.localPosition.dy - center.dy;
                  var angle = math.atan2(dy, dx) + math.pi / 2;
                  if (angle < 0) angle += 2 * math.pi;
                  final targetFrac = angle / (2 * math.pi);

                  double acc = 0;
                  for (int i = 0; i < widget.items.length; i++) {
                    acc += widget.items[i].amount / total;
                    if (targetFrac <= acc) {
                      FeedbackService.selection();
                      setState(() => _selectedIdx = i);
                      break;
                    }
                  }
                },
                child: CustomPaint(
                  size: const Size(148, 148),
                  painter: _DonutRingPainter(
                    items: widget.items,
                    total: total,
                    selectedIdx: safeIdx,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeItem.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatMoney(activeItem.amount, widget.currency, true),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      '$activePct%',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(math.min(6, widget.items.length), (idx) {
          final item = widget.items[idx];
          final pct = ((item.amount / total) * 100).round();
          final selected = idx == safeIdx;

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () {
                FeedbackService.selection();
                setState(() => _selectedIdx = idx);
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? tokens.elevatedCardBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(item.colorHex),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      formatMoney(item.amount, widget.currency),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '$pct%',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 11, color: tokens.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DonutRingPainter extends CustomPainter {
  final List<CategorySlice> items;
  final double total;
  final int selectedIdx;

  _DonutRingPainter({
    required this.items,
    required this.total,
    required this.selectedIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 56.0;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < items.length; i++) {
      final sweep = (items[i].amount / total) * 2 * math.pi;
      final paint = Paint()
        ..color = Color(items[i].colorHex)
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == selectedIdx ? 18.0 : 14.0
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) =>
      oldDelegate.selectedIdx != selectedIdx ||
      oldDelegate.total != total ||
      oldDelegate.items != items;
}

