enum AppLang { en, hi }

class SStrings {
  const SStrings(this.lang);
  final AppLang lang;

  bool get isHi => lang == AppLang.hi;

  String get appTitle => 'सूत्रधार';
  String get appSubtitle => isHi ? 'सदस्यता एवं विशेषाधिकार' : 'Sutradhaar Membership';
  String get resetBtn => isHi ? 'रीसेट' : 'Reset';
  String get heroBadge => isHi ? 'हर भारतीय की आवाज़ • VOICE OF INDIA' : 'VOICE OF INDIA • हर भारतीय की आवाज़';
  String get heroHeadline => isHi
      ? 'अपनी कहानी, संस्कृति और ज्ञान को नई उड़ान दें'
      : 'Unlock Unlimited Storytelling, Culture & AI Wisdom';
  String get heroSub => isHi
      ? 'बिना विज्ञापन, ऑफ़लाइन ऑडियो, और परिवार के साथ साझा अनुभव।'
      : 'Ad-free originals, lossless offline audio, and shared family access across devices.';

  // Active Membership Dashboard
  String get myMembership => isHi ? 'मेरी सदस्यता (Active)' : 'My Membership';
  String get statusActive => isHi ? 'सक्रिय' : 'Active';
  String get statusPaused => isHi ? 'रोकी गई' : 'Paused';
  String get statusTrial => isHi ? '7-दिन निःशुल्क ट्रायल' : '7-Day Free Trial';
  String get validUntil => isHi ? 'वैधता / नवीनीकरण' : 'Valid / Next Billing';
  String get paymentMandate => isHi ? 'भुगतान माध्यम' : 'Payment / Source';
  String get actionFamily => isHi ? 'परिवार सीटें (5)' : 'Parivaar Seats';
  String get actionInvoices => isHi ? 'GST चालान' : 'GST Invoices';
  String get actionReferral => isHi ? 'रेफ़र और कमाएं' : 'Share & Earn';
  String get actionManage => isHi ? 'प्लान प्रबंधन' : 'Manage Plan';

  // Unique Code & QR
  String get codeCardTitle => isHi ? 'यूनिक एक्टिवेशन कोड या वाउचर' : 'Have a Unique Activation Code?';
  String get codeCardSub => isHi
      ? 'पार्टनर वाउचर, इवेंट पास या गिफ़्ट कोड दर्ज करें या QR स्कैन करें'
      : 'Enter a partner voucher, founder pass, or scan a physical QR card';
  String get codePlaceholder => 'SUTRA-XXXX-XXXX';
  String get redeemBtn => isHi ? 'कोड लागू करें' : 'Redeem';
  String get scanQrBtn => isHi ? 'QR स्कैन' : 'Scan QR';
  String get pasteBtn => isHi ? 'पेस्ट' : 'Paste';

  // Billing & Trial
  String get billingMonthly => isHi ? 'मासिक' : 'Monthly';
  String get billingAnnual => isHi ? 'वार्षिक (40% बचत)' : 'Annual • Save 40%';
  String get billingLifetime => isHi ? 'आजीवन पास' : 'Lifetime Pass';
  String get freeTrialTitle => isHi ? '7-दिन का निःशुल्क ट्रायल शुरू करें' : 'Start 7-day free trial';
  String get freeTrialSubZero => isHi ? 'आज ₹0 देय • कभी भी रद्द करें' : '₹0 due today • Cancel anytime via UPI';

  // Matrix & Checkout
  String get compareAllTitle => isHi ? 'सभी 15 सुविधाओं की तुलना करें' : 'Compare all 15 features';
  String get proceedCheckout => isHi ? 'सदस्यता सक्रिय करें' : 'Continue to Activation';
  String get currentPlanLabel => isHi ? 'वर्तमान सक्रिय प्लान' : 'Current Active Plan';
}
