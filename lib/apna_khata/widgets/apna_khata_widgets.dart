import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/apna_khata_models.dart';
import '../utils/apna_khata_utils.dart';
class KhataIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const KhataIcon({
    super.key,
    required this.name,
    required this.size,
    required this.color,
  });

  static IconData _resolveLucide(String key) {
    switch (key) {
      case 'IndianRupee':
        return LucideIcons.indianRupee;
      case 'Building2':
        return LucideIcons.building2;
      case 'Users':
        return LucideIcons.users;
      case 'Wallet':
        return LucideIcons.wallet;
      case 'BarChart3':
        return LucideIcons.barChart3;
      case 'MoreHorizontal':
        return LucideIcons.moreHorizontal;
      case 'Plus':
        return LucideIcons.plus;
      case 'ChevronRight':
        return LucideIcons.chevronRight;
      case 'CheckCircle2':
        return LucideIcons.checkCircle2;
      case 'Undo2':
        return LucideIcons.undo2;
      case 'UserCheck':
        return LucideIcons.userCheck;
      case 'Search':
        return LucideIcons.search;
      case 'Phone':
        return LucideIcons.phone;
      case 'MessageSquare':
        return LucideIcons.messageSquare;
      case 'Bell':
        return LucideIcons.bell;
      case 'ArrowUpRight':
        return LucideIcons.arrowUpRight;
      case 'ArrowDownLeft':
        return LucideIcons.arrowDownLeft;
      case 'Calendar':
        return LucideIcons.calendar;
      case 'FileText':
        return LucideIcons.fileText;
      case 'Download':
        return LucideIcons.download;
      case 'QrCode':
        return LucideIcons.qrCode;
      case 'Edit3':
        return LucideIcons.edit3;
      case 'Trash2':
        return LucideIcons.trash2;
      case 'Check':
        return LucideIcons.check;
      case 'X':
        return LucideIcons.x;
      case 'Clock':
        return LucideIcons.clock;
      case 'ShieldCheck':
        return LucideIcons.shieldCheck;
      case 'Copy':
        return LucideIcons.copy;
      case 'Share2':
        return LucideIcons.share2;
      case 'UserPlus':
        return LucideIcons.userPlus;
      case 'ChevronDown':
        return LucideIcons.chevronDown;
      case 'Sun':
        return LucideIcons.sun;
      case 'Moon':
        return LucideIcons.moon;
      default:
        return LucideIcons.circle;
    }
  }

  static IconData _resolveFallback(String key) {
    switch (key) {
      case 'Building2':
        return Icons.business_rounded;
      case 'Users':
        return Icons.people_alt_rounded;
      case 'Wallet':
        return Icons.account_balance_wallet_rounded;
      case 'BarChart3':
        return Icons.bar_chart_rounded;
      case 'MoreHorizontal':
        return Icons.more_horiz_rounded;
      case 'Plus':
        return Icons.add_rounded;
      case 'ChevronRight':
        return Icons.chevron_right_rounded;
      case 'CheckCircle2':
        return Icons.check_circle_rounded;
      case 'Undo2':
        return Icons.undo_rounded;
      case 'UserCheck':
        return Icons.verified_user_rounded;
      case 'Search':
        return Icons.search_rounded;
      case 'Phone':
        return Icons.call_rounded;
      case 'MessageSquare':
        return Icons.chat_rounded;
      case 'Bell':
        return Icons.notifications_rounded;
      case 'ArrowUpRight':
        return Icons.north_east_rounded;
      case 'ArrowDownLeft':
        return Icons.south_west_rounded;
      case 'Calendar':
        return Icons.calendar_today_rounded;
      case 'FileText':
        return Icons.description_rounded;
      case 'Download':
        return Icons.download_rounded;
      case 'QrCode':
        return Icons.qr_code_2_rounded;
      case 'Edit3':
        return Icons.edit_rounded;
      case 'Trash2':
        return Icons.delete_outline_rounded;
      case 'X':
        return Icons.close_rounded;
      case 'Clock':
        return Icons.schedule_rounded;
      case 'ShieldCheck':
        return Icons.verified_rounded;
      case 'Copy':
        return Icons.copy_rounded;
      case 'Share2':
        return Icons.share_rounded;
      case 'UserPlus':
        return Icons.person_add_alt_1_rounded;
      case 'ChevronDown':
        return Icons.keyboard_arrow_down_rounded;
      case 'Sun':
        return Icons.wb_sunny_rounded;
      case 'Moon':
        return Icons.nightlight_round;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = _resolveLucide(name);
    if (primary.fontFamily != null) {
      return Icon(primary, size: size, color: color);
    }
    return Icon(_resolveFallback(name), size: size, color: color);
  }
}

// ============================================================================
// APPLICATION STATE CONTROLLER
// ============================================================================

// ============================================================================
// NATIVE DATE PICKER & SHARED ANIMATED WIDGETS
// ============================================================================

Future<String?> pickKhataDate({
  required BuildContext context,
  required KhataThemeTokens tokens,
  required String currentIso,
  String? helpText,
}) async {
  KhataFeedback.tapSelection();
  final parsed = KhataFormatters.parseIsoDate(currentIso) ?? DateTime.now();
  final initial = DateTime(parsed.year, parsed.month, parsed.day);
  final firstDate = DateTime(2000, 1, 1);
  final lastDate = DateTime(2100, 12, 31);
  final clampedInitial = initial.isBefore(firstDate)
      ? firstDate
      : (initial.isAfter(lastDate) ? lastDate : initial);

  final picked = await showDatePicker(
    context: context,
    initialDate: clampedInitial,
    firstDate: firstDate,
    lastDate: lastDate,
    helpText: helpText,
    builder: (ctx, child) {
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          brightness: tokens.isDark ? Brightness.dark : Brightness.light,
          colorScheme: ColorScheme(
            brightness: tokens.isDark ? Brightness.dark : Brightness.light,
            primary: tokens.accentPrimary,
            onPrimary: tokens.onAccent,
            secondary: tokens.accentSoftText,
            onSecondary: tokens.surfaceCard,
            error: tokens.negativeText,
            onError: Colors.white,
            surface: tokens.surfaceCard,
            onSurface: tokens.textPrimary,
          ),
          dialogBackgroundColor: tokens.surfaceCard,
          datePickerTheme: DatePickerThemeData(
            backgroundColor: tokens.surfaceCard,
            headerBackgroundColor: tokens.headerBackground,
            headerForegroundColor: tokens.textPrimary,
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.onAccent;
              if (states.contains(WidgetState.disabled)) {
                return tokens.textMuted.withOpacity(0.4);
              }
              return tokens.textPrimary;
            }),
            dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.accentPrimary;
              return null;
            }),
            todayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return tokens.onAccent;
              return tokens.accentPrimary;
            }),
            todayBorder: BorderSide(color: tokens.accentPrimary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );

  if (picked == null) return null;
  KhataFeedback.tapLight();
  return '${picked.year}-${KhataFormatters.twoDigits(picked.month)}-${KhataFormatters.twoDigits(picked.day)}';
}

class KhataPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;
  final Curve curve;

  const KhataPressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.97,
    this.duration = const Duration(milliseconds: 110),
    this.curve = Curves.easeInOut,
  });

  @override
  State<KhataPressScale> createState() => _KhataPressScaleState();
}

class _KhataPressScaleState extends State<KhataPressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final targetScale = (!reduceMotion && _isPressed) ? widget.pressedScale : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap?.call();
      },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: targetScale,
        duration: reduceMotion ? Duration.zero : widget.duration,
        curve: widget.curve,
        child: widget.child,
      ),
    );
  }
}

class KhataCreditProgressBar extends StatelessWidget {
  final KhataThemeTokens tokens;
  final double usedAmount;
  final double creditLimit;

  const KhataCreditProgressBar({
    super.key,
    required this.tokens,
    required this.usedAmount,
    required this.creditLimit,
  });

  @override
  Widget build(BuildContext context) {
    if (creditLimit <= 0) return const SizedBox.shrink();
    final safeUsed = usedAmount < 0 ? 0.0 : usedAmount;
    final ratio = (safeUsed / creditLimit).clamp(0.0, 1.0);
    final exceeded = safeUsed > creditLimit;
    final barColor = exceeded ? tokens.negativeText : tokens.accentPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Credit Limit Usage',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
            Text(
              '${KhataFormatters.formatInr(safeUsed)} / ${KhataFormatters.formatInr(creditLimit)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: tokens.isDark
                ? const Color(0xFF03140E)
                : tokens.accentPrimary.withOpacity(0.18),
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  width: constraints.maxWidth * ratio,
                  height: 6,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class KhataToastOverlay extends StatelessWidget {
  final KhataThemeTokens tokens;
  final List<ToastMessage> toasts;
  final bool hasUndo;
  final String? undoLabel;
  final VoidCallback onUndo;

  const KhataToastOverlay({
    super.key,
    required this.tokens,
    required this.toasts,
    required this.hasUndo,
    this.undoLabel,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final dur = reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return IgnorePointer(
      ignoring: !hasUndo,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: dur,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: hasUndo
                ? IgnorePointer(
                    key: const ValueKey('undo-active'),
                    ignoring: false,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF022C22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF047857).withOpacity(0.65),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Deleted "${undoLabel ?? ''}"',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: onUndo,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                KhataIcon(
                                  name: 'Undo2',
                                  size: 14,
                                  color: Color(0xFFFCD34D),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'UNDO',
                                  style: TextStyle(
                                    color: Color(0xFFFCD34D),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('undo-empty')),
          ),
          ...toasts.map((t) {
            final isWarn = t.tone == ToastTone.warning;
            return AnimatedSwitcher(
              key: ValueKey('toast-${t.id}'),
              duration: dur,
              child: Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: isWarn ? const Color(0xFF451A03) : const Color(0xFF022C22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isWarn
                        ? const Color(0xFFB45309).withOpacity(0.65)
                        : const Color(0xFF047857).withOpacity(0.65),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KhataIcon(
                      name: 'CheckCircle2',
                      size: 14,
                      color: Color(0xFF34D399),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        t.text,
                        style: TextStyle(
                          color: isWarn
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFECFDF5),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

Future<T?> showKhataSheet<T>({
  required BuildContext context,
  required KhataThemeTokens tokens,
  required Widget Function(BuildContext sheetContext) builder,
}) {
  KhataFeedback.tapLight();
  final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.5),
    transitionAnimationController: reduceMotion
        ? (AnimationController(vsync: Navigator.of(context), duration: Duration.zero)
          ..value = 1.0)
        : null,
    builder: (ctx) {
      final viewInsets = MediaQuery.of(ctx).viewInsets;
      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: tokens.shellBackground,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border.all(color: tokens.borderSubtle),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x38000000),
                      blurRadius: 24,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: builder(ctx),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// ============================================================================
// SHEETS / MODALS
// ============================================================================

