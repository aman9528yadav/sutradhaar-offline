enum BillingCycle { monthly, annual, lifetime }

enum PlanTierId { starter, pro, parivaar, founder }

enum PaymentMethodType { upi, card, netbanking }

class PlanTier {
  const PlanTier({
    required this.id,
    required this.hindiName,
    required this.englishName,
    required this.taglineEn,
    required this.taglineHi,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.lifetimePrice,
    required this.maxSeats,
    required this.unlockedToolsCount,
    required this.aiDailyQuota,
    required this.isPopular,
    required this.highlightsEn,
    required this.highlightsHi,
    this.badgeEn,
    this.badgeHi,
  });

  final PlanTierId id;
  final String hindiName;
  final String englishName;
  final String taglineEn;
  final String taglineHi;
  final int monthlyPrice;
  final int annualPrice;
  final int lifetimePrice;
  final int maxSeats;
  final int unlockedToolsCount;
  final int aiDailyQuota;
  final bool isPopular;
  final String? badgeEn;
  final String? badgeHi;
  final List<String> highlightsEn;
  final List<String> highlightsHi;

  int priceFor(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.monthly:
        return monthlyPrice;
      case BillingCycle.annual:
        return annualPrice;
      case BillingCycle.lifetime:
        return lifetimePrice;
    }
  }
}

class FamilyMemberSeat {
  const FamilyMemberSeat({
    required this.id,
    required this.name,
    required this.relation,
    required this.contact,
    required this.status,
    required this.isOwner,
  });

  final String id;
  final String name;
  final String relation;
  final String contact;
  final String status; // 'Active' | 'Invited'
  final bool isOwner;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'contact': contact,
        'status': status,
        'isOwner': isOwner,
      };

  factory FamilyMemberSeat.fromJson(Map<String, dynamic> json) =>
      FamilyMemberSeat(
        id: json['id'] as String,
        name: json['name'] as String,
        relation: json['relation'] as String,
        contact: json['contact'] as String,
        status: json['status'] as String,
        isOwner: json['isOwner'] as bool? ?? false,
      );
}

class GstInvoice {
  const GstInvoice({
    required this.invoiceNo,
    required this.dateLabel,
    required this.planLabel,
    required this.baseAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.totalAmount,
    required this.paymentSource,
  });

  final String invoiceNo;
  final String dateLabel;
  final String planLabel;
  final double baseAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double totalAmount;
  final String paymentSource;

  Map<String, dynamic> toJson() => {
        'invoiceNo': invoiceNo,
        'dateLabel': dateLabel,
        'planLabel': planLabel,
        'baseAmount': baseAmount,
        'cgstAmount': cgstAmount,
        'sgstAmount': sgstAmount,
        'totalAmount': totalAmount,
        'paymentSource': paymentSource,
      };

  factory GstInvoice.fromJson(Map<String, dynamic> json) => GstInvoice(
        invoiceNo: json['invoiceNo'] as String,
        dateLabel: json['dateLabel'] as String,
        planLabel: json['planLabel'] as String,
        baseAmount: (json['baseAmount'] as num).toDouble(),
        cgstAmount: (json['cgstAmount'] as num).toDouble(),
        sgstAmount: (json['sgstAmount'] as num).toDouble(),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        paymentSource: json['paymentSource'] as String,
      );
}

class CodeRedemptionOutcome {
  const CodeRedemptionOutcome({
    required this.success,
    required this.code,
    required this.titleEn,
    required this.titleHi,
    required this.messageEn,
    required this.messageHi,
    this.isDiscount = false,
    this.discountLabel,
    this.grantedTier,
    this.validityLabel,
    this.certificateNo,
  });

  final bool success;
  final String code;
  final String titleEn;
  final String titleHi;
  final String messageEn;
  final String messageHi;
  final bool isDiscount;
  final String? discountLabel;
  final PlanTierId? grantedTier;
  final String? validityLabel;
  final String? certificateNo;
}

class FeatureComparisonRow {
  const FeatureComparisonRow({
    required this.featureEn,
    required this.featureHi,
    required this.starter,
    required this.pro,
    required this.parivaar,
    required this.founder,
  });

  final String featureEn;
  final String featureHi;
  final String starter;
  final String pro;
  final String parivaar;
  final String founder;
}

class SutradhaarCatalog {
  static const List<PlanTier> plans = [
    PlanTier(
      id: PlanTierId.starter,
      hindiName: 'आरंभ',
      englishName: 'Starter',
      taglineEn: 'Essential everyday offline utilities after Sutradhaar ID login',
      taglineHi: 'साइन-इन के बाद दैनिक ऑफ़लाइन टूल्स (कैलकुलेटर, पंचांग, नोट्स)',
      monthlyPrice: 0,
      annualPrice: 0,
      lifetimePrice: 0,
      maxSeats: 1,
      unlockedToolsCount: 14,
      aiDailyQuota: 5,
      isPopular: false,
      badgeEn: 'Free on Login',
      badgeHi: 'लॉगिन पर मुफ़्त',
      highlightsEn: [
        '14 Core Tools (Calculator, Panchang, Unit Converter, Notes, QR)',
        'Local-first Hive & secure on-device data storage',
        '5 AI Copilot queries per day',
      ],
      highlightsHi: [
        '14 मुख्य टूल्स (कैलकुलेटर, पंचांग, यूनिट कन्वर्टर, नोट्स, QR)',
        '100% ऑफ़लाइन और डिवाइस पर सुरक्षित डेटा स्टोरेज',
        'प्रतिदिन 5 AI कोपायलट प्रश्न',
      ],
    ),
    PlanTier(
      id: PlanTierId.pro,
      hindiName: 'प्रवीण',
      englishName: 'Sutradhaar Pro',
      taglineEn: 'Full business Khata, encrypted vaults, Mandi Bhav & AI suite',
      taglineHi: 'व्यापार खाता, एन्क्रिप्टेड वॉल्ट, मंडी भाव और प्रवीण AI सूट',
      monthlyPrice: 99,
      annualPrice: 799,
      lifetimePrice: 2499,
      maxSeats: 1,
      unlockedToolsCount: 25,
      aiDailyQuota: 50,
      isPopular: true,
      badgeEn: 'Popular',
      badgeHi: 'लोकप्रिय',
      highlightsEn: [
        'All 25 Pro Tools (Khata Ledger, Password & Document Vault)',
        'Loan/EMI, Discount, Split Bill, Warranty Tracker & Mandi Bhav',
        '50 AI Copilot prompts/day + Astrology Kundli & Study Tracker',
        'Priority app updates & GST tax invoice',
      ],
      highlightsHi: [
        'सभी 25 प्रो टूल्स (खाता लेज़र, पासवर्ड और डॉक्यूमेंट वॉल्ट)',
        'लोन/EMI, डिस्काउंट, स्प्लिट बिल, वारंटी ट्रैकर और मंडी भाव',
        'प्रतिदिन 50 AI कोपायलट प्रश्न + कुंडली और स्टडी ट्रैकर',
        'प्राथमिकता अपडेट और GST टैक्स चालान',
      ],
    ),
    PlanTier(
      id: PlanTierId.parivaar,
      hindiName: 'परिवार',
      englishName: 'Sutradhaar Parivaar',
      taglineEn: 'Share all 26 tools + Sutradhaar ID across 5 family members',
      taglineHi: 'परिवार के 5 सदस्यों के साथ सभी 26 टूल्स और सूत्रधार ID साझा करें',
      monthlyPrice: 179,
      annualPrice: 1499,
      lifetimePrice: 3999,
      maxSeats: 5,
      unlockedToolsCount: 26,
      aiDailyQuota: 120,
      isPopular: false,
      badgeEn: '5 Family Seats',
      badgeHi: '5 परिवार सीटें',
      highlightsEn: [
        'All 26 Tools including shared Sutradhaar ID family card',
        'Up to 5 family seats with independent device logins',
        '120 AI Copilot prompts/day across linked family accounts',
        'Shared family warranty & utility access',
      ],
      highlightsHi: [
        'सभी 26 टूल्स और साझा सूत्रधार परिवार ID कार्ड',
        '5 परिवार सदस्यों के लिए अलग लॉगिन और सीट प्रबंधन',
        'प्रतिदिन 120 AI कोपायलट प्रश्न',
        'परिवार के लिए साझा वारंटी और वॉल्ट सुविधा',
      ],
    ),
    PlanTier(
      id: PlanTierId.founder,
      hindiName: 'संस्थापक',
      englishName: 'Founder Circle',
      taglineEn: 'VIP priority access, early beta tools & highest AI quota',
      taglineHi: 'VIP प्राथमिकता, अर्ली बीटा टूल्स और सर्वाधिक AI कोटा',
      monthlyPrice: 499,
      annualPrice: 3999,
      lifetimePrice: 6999,
      maxSeats: 5,
      unlockedToolsCount: 26,
      aiDailyQuota: 500,
      isPopular: false,
      badgeEn: 'VIP Circle',
      badgeHi: 'VIP सर्कल',
      highlightsEn: [
        'All 26 Tools + early access to new beta tools & features',
        '500 AI Copilot prompts/day with priority routing',
        '5 Parivaar family seats + Founder Circle digital badge',
        'Direct priority support & lifetime pass option',
      ],
      highlightsHi: [
        'सभी 26 टूल्स + नए बीटा टूल्स का सबसे पहले एक्सेस',
        'प्रतिदिन 500 AI कोपायलट प्रश्न और प्राथमिकता सपोर्ट',
        '5 परिवार सीटें + संस्थापक सर्कल डिजिटल बैज',
        'आजीवन पास विकल्प और सीधी सहायता',
      ],
    ),
  ];

  static const List<FeatureComparisonRow> comparisonRows = [
    FeatureComparisonRow(
      featureEn: 'Guest Mode (No Login)',
      featureHi: 'गेस्ट मोड (बिना लॉगिन)',
      starter: 'Calculator Only',
      pro: 'Calculator Only',
      parivaar: 'Calculator Only',
      founder: 'Calculator Only',
    ),
    FeatureComparisonRow(
      featureEn: 'Tools Unlocked (Admin Synced)',
      featureHi: 'अनलॉक्ड टूल्स (एडमिन सिंक)',
      starter: '14 Core',
      pro: '25 Pro',
      parivaar: 'All 26',
      founder: 'All 26 + Beta',
    ),
    FeatureComparisonRow(
      featureEn: 'Panchang, Notes, QR & Converters',
      featureHi: 'पंचांग, नोट्स, QR और कन्वर्टर',
      starter: 'Included',
      pro: 'Included',
      parivaar: 'Included',
      founder: 'Included',
    ),
    FeatureComparisonRow(
      featureEn: 'Khata Ledger & Budget Suite',
      featureHi: 'खाता बही और बजट सूट',
      starter: 'Budget Only',
      pro: 'Full Khata',
      parivaar: 'Full Khata',
      founder: 'Full Khata',
    ),
    FeatureComparisonRow(
      featureEn: 'Password & Document Vaults',
      featureHi: 'पासवर्ड और डॉक्यूमेंट वॉल्ट',
      starter: '—',
      pro: 'AES-256 Lock',
      parivaar: 'AES-256 Lock',
      founder: 'AES-256 Lock',
    ),
    FeatureComparisonRow(
      featureEn: 'Loan/EMI, Discount & Split Bill',
      featureHi: 'लोन/EMI, डिस्काउंट और स्प्लिट बिल',
      starter: '—',
      pro: 'Included',
      parivaar: 'Included',
      founder: 'Included',
    ),
    FeatureComparisonRow(
      featureEn: 'Mandi Bhav & Warranty Tracker',
      featureHi: 'मंडी भाव और वारंटी ट्रैकर',
      starter: '—',
      pro: 'Included',
      parivaar: 'Included',
      founder: 'Included',
    ),
    FeatureComparisonRow(
      featureEn: 'Astrology Kundli & Study Tracker',
      featureHi: 'ज्योतिष कुंडली और स्टडी ट्रैकर',
      starter: '—',
      pro: 'Included',
      parivaar: 'Included',
      founder: 'Included',
    ),
    FeatureComparisonRow(
      featureEn: 'AI Copilot Daily Quota',
      featureHi: 'AI कोपायलट दैनिक सीमा',
      starter: '5 / day',
      pro: '50 / day',
      parivaar: '120 / day',
      founder: '500 / day',
    ),
    FeatureComparisonRow(
      featureEn: 'Sutradhaar ID Family Seats',
      featureHi: 'सूत्रधार ID परिवार सीटें',
      starter: '1 Seat',
      pro: '1 Seat',
      parivaar: '5 Seats',
      founder: '5 Seats',
    ),
    FeatureComparisonRow(
      featureEn: 'GST Tax Invoice Breakdown',
      featureHi: 'GST टैक्स चालान',
      starter: '—',
      pro: 'Included',
      parivaar: 'Included',
      founder: 'Included',
    ),
    FeatureComparisonRow(
      featureEn: 'Priority Support & Beta Builds',
      featureHi: 'प्राथमिकता सहायता और बीटा',
      starter: 'Standard',
      pro: 'Priority',
      parivaar: 'Priority',
      founder: 'VIP Direct',
    ),
  ];
}
