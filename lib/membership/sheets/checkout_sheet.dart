import 'dart:async';
import 'package:flutter/material.dart';
import '../models/membership_models.dart';
import '../services/feedback_service.dart';
import '../state/membership_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/mandala_and_motion.dart';
import '../widgets/sutradhaar_icon.dart';

class CheckoutBottomSheet extends StatefulWidget {
  const CheckoutBottomSheet({
    super.key,
    required this.controller,
    required this.tokens,
    required this.plan,
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;
  final PlanTier plan;

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet>
    with SingleTickerProviderStateMixin {
  PaymentMethodType _method = PaymentMethodType.upi;
  String _upiApp = 'Google Pay';
  late final TextEditingController _upiIdCtrl;
  final TextEditingController _cardLast4Ctrl = TextEditingController();
  String _bankName = 'HDFC Bank';
  late final TextEditingController _promoCtrl;
  late final AnimationController _promoShakeCtrl;

  String? _promoFeedback;
  bool _promoIsError = false;
  bool _processing = false;
  Timer? _payTimer;

  static const List<String> _upiApps = ['Google Pay', 'PhonePe', 'Paytm UPI'];
  static const List<String> _banks = [
    'HDFC Bank',
    'SBI NetBanking',
    'ICICI Bank',
    'Axis Bank',
  ];

  @override
  void initState() {
    super.initState();
    _upiIdCtrl = TextEditingController();
    _promoCtrl = TextEditingController(
      text: widget.controller.appliedPromoCode ?? '',
    );
    _promoShakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.controller.appliedPromoCode != null) {
      _promoFeedback =
          'Applied ${widget.controller.appliedPromoCode} (${widget.controller.appliedDiscountLabel})';
    }
  }

  @override
  void dispose() {
    _payTimer?.cancel();
    _upiIdCtrl.dispose();
    _cardLast4Ctrl.dispose();
    _promoCtrl.dispose();
    _promoShakeCtrl.dispose();
    super.dispose();
  }

  void _handleApplyPromo() {
    final code = _promoCtrl.text.trim();
    if (code.isEmpty) return;
    final ok = widget.controller.applyPromoCode(code);
    setState(() {
      if (ok) {
        _promoIsError = false;
        _promoFeedback =
            'Applied ${widget.controller.appliedPromoCode} (${widget.controller.appliedDiscountLabel})';
        FeedbackService.medium();
      } else {
        _promoIsError = true;
        _promoFeedback = 'Unrecognized discount code.';
        FeedbackService.error();
        _promoShakeCtrl.forward(from: 0);
      }
    });
  }

  void _confirmPayment() {
    if (_processing) return;
    final c = widget.controller;
    final payableNow = c.computePayableAmount(widget.plan);
    final isFreeTrialCheckout =
        payableNow == 0 && c.freeTrialEnabled && c.canClaimFreeTrial;

    if (!isFreeTrialCheckout && widget.plan.id != PlanTierId.starter) {
      FeedbackService.medium();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Online payment is not active yet. Redeem an activation code or contact support to upgrade.',
          ),
        ),
      );
      Navigator.of(context).pop(false);
      return;
    }

    FeedbackService.medium();
    setState(() => _processing = true);

    String detail;
    switch (_method) {
      case PaymentMethodType.upi:
        final upi = _upiIdCtrl.text.trim();
        detail = upi.isNotEmpty ? upi : _upiApp;
        break;
      case PaymentMethodType.card:
        final digits = _cardLast4Ctrl.text.trim();
        detail = digits.length >= 4
            ? digits.substring(digits.length - 4)
            : 'Card';
        break;
      case PaymentMethodType.netbanking:
        detail = _bankName;
        break;
    }

    _payTimer?.cancel();
    _payTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      widget.controller.completeCheckout(
        plan: widget.plan,
        method: _method,
        handleOrDetail: detail,
      );
      FeedbackService.success();
      Navigator.of(context).pop(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final c = widget.controller;
    final s = c.strings;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final rawPrice = widget.plan.priceFor(c.selectedCycle);
    final payableNow = c.computePayableAmount(widget.plan);
    final isTrial = widget.plan.id != PlanTierId.starter &&
        c.freeTrialEnabled &&
        c.selectedCycle != BillingCycle.lifetime;
    final discountLabel = c.appliedDiscountLabel;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: t.borderSubtle),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.isHi
                                ? '${widget.plan.hindiName} (${widget.plan.englishName})'
                                : '${widget.plan.englishName} • ${widget.plan.hindiName}',
                            style: TextStyle(
                              color: t.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${c.selectedCycle.name.toUpperCase()} • ${widget.plan.unlockedToolsCount}/26 Tools',
                            style: TextStyle(
                              color: t.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Close',
                      child: IconButton(
                        tooltip: 'Close',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () => Navigator.of(context).pop(false),
                        icon: SutradhaarIcon(
                          SutradhaarGlyph.close,
                          size: 20,
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _MethodTab(
                      label: 'UPI AutoPay',
                      glyph: SutradhaarGlyph.upi,
                      selected: _method == PaymentMethodType.upi,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _method = PaymentMethodType.upi);
                      },
                    ),
                    const SizedBox(width: 8),
                    _MethodTab(
                      label: 'Cards',
                      glyph: SutradhaarGlyph.card,
                      selected: _method == PaymentMethodType.card,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _method = PaymentMethodType.card);
                      },
                    ),
                    const SizedBox(width: 8),
                    _MethodTab(
                      label: 'NetBanking',
                      glyph: SutradhaarGlyph.bank,
                      selected: _method == PaymentMethodType.netbanking,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _method = PaymentMethodType.netbanking);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_method == PaymentMethodType.upi) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _upiApps.map((app) {
                      final active = _upiApp == app;
                      return ChoiceChip(
                        label: Text(app),
                        selected: active,
                        selectedColor: t.goldSoft,
                        backgroundColor: t.surfaceInput,
                        labelStyle: TextStyle(
                          color: active ? t.gold : t.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: active ? t.gold : t.borderSubtle,
                        ),
                        onSelected: (_) {
                          FeedbackService.selection();
                          setState(() => _upiApp = app);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _upiIdCtrl,
                    style: TextStyle(color: t.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'UPI ID (optional if paying via $_upiApp)',
                      hintText: 'yourname@upi',
                      hintStyle: TextStyle(color: t.textMuted, fontSize: 13),
                      labelStyle: TextStyle(color: t.textMuted, fontSize: 12),
                      filled: true,
                      fillColor: t.surfaceInput,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                    ),
                  ),
                ] else if (_method == PaymentMethodType.card) ...[
                  TextField(
                    controller: _cardLast4Ctrl,
                    maxLength: 4,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Last 4 digits of Visa / Mastercard / RuPay',
                      hintText: '••••',
                      hintStyle: TextStyle(color: t.textMuted, fontSize: 13),
                      labelStyle: TextStyle(color: t.textMuted, fontSize: 12),
                      filled: true,
                      fillColor: t.surfaceInput,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                    ),
                  ),
                ] else ...[
                  DropdownButtonFormField<String>(
                    initialValue: _bankName,
                    dropdownColor: t.surfaceElevated,
                    style: TextStyle(color: t.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Select Indian Bank',
                      labelStyle: TextStyle(color: t.textMuted, fontSize: 12),
                      filled: true,
                      fillColor: t.surfaceInput,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                    ),
                    items: _banks
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _bankName = val);
                    },
                  ),
                ],
                const SizedBox(height: 12),
                ShakeWidget(
                  controller: _promoShakeCtrl,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          style: TextStyle(color: t.textPrimary, fontSize: 13),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Discount code (e.g. SUTRA-DSC-...)',
                            hintStyle: TextStyle(
                              color: t.textMuted,
                              fontSize: 12,
                            ),
                            filled: true,
                            fillColor: t.surfaceInput,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: t.borderSubtle),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _handleApplyPromo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: t.surfaceElevated,
                            foregroundColor: t.gold,
                            side: BorderSide(
                              color: t.gold.withValues(alpha: 0.5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(s.isHi ? 'लागू करें' : 'Apply'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_promoFeedback != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _promoFeedback!,
                    style: TextStyle(
                      color: _promoIsError ? t.crimson : t.emerald,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.surfaceInput,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.borderSubtle),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Plan Amount (incl. GST)',
                            style: TextStyle(
                              color: t.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '₹$rawPrice',
                            style: TextStyle(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (discountLabel.isNotEmpty && !isTrial) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Promo Discount (${c.appliedPromoCode})',
                              style: TextStyle(
                                color: t.emerald,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '-$discountLabel',
                              style: TextStyle(
                                color: t.emerald,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (isTrial) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '7-Day Trial Debit (${c.firstTrialDebitDateLabel})',
                                style: TextStyle(
                                  color: t.emerald,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Scheduled',
                              style: TextStyle(
                                color: t.emerald,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.isHi ? 'आज देय राशि' : 'Due Today',
                            style: TextStyle(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '₹$payableNow',
                            style: TextStyle(
                              color: t.gold,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: t.saffronGoldGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ElevatedButton(
                      onPressed: _processing ? null : _confirmPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _processing
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: t.onAccent,
                              ),
                            )
                          : Text(
                              isTrial
                                  ? (s.isHi
                                      ? '₹0 में ट्रायल शुरू करें'
                                      : 'Start 7-Day Free Trial (₹0)')
                                  : (s.isHi
                                      ? '₹$payableNow का भुगतान करें'
                                      : 'Pay ₹$payableNow & Activate'),
                              style: TextStyle(
                                color: t.onAccent,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodTab extends StatelessWidget {
  const _MethodTab({
    required this.label,
    required this.glyph,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final SutradhaarGlyph glyph;
  final bool selected;
  final SutradhaarTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? t.goldSoft : t.surfaceInput,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? t.gold : t.borderSubtle),
          ),
          child: Column(
            children: [
              SutradhaarIcon(
                glyph,
                size: 18,
                color: selected ? t.gold : t.textSecondary,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? t.gold : t.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
