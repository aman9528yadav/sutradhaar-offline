import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../theme/vault_theme.dart';

class StatusBadge extends StatefulWidget {
  const StatusBadge({
    super.key,
    required this.status,
    required this.tokens,
  });

  final WarrantyStatus status;
  final VaultThemeTokens tokens;

  @override
  State<StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<StatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseOpacity = Tween<double>(begin: 1.0, end: 0.35).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (widget.status == WarrantyStatus.expiringSoon) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant StatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == WarrantyStatus.expiringSoon) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final VaultThemeTokens t = widget.tokens;

    Color bg;
    Color fg;
    Color dot;

    switch (widget.status) {
      case WarrantyStatus.active:
        bg = t.accentSoftBg;
        fg = t.accentSoftText;
        dot = t.accent;
      case WarrantyStatus.expiringSoon:
        bg = t.amberSoftBg;
        fg = t.amberSoftText;
        dot = t.amberAccent;
      case WarrantyStatus.expired:
        bg = t.roseSoftBg;
        fg = t.roseSoftText;
        dot = t.roseAccent;
    }

    Widget dotWidget = Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
    );

    if (widget.status == WarrantyStatus.expiringSoon && !reduceMotion) {
      dotWidget = FadeTransition(
        opacity: _pulseOpacity,
        child: dotWidget,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: dot.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          dotWidget,
          const SizedBox(width: 5),
          Text(
            widget.status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
