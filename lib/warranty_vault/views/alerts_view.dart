import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/swipeable_warranty_card.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    final VaultThemeTokens t = controller.tokens;
    final AlertBuckets buckets = controller.alertItems;
    final int cadence = controller.reminderCadenceDays;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Alerts & Claims',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      'Active expiry threshold: $cadence days before end date',
                      style: TextStyle(fontSize: 12, color: t.textMuted),
                    ),
                  ],
                ),
              ),
              Row(
                children: kCadenceOptions.map((int d) {
                  final bool active = cadence == d;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: GestureDetector(
                      onTap: () => controller.dispatch(SetCadenceEvent(d)),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active ? t.accent : t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${d}d',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: active ? t.onAccent : t.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              AppIcon(
                AppIconName.alertTriangle,
                size: 14,
                color: t.amberAccent,
              ),
              const SizedBox(width: 6),
              Text(
                'EXPIRING WITHIN $cadence DAYS (${buckets.urgent.length})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: t.amberAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (buckets.urgent.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.border),
              ),
              child: Text(
                'No warranties expiring within $cadence days.',
                style: TextStyle(fontSize: 12, color: t.textMuted),
              ),
            )
          else
            for (final EnrichedWarrantyItem ew in buckets.urgent) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.amberBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () =>
                          controller.dispatch(OpenDetailEvent(ew.item.id)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: t.amberSoftBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${ew.metrics.remainingDays} days left',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: t.amberSoftText,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'Exp ${formatDisplayDate(ew.item.expirationDate)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: t.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ew.item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: t.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${ew.item.brand} • ${ew.item.coverageType}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppIcon(
                            AppIconName.chevronRight,
                            size: 16,
                            color: t.textMuted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.border)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller
                                  .dispatch(OpenClaimSheetEvent(ew.item.id)),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 42),
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    AppIcon(
                                      AppIconName.phoneCall,
                                      size: 14,
                                      color: t.onAccent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Support & Log Claim',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: t.onAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => controller
                                .dispatch(OpenDetailEvent(ew.item.id)),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: t.surfaceSubtle,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Details',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: t.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          if (buckets.upcoming60.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                AppIcon(AppIconName.clock, size: 14, color: t.accent),
                const SizedBox(width: 6),
                Text(
                  'UPCOMING BEYOND ${cadence}D (UP TO 60D) (${buckets.upcoming60.length})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: t.accentSoftText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final EnrichedWarrantyItem ew in buckets.upcoming60) ...<Widget>[
              SwipeableWarrantyCard(
                enriched: ew,
                tokens: t,
                onEvent: controller.dispatch,
              ),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 10),
          Text(
            'EXPIRED COVERAGE (${buckets.expired.length})',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: t.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (buckets.expired.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.border),
              ),
              child: Text(
                'No expired warranties.',
                style: TextStyle(fontSize: 12, color: t.textMuted),
              ),
            )
          else
            for (final EnrichedWarrantyItem ew in buckets.expired) ...<Widget>[
              SwipeableWarrantyCard(
                enriched: ew,
                tokens: t,
                onEvent: controller.dispatch,
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
