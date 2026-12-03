import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppSymbols {
  static const String bullet = '\u2022';
  static const String emDash = '\u2014';
  static const String enDash = '\u2013';
  static const String arrowRight = '\u2192';
  static const String check = '\u2713';
  static const String ellipsis = '\u2026';
  static const String multiply = '\u00D7';
  static const String degree = '\u00B0';
  static const String rupee = '\u20B9';
}

class AppThemeSpec {
  final String id;
  final String label;
  final Color primary;
  final Color darkShellBg;
  final Color darkCardBg;
  final Color darkCardBorder;
  final Color darkSubTileBg;
  final Color lightShellBg;
  final Color lightCardBg;
  final Color lightCardBorder;
  final Color lightSubTileBg;

  const AppThemeSpec({
    required this.id,
    required this.label,
    required this.primary,
    required this.darkShellBg,
    required this.darkCardBg,
    required this.darkCardBorder,
    required this.darkSubTileBg,
    required this.lightShellBg,
    required this.lightCardBg,
    required this.lightCardBorder,
    required this.lightSubTileBg,
  });

  Color shellBg(bool isDark) => isDark ? darkShellBg : lightShellBg;
  Color cardBg(bool isDark) => isDark ? darkCardBg : lightCardBg;
  Color cardBorder(bool isDark) => isDark ? darkCardBorder : lightCardBorder;
  Color subTileBg(bool isDark) => isDark ? darkSubTileBg : lightSubTileBg;
}

class AppThemes {
  static const List<String> order = [
    'emerald',
    'rose',
    'indigo',
    'amber',
    'slate',
  ];

  static const Map<String, AppThemeSpec> map = {
    'emerald': AppThemeSpec(
      id: 'emerald',
      label: 'Emerald',
      primary: Color(0xFF10B981),
      darkShellBg: Color(0xFF061A14),
      darkCardBg: Color(0xFF0B261E),
      darkCardBorder: Color(0xFF153B30),
      darkSubTileBg: Color(0xFF0E3127),
      lightShellBg: Color(0xFFF3FBF7),
      lightCardBg: Color(0xFFFFFFFF),
      lightCardBorder: Color(0xFFCDEADD),
      lightSubTileBg: Color(0xFFE8F7F0),
    ),
    'rose': AppThemeSpec(
      id: 'rose',
      label: 'Rose',
      primary: Color(0xFFF43F5E),
      darkShellBg: Color(0xFF1C070D),
      darkCardBg: Color(0xFF2B0B15),
      darkCardBorder: Color(0xFF471323),
      darkSubTileBg: Color(0xFF370E1B),
      lightShellBg: Color(0xFFFDF5F7),
      lightCardBg: Color(0xFFFFFFFF),
      lightCardBorder: Color(0xFFF7D2DC),
      lightSubTileBg: Color(0xFFFBE8EE),
    ),
    'indigo': AppThemeSpec(
      id: 'indigo',
      label: 'Indigo',
      primary: Color(0xFF6366F1),
      darkShellBg: Color(0xFF090B1E),
      darkCardBg: Color(0xFF101433),
      darkCardBorder: Color(0xFF1D2459),
      darkSubTileBg: Color(0xFF151A42),
      lightShellBg: Color(0xFFF5F6FE),
      lightCardBg: Color(0xFFFFFFFF),
      lightCardBorder: Color(0xFFD7DBFB),
      lightSubTileBg: Color(0xFFE9ECFC),
    ),
    'amber': AppThemeSpec(
      id: 'amber',
      label: 'Amber',
      primary: Color(0xFFF59E0B),
      darkShellBg: Color(0xFF1B1105),
      darkCardBg: Color(0xFF291A08),
      darkCardBorder: Color(0xFF452C0E),
      darkSubTileBg: Color(0xFF36220A),
      lightShellBg: Color(0xFFFEF9F0),
      lightCardBg: Color(0xFFFFFFFF),
      lightCardBorder: Color(0xFFF8E2B8),
      lightSubTileBg: Color(0xFFFDF0D5),
    ),
    'slate': AppThemeSpec(
      id: 'slate',
      label: 'Slate',
      primary: Color(0xFF0EA5E9),
      darkShellBg: Color(0xFF07131D),
      darkCardBg: Color(0xFF0D2030),
      darkCardBorder: Color(0xFF18364F),
      darkSubTileBg: Color(0xFF11293E),
      lightShellBg: Color(0xFFF2F8FC),
      lightCardBg: Color(0xFFFFFFFF),
      lightCardBorder: Color(0xFFCCE4F6),
      lightSubTileBg: Color(0xFFE3F1FB),
    ),
  };

  static AppThemeSpec byId(String id) => map[id] ?? map['emerald']!;
}

class AppColors {
  static const Color darkTextPrimary = Color(0xFFF4F4F5);
  static const Color lightTextPrimary = Color(0xFF18181B);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color zinc400 = Color(0xFFA1A1AA);
  static const Color zinc600 = Color(0xFF52525B);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color partialDarkFallback = Color(0xFF27493F);
}

class HabitIcons {
  static const Map<String, IconData> registry = {
    'droplets': LucideIcons.droplets,
    'footprints': LucideIcons.footprints,
    'yoga': LucideIcons.sprout,
    'book': LucideIcons.bookMarked,
    'dumbbell': LucideIcons.dumbbell,
    'brain': LucideIcons.brain,
    'coffee': LucideIcons.coffee,
    'moon': LucideIcons.moonStar,
    'heart': LucideIcons.heartPulse,
    'briefcase': LucideIcons.briefcase,
    'wallet': LucideIcons.wallet,
    'target': LucideIcons.target,
    'check': LucideIcons.circleCheck,
    'sunrise': LucideIcons.sunrise,
    'sunset': LucideIcons.sunset,
    'smile': LucideIcons.smile,
    'zap': LucideIcons.zap,
    'shield': LucideIcons.shieldCheck,
    'music': LucideIcons.music,
    'laptop': LucideIcons.laptop,
    'award': LucideIcons.award,
  };

  static IconData resolve(String key) => registry[key] ?? LucideIcons.target;
}

class HabitIcon extends StatelessWidget {
  final String iconKey;
  final double size;
  final Color? color;

  const HabitIcon({
    super.key,
    this.iconKey = 'target',
    this.size = 16.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      HabitIcons.resolve(iconKey),
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}

class SpringPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final HitTestBehavior behavior;

  const SpringPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<SpringPressable> createState() => _SpringPressableState();
}

class _SpringPressableState extends State<SpringPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const SpringDescription _spring = SpringDescription(
    mass: 1.0,
    stiffness: 550.0,
    damping: 28.0,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    final sim = SpringSimulation(_spring, _controller.value, target, 0.0);
    _controller.animateWith(sim);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: enabled ? (_) => _animateTo(widget.pressedScale) : null,
      onTapUp: enabled
          ? (_) {
              _animateTo(1.0);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: enabled ? () => _animateTo(1.0) : null,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _controller.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

Future<T?> showAppGeneralDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double barrierAlpha = 0.65,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: barrierAlpha),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, animation, secondaryAnimation) => builder(ctx),
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class AppDropdownOption<T> {
  final T value;
  final String label;

  const AppDropdownOption({
    required this.value,
    required this.label,
  });
}

class AppFloatingDropdown<T> extends StatefulWidget {
  final T value;
  final List<AppDropdownOption<T>> options;
  final ValueChanged<T> onChanged;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color borderColor;
  final Color accentColor;
  final Color textColor;

  const AppFloatingDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.borderColor,
    required this.accentColor,
    required this.textColor,
  });

  @override
  State<AppFloatingDropdown<T>> createState() => _AppFloatingDropdownState<T>();
}

class _AppFloatingDropdownState<T> extends State<AppFloatingDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggleMenu() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted && _isOpen) {
      setState(() => _isOpen = false);
    }
  }

  void _showOverlay() {
    final renderBox = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4.0),
              child: Material(
                color: Colors.transparent,
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, t, child) {
                    return Opacity(
                      opacity: t,
                      child: Align(
                        alignment: Alignment.topLeft,
                        heightFactor: t.clamp(0.01, 1.0),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    width: size.width,
                    constraints: const BoxConstraints(maxHeight: 220.0),
                    decoration: BoxDecoration(
                      color: widget.surfaceColor,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: widget.borderColor, width: 1.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 16.0,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13.0),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < widget.options.length; i++) ...[
                              if (i > 0)
                                Container(
                                  height: 1.0,
                                  color: widget.borderColor.withValues(alpha: 0.5),
                                ),
                              SpringPressable(
                                pressedScale: 0.97,
                                onTap: () {
                                  final selected = widget.options[i].value;
                                  _removeOverlay();
                                  widget.onChanged(selected);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0,
                                    vertical: 8.5,
                                  ),
                                  color: widget.options[i].value == widget.value
                                      ? widget.accentColor.withValues(alpha: 0.14)
                                      : Colors.transparent,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          widget.options[i].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            fontWeight: widget.options[i].value == widget.value
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: widget.options[i].value == widget.value
                                                ? widget.accentColor
                                                : widget.textColor,
                                          ),
                                        ),
                                      ),
                                      if (widget.options[i].value == widget.value)
                                        Icon(
                                          LucideIcons.check,
                                          size: 13.0,
                                          color: widget.accentColor,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = widget.options.firstWhere(
      (o) => o.value == widget.value,
      orElse: () => widget.options.first,
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: SpringPressable(
        pressedScale: 0.98,
        onTap: _toggleMenu,
        child: Container(
          key: _anchorKey,
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selectedOption.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: widget.textColor,
                  ),
                ),
              ),
              const SizedBox(width: 4.0),
              AnimatedRotation(
                turns: _isOpen ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  LucideIcons.chevronDown,
                  size: 14.0,
                  color: widget.textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
