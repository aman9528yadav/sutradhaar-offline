import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter/physics.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'calendar_theme.dart';

// ============================================================================
// 5. Custom Spring Physics Button, Floating Overlay Dropdown & Custom Dialogs
// ============================================================================
class SpringPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final HitTestBehavior behavior;

  const SpringPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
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
    final simulation = SpringSimulation(
      _spring,
      _controller.value,
      target,
      0.0,
    );
    _controller.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: widget.onTap == null
          ? null
          : (_) => _animateTo(widget.pressedScale),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _animateTo(1.0);
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => _animateTo(1.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _controller.value.clamp(0.88, 1.04),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class AppDropdownItem<T> {
  final T value;
  final String label;
  const AppDropdownItem({required this.value, required this.label});
}

/// Floating OverlayEntry Dropdown — floats cleanly over content without shifting layout
class AppFloatingDropdown<T> extends StatefulWidget {
  final T value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T> onChanged;
  final Color fieldBg;
  final Color fieldBorder;
  final Color fieldText;
  final Color menuBg;
  final Color menuBorder;
  final Color activeItemBg;
  final Color activeItemText;
  final Color mutedText;
  final double? minMenuWidth;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final FontWeight fontWeight;
  final double borderRadius;

  const AppFloatingDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.fieldBg,
    required this.fieldBorder,
    required this.fieldText,
    required this.menuBg,
    required this.menuBorder,
    required this.activeItemBg,
    required this.activeItemText,
    required this.mutedText,
    this.minMenuWidth,
    this.padding = const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
    this.fontSize = 12.0,
    this.fontWeight = FontWeight.w600,
    this.borderRadius = 12.0,
  });

  @override
  State<AppFloatingDropdown<T>> createState() => _AppFloatingDropdownState<T>();
}

class _AppFloatingDropdownState<T> extends State<AppFloatingDropdown<T>>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
    );
  }

  @override
  void dispose() {
    _removeOverlay(immediate: true);
    _animController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_overlayEntry != null) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _removeOverlay({bool immediate = false}) {
    if (_overlayEntry == null) return;
    if (immediate) {
      _overlayEntry?.remove();
      _overlayEntry = null;
      return;
    }
    _animController.reverse().whenComplete(() {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }

  void _showOverlay() {
    final renderBox =
        _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.sizeOf(context);
    final menuWidth = math.max(widget.minMenuWidth ?? size.width, size.width);
    final openUpward = offset.dy > screenSize.height * 0.62;
    final alignRight = (offset.dx + menuWidth) > (screenSize.width - 12.0);

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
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
              targetAnchor: openUpward
                  ? (alignRight ? Alignment.topRight : Alignment.topLeft)
                  : (alignRight ? Alignment.bottomRight : Alignment.bottomLeft),
              followerAnchor: openUpward
                  ? (alignRight ? Alignment.bottomRight : Alignment.bottomLeft)
                  : (alignRight ? Alignment.topRight : Alignment.topLeft),
              offset: Offset(0, openUpward ? -6.0 : 6.0),
              child: Material(
                type: MaterialType.transparency,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _animController,
                    curve: Curves.easeOut,
                  ),
                  child: SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: _animController,
                      curve: Curves.easeOutCubic,
                    ),
                    axisAlignment: openUpward ? 1.0 : -1.0,
                    child: Container(
                      width: menuWidth,
                      constraints: const BoxConstraints(maxHeight: 230.0),
                      decoration: BoxDecoration(
                        color: widget.menuBg,
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius),
                        border:
                            Border.all(color: widget.menuBorder, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.slate950.withValues(alpha: 0.25),
                            blurRadius: 16.0,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius - 1.5),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: List.generate(widget.items.length, (i) {
                              final item = widget.items[i];
                              final isSelected = item.value == widget.value;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SpringPressable(
                                    pressedScale: 0.98,
                                    onTap: () {
                                      widget.onChanged(item.value);
                                      _removeOverlay();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                        vertical: 9.0,
                                      ),
                                      color: isSelected
                                          ? widget.activeItemBg
                                          : widget.menuBg,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: widget.fontSize,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: isSelected
                                                    ? widget.activeItemText
                                                    : widget.fieldText,
                                              ),
                                            ),
                                          ),
                                          if (isSelected) ...[
                                            const SizedBox(width: 6.0),
                                            Icon(
                                              LucideIcons.check,
                                              size: 13.0,
                                              color: widget.activeItemText,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (i < widget.items.length - 1)
                                    Container(
                                      height: 1.0,
                                      color: widget.menuBorder
                                          .withValues(alpha: 0.45),
                                    ),
                                ],
                              );
                            }),
                          ),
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

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    _animController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.items.firstWhere(
      (it) => it.value == widget.value,
      orElse: () => widget.items.first,
    );
    return CompositedTransformTarget(
      link: _layerLink,
      child: SpringPressable(
        key: _anchorKey,
        pressedScale: 0.97,
        onTap: _toggleMenu,
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.fieldBg,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: widget.fieldBorder, width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  current.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: widget.fontWeight,
                    color: widget.fieldText,
                  ),
                ),
              ),
              const SizedBox(width: 6.0),
              Icon(
                LucideIcons.chevronDown,
                size: 14.0,
                color: widget.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Bottom Sheet Dialog via showGeneralDialog (NO Material showModalBottomSheet)
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss sheet',
    barrierColor: AppColors.modalBackdrop.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {},
                child: builder(dialogContext),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: child,
        ),
      );
    },
  );
}
