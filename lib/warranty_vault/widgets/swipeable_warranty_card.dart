import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../services/feedback_service.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import 'app_icon.dart';
import 'status_badge.dart';

class SwipeableWarrantyCard extends StatefulWidget {
  const SwipeableWarrantyCard({
    super.key,
    required this.enriched,
    required this.tokens,
    required this.onEvent,
  });

  final EnrichedWarrantyItem enriched;
  final VaultThemeTokens tokens;
  final void Function(VaultEvent) onEvent;

  @override
  State<SwipeableWarrantyCard> createState() => _SwipeableWarrantyCardState();
}

class _SwipeableWarrantyCardState extends State<SwipeableWarrantyCard> {
  static const double _swipeThreshold = 64.0;
  static const double _maxDrag = 110.0;

  double _dragX = 0.0;
  bool _isDragging = false;
  bool _crossedThreshold = false;

  void _onHorizontalDragStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
      _crossedThreshold = false;
    });
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    final double next = (_dragX + details.delta.dx).clamp(-_maxDrag, _maxDrag);
    final bool nowCrossed = next.abs() >= _swipeThreshold;
    if (nowCrossed && !_crossedThreshold) {
      VaultFeedback.medium();
      _crossedThreshold = true;
    } else if (!nowCrossed) {
      _crossedThreshold = false;
    }
    setState(() {
      _dragX = next;
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final double finalX = _dragX;
    setState(() {
      _isDragging = false;
      _dragX = 0.0;
      _crossedThreshold = false;
    });

    if (finalX >= _swipeThreshold) {
      widget.onEvent(ToggleClaimedEvent(widget.enriched.item.id));
    } else if (finalX <= -_swipeThreshold) {
      widget.onEvent(OpenEditFormEvent(widget.enriched.item));
    }
  }

  @override
  Widget build(BuildContext context) {
    final WarrantyItem item = widget.enriched.item;
    final WarrantyMetrics metrics = widget.enriched.metrics;
    final VaultThemeTokens t = widget.tokens;
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final Color progressColor = switch (metrics.status) {
      WarrantyStatus.expired => t.roseAccent.withValues(alpha: 0.75),
      WarrantyStatus.expiringSoon => t.amberAccent,
      WarrantyStatus.active => t.accent,
    };

    final String daysLabel = metrics.remainingDays < 0
        ? 'Expired ${metrics.remainingDays.abs()}d ago'
        : metrics.remainingDays == 0
            ? 'Expires today'
            : '${metrics.remainingDays}d remaining';

    final double claimHintOpacity =
        _dragX > 16 ? ((_dragX - 16) / 48).clamp(0.0, 1.0) : 0.0;
    final double editHintOpacity =
        _dragX < -16 ? (((-_dragX) - 16) / 48).clamp(0.0, 1.0) : 0.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Container(
              color: t.surfaceSubtle,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Opacity(
                    opacity: claimHintOpacity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppIcon(
                          AppIconName.checkCircle2,
                          size: 16,
                          color: t.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.isClaimed ? 'Unclaim' : 'Mark Claimed',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Opacity(
                    opacity: editHintOpacity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.amberAccent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        AppIcon(
                          AppIconName.edit3,
                          size: 16,
                          color: t.amberAccent,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onHorizontalDragStart: _onHorizontalDragStart,
            onHorizontalDragUpdate: _onHorizontalDragUpdate,
            onHorizontalDragEnd: _onHorizontalDragEnd,
            onTap: () {
              if (_dragX.abs() < 6) {
                widget.onEvent(OpenDetailEvent(item.id));
              }
            },
            child: AnimatedContainer(
              duration: _isDragging || reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(_dragX, 0, 0),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: t.border),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: t.accentSoftBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          resolveItemIconName(item),
                          size: 20,
                          color: t.accentSoftText,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.brand} • ${item.coverageType == 'Extended / AMC' ? 'AMC' : 'Std'} • ${formatINR(item.price)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: metrics.status, tokens: t),
                    ],
                  ),
                  if (item.isClaimed ||
                      metrics.hasActiveReturnWindow ||
                      item.claims.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        if (item.isClaimed)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentSoftBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AppIcon(
                                  AppIconName.tag,
                                  size: 10,
                                  color: t.accentSoftText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Claimed',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: t.accentSoftText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (metrics.hasActiveReturnWindow)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: t.tealSoftBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Return window: ${metrics.returnDaysLeft}d left',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: t.tealSoftText,
                              ),
                            ),
                          ),
                        if (item.claims.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: t.surfaceSubtle,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AppIcon(
                                  AppIconName.history,
                                  size: 10,
                                  color: t.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${item.claims.length} log${item.claims.length > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 6,
                      width: double.infinity,
                      color: t.surfaceSubtle,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            end: (metrics.progressPercent / 100.0).clamp(0.0, 1.0),
                          ),
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          builder: (BuildContext ctx, double val, Widget? child) {
                            return FractionallySizedBox(
                              widthFactor: val,
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: progressColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        daysLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        'Exp: ${formatDisplayDate(item.expirationDate)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: t.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: t.border)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        GestureDetector(
                          onTap: () =>
                              widget.onEvent(ToggleClaimedEvent(item.id)),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 34),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: item.isClaimed ? t.accent : t.accentSoftBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.isClaimed ? 'Claimed ✓' : 'Mark Claimed',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color:
                                    item.isClaimed ? t.onAccent : t.accentSoftText,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            GestureDetector(
                              onTap: () =>
                                  widget.onEvent(OpenEditFormEvent(item)),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () =>
                                  widget.onEvent(DeleteWarrantyEvent(item.id)),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: t.roseSoftBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Archive',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: t.roseSoftText,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
