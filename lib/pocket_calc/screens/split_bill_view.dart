import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logic/calc_engine.dart';
import '../state/pocket_calc_controller.dart';
import '../theme/pocket_theme.dart';
import '../widgets/common_widgets.dart';

class SplitBillView extends StatefulWidget {
  final PocketCalcController controller;

  const SplitBillView({super.key, required this.controller});

  @override
  State<SplitBillView> createState() => _SplitBillViewState();
}

class _SplitBillViewState extends State<SplitBillView> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submitParticipant() {
    final text = _nameController.text.trim();
    if (text.isEmpty) return;
    widget.controller.addParticipant(text);
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final currency = widget.controller.currency;
    final res = widget.controller.splitBillResult;
    final hasCustomPeople = widget.controller.participants.isNotEmpty;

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
                    'Per Person Share',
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
                CalcEngine.formatMoney(res.perPersonTotal, currency),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total ${CalcEngine.formatMoney(res.grandTotal, currency)} across ${res.peopleCount} ${res.peopleCount == 1 ? 'person' : 'people'}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: tokens.accent,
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
                'Bill & Split Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              PocketNumericField(
                label: 'Bill Amount',
                value: widget.controller.splitBill,
                hintText: CalcEngine.sampleSplitBill.toStringAsFixed(0),
                prefixText: currency.symbol,
                leadingIcon: LucideIcons.receipt,
                onChanged: widget.controller.setSplitBill,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PocketNumericField(
                      label: 'Tip',
                      value: widget.controller.splitTipPercent,
                      hintText: CalcEngine.sampleSplitTipPercent.toStringAsFixed(0),
                      suffixText: '%',
                      leadingIcon: LucideIcons.heartHandshake,
                      onChanged: widget.controller.setSplitTipPercent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PocketNumericField(
                      label: 'Tax',
                      value: widget.controller.splitTaxPercent,
                      hintText: CalcEngine.sampleSplitTaxPercent.toStringAsFixed(0),
                      suffixText: '%',
                      leadingIcon: LucideIcons.percent,
                      onChanged: widget.controller.setSplitTaxPercent,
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
                      label: hasCustomPeople
                          ? 'People (from added list)'
                          : 'Number of People',
                      value: hasCustomPeople
                          ? widget.controller.participants.length.toString()
                          : widget.controller.splitPeopleCount,
                      hintText: CalcEngine.sampleSplitPeople.toString(),
                      leadingIcon: LucideIcons.users,
                      allowDecimal: false,
                      onChanged: hasCustomPeople
                          ? (_) {}
                          : widget.controller.setSplitPeopleCount,
                    ),
                  ),
                  if (!hasCustomPeople) ...[
                    const SizedBox(width: 10),
                    _StepperCircleButton(
                      icon: LucideIcons.minus,
                      onTap: () => widget.controller.stepSplitPeople(-1),
                    ),
                    const SizedBox(width: 6),
                    _StepperCircleButton(
                      icon: LucideIcons.plus,
                      onTap: () => widget.controller.stepSplitPeople(1),
                    ),
                  ],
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
                'Add Person (Optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: tokens.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: tokens.borderSubtle),
                      ),
                      child: TextField(
                        controller: _nameController,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          border: InputBorder.none,
                          hintText: 'Enter person name',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: tokens.textMuted,
                          ),
                        ),
                        onSubmitted: (_) => _submitParticipant(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressScaleButton(
                    onTap: _submitParticipant,
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: tokens.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.userPlus,
                            size: 16,
                            color: tokens.onAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: tokens.onAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.controller.participants.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...widget.controller.participants.map((person) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: person.isSettled
                            ? tokens.positive.withValues(alpha: 0.45)
                            : tokens.borderSubtle,
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => widget.controller
                              .toggleParticipantSettled(person.id),
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            person.isSettled
                                ? LucideIcons.circleCheck
                                : LucideIcons.circle,
                            size: 20,
                            color: person.isSettled
                                ? tokens.positive
                                : tokens.textMuted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            person.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              decoration: person.isSettled
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: person.isSettled
                                  ? tokens.textMuted
                                  : tokens.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          CalcEngine.formatMoney(
                            res.perPersonTotal,
                            currency,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: person.isSettled
                                ? tokens.positive
                                : tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              widget.controller.removeParticipant(person.id),
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            LucideIcons.x,
                            size: 18,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        PocketSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Split Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              BreakdownRow(
                label: 'Base Bill',
                value: CalcEngine.formatMoney(res.billAmount, currency),
              ),
              BreakdownRow(
                label: 'Tip (${res.tipPercent.toStringAsFixed(1)}%)',
                value: '+${CalcEngine.formatMoney(res.tipAmount, currency)}',
                valueColor: tokens.positive,
              ),
              BreakdownRow(
                label: 'Tax (${res.taxPercent.toStringAsFixed(1)}%)',
                value: '+${CalcEngine.formatMoney(res.taxAmount, currency)}',
                valueColor: tokens.warning,
              ),
              BreakdownRow(
                label: 'Grand Total',
                value: CalcEngine.formatMoney(res.grandTotal, currency),
                isBold: true,
              ),
              Divider(color: tokens.borderSubtle, height: 18),
              BreakdownRow(
                label: 'Base Share / Person',
                value: CalcEngine.formatMoney(res.perPersonBase, currency),
              ),
              BreakdownRow(
                label: 'Tip + Tax / Person',
                value: CalcEngine.formatMoney(
                  res.perPersonTip + res.perPersonTax,
                  currency,
                ),
              ),
              BreakdownRow(
                label: 'Total Per Person',
                value: CalcEngine.formatMoney(res.perPersonTotal, currency),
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

class _StepperCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PressScaleButton(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: tokens.surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.borderSubtle),
        ),
        child: Icon(icon, size: 20, color: tokens.textPrimary),
      ),
    );
  }
}
