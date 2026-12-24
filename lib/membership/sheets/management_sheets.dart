import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/feedback_service.dart';
import '../state/membership_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/sutradhaar_icon.dart';

class ParivaarSeatsSheet extends StatefulWidget {
  const ParivaarSeatsSheet({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;

  @override
  State<ParivaarSeatsSheet> createState() => _ParivaarSeatsSheetState();
}

class _ParivaarSeatsSheetState extends State<ParivaarSeatsSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _relationCtrl =
      TextEditingController(text: 'Family');
  final TextEditingController _contactCtrl = TextEditingController();
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _relationCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  void _addMember() {
    final name = _nameCtrl.text.trim();
    final rel = _relationCtrl.text.trim().isEmpty
        ? 'Family'
        : _relationCtrl.text.trim();
    final contact = _contactCtrl.text.trim();

    if (name.isEmpty || contact.isEmpty) {
      FeedbackService.error();
      setState(() => _errorMsg = 'Enter member name and mobile/email.');
      return;
    }

    final added = widget.controller.addFamilyMember(name, rel, contact);
    if (!added) {
      FeedbackService.error();
      setState(() => _errorMsg = 'All 5 Parivaar seats are currently occupied.');
      return;
    }

    FeedbackService.success();
    _nameCtrl.clear();
    _contactCtrl.clear();
    setState(() => _errorMsg = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final seats = widget.controller.familySeats;
        final maxSeats = widget.controller.activePlanDetails.maxSeats;
        final isHi = widget.controller.strings.isHi;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              decoration: BoxDecoration(
                color: t.surfaceCard,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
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
                        SutradhaarIcon(
                          SutradhaarGlyph.users,
                          size: 20,
                          color: t.gold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            maxSeats > 1
                                ? (isHi
                                    ? 'परिवार सीट प्रबंधन (${seats.length}/$maxSeats)'
                                    : 'Parivaar Seats (${seats.length}/$maxSeats used)')
                                : (isHi ? 'परिवार सीटें' : 'Parivaar Seats'),
                            style: TextStyle(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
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
                            onPressed: () => Navigator.of(context).pop(),
                            icon: SutradhaarIcon(
                              SutradhaarGlyph.close,
                              size: 20,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (maxSeats <= 1) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: t.goldSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: t.gold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          isHi
                              ? 'परिवार के 5 सदस्यों तक सीटें साझा करने के लिए Sutradhaar Parivaar या Founder Circle प्लान पर अपग्रेड करें।'
                              : 'Upgrade to Sutradhaar Parivaar or Founder Circle to share all 26 tools across up to 5 family seats.',
                          style: TextStyle(
                            color: t.textPrimary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ] else ...[
                      ...seats.map((seat) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: t.surfaceInput,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      seat.name,
                                      style: TextStyle(
                                        color: t.textPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      '${seat.relation} • ${seat.contact}',
                                      style: TextStyle(
                                        color: t.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: seat.status == 'Active'
                                      ? t.emeraldBg
                                      : t.amberWarnBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  seat.status,
                                  style: TextStyle(
                                    color: seat.status == 'Active'
                                        ? t.emerald
                                        : t.amberWarn,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (!seat.isOwner) ...[
                                const SizedBox(width: 4),
                                Semantics(
                                  button: true,
                                  label: 'Remove ${seat.name}',
                                  child: IconButton(
                                    constraints: const BoxConstraints(
                                      minWidth: 44,
                                      minHeight: 44,
                                    ),
                                    onPressed: () {
                                      FeedbackService.light();
                                      widget.controller
                                          .removeFamilyMember(seat.id);
                                    },
                                    icon: SutradhaarIcon(
                                      SutradhaarGlyph.trash,
                                      size: 17,
                                      color: t.crimson,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                      if (seats.length < maxSeats) ...[
                        const SizedBox(height: 10),
                        Text(
                          isHi
                              ? 'नया सदस्य जोड़ें'
                              : 'Invite Family Member',
                          style: TextStyle(
                            color: t.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameCtrl,
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'Full Name',
                                  hintStyle: TextStyle(
                                    color: t.textMuted,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: t.surfaceInput,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: t.borderSubtle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 105,
                              child: TextField(
                                controller: _relationCtrl,
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'Relation',
                                  hintStyle: TextStyle(
                                    color: t.textMuted,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: t.surfaceInput,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: t.borderSubtle,
                                    ),
                                  ),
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
                                controller: _contactCtrl,
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: 'Mobile (+91...) or Email',
                                  hintStyle: TextStyle(
                                    color: t.textMuted,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: t.surfaceInput,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: t.borderSubtle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: _addMember,
                                icon: SutradhaarIcon(
                                  SutradhaarGlyph.userPlus,
                                  size: 16,
                                  color: t.onAccent,
                                ),
                                label: Text(
                                  isHi ? 'जोड़ें' : 'Add',
                                  style: TextStyle(
                                    color: t.onAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: t.gold,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    if (_errorMsg != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _errorMsg!,
                        style: TextStyle(color: t.crimson, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class GstInvoicesSheet extends StatelessWidget {
  const GstInvoicesSheet({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final invoices = controller.invoices;
    final isHi = controller.strings.isHi;

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: t.surfaceCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: t.borderSubtle),
        ),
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
                SutradhaarIcon(
                  SutradhaarGlyph.receipt,
                  size: 20,
                  color: t.gold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isHi
                        ? 'GST कर चालान (18% CGST+SGST)'
                        : 'Billing & GST Invoices',
                    style: TextStyle(
                      color: t.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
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
                    onPressed: () => Navigator.of(context).pop(),
                    icon: SutradhaarIcon(
                      SutradhaarGlyph.close,
                      size: 20,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (invoices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: t.surfaceInput,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.borderSubtle),
                ),
                child: Column(
                  children: [
                    SutradhaarIcon(
                      SutradhaarGlyph.receipt,
                      size: 28,
                      color: t.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isHi
                          ? 'अभी कोई चालान नहीं है'
                          : 'No invoices yet',
                      style: TextStyle(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isHi
                          ? 'प्लान अपग्रेड या कोड लागू करने के बाद रसीद यहाँ दिखेगी।'
                          : 'Your receipts and GST breakdowns appear here after upgrading or redeeming a key.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: invoices.length,
                  itemBuilder: (context, index) {
                    final inv = invoices[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: t.surfaceInput,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                inv.invoiceNo,
                                style: TextStyle(
                                  color: t.gold,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                inv.dateLabel,
                                style: TextStyle(
                                  color: t.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            inv.planLabel,
                            style: TextStyle(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Base ₹${inv.baseAmount.toStringAsFixed(2)} • CGST ₹${inv.cgstAmount.toStringAsFixed(2)} • SGST ₹${inv.sgstAmount.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: t.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total: ₹${inv.totalAmount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  FeedbackService.medium();
                                  Clipboard.setData(
                                    ClipboardData(
                                      text:
                                          '${inv.invoiceNo} | ${inv.planLabel} | Total ₹${inv.totalAmount.toStringAsFixed(2)}',
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Invoice ${inv.invoiceNo} summary copied',
                                      ),
                                    ),
                                  );
                                },
                                icon: SutradhaarIcon(
                                  SutradhaarGlyph.download,
                                  size: 15,
                                  color: t.saffron,
                                ),
                                label: Text(
                                  isHi ? 'रसीद कॉपी करें' : 'Copy Receipt',
                                  style: TextStyle(
                                    color: t.saffron,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ReferralSheet extends StatelessWidget {
  const ReferralSheet({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final isHi = controller.strings.isHi;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: t.borderSubtle),
            ),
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
                    SutradhaarIcon(
                      SutradhaarGlyph.gift,
                      size: 22,
                      color: t.saffron,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isHi
                            ? 'रेफ़र करें और लाभ पाएं'
                            : 'Share Sutradhaar & Earn Bonus Days',
                        style: TextStyle(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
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
                        onPressed: () => Navigator.of(context).pop(),
                        icon: SutradhaarIcon(
                          SutradhaarGlyph.close,
                          size: 20,
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isHi
                      ? 'अपने मित्रों के साथ आपका व्यक्तिगत रेफ़रल कोड साझा करें।'
                      : 'Share your personal invite code with friends to unlock bonus membership days once referral tracking is active.',
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: t.surfaceInput,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.gold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          controller.personalReferralCode,
                          style: TextStyle(
                            color: t.gold,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Copy referral code',
                        child: IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () {
                            FeedbackService.light();
                            Clipboard.setData(
                              ClipboardData(
                                text: controller.personalReferralCode,
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Referral code copied'),
                              ),
                            );
                          },
                          icon: SutradhaarIcon(
                            SutradhaarGlyph.copy,
                            size: 18,
                            color: t.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Invites Shared',
                        value: '${controller.referralCount}',
                        tokens: t,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStat(
                        label: 'Bonus Months',
                        value: '+${controller.freeMonthsEarned}',
                        tokens: t,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      FeedbackService.success();
                      controller.recordReferralShare();
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              'Try Sutradhaar (26 offline tools + Panchang + Khata). Use my invite code ${controller.personalReferralCode}!',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invite message copied to clipboard'),
                        ),
                      );
                    },
                    icon: SutradhaarIcon(
                      SutradhaarGlyph.share,
                      size: 17,
                      color: t.onAccent,
                    ),
                    label: Text(
                      isHi ? 'आमंत्रण लिंक साझा करें' : 'Copy Invite Link',
                      style: TextStyle(
                        color: t.onAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.saffron,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.tokens,
  });

  final String label;
  final String value;
  final SutradhaarTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.surfaceInput,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: tokens.textMuted, fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: tokens.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class ManageSubscriptionSheet extends StatelessWidget {
  const ManageSubscriptionSheet({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final isHi = controller.strings.isHi;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: t.borderSubtle),
            ),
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
                Text(
                  isHi ? 'सदस्यता प्रबंधन' : 'Manage Membership',
                  style: TextStyle(
                    color: t.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${controller.activePlanDetails.englishName} • ${controller.paymentMandateLabel}',
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      FeedbackService.medium();
                      controller.togglePauseSubscription();
                      Navigator.of(context).pop();
                    },
                    icon: SutradhaarIcon(
                      controller.isPaused
                          ? SutradhaarGlyph.play
                          : SutradhaarGlyph.pause,
                      size: 18,
                      color: t.amberWarn,
                    ),
                    label: Text(
                      controller.isPaused
                          ? (isHi
                              ? 'सदस्यता फिर शुरू करें'
                              : 'Resume Membership')
                          : (isHi
                              ? 'सदस्यता अस्थायी रूप से रोकें'
                              : 'Pause Renewal'),
                      style: TextStyle(
                        color: t.amberWarn,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: t.amberWarn.withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      FeedbackService.error();
                      controller.cancelToStarter();
                      Navigator.of(context).pop();
                    },
                    icon: SutradhaarIcon(
                      SutradhaarGlyph.warning,
                      size: 18,
                      color: t.crimson,
                    ),
                    label: Text(
                      isHi
                          ? 'रद्द करें और Starter (₹0) पर जाएं'
                          : 'Cancel & Switch to Starter (₹0)',
                      style: TextStyle(
                        color: t.crimson,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: t.crimson.withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
