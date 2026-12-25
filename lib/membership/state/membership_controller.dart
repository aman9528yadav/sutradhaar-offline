import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../l10n/sutradhaar_strings.dart';
import '../models/membership_models.dart';

class MembershipController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_membership_state_v2';

  MembershipController() {
    SutradhaarRemoteControl.instance.addListener(_onRemoteChanged);
    if (SutradhaarRemoteControl.instance.isUserLoggedIn) {
      _syncFromRemoteControl(notify: false);
    }
  }

  AppLang _lang = AppLang.en;
  BillingCycle _selectedCycle = BillingCycle.annual;
  PlanTierId _selectedPlanForCheckout = PlanTierId.pro;
  bool _freeTrialEnabled = true;

  // Active subscription state
  PlanTierId _activeTier = PlanTierId.starter;
  bool _isPaused = false;
  bool _isTrialing = false;
  DateTime? _trialEndsAt;
  final Set<String> _claimedTrialEmails = <String>{};
  String _validUntilLabel = 'Free Forever';
  String _paymentMandateLabel = 'None';
  String? _activeVoucherCode;
  String? _certificateNumber;
  int _referralCount = 0;
  int _freeMonthsEarned = 0;

  // Promo & redeemed tracking
  final Set<String> _redeemedCodes = <String>{};
  String? _appliedPromoCode;
  int _promoDiscountPercent = 0;
  int _promoFlatInr = 0;

  List<FamilyMemberSeat> _familySeats = <FamilyMemberSeat>[];
  List<GstInvoice> _invoices = <GstInvoice>[];

  AppLang get lang => _lang;
  SStrings get strings => SStrings(_lang);
  BillingCycle get selectedCycle => _selectedCycle;
  PlanTierId get selectedPlanForCheckout => _selectedPlanForCheckout;
  bool get freeTrialEnabled => _freeTrialEnabled;

  PlanTierId get activeTier => _activeTier;
  bool get hasPaidMembership => _activeTier != PlanTierId.starter;
  bool get isPaused => _isPaused;
  bool get isTrialing => _isTrialing;
  DateTime? get trialEndsAt => _trialEndsAt;

  String get _currentEmailKey =>
      (currentFirebaseUser?.email ?? 'guest_local').trim().toLowerCase();

  bool get hasClaimedTrial => _claimedTrialEmails.contains(_currentEmailKey);

  bool get canClaimFreeTrial =>
      !hasClaimedTrial && _selectedCycle != BillingCycle.lifetime;

  bool get isOnActiveTrial =>
      _isTrialing && _trialEndsAt != null && DateTime.now().isBefore(_trialEndsAt!);

  int get trialDaysRemaining {
    if (!isOnActiveTrial) return 0;
    final hours = _trialEndsAt!.difference(DateTime.now()).inHours;
    return (hours / 24).ceil().clamp(1, 7);
  }

  String get validUntilLabel => _validUntilLabel;
  String get paymentMandateLabel => _paymentMandateLabel;
  String? get activeVoucherCode => _activeVoucherCode;
  String? get certificateNumber => _certificateNumber;
  int get referralCount => _referralCount;
  int get freeMonthsEarned => _freeMonthsEarned;

  User? get currentFirebaseUser {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get isGuest =>
      currentFirebaseUser == null &&
      !SutradhaarRemoteControl.instance.isUserLoggedIn;

  String get personalReferralCode {
    final uid = currentFirebaseUser?.uid;
    if (uid != null && uid.length >= 6) {
      return 'SUTRA-${uid.substring(0, 6).toUpperCase()}';
    }
    return 'SUTRA-INVITE';
  }

  String? get appliedPromoCode => _appliedPromoCode;
  int get promoDiscountPercent => _promoDiscountPercent;
  int get promoFlatInr => _promoFlatInr;
  String get appliedDiscountLabel {
    if (_promoDiscountPercent > 0) return '$_promoDiscountPercent% OFF';
    if (_promoFlatInr > 0) return '₹$_promoFlatInr OFF';
    return '';
  }

  List<FamilyMemberSeat> get familySeats => List.unmodifiable(_familySeats);
  List<GstInvoice> get invoices => List.unmodifiable(_invoices);

  static String _tierKeyForId(PlanTierId id) => switch (id) {
        PlanTierId.starter => 'starter',
        PlanTierId.pro => 'pro',
        PlanTierId.parivaar => 'parivaar',
        PlanTierId.founder => 'founder',
      };

  static PlanTierId _planTierFromString(dynamic raw) {
    return switch (SutradhaarRemoteControl.normalizeTierString(raw)) {
      'pro' => PlanTierId.pro,
      'parivaar' => PlanTierId.parivaar,
      'founder' => PlanTierId.founder,
      _ => PlanTierId.starter,
    };
  }

  PlanTier livePlanFor(PlanTierId id) {
    final base = SutradhaarCatalog.plans.firstWhere(
      (p) => p.id == id,
      orElse: () => SutradhaarCatalog.plans.first,
    );
    final remote = SutradhaarRemoteControl.instance;
    final tierKey = _tierKeyForId(id);
    final override = remote.remotePlans[tierKey];
    final unlockedCount = remote.unlockedToolsCountForTier(tierKey);
    if (override == null && unlockedCount == base.unlockedToolsCount) {
      return base;
    }
    return PlanTier(
      id: base.id,
      hindiName: base.hindiName,
      englishName: base.englishName,
      taglineEn: (override?.tagline.trim().isNotEmpty ?? false)
          ? override!.tagline.trim()
          : base.taglineEn,
      taglineHi: base.taglineHi,
      monthlyPrice: override?.monthlyInr ?? base.monthlyPrice,
      annualPrice: override?.annualInr ?? base.annualPrice,
      lifetimePrice: override?.lifetimeInr ?? base.lifetimePrice,
      maxSeats: base.maxSeats,
      unlockedToolsCount: unlockedCount,
      aiDailyQuota:
          (override != null && override.aiDailyQuota > 0)
              ? override.aiDailyQuota
              : base.aiDailyQuota,
      isPopular: base.isPopular,
      badgeEn: base.badgeEn,
      badgeHi: base.badgeHi,
      highlightsEn: base.highlightsEn,
      highlightsHi: base.highlightsHi,
    );
  }

  PlanTier get activePlanDetails => livePlanFor(_activeTier);

  void _onRemoteChanged() {
    _syncFromRemoteControl(notify: true);
  }

  void _syncFromRemoteControl({required bool notify}) {
    final remote = SutradhaarRemoteControl.instance;
    if (remote.isUserLoggedIn) {
      final remoteTier = _planTierFromString(remote.userTier);
      _activeTier = remoteTier;
      _validUntilLabel = remote.validUntilFormattedLabel;
      _certificateNumber = remote.certificateId;
      _paymentMandateLabel = remote.activationSource ??
          (remoteTier == PlanTierId.starter
              ? 'Starter Plan • Free'
              : 'Sutradhaar Remote Sync');
      _isPaused = remote.isUserSuspended;
      _isTrialing = false;
      if (remote.familyMembers.isNotEmpty) {
        _familySeats = remote.familyMembers
            .map((m) => FamilyMemberSeat(
                  id: m['id']?.toString() ??
                      'seat-${DateTime.now().microsecondsSinceEpoch}',
                  name: m['name']?.toString() ?? 'Family Member',
                  relation: m['relation']?.toString() ?? 'Member',
                  contact: m['contact']?.toString() ?? '',
                  status: m['status']?.toString() ?? 'Active',
                  isOwner: m['isOwner'] as bool? ?? false,
                ))
            .toList();
      } else if (remoteTier != PlanTierId.parivaar &&
          remoteTier != PlanTierId.founder) {
        _familySeats = <FamilyMemberSeat>[];
      }
      _ensureOwnerSeatIfFamilyTier();
    }
    if (notify) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    SutradhaarRemoteControl.instance.removeListener(_onRemoteChanged);
    super.dispose();
  }

  DateTime get today => DateTime.now();

  String get firstTrialDebitDateLabel {
    final debitDate = today.add(const Duration(days: 7));
    return _formatIndianDate(debitDate);
  }

  String _formatIndianDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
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
      final cycleIdx = (map['selectedCycle'] as int? ?? 1)
          .clamp(0, BillingCycle.values.length - 1);
      _selectedCycle = BillingCycle.values[cycleIdx];
      final checkoutIdx = (map['selectedPlanForCheckout'] as int? ?? 1)
          .clamp(0, PlanTierId.values.length - 1);
      _selectedPlanForCheckout = PlanTierId.values[checkoutIdx];
      _freeTrialEnabled = map['freeTrialEnabled'] as bool? ?? true;
      final tierIdx = (map['activeTier'] as int? ?? 0)
          .clamp(0, PlanTierId.values.length - 1);
      _activeTier = PlanTierId.values[tierIdx];
      _isPaused = map['isPaused'] as bool? ?? false;
      _isTrialing = map['isTrialing'] as bool? ?? false;
      final trialEndRaw = map['trialEndsAt'] as String?;
      _trialEndsAt = trialEndRaw != null ? DateTime.tryParse(trialEndRaw) : null;
      if (map['claimedTrialEmails'] is List) {
        _claimedTrialEmails
          ..clear()
          ..addAll((map['claimedTrialEmails'] as List).map((e) => e.toString().trim().toLowerCase()));
      }
      _validUntilLabel = map['validUntilLabel'] as String? ?? 'Free Forever';
      _paymentMandateLabel = map['paymentMandateLabel'] as String? ?? 'None';
      _activeVoucherCode = map['activeVoucherCode'] as String?;
      _certificateNumber = map['certificateNumber'] as String?;
      _referralCount = map['referralCount'] as int? ?? 0;
      _freeMonthsEarned = map['freeMonthsEarned'] as int? ?? 0;
      _appliedPromoCode = map['appliedPromoCode'] as String?;
      _promoDiscountPercent = map['promoDiscountPercent'] as int? ?? 0;
      _promoFlatInr = map['promoFlatInr'] as int? ?? 0;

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
      if (hasClaimedTrial) {
        _freeTrialEnabled = false;
      }
      _expireTrialIfNeeded();
      notifyListeners();
    } catch (_) {
      // Fallback cleanly to defaults if storage is corrupted.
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
        'trialEndsAt': _trialEndsAt?.toIso8601String(),
        'claimedTrialEmails': _claimedTrialEmails.toList(),
        'validUntilLabel': _validUntilLabel,
        'paymentMandateLabel': _paymentMandateLabel,
        'activeVoucherCode': _activeVoucherCode,
        'certificateNumber': _certificateNumber,
        'referralCount': _referralCount,
        'freeMonthsEarned': _freeMonthsEarned,
        'appliedPromoCode': _appliedPromoCode,
        'promoDiscountPercent': _promoDiscountPercent,
        'promoFlatInr': _promoFlatInr,
        'redeemedCodes': _redeemedCodes.toList(),
        'familySeats': _familySeats.map((e) => e.toJson()).toList(),
        'invoices': _invoices.map((e) => e.toJson()).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(map));
    } catch (_) {}
  }

  void _ensureOwnerSeatIfFamilyTier() {
    if (activePlanDetails.maxSeats <= 1) return;
    if (_familySeats.any((s) => s.isOwner)) return;
    final user = currentFirebaseUser;
    final displayName = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : 'Primary Owner';
    final contact = (user?.email?.trim().isNotEmpty ?? false)
        ? user!.email!.trim()
        : (user?.phoneNumber ?? 'Verified Account');
    _familySeats = [
      FamilyMemberSeat(
        id: 'seat-owner',
        name: '$displayName (You)',
        relation: 'Primary Admin',
        contact: contact,
        status: 'Active',
        isOwner: true,
      ),
      ..._familySeats,
    ];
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
    if (_selectedCycle == BillingCycle.lifetime || hasClaimedTrial) return;
    _freeTrialEnabled = enabled;
    notifyListeners();
    _saveToStorage();
  }

  void _expireTrialIfNeeded() {
    if (!_isTrialing || _trialEndsAt == null) return;
    if (DateTime.now().isBefore(_trialEndsAt!)) return;
    _activeTier = PlanTierId.starter;
    _isTrialing = false;
    _trialEndsAt = null;
    _validUntilLabel = 'Free Forever';
    _paymentMandateLabel = 'None';
    _saveToStorage();
    _syncTrialStateToFirestore(tier: 'starter', trialClaimed: true, trialEndsAt: null);
  }

  void _syncTrialStateToFirestore({
    String? tier,
    required bool trialClaimed,
    DateTime? trialEndsAt,
  }) {
    try {
      if (Firebase.apps.isEmpty) return;
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null || uid.isEmpty) return;
      final payload = <String, dynamic>{
        'trialClaimed': trialClaimed,
        'updatedAt': DateTime.now().toIso8601String(),
        if (tier != null) 'tier': tier,
        if (trialEndsAt != null) 'trialEndsAt': trialEndsAt.toIso8601String(),
        if (trialEndsAt == null) 'trialEndsAt': null,
      };
      FirebaseFirestore.instance.collection('users').doc(uid).set(
            payload,
            SetOptions(merge: true),
          );
    } catch (_) {}
  }

  void selectPlanForCheckout(PlanTierId id) {
    _selectedPlanForCheckout = id;
    notifyListeners();
    _saveToStorage();
  }

  ({int percent, int flatInr})? _parseDiscountCode(String code) {
    if (code == 'SUTRA20') return (percent: 20, flatInr: 0);
    if (code == 'INDIA10') return (percent: 10, flatInr: 0);

    final pctMatch = RegExp(r'-DSC-[A-Z0-9]+-(\d+)OFF$').firstMatch(code);
    if (pctMatch != null) {
      final val = (int.tryParse(pctMatch.group(1) ?? '') ?? 0).clamp(1, 95);
      if (val > 0) return (percent: val, flatInr: 0);
    }

    final flatMatch = RegExp(r'-DSC-[A-Z0-9]+-(\d+)RS$').firstMatch(code);
    if (flatMatch != null) {
      final val = (int.tryParse(flatMatch.group(1) ?? '') ?? 0).clamp(1, 5000);
      if (val > 0) return (percent: 0, flatInr: val);
    }
    return null;
  }

  bool applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    final parsed = _parseDiscountCode(code);
    if (parsed == null) return false;
    _appliedPromoCode = code;
    _promoDiscountPercent = parsed.percent;
    _promoFlatInr = parsed.flatInr;
    notifyListeners();
    _saveToStorage();
    return true;
  }

  void clearPromoCode() {
    _appliedPromoCode = null;
    _promoDiscountPercent = 0;
    _promoFlatInr = 0;
    notifyListeners();
    _saveToStorage();
  }

  int computePayableAmount(PlanTier plan) {
    if (plan.id == PlanTierId.starter) return 0;
    if (_freeTrialEnabled && canClaimFreeTrial) {
      return 0;
    }
    final base = plan.priceFor(_selectedCycle);
    var amount = (base * (100 - _promoDiscountPercent) / 100).round();
    amount -= _promoFlatInr;
    return amount < 0 ? 0 : amount;
  }

  void completeCheckout({
    required PlanTier plan,
    required PaymentMethodType method,
    required String handleOrDetail,
    String? verifiedPaymentId,
  }) {
    final paidNow = computePayableAmount(plan);
    final isTrial = _freeTrialEnabled && canClaimFreeTrial;
    final hasVerifiedPayment =
        verifiedPaymentId != null && verifiedPaymentId.trim().isNotEmpty;
    if (!isTrial && plan.id != PlanTierId.starter && !hasVerifiedPayment) {
      return;
    }
    final now = today;

    _activeTier = plan.id;
    _isPaused = false;
    _isTrialing = isTrial;
    _activeVoucherCode = null;
    _certificateNumber = null;

    if (isTrial) {
      final endsAt = DateTime.now().add(const Duration(days: 7));
      _trialEndsAt = endsAt;
      _claimedTrialEmails.add(_currentEmailKey);
      _freeTrialEnabled = false;
      _validUntilLabel = 'Trial ends $firstTrialDebitDateLabel';
      _syncTrialStateToFirestore(trialClaimed: true, trialEndsAt: endsAt);
    } else if (_selectedCycle == BillingCycle.lifetime) {
      _trialEndsAt = null;
      _validUntilLabel = 'Lifetime Pass';
    } else if (_selectedCycle == BillingCycle.annual) {
      _trialEndsAt = null;
      _validUntilLabel = _formatIndianDate(now.add(const Duration(days: 365)));
    } else {
      _trialEndsAt = null;
      _validUntilLabel = _formatIndianDate(now.add(const Duration(days: 30)));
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

    _ensureOwnerSeatIfFamilyTier();

    final baseExclGst = paidNow == 0
        ? 0.0
        : double.parse((paidNow / 1.18).toStringAsFixed(2));
    final halfGst = paidNow == 0
        ? 0.0
        : double.parse(((paidNow - baseExclGst) / 2).toStringAsFixed(2));

    _invoices.insert(
      0,
      GstInvoice(
        invoiceNo: 'INV-SUT-${now.year}-${1000 + _invoices.length * 37}',
        dateLabel: _formatIndianDate(now),
        planLabel:
            '${plan.englishName} (${isTrial ? '7-Day Trial' : _selectedCycle.name.toUpperCase()})',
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
        messageEn: 'Enter a valid code (e.g. SUTRA-PRO-XXXX-XXXX).',
        messageHi: 'कृपया एक मान्य कोड दर्ज करें (जैसे SUTRA-PRO-XXXX-XXXX)।',
      );
    }

    // Discount code support (e.g. SUTRA-DSC-8K4X-50OFF, SUTRA-DSC-M4P9-200RS)
    final discount = _parseDiscountCode(code);
    if (discount != null) {
      _appliedPromoCode = code;
      _promoDiscountPercent = discount.percent;
      _promoFlatInr = discount.flatInr;
      notifyListeners();
      _saveToStorage();

      final label = appliedDiscountLabel;
      return CodeRedemptionOutcome(
        success: true,
        isDiscount: true,
        discountLabel: label,
        code: code,
        titleEn: 'Discount Code Applied ($label)',
        titleHi: 'डिस्काउंट कोड लागू ($label)',
        messageEn:
            'Select any Pro, Parivaar, or Founder plan below to check out with $label.',
        messageHi: 'नीचे कोई भी प्लान चुनें — चेकआउट पर $label स्वतः लागू होगा।',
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

    final PlanTierId? granted;
    String validity;
    final now = today;

    if (code.contains('-FND-') || code.startsWith('FOUNDER-')) {
      granted = PlanTierId.founder;
      validity = 'Lifetime Pass';
    } else if (code.contains('-PRV-') || code.startsWith('PARIVAAR-')) {
      granted = PlanTierId.parivaar;
      validity = _formatIndianDate(now.add(const Duration(days: 365)));
    } else if (code.contains('-PRO-') || code.startsWith('SUTRA-PRO')) {
      granted = PlanTierId.pro;
      validity = _formatIndianDate(now.add(const Duration(days: 90)));
    } else {
      granted = null;
      validity = '';
    }

    if (granted == null) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Unrecognized Key Format',
        titleHi: 'अमान्य कोड प्रारूप',
        messageEn:
            'Use an Admin-issued activation key (SUTRA-PRO/PRV/FND-...) or discount code (SUTRA-DSC-...).',
        messageHi:
            'कृपया एडमिन द्वारा जारी वैध एक्टिवेशन या डिस्काउंट कोड दर्ज करें।',
      );
    }

    final cert = 'CERT-SUTRA-${code.hashCode.abs() % 89999 + 10000}';
    _redeemedCodes.add(code);
    _activeTier = granted;
    _isPaused = false;
    _isTrialing = false;
    _activeVoucherCode = code;
    _certificateNumber = cert;
    _validUntilLabel = validity;
    _paymentMandateLabel = 'Activation Key • $code';

    _ensureOwnerSeatIfFamilyTier();

    _invoices.insert(
      0,
      GstInvoice(
        invoiceNo: 'VCH-SUT-${now.year}-${2000 + _invoices.length * 19}',
        dateLabel: _formatIndianDate(now),
        planLabel: '${activePlanDetails.englishName} (Key $code)',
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

  Future<CodeRedemptionOutcome> redeemActivationCodeAsync(
    String rawInput,
  ) async {
    final code = rawInput.trim().toUpperCase();
    if (code.isEmpty || code.length < 6) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Incomplete Key Format',
        titleHi: 'अधूरा कोड प्रारूप',
        messageEn: 'Enter a valid code (e.g. SUTRA-PRO-XXXX-XXXX).',
        messageHi: 'कृपया एक मान्य कोड दर्ज करें (जैसे SUTRA-PRO-XXXX-XXXX)।',
      );
    }

    if (Firebase.apps.isEmpty) {
      return redeemActivationCode(code);
    }

    final user = currentFirebaseUser;
    if (user == null) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Sign In Required',
        titleHi: 'लॉगिन आवश्यक है',
        messageEn:
            'Please sign in with your Sutradhaar ID first before redeeming a promo or activation code.',
        messageHi:
            'कोड रिडीम करने से पहले कृपया अपने सूत्रधार ID से लॉगिन करें।',
      );
    }

    try {
      await SutradhaarRemoteControl.instance.ensureUserProfileProvisioned(user);
      final fs = FirebaseFirestore.instance;
      final codeHash = sha256.convert(utf8.encode(code)).toString();
      final codeRef = fs.collection('membership_codes').doc(codeHash);
      final ledgerId = '${user.uid}_$codeHash';
      final ledgerRef = fs.collection('redemption_ledger').doc(ledgerId);
      final userRef = fs.collection('users').doc(user.uid);

      final outcome = await fs.runTransaction<CodeRedemptionOutcome>((tx) async {
        final codeSnap = await tx.get(codeRef);
        final ledgerSnap = await tx.get(ledgerRef);
        final userSnap = await tx.get(userRef);

        if (!codeSnap.exists) {
          return CodeRedemptionOutcome(
            success: false,
            code: code,
            titleEn: 'Invalid or Unknown Key',
            titleHi: 'अमान्य या अज्ञात कोड',
            messageEn:
                'This code was not found in Sutradhaar Admin records.',
            messageHi: 'यह कोड सूत्रधार एडमिन रिकॉर्ड में नहीं मिला।',
          );
        }

        final codeData = codeSnap.data()!;
        final status = codeData['status']?.toString() ?? 'active';
        final usedCount = (codeData['usedCount'] as num?)?.toInt() ?? 0;
        final maxUses = (codeData['maxUses'] as num?)?.toInt() ?? 1;
        final expiresAt = SutradhaarRemoteControl.parseTimestampOrIso(
          codeData['expiresAtTs'] ?? codeData['expiresAt'],
        );

        if (status != 'active' || usedCount >= maxUses) {
          return CodeRedemptionOutcome(
            success: false,
            code: code,
            titleEn: 'Code Unavailable',
            titleHi: 'कोड उपलब्ध नहीं है',
            messageEn:
                'This key is $status or has reached its maximum uses.',
            messageHi: 'यह कोड पहले से उपयोग या निष्क्रिय हो चुका है।',
          );
        }

        if (expiresAt != null && DateTime.now().isAfter(expiresAt)) {
          return CodeRedemptionOutcome(
            success: false,
            code: code,
            titleEn: 'Code Expired',
            titleHi: 'कोड समाप्त हो गया है',
            messageEn: 'This promo pass has passed its expiry date.',
            messageHi: 'इस कोड की वैधता समाप्त हो चुकी है।',
          );
        }

        if (ledgerSnap.exists) {
          return CodeRedemptionOutcome(
            success: false,
            code: code,
            titleEn: 'Code Already Redeemed',
            titleHi: 'यह कोड पहले ही उपयोग हो चुका है',
            messageEn: 'You have already redeemed this code on your account.',
            messageHi: 'आप इस कोड का उपयोग पहले ही कर चुके हैं।',
          );
        }

        if (!userSnap.exists ||
            userSnap.data()?['status']?.toString() == 'suspended') {
          return CodeRedemptionOutcome(
            success: false,
            code: code,
            titleEn: 'Account Unavailable',
            titleHi: 'खाता अनुपलब्ध',
            messageEn: 'Your account cannot redeem codes right now.',
            messageHi: 'आपका खाता अभी कोड रिडीम नहीं कर सकता।',
          );
        }

        final codeType = codeData['type']?.toString() ?? 'activation';
        final tierStr =
            SutradhaarRemoteControl.normalizeTierString(codeData['tier']);
        final batchId = codeData['batchId']?.toString() ?? 'BATCH';
        final now = DateTime.now();
        final nowIso = now.toIso8601String();
        final masked = code.length > 8
            ? '${code.substring(0, 6)}****${code.substring(code.length - 2)}'
            : code;
        final nextUsedCount = usedCount + 1;

        final remote = SutradhaarRemoteControl.instance;
        final userName = (user.displayName?.trim().isNotEmpty ?? false)
            ? user.displayName!.trim()
            : (user.email?.split('@').first ?? 'Sutradhaar User');

        tx.update(codeRef, {
          'usedCount': nextUsedCount,
          'status': nextUsedCount >= maxUses ? 'redeemed' : 'active',
          'lastRedeemedBy': user.uid,
          'lastRedeemedAt': FieldValue.serverTimestamp(),
        });

        if (codeType == 'discount') {
          final pct = (codeData['discountPercent'] as num?)?.toInt() ?? 0;
          final flat = (codeData['discountFlatInr'] as num?)?.toInt() ?? 0;
          final label = pct > 0
              ? '$pct% OFF'
              : (flat > 0 ? '₹$flat OFF' : 'Special Discount');

          tx.set(ledgerRef, {
            'id': ledgerId,
            'uid': user.uid,
            'codeHash': codeHash,
            'code': masked,
            'batchId': batchId,
            'type': 'discount',
            'tier': tierStr,
            'userName': userName,
            'userEmail': user.email ?? '',
            'benefitLabel': label,
            'deviceModel': remote.deviceModel,
            'appBuild': 'v${remote.appVersionName} (${remote.appBuildNumber})',
            'redeemedAt': nowIso,
            'success': true,
          });

          return CodeRedemptionOutcome(
            success: true,
            isDiscount: true,
            discountLabel: label,
            code: code,
            titleEn: 'Discount Code Applied ($label)',
            titleHi: 'डिस्काउंट कोड लागू ($label)',
            messageEn:
                'Discount verified! Select any plan below to apply $label at checkout.',
            messageHi:
                'कोड सत्यापित! चेकआउट पर $label स्वतः लागू होगा।',
          );
        }

        final durationDays = (codeData['durationDays'] as num?)?.toInt() ?? 90;
        final isLifetime =
            (codeData['isLifetime'] as bool?) ?? (durationDays == 0);
        final effectiveDays = durationDays < 1 ? 30 : durationDays;
        final existingValid = SutradhaarRemoteControl.parseTimestampOrIso(
          userSnap.data()?['validUntil'],
        );
        final base = (existingValid != null && existingValid.isAfter(now))
            ? existingValid
            : now;
        final DateTime? nextValid =
            isLifetime ? null : base.add(Duration(days: effectiveDays));
        final cert = 'CERT-SUTRA-${codeHash.substring(0, 6).toUpperCase()}';
        final validityLabel =
            isLifetime ? 'Lifetime Pass' : _formatIndianDate(nextValid!);
        final grantedTier = _planTierFromString(tierStr);
        final planObj = livePlanFor(grantedTier);

        tx.set(ledgerRef, {
          'id': ledgerId,
          'uid': user.uid,
          'codeHash': codeHash,
          'code': masked,
          'batchId': batchId,
          'type': 'activation',
          'tier': tierStr,
          'userName': userName,
          'userEmail': user.email ?? '',
          'benefitLabel':
              '${planObj.englishName} (${isLifetime ? "Lifetime" : "$effectiveDays d"})',
          'deviceModel': remote.deviceModel,
          'appBuild': 'v${remote.appVersionName} (${remote.appBuildNumber})',
          'redeemedAt': nowIso,
          'success': true,
        });

        tx.update(userRef, {
          'tier': tierStr,
          'activeBatchId': batchId,
          'validUntil':
              nextValid != null ? Timestamp.fromDate(nextValid) : null,
          'certificateId': cert,
          'activationSource': 'Activation Key • $masked',
          'activatedOn': nowIso,
          'lastRedeemedCodeHash': codeHash,
          'updatedAt': nowIso,
        });

        return CodeRedemptionOutcome(
          success: true,
          code: code,
          titleEn: 'Membership Activated!',
          titleHi: 'सदस्यता सक्रिय हो गई!',
          messageEn: '${planObj.englishName} unlocked until $validityLabel.',
          messageHi: '${planObj.hindiName} ($validityLabel तक) सक्रिय है।',
          grantedTier: grantedTier,
          validityLabel: validityLabel,
          certificateNo: cert,
        );
      });

      if (outcome.success) {
        if (outcome.isDiscount) {
          final pct = outcome.discountLabel?.contains('%') == true
              ? (int.tryParse(
                    outcome.discountLabel!.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0)
              : 0;
          final flat = outcome.discountLabel?.contains('₹') == true
              ? (int.tryParse(
                    outcome.discountLabel!.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0)
              : 0;
          _appliedPromoCode = code;
          _promoDiscountPercent = pct;
          _promoFlatInr = flat;
        } else if (outcome.grantedTier != null) {
          _redeemedCodes.add(code);
          _activeTier = outcome.grantedTier!;
          _isPaused = false;
          _isTrialing = false;
          _activeVoucherCode = code;
          _certificateNumber = outcome.certificateNo;
          _validUntilLabel = outcome.validityLabel ?? 'Active';
          _paymentMandateLabel = 'Activation Key • $code';
          _ensureOwnerSeatIfFamilyTier();
        }
        notifyListeners();
        _saveToStorage();
      }
      return outcome;
    } on FirebaseException catch (e) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Verification Failed',
        titleHi: 'सत्यापन विफल',
        messageEn: e.message ?? 'Could not verify code with Sutradhaar server.',
        messageHi: 'सर्वर से कोड सत्यापित नहीं हो सका।',
      );
    } catch (_) {
      return CodeRedemptionOutcome(
        success: false,
        code: code,
        titleEn: 'Network Error',
        titleHi: 'नेटवर्क त्रुटि',
        messageEn: 'Check your internet connection and retry.',
        messageHi: 'इंटरनेट कनेक्शन जांचें और पुनः प्रयास करें।',
      );
    }
  }

  bool addFamilyMember(String name, String relation, String contact) {
    if (_familySeats.length >= activePlanDetails.maxSeats) return false;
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

  void recordReferralShare() {
    _referralCount += 1;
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
    _familySeats = <FamilyMemberSeat>[];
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
    _promoFlatInr = 0;
    _selectedCycle = BillingCycle.annual;
    _freeTrialEnabled = true;
    _referralCount = 0;
    _freeMonthsEarned = 0;
    _familySeats = <FamilyMemberSeat>[];
    _invoices = <GstInvoice>[];
    _redeemedCodes.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
