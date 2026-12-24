import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logic/calc_engine.dart';
import '../models/calc_models.dart';
import '../state/pocket_calc_controller.dart';
import '../theme/pocket_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/emi_donut_chart.dart';

class EmiView extends StatefulWidget {
  final PocketCalcController controller;

  const EmiView({super.key, required this.controller});

  @override
  State<EmiView> createState() => _EmiViewState();
}

class _EmiViewState extends State<EmiView> {
  bool _isFlatRate = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final tokens = context.tokens;
    final currency = controller.currency;
    final baseRes = controller.emiResult;
    final isYears = controller.tenureUnit == TenureUnit.years;
    final p = double.tryParse(controller.loanPrincipal) ?? CalcEngine.sampleLoanPrincipal;
    final r = double.tryParse(controller.loanRate) ?? CalcEngine.sampleLoanRate;
    final tVal = double.tryParse(controller.loanTenure) ?? (isYears ? 5.0 : 60.0);
    final months = isYears ? (tVal * 12).round() : tVal.round();
    final flatInterest = p * (r / 100.0) * (months / 12.0);
    final flatTotal = p + flatInterest;
    final flatEmi = months > 0 ? flatTotal / months : 0.0;
    final res = _isFlatRate
        ? EmiResult(
            monthlyEmi: flatEmi,
            totalInterest: flatInterest,
            totalPayment: flatTotal,
            principal: p,
            totalMonths: months,
            annualRate: r,
            principalRatio: flatTotal > 0 ? p / flatTotal : 0.0,
            interestRatio: flatTotal > 0 ? flatInterest / flatTotal : 0.0,
            isSamplePreview: baseRes.isSamplePreview,
            yearlySchedule: baseRes.yearlySchedule,
          )
        : baseRes;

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
                    'Monthly EMI',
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
                CalcEngine.formatMoney(res.monthlyEmi, currency),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  EmiDonutChart(
                    principalRatio: res.principalRatio,
                    interestRatio: res.interestRatio,
                    centerTopLabel: 'Total Pay',
                    centerValue:
                        CalcEngine.formatCompactMoney(res.totalPayment, currency),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      children: [
                        _LegendMetricTile(
                          dotColor: tokens.accent,
                          label: 'Principal',
                          value: CalcEngine.formatCompactMoney(
                            res.principal,
                            currency,
                          ),
                          percentText:
                              '${(res.principalRatio * 100).toStringAsFixed(1)}%',
                        ),
                        const SizedBox(height: 8),
                        _LegendMetricTile(
                          dotColor: tokens.warning,
                          label: 'Total Interest',
                          value: CalcEngine.formatCompactMoney(
                            res.totalInterest,
                            currency,
                          ),
                          percentText:
                              '${(res.interestRatio * 100).toStringAsFixed(1)}%',
                        ),
                        const SizedBox(height: 8),
                        _LegendMetricTile(
                          dotColor: tokens.accentSecondary,
                          label: 'Total Payable',
                          value: CalcEngine.formatCompactMoney(
                            res.totalPayment,
                            currency,
                          ),
                          percentText: '${res.totalMonths} mo',
                        ),
                      ],
                    ),
                  ),
                ],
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
                'Loan Parameters',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              PocketNumericField(
                label: 'Loan Principal Amount',
                value: controller.loanPrincipal,
                hintText: CalcEngine.sampleLoanPrincipal.toStringAsFixed(0),
                prefixText: currency.symbol,
                leadingIcon: LucideIcons.landmark,
                onChanged: controller.setLoanPrincipal,
              ),
              const SizedBox(height: 12),
              PocketNumericField(
                label: 'Annual Interest Rate',
                value: controller.loanRate,
                hintText: CalcEngine.sampleLoanRate.toStringAsFixed(1),
                suffixText: '% p.a.',
                leadingIcon: LucideIcons.trendingUp,
                onChanged: controller.setLoanRate,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Reducing Rate')),
                      selected: !_isFlatRate,
                      onSelected: (_) => setState(() => _isFlatRate = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Flat Rate')),
                      selected: _isFlatRate,
                      onSelected: (_) => setState(() => _isFlatRate = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: PocketNumericField(
                      label: 'Loan Tenure',
                      value: controller.loanTenure,
                      hintText: isYears
                          ? CalcEngine.sampleLoanTenureYears.toString()
                          : CalcEngine.sampleLoanTenureMonths.toString(),
                      suffixText: isYears ? 'Yrs' : 'Mos',
                      leadingIcon: LucideIcons.clock,
                      allowDecimal: false,
                      onChanged: controller.setLoanTenure,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: tokens.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TenureUnitButton(
                          label: 'Years',
                          selected: isYears,
                          onTap: () => controller.setTenureUnit(TenureUnit.years),
                        ),
                        _TenureUnitButton(
                          label: 'Months',
                          selected: !isYears,
                          onTap: () => controller.setTenureUnit(TenureUnit.months),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PocketSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BreakdownRow(
                label: 'Principal Amount',
                value: CalcEngine.formatMoney(res.principal, currency),
              ),
              BreakdownRow(
                label: 'Total Interest Payable',
                value: CalcEngine.formatMoney(res.totalInterest, currency),
                valueColor: tokens.warning,
              ),
              BreakdownRow(
                label: 'Total Payment (${res.totalMonths} months)',
                value: CalcEngine.formatMoney(res.totalPayment, currency),
                valueColor: tokens.accent,
                isBold: true,
              ),
              if (res.yearlySchedule.isNotEmpty) ...[
                Divider(color: tokens.borderSubtle, height: 18),
                GestureDetector(
                  onTap: controller.toggleAmortization,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Amortization Schedule',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      AnimatedRotation(
                        turns: controller.showAmortization ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          LucideIcons.chevronDown,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  child: controller.showAmortization
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            children: res.yearlySchedule.map((row) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.surfaceMuted,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Mo ${row.year}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'P: ${CalcEngine.formatCompactMoney(row.principalPaid, currency)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: tokens.accent,
                                      ),
                                    ),
                                    Text(
                                      'I: ${CalcEngine.formatCompactMoney(row.interestPaid, currency)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: tokens.warning,
                                      ),
                                    ),
                                    Text(
                                      'Bal: ${CalcEngine.formatCompactMoney(row.endingBalance, currency)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: tokens.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendMetricTile extends StatelessWidget {
  final Color dotColor;
  final String label;
  final String value;
  final String percentText;

  const _LegendMetricTile({
    required this.dotColor,
    required this.label,
    required this.value,
    required this.percentText,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: tokens.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            percentText,
            style: TextStyle(
              fontSize: 11,
              color: tokens.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TenureUnitButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TenureUnitButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? tokens.onAccent : tokens.textSecondary,
          ),
        ),
      ),
    );
  }
}
