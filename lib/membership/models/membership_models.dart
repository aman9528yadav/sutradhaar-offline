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
    required this.isPopular,
    required this.highlightsEn,
    required this.highlightsHi,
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
  final bool isPopular;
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

  factory FamilyMemberSeat.fromJson(Map<String, dynamic> json) => FamilyMemberSeat(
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
  });

  final String featureEn;
  final String featureHi;
  final String starter;
  final String pro;
  final String parivaar;
}

class SutradhaarCatalog {
  static const List<PlanTier> plans = [
    PlanTier(
      id: PlanTierId.starter,
      hindiName: 'आरंभ',
      englishName: 'Starter',
      taglineEn: 'Explore daily cultural digests & community previews',
      taglineHi: 'दैनिक सांस्कृतिक झलक और चुनिंदा ऑडियो कहानियां',
      monthlyPrice: 0,
      annualPrice: 0,
      lifetimePrice: 0,
      maxSeats: 1,
      isPopular: false,
      highlightsEn: [
        '3 curated Sutradhaar stories per week',
        'Standard 128kbps streaming audio',
        '5 Sutradhaar AI companion queries/day',
      ],
      highlightsHi: [
        'प्रति सप्ताह 3 चुनिंदा सूत्रधार कहानियां',
        'मानक 128kbps स्ट्रीमिंग ऑडियो',
        'प्रतिदिन 5 सूत्रधार AI प्रश्न',
      ],
    ),
    PlanTier(
      id: PlanTierId.pro,
      hindiName: 'प्रवीण',
      englishName: 'Sutradhaar Pro',
      taglineEn: 'Complete ad-free archive, lossless audio & AI Sutradhaar',
      taglineHi: 'संपूर्ण विज्ञापन-मुक्त संग्रह, लॉसलेस ऑडियो और असीमित AI',
      monthlyPrice: 299,
      annualPrice: 2149,
      lifetimePrice: 4999,
      maxSeats: 1,
      isPopular: true,
      highlightsEn: [
        'Unlimited ad-free Originals, Epics & Podcasts',
        'Lossless 24-bit Dolby spatial audio & offline downloads',
        'Unlimited Sutradhaar AI context & bilingual transcripts',
        'Early access to live Baithaks & creator Q&As',
      ],
      highlightsHi: [
        'असीमित विज्ञापन-मुक्त ओरिजिनल्स, महाकाव्य और पॉडकास्ट',
        'लॉसलेस 24-बिट ऑडियो और ऑफ़लाइन डाउनलोड',
        'असीमित सूत्रधार AI और द्विभाषी ट्रांसक्रिप्ट',
        'लाइव बैठकों और रचनाकार संवाद में प्राथमिकता',
      ],
    ),
    PlanTier(
      id: PlanTierId.parivaar,
      hindiName: 'परिवार',
      englishName: 'Sutradhaar Parivaar',
      taglineEn: '5 private profiles for elders, parents & kids under one roof',
      taglineHi: 'एक ही सदस्यता में परिवार के 5 सदस्यों के लिए अलग प्रोफ़ाइल',
      monthlyPrice: 449,
      annualPrice: 3299,
      lifetimePrice: 7499,
      maxSeats: 5,
      isPopular: false,
      highlightsEn: [
        '5 independent member logins with personal watchlists',
        'Dedicated Bala-Katha Kids Mode & Elders large-font UI',
        'All Sutradhaar Pro benefits + shared family library',
        'Priority concierge support & festive gift passes',
      ],
      highlightsHi: [
        '5 अलग-अलग सदस्य लॉगिन और व्यक्तिगत वॉचलिस्ट',
        'समर्पित बाल-कथा मोड और वरिष्ठ नागरिक सरल मोड',
        'प्रवीण (Pro) की सभी सुविधाएं + साझा परिवार लाइब्रेरी',
        'प्राथमिकता सहायता और उत्सव गिफ़्ट पास',
      ],
    ),
  ];

  static const List<FeatureComparisonRow> comparisonRows = [
    FeatureComparisonRow(featureEn: 'Ad-Free Listening & Reading', featureHi: 'विज्ञापन-मुक्त अनुभव', starter: 'No', pro: 'Yes', parivaar: 'Yes'),
    FeatureComparisonRow(featureEn: 'Full Archive (2,500+ Titles)', featureHi: 'संपूर्ण संग्रह (2,500+ रचनाएं)', starter: 'Limited', pro: 'Unlimited', parivaar: 'Unlimited'),
    FeatureComparisonRow(featureEn: 'Audio Bitrate Quality', featureHi: 'ऑडियो गुणवत्ता', starter: '128 kbps', pro: '24-bit Lossless', parivaar: '24-bit Lossless'),
    FeatureComparisonRow(featureEn: 'Offline Downloads', featureHi: 'ऑफ़लाइन डाउनलोड', starter: '—', pro: 'Unlimited', parivaar: 'Unlimited'),
    FeatureComparisonRow(featureEn: 'Sutradhaar AI Companion', featureHi: 'सूत्रधार AI सहायक', starter: '5 / day', pro: 'Unlimited', parivaar: 'Unlimited'),
    FeatureComparisonRow(featureEn: 'Member Profiles / Seats', featureHi: 'सदस्य प्रोफ़ाइल / सीटें', starter: '1 Seat', pro: '1 Seat', parivaar: '5 Seats'),
    FeatureComparisonRow(featureEn: 'Bala-Katha Kids Safe Mode', featureHi: 'बाल-कथा सुरक्षित मोड', starter: '—', pro: 'Yes', parivaar: 'Dedicated'),
    FeatureComparisonRow(featureEn: 'Senior Large-Text Mode', featureHi: 'वरिष्ठ नागरिक बड़ा फ़ॉन्ट मोड', starter: '—', pro: 'Yes', parivaar: 'Yes'),
    FeatureComparisonRow(featureEn: 'Bilingual Synced Transcripts', featureHi: 'द्विभाषी सिंक ट्रांसक्रिप्ट', starter: 'Preview', pro: 'Full', parivaar: 'Full'),
    FeatureComparisonRow(featureEn: 'Live Baithak Event Passes', featureHi: 'लाइव बैठक इवेंट पास', starter: '—', pro: 'Included', parivaar: 'VIP + Guest'),
    FeatureComparisonRow(featureEn: 'Sleep Timer & Ambient Tanpura', featureHi: 'स्लीप टाइमर और तानपुरा', starter: 'Basic', pro: 'Full', parivaar: 'Full'),
    FeatureComparisonRow(featureEn: 'Cross-Device Sync', featureHi: 'मल्टी-डिवाइस सिंक', starter: '1 Device', pro: '3 Devices', parivaar: '10 Devices'),
    FeatureComparisonRow(featureEn: 'GST Tax Invoice Download', featureHi: 'GST टैक्स चालान', starter: '—', pro: 'Instant PDF', parivaar: 'Instant PDF'),
    FeatureComparisonRow(featureEn: 'Monthly Guest Gift Passes', featureHi: 'मासिक अतिथि गिफ़्ट पास', starter: '—', pro: '1 / mo', parivaar: '3 / mo'),
    FeatureComparisonRow(featureEn: 'Founder Badge & Merch Access', featureHi: 'संस्थापक बैज और मर्चेंडाइज़', starter: '—', pro: 'Eligible', parivaar: 'Priority'),
  ];
}
