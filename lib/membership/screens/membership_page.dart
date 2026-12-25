import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../support/tawk_support_sheet.dart';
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
    this.onBack,
    this.isDark,
    this.isGuestOverride,
    this.onOpenLogin,
    this.onOpenSupport,
  });

  final MembershipController controller;
  final VoidCallback? onBack;
  final bool? isDark;
  final bool? isGuestOverride;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onOpenSupport;

  @override
  State<SutradhaarMembershipPage> createState() =>
      _SutradhaarMembershipPageState();
}

class _SutradhaarMembershipPageState extends State<SutradhaarMembershipPage> {
  final TextEditingController _inlineCodeCtrl = TextEditingController();
  bool _matrixExpanded = false;

  @override
  void dispose() {
    _inlineCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCodeSheet(
    SutradhaarTokens t, {
    String initialCode = '',
  }) async {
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
      builder: (_) =>
          QrScannerModal(tokens: t, controller: widget.controller),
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
        const SnackBar(
          content: Text('Starter (आरंभ) ₹0 plan selected'),
        ),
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

  void _handleBack() {
    FeedbackService.selection();
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleSupport(SutradhaarTokens t) {
    FeedbackService.selection();
    if (widget.onOpenSupport != null) {
      widget.onOpenSupport!();
      return;
    }
    TawkSupportSheet.show(context, darkMode: t.isDark);
  }

  @override
  Widget build(BuildContext context) {
    final resolvedDark =
        widget.isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final t = SutradhaarTokens.of(isDark: resolvedDark);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final isGuest = widget.isGuestOverride ?? c.isGuest;

        return Scaffold(
          backgroundColor: t.bgPrimary,
          body: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final swipedRight =
                    (details.primaryVelocity ?? details.velocity.pixelsPerSecond.dx) >
                        300;
                if (swipedRight) {
                  _handleBack();
                }
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildTopHeader(t, c),
                        const SizedBox(height: 14),
                        if (isGuest) ...[
                          _buildGuestBanner(t, c),
                          const SizedBox(height: 14),
                        ],
                        if (!isGuest || c.hasPaidMembership) ...[
                          _buildActiveMembershipCard(t, c),
                          const SizedBox(height: 14),
                        ],
                        _buildHeroCard(t, c),
                        const SizedBox(height: 14),
                        _buildUniqueCodeCard(t, c),
                        const SizedBox(height: 16),
                        _buildBillingCycleBar(t, c),
                        const SizedBox(height: 10),
                        if (c.canClaimFreeTrial) ...[
                          _buildTrialToggleCard(t, c),
                          const SizedBox(height: 14),
                        ] else
                          const SizedBox(height: 6),
                        ...SutradhaarCatalog.plans.map(
                          (basePlan) {
                            final livePlan = c.livePlanFor(basePlan.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _buildPlanCard(t, c, livePlan),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        _buildComparisonSection(t, c),
                        const SizedBox(height: 14),
                        _buildSupportFooter(t, c),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    final canGoBack = widget.onBack != null || Navigator.of(context).canPop();

    return Row(
      children: [
        if (canGoBack) ...[
          Semantics(
            button: true,
            label: 'Back',
            child: InkWell(
              onTap: _handleBack,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSubtle),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.arrowLeft,
                  size: 18,
                  color: t.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: t.saffronGoldGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            'सू',
            style: TextStyle(
              color: t.onAccent,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                s.appSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: t.textMuted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Semantics(
          button: true,
          label: s.isHi ? 'Switch to English' : 'Switch to Hindi',
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              FeedbackService.selection();
              c.toggleLanguage();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: t.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.borderAccent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SutradhaarIcon(
                    SutradhaarGlyph.globe,
                    size: 14,
                    color: t.gold,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    s.isHi ? 'EN' : 'हिं',
                    style: TextStyle(
                      color: t.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Semantics(
          button: true,
          label: 'Help and Support',
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _handleSupport(t),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: t.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSubtle),
              ),
              alignment: Alignment.center,
              child: Icon(
                LucideIcons.lifeBuoy,
                size: 18,
                color: t.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuestBanner(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: t.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.saffron.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: SutradhaarIcon(
                  SutradhaarGlyph.shieldCheck,
                  size: 18,
                  color: t.saffron,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.guestTitle,
                      style: TextStyle(
                        color: t.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.guestSub,
                      style: TextStyle(
                        color: t.textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                FeedbackService.medium();
                if (widget.onOpenLogin != null) {
                  widget.onOpenLogin!();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Open Sutradhaar ID (Profile tab) to sign in',
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: t.saffron,
                foregroundColor: t.onAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                s.signInBtn,
                style: TextStyle(
                  color: t.onAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveMembershipCard(
    SutradhaarTokens t,
    MembershipController c,
  ) {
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
        border: Border.all(
          color: c.hasPaidMembership
              ? t.gold.withValues(alpha: 0.6)
              : t.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SutradhaarIcon(SutradhaarGlyph.crown, size: 18, color: t.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.myMembership,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${plan.englishName} • ${plan.hindiName}',
            style: TextStyle(
              color: t.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (c.isOnActiveTrial) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.emerald.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: t.emerald.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                '7-DAY TRIAL • ${c.trialDaysRemaining} ${c.trialDaysRemaining == 1 ? 'day' : 'days'} left',
                style: TextStyle(
                  color: t.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ] else if (c.hasClaimedTrial) ...[
            const SizedBox(height: 6),
            Text(
              'Trial used',
              style: TextStyle(
                color: t.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _QuotaBadge(
                label: '${plan.unlockedToolsCount}/26 Tools Unlocked',
                color: t.emerald,
                tokens: t,
              ),
              _QuotaBadge(
                label: '${plan.aiDailyQuota} AI Prompts/Day',
                color: t.gold,
                tokens: t,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.validUntil,
                      style: TextStyle(color: t.textMuted, fontSize: 11),
                    ),
                    Text(
                      c.validUntilLabel,
                      style: TextStyle(
                        color: t.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.paymentMandate,
                      style: TextStyle(color: t.textMuted, fontSize: 11),
                    ),
                    Text(
                      c.paymentMandateLabel,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: t.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (c.hasPaidMembership) ...[
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.7,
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
                      builder: (_) =>
                          ParivaarSeatsSheet(controller: c, tokens: t),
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
                      builder: (_) =>
                          GstInvoicesSheet(controller: c, tokens: t),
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
                      builder: (_) =>
                          ManageSubscriptionSheet(controller: c, tokens: t),
                    );
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroCard(SutradhaarTokens t, MembershipController c) {
    final s = c.strings;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(
        painter: MandalaWatermarkPainter(
          color: t.gold.withValues(alpha: t.isDark ? 0.16 : 0.12),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: t.heroCardGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.borderAccent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: t.gold.withValues(alpha: 0.45)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SutradhaarIcon(
                      SutradhaarGlyph.sparkles,
                      size: 13,
                      color: t.gold,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        s.heroBadge,
                        style: TextStyle(
                          color: t.gold,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.heroHeadline,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 19.5,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.heroSub,
                style: TextStyle(
                  color: t.textSecondary,
                  fontSize: 12.5,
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
            children: [
              SutradhaarIcon(SutradhaarGlyph.ticket, size: 18, color: t.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.codeCardTitle,
                  style: TextStyle(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openQrDirect(t),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: SutradhaarIcon(
                  SutradhaarGlyph.qrCode,
                  size: 16,
                  color: t.saffron,
                ),
                label: Text(
                  s.scanQrBtn,
                  style: TextStyle(
                    color: t.saffron,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inlineCodeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    fontSize: 13.5,
                  ),
                  onChanged: (val) {
                    final upper = val.toUpperCase();
                    if (upper != val) {
                      _inlineCodeCtrl.value = TextEditingValue(
                        text: upper,
                        selection:
                            TextSelection.collapsed(offset: upper.length),
                      );
                    }
                  },
                  onSubmitted: (val) => _openCodeSheet(t, initialCode: val),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: s.codePlaceholder,
                    hintStyle: TextStyle(
                      color: t.textMuted,
                      fontSize: 12.5,
                      letterSpacing: 1.0,
                    ),
                    filled: true,
                    fillColor: t.surfaceInput,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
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
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () =>
                      _openCodeSheet(t, initialCode: _inlineCodeCtrl.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.gold,
                    foregroundColor: t.onAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    s.redeemBtn,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (c.appliedPromoCode != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: t.emeraldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: t.emerald.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  SutradhaarIcon(
                    SutradhaarGlyph.checkCircle,
                    size: 15,
                    color: t.emerald,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Promo ${c.appliedPromoCode} (${c.appliedDiscountLabel}) active at checkout',
                      style: TextStyle(
                        color: t.emerald,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: c.clearPromoCode,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: SutradhaarIcon(
                        SutradhaarGlyph.close,
                        size: 14,
                        color: t.emerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: active ? t.surfaceElevated : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active
                        ? t.gold.withValues(alpha: 0.6)
                        : Colors.transparent,
                  ),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    entry.$2,
                    maxLines: 1,
                    style: TextStyle(
                      color: active ? t.gold : t.textSecondary,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 12,
                    ),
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
        border: Border.all(
          color: c.freeTrialEnabled
              ? t.emerald.withValues(alpha: 0.5)
              : t.borderSubtle,
        ),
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
                  style: TextStyle(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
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
            activeThumbColor: t.emerald,
            onChanged: (val) {
              FeedbackService.selection();
              c.setFreeTrialEnabled(val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(
    SutradhaarTokens t,
    MembershipController c,
    PlanTier plan,
  ) {
    final s = c.strings;
    final isSelected = c.selectedPlanForCheckout == plan.id;
    final isCurrentActive = c.activeTier == plan.id;
    final basePrice = plan.priceFor(c.selectedCycle);

    var discountedPrice = basePrice;
    if (basePrice > 0 && c.appliedPromoCode != null) {
      discountedPrice =
          (basePrice * (100 - c.promoDiscountPercent) / 100).round() -
              c.promoFlatInr;
      if (discountedPrice < 0) discountedPrice = 0;
    }
    final hasDiscount = discountedPrice < basePrice;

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
    final badgeText = s.isHi ? plan.badgeHi : plan.badgeEn;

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
            color: isSelected
                ? t.gold
                : (plan.isPopular
                    ? t.saffron.withValues(alpha: 0.55)
                    : t.borderSubtle),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${plan.englishName} • ${plan.hindiName}',
                        style: TextStyle(
                          color: t.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.isHi ? plan.taglineHi : plan.taglineEn,
                        style: TextStyle(color: t.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (badgeText != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: plan.isPopular ? t.saffronGoldGradient : null,
                      color: plan.isPopular ? null : t.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: plan.isPopular
                          ? null
                          : Border.all(color: t.borderSubtle),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: plan.isPopular ? t.onAccent : t.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _QuotaBadge(
                  label: '${plan.unlockedToolsCount}/26 Tools',
                  color: t.emerald,
                  tokens: t,
                ),
                _QuotaBadge(
                  label: '${plan.aiDailyQuota} AI/day',
                  color: t.gold,
                  tokens: t,
                ),
                _QuotaBadge(
                  label:
                      '${plan.maxSeats} Seat${plan.maxSeats > 1 ? 's' : ''}',
                  color: t.textSecondary,
                  tokens: t,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasDiscount)
                  Text(
                    '₹$basePrice',
                    style: TextStyle(
                      color: t.textMuted,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(
                  '₹$discountedPrice',
                  style: TextStyle(
                    color: t.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  cycleSuffix,
                  style: TextStyle(
                    color: t.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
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
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: SutradhaarIcon(
                        SutradhaarGlyph.check,
                        size: 15,
                        color: t.emerald,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line,
                        style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: isCurrentActive
                  ? OutlinedButton(
                      onPressed: () => _openCheckout(t, plan),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: t.emerald),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        s.currentPlanLabel,
                        style: TextStyle(
                          color: t.emerald,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () => _openCheckout(t, plan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            plan.isPopular ? t.saffron : t.surfaceElevated,
                        foregroundColor:
                            plan.isPopular ? t.onAccent : t.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        plan.id == PlanTierId.starter
                            ? (s.isHi ? 'आरंभ चुनें' : 'Select Starter')
                            : s.proceedCheckout,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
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
                children: [
                  Expanded(
                    child: Text(
                      s.compareAllTitle,
                      style: TextStyle(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _matrixExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: SutradhaarIcon(
                      SutradhaarGlyph.chevronDown,
                      size: 20,
                      color: t.gold,
                    ),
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
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 480),
                        child: Table(
                          columnWidths: const {
                            0: FixedColumnWidth(160),
                            1: FixedColumnWidth(80),
                            2: FixedColumnWidth(80),
                            3: FixedColumnWidth(80),
                            4: FixedColumnWidth(80),
                          },
                          border: TableBorder.all(
                            color: t.borderSubtle,
                            width: 0.8,
                          ),
                          children: [
                            TableRow(
                              decoration:
                                  BoxDecoration(color: t.surfaceElevated),
                              children: [
                                _Cell(
                                  'Feature',
                                  color: t.textPrimary,
                                  bold: true,
                                ),
                                _Cell(
                                  'Starter',
                                  color: t.textSecondary,
                                  bold: true,
                                ),
                                _Cell('Pro', color: t.gold, bold: true),
                                _Cell(
                                  'Parivaar',
                                  color: t.saffron,
                                  bold: true,
                                ),
                                _Cell(
                                  'Founder',
                                  color: t.emerald,
                                  bold: true,
                                ),
                              ],
                            ),
                            ...SutradhaarCatalog.comparisonRows.map(
                              (row) => TableRow(
                                children: [
                                  _Cell(
                                    s.isHi ? row.featureHi : row.featureEn,
                                    color: t.textSecondary,
                                  ),
                                  _Cell(row.starter, color: t.textMuted),
                                  _Cell(
                                    row.pro,
                                    color: t.textPrimary,
                                    bold: true,
                                  ),
                                  _Cell(
                                    row.parivaar,
                                    color: t.textPrimary,
                                    bold: true,
                                  ),
                                  _Cell(
                                    row.founder,
                                    color: t.textPrimary,
                                    bold: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportFooter(SutradhaarTokens t, MembershipController c) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () => _handleSupport(t),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: t.borderSubtle),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(LucideIcons.lifeBuoy, size: 17, color: t.saffron),
        label: Text(
          c.strings.supportCta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: t.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _QuotaBadge extends StatelessWidget {
  const _QuotaBadge({
    required this.label,
    required this.color,
    required this.tokens,
  });

  final String label;
  final Color color;
  final SutradhaarTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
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
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
