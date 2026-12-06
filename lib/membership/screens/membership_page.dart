import 'package:flutter/material.dart';
import '../models/membership_models.dart';
import '../services/feedback_service.dart';
import '../sheets/checkout_sheet.dart';
import '../sheets/code_and_qr_sheets.dart';
import '../sheets/management_sheets.dart';
import '../state/membership_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/mandala_and_motion.dart';
import '../widgets/sutradhaar_icon.dart';

class SutradhaarMembershipPage extends StatefulWidget {
  const SutradhaarMembershipPage({
    super.key,
    required this.controller,
  });

  final MembershipController controller;

  @override
  State<SutradhaarMembershipPage> createState() => _SutradhaarMembershipPageState();
}

class _SutradhaarMembershipPageState extends State<SutradhaarMembershipPage> {
  final TextEditingController _inlineCodeCtrl = TextEditingController();
  bool _matrixExpanded = false;
  double? _dragStartDx;

  @override
  void dispose() {
    _inlineCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCodeSheet(SutradhaarTokens t, {String initialCode = ''}) async {
    await FeedbackService.selection();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CodeRedemptionSheet(
        controller: widget.controller,
        tokens: t,
        initialCode: initialCode,
      ),
    );
  }

  Future<void> _openQrDirect(SutradhaarTokens t) async {
    await FeedbackService.selection();
    if (!mounted) return;
    final scanned = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QrScannerModal(tokens: t, controller: widget.controller),
    );
    if (scanned != null && scanned.isNotEmpty && mounted) {
      _inlineCodeCtrl.text = scanned;
      _openCodeSheet(t, initialCode: scanned);
    }
  }

  Future<void> _openCheckout(SutradhaarTokens t, PlanTier plan) async {
    if (plan.id == PlanTierId.starter) {
      FeedbackService.selection();
      widget.controller.selectPlanForCheckout(PlanTierId.starter);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Starter (आरंभ) ₹0 plan selected')),
      );
      return;
    }

    await FeedbackService.medium();
    if (!mounted) return;
    final completed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckoutBottomSheet(
        controller: widget.controller,
        tokens: t,
        plan: plan,
      ),
    );
    if (completed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.strings.isHi
                ? 'सदस्यता सफलतापूर्वक सक्रिय हो गई!'
                : 'Sutradhaar membership activated!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const t = SutradhaarTokens.dark;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;

        return Scaffold(
          backgroundColor: t.bgPrimary,
          body: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (details) {
                _dragStartDx = details.localPosition.dx;
              },
              onHorizontalDragEnd: (details) {
                final canPop = Navigator.of(context).canPop();
                if (!canPop) return;
                final startedFromLeft = (_dragStartDx ?? 0) < 44;
                final swipedRight = details.velocity.pixelsPerSecond.dx > 400;
                if (startedFromLeft && swipedRight) {
                  FeedbackService.selection();
                  Navigator.of(context).pop();
                }
                _dragStartDx = null;
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildTopHeader(t, c),
                      const SizedBox(height: 16),
                      if (c.hasPaidMembership) ...[
                        _buildActiveMembershipCard(t, c),
                        const SizedBox(height: 16),
                      ],
                      _buildHeroCard(t, c),
                      const SizedBox(height: 16),
                      _buildUniqueCodeCard(t, c),
                      const SizedBox(height: 18),
                      _buildBillingCycleBar(t, c),
                      const SizedBox(height: 12),
                      if (c.selectedCycle != BillingCycle.lifetime) ...[
                        _buildTrialToggleCard(t, c),
                        const SizedBox(height: 16),
                      ],
                      ...SutradhaarCatalog.plans.map(
                        (plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _buildPlanCard(t, c, plan),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildComparisonSection(t, c),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ));
      },
    );
  }

  Widget _buildTopHeader(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    final canPop = Navigator.of(context).canPop();
    return Row(
      children: [
        if (canPop) ...[
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              FeedbackService.selection();
              Navigator.of(context).pop();
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: t.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSubtle),
              ),
              alignment: Alignment.center,
              child: SutradhaarIcon(
                SutradhaarGlyph.close,
                size: 16,
                color: t.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: t.saffronGoldGradient,
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Text(
            'सू',
            style: TextStyle(
              color: t.onAccent,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.appTitle,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                s.appSubtitle,
                style: TextStyle(color: t.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            FeedbackService.selection();
            c.toggleLanguage();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.borderAccent),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SutradhaarIcon(SutradhaarGlyph.globe, size: 14, color: t.gold),
                const SizedBox(width: 5),
                Text(
                  s.isHi ? 'EN / हिन्दी' : 'हिन्दी / EN',
                  style: TextStyle(
                    color: t.gold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            FeedbackService.light();
            await c.resetDemoState();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Membership state reset to default')),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SutradhaarIcon(SutradhaarGlyph.reset, size: 13, color: t.textSecondary),
                const SizedBox(width: 4),
                Text(
                  s.resetBtn,
                  style: TextStyle(color: t.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveMembershipCard(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    final plan = c.activePlanDetails;
    final statusText = c.isPaused
        ? s.statusPaused
        : (c.isTrialing ? s.statusTrial : s.statusActive);
    final statusColor = c.isPaused
        ? t.amberWarn
        : (c.isTrialing ? t.gold : t.emerald);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.gold.withOpacity(0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SutradhaarIcon(SutradhaarGlyph.crown, size: 18, color: t.gold),
                  const SizedBox(width: 6),
                  Text(
                    s.myMembership,
                    style: TextStyle(color: t.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(color: statusColor, fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${plan.englishName} • ${plan.hindiName}',
            style: TextStyle(color: t.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.validUntil, style: TextStyle(color: t.textMuted, fontSize: 11)),
                    Text(c.validUntilLabel, style: TextStyle(color: t.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.paymentMandate, style: TextStyle(color: t.textMuted, fontSize: 11)),
                    Text(
                      c.paymentMandateLabel,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: t.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.9,
            children: [
              _ActionTile(
                label: s.actionFamily,
                glyph: SutradhaarGlyph.users,
                tokens: t,
                onTap: () {
                  FeedbackService.selection();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ParivaarSeatsSheet(controller: c, tokens: t),
                  );
                },
              ),
              _ActionTile(
                label: s.actionInvoices,
                glyph: SutradhaarGlyph.receipt,
                tokens: t,
                onTap: () {
                  FeedbackService.selection();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => GstInvoicesSheet(controller: c, tokens: t),
                  );
                },
              ),
              _ActionTile(
                label: s.actionReferral,
                glyph: SutradhaarGlyph.gift,
                tokens: t,
                onTap: () {
                  FeedbackService.selection();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ReferralSheet(controller: c, tokens: t),
                  );
                },
              ),
              _ActionTile(
                label: s.actionManage,
                glyph: SutradhaarGlyph.pause,
                tokens: t,
                onTap: () {
                  FeedbackService.selection();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ManageSubscriptionSheet(controller: c, tokens: t),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: CustomPaint(
        painter: MandalaWatermarkPainter(color: t.gold.withOpacity(0.16)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: t.heroCardGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: t.borderAccent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: t.gold.withOpacity(0.45)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SutradhaarIcon(SutradhaarGlyph.sparkles, size: 13, color: t.gold),
                    const SizedBox(width: 6),
                    Text(
                      s.heroBadge,
                      style: TextStyle(
                        color: t.gold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.heroHeadline,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.heroSub,
                style: TextStyle(
                  color: t.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUniqueCodeCard(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SutradhaarIcon(SutradhaarGlyph.ticket, size: 18, color: t.gold),
                  const SizedBox(width: 8),
                  Text(
                    s.codeCardTitle,
                    style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => _openQrDirect(t),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: SutradhaarIcon(SutradhaarGlyph.qrCode, size: 16, color: t.saffron),
                label: Text(
                  s.scanQrBtn,
                  style: TextStyle(color: t.saffron, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inlineCodeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    fontSize: 13.5,
                  ),
                  onChanged: (val) {
                    final upper = val.toUpperCase();
                    if (upper != val) {
                      _inlineCodeCtrl.value = TextEditingValue(
                        text: upper,
                        selection: TextSelection.collapsed(offset: upper.length),
                      );
                    }
                  },
                  onSubmitted: (val) => _openCodeSheet(t, initialCode: val),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: s.codePlaceholder,
                    hintStyle: TextStyle(color: t.textMuted, fontSize: 12.5, letterSpacing: 1.0),
                    filled: true,
                    fillColor: t.surfaceInput,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: t.borderSubtle),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: t.gold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _openCodeSheet(t, initialCode: _inlineCodeCtrl.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.gold,
                  foregroundColor: t.onAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  s.redeemBtn,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillingCycleBar(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    final items = [
      (BillingCycle.monthly, s.billingMonthly),
      (BillingCycle.annual, s.billingAnnual),
      (BillingCycle.lifetime, s.billingLifetime),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Row(
        children: items.map((entry) {
          final active = c.selectedCycle == entry.$1;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                FeedbackService.selection();
                c.setBillingCycle(entry.$1);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                decoration: BoxDecoration(
                  color: active ? t.surfaceElevated : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: active ? t.gold.withOpacity(0.6) : Colors.transparent),
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? t.gold : t.textSecondary,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTrialToggleCard(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.freeTrialEnabled ? t.emerald.withOpacity(0.5) : t.borderSubtle),
      ),
      child: Row(
        children: [
          SutradhaarIcon(SutradhaarGlyph.zap, size: 18, color: t.emerald),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.freeTrialTitle,
                  style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                Text(
                  c.freeTrialEnabled
                      ? '${s.freeTrialSubZero} • First debit ${c.firstTrialDebitDateLabel}'
                      : s.freeTrialSubZero,
                  style: TextStyle(color: t.textMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          Switch(
            value: c.freeTrialEnabled,
            activeColor: t.emerald,
            onChanged: (val) {
              FeedbackService.selection();
              c.setFreeTrialEnabled(val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(SutradhaarTokens t, MembershipController c, PlanTier plan) {
    final s = c.strings;
    final isSelected = c.selectedPlanForCheckout == plan.id;
    final isCurrentActive = c.activeTier == plan.id;
    final price = plan.priceFor(c.selectedCycle);

    String cycleSuffix;
    switch (c.selectedCycle) {
      case BillingCycle.monthly:
        cycleSuffix = s.isHi ? '/माह' : '/month';
        break;
      case BillingCycle.annual:
        cycleSuffix = s.isHi ? '/वर्ष' : '/year';
        break;
      case BillingCycle.lifetime:
        cycleSuffix = s.isHi ? 'एकमुश्त' : 'one-time';
        break;
    }

    final highlights = s.isHi ? plan.highlightsHi : plan.highlightsEn;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        FeedbackService.selection();
        c.selectPlanForCheckout(plan.id);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? t.gold : (plan.isPopular ? t.saffron.withOpacity(0.55) : t.borderSubtle),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${plan.englishName} • ${plan.hindiName}',
                      style: TextStyle(color: t.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      s.isHi ? plan.taglineHi : plan.taglineEn,
                      style: TextStyle(color: t.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                if (plan.isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: t.saffronGoldGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      s.isHi ? 'लोकप्रिय' : 'Popular',
                      style: TextStyle(color: t.onAccent, fontSize: 10.5, fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹$price',
                  style: TextStyle(color: t.gold, fontSize: 26, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 6),
                Text(
                  cycleSuffix,
                  style: TextStyle(color: t.textMuted, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...highlights.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SutradhaarIcon(SutradhaarGlyph.check, size: 15, color: t.emerald),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line,
                        style: TextStyle(color: t.textSecondary, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: isCurrentActive
                  ? OutlinedButton(
                      onPressed: () => _openCheckout(t, plan),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: t.emerald),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        s.currentPlanLabel,
                        style: TextStyle(color: t.emerald, fontWeight: FontWeight.w700),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () => _openCheckout(t, plan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: plan.isPopular ? t.saffron : t.surfaceElevated,
                        foregroundColor: plan.isPopular ? t.onAccent : t.textPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        plan.id == PlanTierId.starter
                            ? (s.isHi ? 'आरंभ चुनें' : 'Select Starter')
                            : s.proceedCheckout,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSection(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return Container(
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              FeedbackService.selection();
              setState(() => _matrixExpanded = !_matrixExpanded);
            },
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.compareAllTitle,
                    style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                  AnimatedRotation(
                    turns: _matrixExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: SutradhaarIcon(SutradhaarGlyph.chevronDown, size: 20, color: t.gold),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: !_matrixExpanded
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(2.2),
                        1: FlexColumnWidth(1.0),
                        2: FlexColumnWidth(1.1),
                        3: FlexColumnWidth(1.1),
                      },
                      border: TableBorder.all(color: t.borderSubtle.withOpacity(0.55), width: 0.7),
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: t.surfaceElevated),
                          children: [
                            _Cell('Feature', color: t.textPrimary, bold: true),
                            _Cell('आरंभ', color: t.textSecondary, bold: true),
                            _Cell('प्रवीण', color: t.gold, bold: true),
                            _Cell('परिवार', color: t.saffron, bold: true),
                          ],
                        ),
                        ...SutradhaarCatalog.comparisonRows.map(
                          (row) => TableRow(
                            children: [
                              _Cell(s.isHi ? row.featureHi : row.featureEn, color: t.textSecondary),
                              _Cell(row.starter, color: t.textMuted),
                              _Cell(row.pro, color: t.textPrimary, bold: true),
                              _Cell(row.parivaar, color: t.textPrimary, bold: true),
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

class _Cell extends StatelessWidget {
  const _Cell(this.text, {required this.color, this.bold = false});
  final String text;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.glyph,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final SutradhaarGlyph glyph;
  final SutradhaarTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: tokens.surfaceInput,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.borderSubtle),
        ),
        child: Row(
          children: [
            SutradhaarIcon(glyph, size: 16, color: tokens.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: tokens.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
