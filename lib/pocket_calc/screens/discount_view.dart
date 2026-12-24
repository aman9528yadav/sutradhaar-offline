import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logic/calc_engine.dart';
import '../state/pocket_calc_controller.dart';
import '../theme/pocket_theme.dart';
import '../widgets/common_widgets.dart';

class DiscountView extends StatelessWidget {
  final PocketCalcController controller;

  const DiscountView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final currency = controller.currency;
    final res = controller.discountResult;
    final savingsRatio = res.originalPrice > 0
        ? (res.totalDiscountAmount / res.originalPrice).clamp(0.0, 1.0)
        : 0.0;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
      children: [
        PocketSurfaceCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Final Payable Price',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.textSecondary,
                    ),
                  ),
                  SamplePreviewBadge(visible: res.isSamplePreview),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                CalcEngine.formatMoney(res.finalPrice, currency),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'You save ${CalcEngine.formatMoney(res.totalDiscountAmount, currency)} (${res.effectiveDiscountPercent.toStringAsFixed(1)}% off)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: tokens.positive,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 8,
                  color: tokens.surfaceMuted,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: savingsRatio),
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutCubic,
                      builder: (context, widthFactor, _) {
                        return FractionallySizedBox(
                          widthFactor: widthFactor,
                          child: Container(
                            height: 8,
                            color: tokens.accent,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PocketSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Price & Discounts',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              PocketNumericField(
                label: 'Original Price',
                value: controller.discountPrice,
                hintText: CalcEngine.sampleDiscountPrice.toStringAsFixed(0),
                prefixText: currency.symbol,
                leadingIcon: LucideIcons.tag,
                onChanged: controller.setDiscountPrice,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PocketNumericField(
                      label: 'Discount',
                      value: controller.discountPercent,
                      hintText: CalcEngine.sampleDiscountPercent.toStringAsFixed(0),
                      suffixText: '%',
                      leadingIcon: LucideIcons.tag,
                      onChanged: controller.setDiscountPercent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PocketNumericField(
                      label: 'Extra Discount',
                      value: controller.extraDiscountPercent,
                      hintText:
                          CalcEngine.sampleExtraDiscountPercent.toStringAsFixed(0),
                      suffixText: '%',
                      leadingIcon: LucideIcons.percent,
                      onChanged: controller.setExtraDiscountPercent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PocketNumericField(
                label: 'Tax / GST (Optional)',
                value: controller.discountTaxPercent,
                hintText: CalcEngine.sampleDiscountTaxPercent.toStringAsFixed(0),
                suffixText: '%',
                leadingIcon: LucideIcons.wallet,
                onChanged: controller.setDiscountTaxPercent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PocketSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calculation Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              BreakdownRow(
                label: 'Original Price',
                value: CalcEngine.formatMoney(res.originalPrice, currency),
              ),
              BreakdownRow(
                label: 'Primary Discount (${res.discountPercent.toStringAsFixed(1)}%)',
                value: '-${CalcEngine.formatMoney(res.firstDiscountAmount, currency)}',
                valueColor: tokens.positive,
              ),
              if (res.extraDiscountPercent > 0)
                BreakdownRow(
                  label:
                      'Extra Discount (${res.extraDiscountPercent.toStringAsFixed(1)}%)',
                  value:
                      '-${CalcEngine.formatMoney(res.extraDiscountAmount, currency)}',
                  valueColor: tokens.positive,
                ),
              BreakdownRow(
                label: 'Subtotal After Discount',
                value: CalcEngine.formatMoney(res.discountedSubtotal, currency),
              ),
              BreakdownRow(
                label: 'Tax (${res.taxPercent.toStringAsFixed(1)}%)',
                value: '+${CalcEngine.formatMoney(res.taxAmount, currency)}',
                valueColor: tokens.warning,
              ),
              Divider(color: tokens.borderSubtle, height: 18),
              BreakdownRow(
                label: 'Final Payable Price',
                value: CalcEngine.formatMoney(res.finalPrice, currency),
                valueColor: tokens.accent,
                isBold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
