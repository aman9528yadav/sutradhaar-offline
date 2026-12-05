import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/sutradhaar_strings.dart';
import '../models/membership_models.dart';

class MembershipController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_membership_state_v2';

  AppLang _lang = AppLang.en;
  BillingCycle _selectedCycle = BillingCycle.annual;
  PlanTierId _selectedPlanForCheckout = PlanTierId.pro;
  bool _freeTrialEnabled = true;

  // Active subscription state
  PlanTierId _activeTier = PlanTierId.starter;
  bool _isPaused = false;
  bool _isTrialing = false;
  String _validUntilLabel = 'Free Forever';
  String _paymentMandateLabel = 'None';
  String? _activeVoucherCode;
  String? _certificateNumber;
  int _referralCount = 2;
  int _freeMonthsEarned = 1;

  // Promo & redeemed tracking
  final Set<String> _redeemedCodes = {'USED-9988-KEY'};
  String? _appliedPromoCode;
  int _promoDiscountPercent = 0;

  List<FamilyMemberSeat> _familySeats = [
    const FamilyMemberSeat(
      id: 'seat-1',
      name: 'Aarav Sharma (You)',
      relation: 'Primary Admin',
      contact: '+91 98110 •••42',
      status: 'Active',
      isOwner: true,
    ),
    const FamilyMemberSeat(
      id: 'seat-2',
      name: 'Maa (Sunita Sharma)',
      relation: 'Mother',
      contact: '+91 98112 •••19',
      status: 'Active',
      isOwner: false,
    ),
    const FamilyMemberSeat(
      id: 'seat-3',
      name: 'Ananya Sharma',
      relation: 'Spouse',
      contact: '+91 98114 •••88',
      status: 'Active',
      isOwner: false,
    ),
  ];

  List<GstInvoice> _invoices = [
    const GstInvoice(
      invoiceNo: 'INV-SUT-2026-0841',
      dateLabel: '05 Dec 2026',
      planLabel: 'Sutradhaar Starter Verification',
      baseAmount: 0,
      cgstAmount: 0,
      sgstAmount: 0,
      totalAmount: 0,
      paymentSource: 'Account Creation',
    ),
  ];

  AppLang get lang => _lang;
  SStrings get strings => SStrings(_lang);
  BillingCycle get selectedCycle => _selectedCycle;
  PlanTierId get selectedPlanForCheckout => _selectedPlanForCheckout;
  bool get freeTrialEnabled => _freeTrialEnabled;

  PlanTierId get activeTier => _activeTier;
  bool get hasPaidMembership => _activeTier != PlanTierId.starter;
  bool get isPaused => _isPaused;
  bool get isTrialing => _isTrialing;
  String get validUntilLabel => _validUntilLabel;
  String get paymentMandateLabel => _paymentMandateLabel;
  String? get activeVoucherCode => _activeVoucherCode;
  String? get certificateNumber => _certificateNumber;
  int get referralCount => _referralCount;
  int get freeMonthsEarned => _freeMonthsEarned;
  String get personalReferralCode => 'SUTRA-REF-849';

  String? get appliedPromoCode => _appliedPromoCode;
  int get promoDiscountPercent => _promoDiscountPercent;
  List<FamilyMemberSeat> get familySeats => List.unmodifiable(_familySeats);
  List<GstInvoice> get invoices => List.unmodifiable(_invoices);

  PlanTier get activePlanDetails {
    if (_activeTier == PlanTierId.founder) {
      return const PlanTier(
        id: PlanTierId.founder,
        hindiName: 'संस्थापक 108',
        englishName: 'Founder 108 Gold Pass',
        taglineEn: 'Lifetime Sovereign Patron with all Parivaar & VIP privileges',
        taglineHi: 'आजीवन संस्थापक संरक्षक — सभी परिवार और VIP विशेषाधिकार सहित',
        monthlyPrice: 0,
        annualPrice: 0,
        lifetimePrice: 0,
        maxSeats: 5,
        isPopular: true,
        highlightsEn: [
          'Lifetime zero-renewal Sovereign access across all tiers',
          '5 Parivaar seats + VIP front-row Baithak invitations',
          'Engraved brass Sutradhaar Founder medallion & priority AI',
        ],
        highlightsHi: [
          'सभी स्तरों पर आजीवन निःशुल्क संप्रभु सदस्यता',
          '5 परिवार सीटें + VIP लाइव बैठक आमंत्रण',
          'उत्कीर्ण पीतल सूत्रधार संस्थापक पदक और प्राथमिकता AI',
        ],
      );
    }
    return SutradhaarCatalog.plans.firstWhere((p) => p.id == _activeTier);
  }

  /// Base date anchored to current context: Saturday, Dec 5, 2026
  DateTime get anchorToday => DateTime(2026, 12, 5);

  String get firstTrialDebitDateLabel {
    final debitDate = anchorToday.add(const Duration(days: 7));
    return _formatIndianDate(debitDate);
  }

  String _formatIndianDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${months[d.month - 1]} ${d.year}';
  }

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;

      _lang = (map['lang'] == 'hi') ? AppLang.hi : AppLang.en;
      _selectedCycle = BillingCycle.values[map['selectedCycle'] as int? ?? 1];
      _selectedPlanForCheckout =
          PlanTierId.values[map['selectedPlanForCheckout'] as int? ?? 1];
      _freeTrialEnabled = map['freeTrialEnabled'] as bool? ?? true;
      _activeTier = PlanTierId.values[map['activeTier'] as int? ?? 0];
      _isPaused = map['isPaused'] as bool? ?? false;
      _isTrialing = map['isTrialing'] as bool? ?? false;
      _validUntilLabel = map['validUntilLabel'] as String? ?? 'Free Forever';
      _paymentMandateLabel = map['paymentMandateLabel'] as String? ?? 'None';
      _activeVoucherCode = map['activeVoucherCode'] as String?;
      _certificateNumber = map['certificateNumber'] as String?;
      _referralCount = map['referralCount'] as int? ?? 2;
      _freeMonthsEarned = map['freeMonthsEarned'] as int? ?? 1;

      if (map['redeemedCodes'] is List) {
        _redeemedCodes
          ..clear()
          ..addAll((map['redeemedCodes'] as List).cast<String>());
      }
      if (map['familySeats'] is List) {
        _familySeats = (map['familySeats'] as List)
            .map((e) => FamilyMemberSeat.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (map['invoices'] is List) {
        _invoices = (map['invoices'] as List)
            .map((e) => GstInvoice.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // Fallback cleanly to defaults if storage is corrupted
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {
        'lang': _lang == AppLang.hi ? 'hi' : 'en',
        'selectedCycle': _selectedCycle.index,
        'selectedPlanForCheckout': _selectedPlanForCheckout.index,
        'freeTrialEnabled': _freeTrialEnabled,
        'activeTier': _activeTier.index,
        'isPaused': _isPaused,
        'isTrialing': _isTrialing,
        'validUntilLabel': _validUntilLabel,
        'paymentMandateLabel': _paymentMandateLabel,
        'activeVoucherCode': _activeVoucherCode,
        'certificateNumber': _certificateNumber,
        'referralCount': _referralCount,
        'freeMonthsEarned': _freeMonthsEarned,
        'redeemedCodes': _redeemedCodes.toList(),
        'familySeats': _familySeats.map((e) => e.toJson()).toList(),
        'invoices': _invoices.map((e) => e.toJson()).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(map));
    } catch (_) {}
  }

  void toggleLanguage() {
    _lang = _lang == AppLang.en ? AppLang.hi : AppLang.en;
    notifyListeners();
    _saveToStorage();
  }

  void setBillingCycle(BillingCycle cycle) {
    _selectedCycle = cycle;
    if (cycle == BillingCycle.lifetime) {
      _freeTrialEnabled = false;
    }
    notifyListeners();
    _saveToStorage();
  }

  void setFreeTrialEnabled(bool enabled) {
    if (_selectedCycle == BillingCycle.lifetime) return;
    _freeTrialEnabled = enabled;
    notifyListeners();
    _saveToStorage();
  }

  void selectPlanForCheckout(PlanTierId id) {
    _selectedPlanForCheckout = id;
    notifyListeners();
    _saveToStorage();
  }

  bool applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code == 'SUTRA20') {
      _appliedPromoCode = code;
      _promoDiscountPercent = 20;
      notifyListeners();
      return true;
    } else if (code == 'INDIA10') {
      _appliedPromoCode = code;
      _promoDiscountPercent = 10;
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearPromoCode() {
    _appliedPromoCode = null;
    _promoDiscountPercent = 0;
    notifyListeners();
  }

  int computePayableAmount(PlanTier plan) {
    if (plan.id == PlanTierId.starter) return 0;
    if (_freeTrialEnabled && _selectedCycle != BillingCycle.lifetime) {
      return 0;
    }
    final base = plan.priceFor(_selectedCycle);
    final discounted = (base * (100 - _promoDiscountPercent) / 100).round();
    return discounted;
  }

  void completeCheckout({
    required PlanTier plan,
    required PaymentMethodType method,
    required String handleOrDetail,
  }) {
    final paidNow = computePayableAmount(plan);
    final isTrial = _freeTrialEnabled && _selectedCycle != BillingCycle.lifetime;

    _activeTier = plan.id;
    _isPaused = false;
    _isTrialing = isTrial;
    _activeVoucherCode = null;
    _certificateNumber = null;

    if (isTrial) {
      _validUntilLabel = 'Trial ends $firstTrialDebitDateLabel';
    } else if (_selectedCycle == BillingCycle.lifetime) {
      _validUntilLabel = 'Lifetime Sovereign Access';
    } else if (_selectedCycle == BillingCycle.annual) {
      _validUntilLabel = _formatIndianDate(DateTime(2027, 12, 5));
    } else {
      _validUntilLabel = _formatIndianDate(DateTime(2027, 1, 5));
    }

    switch (method) {
      case PaymentMethodType.upi:
        _paymentMandateLabel = 'UPI AutoPay • $handleOrDetail';
        break;
      case PaymentMethodType.card:
        _paymentMandateLabel = 'Card •••• $handleOrDetail';
        break;
      case PaymentMethodType.netbanking:
        _paymentMandateLabel = 'NetBanking • $handleOrDetail';
        break;
    }

    final baseExclGst = paidNow == 0 ? 0.0 : double.parse((paidNow / 1.18).toStringAsFixed(2));
    final halfGst = paidNow == 0 ? 0.0 : double.parse(((paidNow - baseExclGst) / 2).toStringAsFixed(2));

    _invoices.insert(
      0,
      GstInvoice(
        invoiceNo: 'INV-SUT-2026-${1000 + _invoices.length * 37}',
        dateLabel: _formatIndianDate(anchorToday),
        planLabel: '${plan.englishName} (${isTrial ? '7-Day Trial' : _selectedCycle.name.toUpperCase()})',
        baseAmount: baseExclGst,
        cgstAmount: halfGst,
        sgstAmount: halfGst,
        totalAmount: paidNow.toDouble(),
        paymentSource: _paymentMandateLabel,
      ),
    );

    notifyListeners();
    _saveToStorage();
  }

  CodeRedemptionOutcome redeemActivationCode(String rawInput) {
    final code = rawInput.trim().toUpperCase();

    if (code.isEmpty || code.length < 6) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Incomplete Key Format',
        titleHi: 'अधूरा कोड प्रारूप',
        messageEn: 'Enter at least 6 characters (e.g. SUTRA-PRO-2026).',
        messageHi: 'कृपया कम से कम 6 अक्षर दर्ज करें (जैसे SUTRA-PRO-2026)।',
      );
    }

    if (code == 'SUTRA-EXP-2024') {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Voucher Expired (31 Dec 2024)',
        titleHi: 'वाउचर की समय-सीमा समाप्त (31 Dec 2024)',
        messageEn: 'This promotional festival voucher has expired and can no longer be claimed.',
        messageHi: 'इस उत्सव वाउचर की वैधता समाप्त हो चुकी है।',
      );
    }

    if (_redeemedCodes.contains(code)) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Code Already Redeemed',
        titleHi: 'यह कोड पहले ही उपयोग हो चुका है',
        messageEn: 'Each unique activation pass can only be redeemed once.',
        messageHi: 'प्रत्येक यूनिक पास केवल एक बार ही उपयोग किया जा सकता है।',
      );
    }

    if (code == 'STARTER-ONLY-01' && hasPaidMembership) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Plan Eligibility Mismatch',
        titleHi: 'प्लान पात्रता मेल नहीं खाती',
        messageEn: 'STARTER-ONLY-01 is reserved exclusively for unsubscribed Starter accounts.',
        messageHi: 'STARTER-ONLY-01 केवल नए Starter खातों के लिए मान्य है।',
      );
    }

    PlanTierId granted = PlanTierId.pro;
    String validity = _formatIndianDate(DateTime(2027, 12, 5));
    String cert = 'CERT-SUTRA-${code.hashCode.abs() % 89999 + 10000}';

    if (code == 'PARIVAAR-VIP-08') {
      granted = PlanTierId.parivaar;
      validity = _formatIndianDate(DateTime(2027, 12, 5));
    } else if (code == 'FOUNDER-108-GOLD') {
      granted = PlanTierId.founder;
      validity = 'Lifetime Sovereign Pass';
    } else if (code == 'SUTRA-PRO-2026') {
      granted = PlanTierId.pro;
      validity = _formatIndianDate(DateTime(2027, 12, 5));
    } else {
      granted = PlanTierId.pro;
      validity = _formatIndianDate(DateTime(2027, 6, 5));
    }

    _redeemedCodes.add(code);
    _activeTier = granted;
    _isPaused = false;
    _isTrialing = false;
    _activeVoucherCode = code;
    _certificateNumber = cert;
    _validUntilLabel = validity;
    _paymentMandateLabel = 'Prepaid Key • $code';

    _invoices.insert(
      0,
      GstInvoice(
        invoiceNo: 'VCH-SUT-2026-${2000 + _invoices.length * 19}',
        dateLabel: _formatIndianDate(anchorToday),
        planLabel: '${activePlanDetails.englishName} (Voucher $code)',
        baseAmount: 0,
        cgstAmount: 0,
        sgstAmount: 0,
        totalAmount: 0,
        paymentSource: 'Activation Key ($code)',
      ),
    );

    notifyListeners();
    _saveToStorage();

    return CodeRedemptionOutcome(
      success: true,
      code: code,
      titleEn: 'Membership Activated!',
      titleHi: 'सदस्यता सक्रिय हो गई!',
      messageEn: '${activePlanDetails.englishName} unlocked until $validity.',
      messageHi: '${activePlanDetails.hindiName} ($validity तक) सक्रिय है।',
      grantedTier: granted,
      validityLabel: validity,
      certificateNo: cert,
    );
  }

  bool addFamilyMember(String name, String relation, String contact) {
    if (_familySeats.length >= 5) return false;
    _familySeats.add(
      FamilyMemberSeat(
        id: 'seat-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        relation: relation.trim(),
        contact: contact.trim(),
        status: 'Invited',
        isOwner: false,
      ),
    );
    notifyListeners();
    _saveToStorage();
    return true;
  }

  void removeFamilyMember(String id) {
    _familySeats.removeWhere((s) => s.id == id && !s.isOwner);
    notifyListeners();
    _saveToStorage();
  }

  void simulateReferralInvite() {
    _referralCount += 1;
    if (_referralCount % 2 == 0) {
      _freeMonthsEarned += 1;
    }
    notifyListeners();
    _saveToStorage();
  }

  void togglePauseSubscription() {
    if (!hasPaidMembership) return;
    _isPaused = !_isPaused;
    notifyListeners();
    _saveToStorage();
  }

  void cancelToStarter() {
    _activeTier = PlanTierId.starter;
    _isPaused = false;
    _isTrialing = false;
    _validUntilLabel = 'Free Forever';
    _paymentMandateLabel = 'None';
    _activeVoucherCode = null;
    _certificateNumber = null;
    notifyListeners();
    _saveToStorage();
  }

  Future<void> resetDemoState() async {
    _activeTier = PlanTierId.starter;
    _isPaused = false;
    _isTrialing = false;
    _validUntilLabel = 'Free Forever';
    _paymentMandateLabel = 'None';
    _activeVoucherCode = null;
    _certificateNumber = null;
    _appliedPromoCode = null;
    _promoDiscountPercent = 0;
    _selectedCycle = BillingCycle.annual;
    _freeTrialEnabled = true;
    _redeemedCodes
      ..clear()
      ..add('USED-9988-KEY');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
