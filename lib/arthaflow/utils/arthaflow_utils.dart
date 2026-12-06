import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/arthaflow_models.dart';

// ============================================================================
// 2. THEME TOKENS (LIGHT & DARK MODE)
// ============================================================================

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  final Color outerBg;
  final Color scaffoldBg;
  final Color cardBg;
  final Color elevatedCardBg;
  final Color inputBg;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final Color onAccent;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color transfer;
  final Color transferSoft;
  final Color warning;
  final Color warningSoft;
  final Color indigo;
  final Color indigoSoft;

  const AppThemeTokens({
    required this.outerBg,
    required this.scaffoldBg,
    required this.cardBg,
    required this.elevatedCardBg,
    required this.inputBg,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.onAccent,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.transfer,
    required this.transferSoft,
    required this.warning,
    required this.warningSoft,
    required this.indigo,
    required this.indigoSoft,
  });

  static const AppThemeTokens light = AppThemeTokens(
    outerBg: Color(0xFFE2E8F0),
    scaffoldBg: Color(0xFFF8FAFC),
    cardBg: Color(0xFFFFFFFF),
    elevatedCardBg: Color(0xFFF1F5F9),
    inputBg: Color(0xFFF8FAFC),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF059669),
    accentDark: Color(0xFF047857),
    accentSoft: Color(0xFFECFDF5),
    onAccent: Color(0xFFFFFFFF),
    income: Color(0xFF059669),
    incomeSoft: Color(0xFFECFDF5),
    expense: Color(0xFFE11D48),
    expenseSoft: Color(0xFFFFF1F2),
    transfer: Color(0xFF2563EB),
    transferSoft: Color(0xFFEFF6FF),
    warning: Color(0xFFD97706),
    warningSoft: Color(0xFFFFFBEB),
    indigo: Color(0xFF4F46E5),
    indigoSoft: Color(0xFFEEF2FF),
  );

  static const AppThemeTokens dark = AppThemeTokens(
    outerBg: Color(0xFF020617),
    scaffoldBg: Color(0xFF020617),
    cardBg: Color(0xFF0F172A),
    elevatedCardBg: Color(0xFF1E293B),
    inputBg: Color(0xFF1E293B),
    border: Color(0xFF1E293B),
    borderStrong: Color(0xFF334155),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF10B981),
    accentDark: Color(0xFF059669),
    accentSoft: Color(0xFF064E3B),
    onAccent: Color(0xFFFFFFFF),
    income: Color(0xFF34D399),
    incomeSoft: Color(0xFF064E3B),
    expense: Color(0xFFFB7185),
    expenseSoft: Color(0xFF4C0519),
    transfer: Color(0xFF60A5FA),
    transferSoft: Color(0xFF172554),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF451A03),
    indigo: Color(0xFF818CF8),
    indigoSoft: Color(0xFF1E1B4B),
  );

  @override
  AppThemeTokens copyWith({
    Color? outerBg,
    Color? scaffoldBg,
    Color? cardBg,
    Color? elevatedCardBg,
    Color? inputBg,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentDark,
    Color? accentSoft,
    Color? onAccent,
    Color? income,
    Color? incomeSoft,
    Color? expense,
    Color? expenseSoft,
    Color? transfer,
    Color? transferSoft,
    Color? warning,
    Color? warningSoft,
    Color? indigo,
    Color? indigoSoft,
  }) {
    return AppThemeTokens(
      outerBg: outerBg ?? this.outerBg,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      elevatedCardBg: elevatedCardBg ?? this.elevatedCardBg,
      inputBg: inputBg ?? this.inputBg,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      income: income ?? this.income,
      incomeSoft: incomeSoft ?? this.incomeSoft,
      expense: expense ?? this.expense,
      expenseSoft: expenseSoft ?? this.expenseSoft,
      transfer: transfer ?? this.transfer,
      transferSoft: transferSoft ?? this.transferSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      indigo: indigo ?? this.indigo,
      indigoSoft: indigoSoft ?? this.indigoSoft,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    return AppThemeTokens(
      outerBg: Color.lerp(outerBg, other.outerBg, t)!,
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      elevatedCardBg: Color.lerp(elevatedCardBg, other.elevatedCardBg, t)!,
      inputBg: Color.lerp(inputBg, other.inputBg, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      income: Color.lerp(income, other.income, t)!,
      incomeSoft: Color.lerp(incomeSoft, other.incomeSoft, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseSoft: Color.lerp(expenseSoft, other.expenseSoft, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      transferSoft: Color.lerp(transferSoft, other.transferSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      indigo: Color.lerp(indigo, other.indigo, t)!,
      indigoSoft: Color.lerp(indigoSoft, other.indigoSoft, t)!,
    );
  }
}

extension ThemeTokensX on BuildContext {
  AppThemeTokens get tokens =>
      Theme.of(this).extension<AppThemeTokens>() ?? AppThemeTokens.light;
}

ThemeData buildArthaTheme(bool isDark) {
  final tokens = isDark ? AppThemeTokens.dark : AppThemeTokens.light;
  final base = isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: tokens.scaffoldBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: tokens.accent,
      brightness: isDark ? Brightness.dark : Brightness.light,
      surface: tokens.cardBg,
    ),
    dividerColor: tokens.border,
    extensions: [tokens],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: tokens.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: tokens.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: tokens.accent, width: 1.5),
      ),
    ),
  );
}

// ============================================================================
// 3. SOUND & HAPTIC FEEDBACK SERVICE
// ============================================================================

class FeedbackService {
  const FeedbackService._();

  static void tapLight() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static void selection() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static void success() {
    try {
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static void warningOrDelete() {
    try {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }

  static void error() {
    try {
      HapticFeedback.vibrate();
      SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }
}

// ============================================================================
// 4. FINANCIAL MATH & DATE UTILITIES
// ============================================================================

String getRelativeDateStr(int daysOffset) {
  final d = DateTime.now().add(Duration(days: daysOffset));
  return DateFormat('yyyy-MM-dd').format(d);
}

DateTime parseDateSafe(String dateStr) {
  try {
    return DateTime.parse(dateStr);
  } catch (_) {
    return DateTime.now();
  }
}

String formatMoney(double amount, [String currencyCode = 'INR', bool compact = false]) {
  final curr = kCurrencies[currencyCode] ?? kCurrencies['INR']!;
  final converted = amount / curr.rateToINR;
  final absVal = converted.abs();
  final sign = converted < 0 ? '-' : '';

  if (compact && currencyCode == 'INR') {
    if (absVal >= 10000000) return '$sign₹${(absVal / 10000000).toStringAsFixed(2)}Cr';
    if (absVal >= 100000) return '$sign₹${(absVal / 100000).toStringAsFixed(2)}L';
    if (absVal >= 1000) return '$sign₹${(absVal / 1000).toStringAsFixed(1)}K';
  } else if (compact) {
    if (absVal >= 1000000) return '$sign${curr.symbol}${(absVal / 1000000).toStringAsFixed(2)}M';
    if (absVal >= 1000) return '$sign${curr.symbol}${(absVal / 1000).toStringAsFixed(1)}K';
  }

  final hasFraction = (absVal % 1).abs() > 0.005;
  try {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: curr.locale,
      decimalDigits: hasFraction ? 2 : 0,
    );
    return '$sign${curr.symbol}${formatter.format(absVal)}';
  } catch (_) {
    return '$sign${curr.symbol}${absVal.toStringAsFixed(hasFraction ? 2 : 0)}';
  }
}

String formatDateDisplay(String dateStr, [String format = 'DD MMM YYYY']) {
  if (dateStr.isEmpty) return '';
  try {
    final d = DateTime.parse(dateStr);
    if (format == 'DD/MM/YYYY') return DateFormat('dd/MM/yyyy').format(d);
    if (format == 'YYYY-MM-DD') return DateFormat('yyyy-MM-dd').format(d);
    return DateFormat('dd MMM yyyy').format(d);
  } catch (_) {
    return dateStr;
  }
}

class EmiCalculation {
  final double emi;
  final double totalPayment;
  final double totalInterest;

  const EmiCalculation({
    required this.emi,
    required this.totalPayment,
    required this.totalInterest,
  });
}

EmiCalculation calculateEMI(double principal, double annualRate, int tenureMonths) {
  final p = math.max(0.0, principal);
  final n = math.max(1, tenureMonths);
  final r = math.max(0.0, annualRate) / 12.0 / 100.0;
  if (p <= 0) return const EmiCalculation(emi: 0, totalPayment: 0, totalInterest: 0);
  if (r == 0) {
    return EmiCalculation(emi: p / n, totalPayment: p, totalInterest: 0);
  }
  final factor = math.pow(1 + r, n).toDouble();
  final emi = (p * r * factor) / (factor - 1);
  final totalPayment = emi * n;
  return EmiCalculation(
    emi: emi,
    totalPayment: totalPayment,
    totalInterest: totalPayment - p,
  );
}

class SimplifiedDebt {
  final String from;
  final String to;
  final double amount;

  const SimplifiedDebt({required this.from, required this.to, required this.amount});
}

class SplitBalanceSummary {
  final Map<String, double> balances;
  final List<SimplifiedDebt> simplified;

  const SplitBalanceSummary({required this.balances, required this.simplified});
}

SplitBalanceSummary calculateSplitBalances(SplitGroupModel group) {
  final balances = <String, double>{};
  for (final m in group.members) {
    balances[m] = 0;
  }
  for (final exp in group.expenses) {
    balances[exp.paidBy] = (balances[exp.paidBy] ?? 0) + exp.amount;
    exp.splits.forEach((member, share) {
      balances[member] = (balances[member] ?? 0) - share;
    });
  }
  for (final stl in group.settlements) {
    balances[stl.from] = (balances[stl.from] ?? 0) + stl.amount;
    balances[stl.to] = (balances[stl.to] ?? 0) - stl.amount;
  }

  final debtors = <MapEntry<String, double>>[];
  final creditors = <MapEntry<String, double>>[];
  balances.forEach((person, bal) {
    if (bal < -0.5) debtors.add(MapEntry(person, -bal));
    if (bal > 0.5) creditors.add(MapEntry(person, bal));
  });

  debtors.sort((a, b) => b.value.compareTo(a.value));
  creditors.sort((a, b) => b.value.compareTo(a.value));

  final debtorList = debtors.map((e) => [e.key, e.value]).toList();
  final creditorList = creditors.map((e) => [e.key, e.value]).toList();
  final simplified = <SimplifiedDebt>[];

  int i = 0;
  int j = 0;
  while (i < debtorList.length && j < creditorList.length) {
    final dAmt = debtorList[i][1] as double;
    final cAmt = creditorList[j][1] as double;
    final pay = math.min(dAmt, cAmt);
    if (pay > 0.5) {
      simplified.add(SimplifiedDebt(
        from: debtorList[i][0] as String,
        to: creditorList[j][0] as String,
        amount: pay.roundToDouble(),
      ));
    }
    debtorList[i][1] = dAmt - pay;
    creditorList[j][1] = cAmt - pay;
    if ((debtorList[i][1] as double) < 0.5) i++;
    if ((creditorList[j][1] as double) < 0.5) j++;
  }

  return SplitBalanceSummary(balances: balances, simplified: simplified);
}

class IndianFyRange {
  final String start;
  final String end;
  final String label;
  const IndianFyRange({required this.start, required this.end, required this.label});
}

IndianFyRange getIndianFinancialYearRange() {
  final now = DateTime.now();
  final fyStartYear = now.month >= 4 ? now.year : now.year - 1;
  final nextShort = (fyStartYear + 1).toString().substring(2);
  return IndianFyRange(
    start: '$fyStartYear-04-01',
    end: '${fyStartYear + 1}-03-31',
    label: 'FY $fyStartYear-$nextShort',
  );
}

// ============================================================================
// 5. GLOBAL STATE CONTROLLER & DEMO DATA
// ============================================================================

const List<DashboardWidgetConfig> kDefaultWidgetOrder = [
  DashboardWidgetConfig(id: 'quick_actions', label: 'Quick Actions', visible: true),
  DashboardWidgetConfig(id: 'cashflow_chart', label: 'Income vs Expense Trend', visible: true),
  DashboardWidgetConfig(id: 'budget_overview', label: 'Monthly Budget Progress', visible: true),
  DashboardWidgetConfig(id: 'smart_insights', label: 'Smart Financial Insights', visible: true),
  DashboardWidgetConfig(id: 'category_donut', label: 'Expense Category Breakdown', visible: true),
  DashboardWidgetConfig(id: 'goals_preview', label: 'Savings Goals Progress', visible: true),
  DashboardWidgetConfig(id: 'upcoming_bills', label: 'Upcoming Bills & EMIs', visible: true),
  DashboardWidgetConfig(id: 'recent_txns', label: 'Recent Transactions', visible: true),
];

const List<CategoryModel> kDefaultCategories = [
  CategoryModel(id: 'cat_food', name: 'Food & Dining', type: 'expense', icon: 'Utensils', colorHex: 0xFFF97316, subs: ['Groceries', 'Swiggy/Zomato', 'Restaurants', 'Coffee & Snacks'], bucket: 'needs'),
  CategoryModel(id: 'cat_housing', name: 'Housing & Rent', type: 'expense', icon: 'Home', colorHex: 0xFF6366F1, subs: ['House Rent', 'Maintenance', 'Home Repairs', 'Furnishing'], bucket: 'needs'),
  CategoryModel(id: 'cat_transport', name: 'Transportation', type: 'expense', icon: 'Car', colorHex: 0xFF0EA5E9, subs: ['Fuel / Petrol', 'Metro / Train', 'Uber / Ola', 'Vehicle Service'], bucket: 'needs'),
  CategoryModel(id: 'cat_bills', name: 'Bills & Utilities', type: 'expense', icon: 'Zap', colorHex: 0xFFEAB308, subs: ['Electricity', 'Jio/Airtel Fiber', 'Mobile Recharge', 'Water & Gas'], bucket: 'needs'),
  CategoryModel(id: 'cat_shopping', name: 'Shopping', type: 'expense', icon: 'ShoppingBag', colorHex: 0xFFEC4899, subs: ['Clothing', 'Electronics', 'Amazon/Flipkart', 'Home Decor'], bucket: 'wants'),
  CategoryModel(id: 'cat_health', name: 'Healthcare', type: 'expense', icon: 'HeartPulse', colorHex: 0xFF10B981, subs: ['Medicines', 'Doctor Visit', 'Lab Tests', 'Fitness & Gym'], bucket: 'needs'),
  CategoryModel(id: 'cat_entertainment', name: 'Entertainment', type: 'expense', icon: 'Film', colorHex: 0xFF8B5CF6, subs: ['Movies', 'Events', 'Gaming', 'Outings'], bucket: 'wants'),
  CategoryModel(id: 'cat_subscriptions', name: 'Subscriptions', type: 'expense', icon: 'Tv', colorHex: 0xFF14B8A6, subs: ['Netflix / Prime', 'Spotify / YouTube', 'iCloud / Google One', 'News & Apps'], bucket: 'wants'),
  CategoryModel(id: 'cat_education', name: 'Education', type: 'expense', icon: 'GraduationCap', colorHex: 0xFF3B82F6, subs: ['Courses', 'Books', 'Certifications', 'Tuition'], bucket: 'needs'),
  CategoryModel(id: 'cat_travel', name: 'Travel', type: 'expense', icon: 'Plane', colorHex: 0xFFF43F5E, subs: ['Flights / IRCTC', 'Hotels', 'Holiday Packages', 'Weekend Trips'], bucket: 'wants'),
  CategoryModel(id: 'cat_personal', name: 'Personal & Gifts', type: 'expense', icon: 'User', colorHex: 0xFF64748B, subs: ['Salon & Grooming', 'Gifts', 'Donations', 'Misc'], bucket: 'wants'),
  CategoryModel(id: 'cat_salary', name: 'Salary', type: 'income', icon: 'Briefcase', colorHex: 0xFF10B981, subs: ['Monthly Salary', 'Annual Bonus', 'Reimbursement']),
  CategoryModel(id: 'cat_freelance', name: 'Freelancing', type: 'income', icon: 'Smartphone', colorHex: 0xFF6366F1, subs: ['Consulting', 'Design/Dev Project', 'Retainer']),
  CategoryModel(id: 'cat_business', name: 'Business Income', type: 'income', icon: 'Building2', colorHex: 0xFF0EA5E9, subs: ['Sales Revenue', 'Commission', 'Profit Share']),
  CategoryModel(id: 'cat_investments', name: 'Investments & Interest', type: 'income', icon: 'TrendingUp', colorHex: 0xFF8B5CF6, subs: ['Mutual Fund / Dividend', 'FD / Savings Interest', 'Stock Gains']),
  CategoryModel(id: 'cat_rental', name: 'Rental & Cashback', type: 'income', icon: 'Percent', colorHex: 0xFFF59E0B, subs: ['House Rent Received', 'UPI / Card Cashback', 'Other Income']),
];

ArthaAppData createDemoData() {
  return ArthaAppData(
    isDemo: true,
    settings: const AppSettings(),
    widgetOrder: kDefaultWidgetOrder,
    categories: kDefaultCategories,
    accounts: const [
      AccountModel(id: 'acc_hdfc', name: 'HDFC Salary Account', type: 'Bank Account', institution: 'HDFC Bank ••4821', openingBalance: 145000, balance: 218450, colorHex: 0xFF0284C7),
      AccountModel(id: 'acc_sbi', name: 'SBI Smart Savings', type: 'Savings Account', institution: 'State Bank of India ••9014', openingBalance: 320000, balance: 356000, colorHex: 0xFF2563EB),
      AccountModel(id: 'acc_gpay', name: 'Google Pay UPI Lite', type: 'UPI Account', institution: 'user@okhdfcbank', openingBalance: 4500, balance: 8240, colorHex: 0xFF10B981),
      AccountModel(id: 'acc_icici_cc', name: 'ICICI Amazon Pay Card', type: 'Credit Card', institution: 'ICICI Bank ••7732', openingBalance: 0, balance: -18650, creditLimit: 250000, colorHex: 0xFFF97316),
      AccountModel(id: 'acc_cash', name: 'Physical Cash Wallet', type: 'Cash', institution: 'Personal Wallet', openingBalance: 3500, balance: 4120, colorHex: 0xFF64748B),
    ],
    transactions: [
      TransactionModel(id: 'tx_1', type: 'income', amount: 142000, categoryId: 'cat_salary', subcategory: 'Monthly Salary', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-15), time: '10:05', notes: 'Monthly Tech Corp Payroll Salary', tags: ['salary', 'payroll'], recurring: true),
      TransactionModel(id: 'tx_2', type: 'expense', amount: 28000, categoryId: 'cat_housing', subcategory: 'House Rent', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-12), time: '11:30', notes: '2BHK Koramangala Monthly House Rent', tags: ['rent', 'fixed'], recurring: true),
      TransactionModel(id: 'tx_3', type: 'expense', amount: 4850, categoryId: 'cat_food', subcategory: 'Groceries', accountId: 'acc_gpay', paymentMethod: 'UPI', date: getRelativeDateStr(-9), time: '19:15', notes: 'BigBasket & Zepto Weekly Groceries', tags: ['groceries', 'home'], recurring: false),
      TransactionModel(id: 'tx_4', type: 'expense', amount: 2450, categoryId: 'cat_transport', subcategory: 'Fuel / Petrol', accountId: 'acc_icici_cc', paymentMethod: 'Credit Card', date: getRelativeDateStr(-6), time: '09:40', notes: 'Shell V-Power Full Tank Petrol', tags: ['fuel', 'car'], recurring: false),
      TransactionModel(id: 'tx_5', type: 'expense', amount: 1179, categoryId: 'cat_bills', subcategory: 'Jio/Airtel Fiber', accountId: 'acc_gpay', paymentMethod: 'UPI', date: getRelativeDateStr(-4), time: '14:20', notes: 'JioFiber 300 Mbps Broadband Bill', tags: ['internet', 'bill'], recurring: true),
      TransactionModel(id: 'tx_6', type: 'income', amount: 18500, categoryId: 'cat_freelance', subcategory: 'Consulting', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-4), time: '17:00', notes: 'UI/UX Fintech Design Audit Milestone', tags: ['freelance', 'side-hustle'], recurring: false),
      TransactionModel(id: 'tx_7', type: 'expense', amount: 890, categoryId: 'cat_food', subcategory: 'Swiggy/Zomato', accountId: 'acc_gpay', paymentMethod: 'UPI', date: getRelativeDateStr(-2), time: '21:10', notes: 'Friday Dinner Biryani & Kebabs', tags: ['food-delivery'], recurring: false),
      TransactionModel(id: 'tx_8', type: 'expense', amount: 6490, categoryId: 'cat_shopping', subcategory: 'Clothing', accountId: 'acc_icici_cc', paymentMethod: 'Credit Card', date: getRelativeDateStr(-1), time: '16:45', notes: 'Winter Jacket & Running Shoes', tags: ['shopping', 'apparel'], recurring: false),
      TransactionModel(id: 'tx_9', type: 'transfer', amount: 15000, categoryId: 'cat_investments', subcategory: 'Transfer', accountId: 'acc_hdfc', toAccountId: 'acc_sbi', paymentMethod: 'NetBanking', date: getRelativeDateStr(-1), time: '10:00', notes: 'Monthly Surplus Sweep to SBI Savings', tags: ['transfer', 'savings'], recurring: true),
      TransactionModel(id: 'tx_10', type: 'expense', amount: 340, categoryId: 'cat_transport', subcategory: 'Metro / Train', accountId: 'acc_cash', paymentMethod: 'Cash', date: getRelativeDateStr(0), time: '09:15', notes: 'Namma Metro Smart Card Recharge', tags: ['commute'], recurring: false),
      TransactionModel(id: 'tx_11', type: 'expense', amount: 1450, categoryId: 'cat_health', subcategory: 'Medicines', accountId: 'acc_gpay', paymentMethod: 'UPI', date: getRelativeDateStr(0), time: '13:20', notes: 'Apollo Pharmacy Vitamins & Wellness', tags: ['health'], recurring: false),
      TransactionModel(id: 'tx_p1', type: 'income', amount: 142000, categoryId: 'cat_salary', subcategory: 'Monthly Salary', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-34), time: '10:00', notes: 'October Monthly Salary Credit', tags: ['salary'], recurring: true),
      TransactionModel(id: 'tx_p2', type: 'expense', amount: 64200, categoryId: 'cat_housing', subcategory: 'House Rent', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-42), time: '12:00', notes: 'October Rent & Festive Home Expenses', tags: ['festive'], recurring: false),
      TransactionModel(id: 'tx_p3', type: 'income', amount: 138000, categoryId: 'cat_salary', subcategory: 'Monthly Salary', accountId: 'acc_hdfc', paymentMethod: 'NetBanking', date: getRelativeDateStr(-65), time: '10:00', notes: 'September Monthly Salary Credit', tags: ['salary'], recurring: true),
      TransactionModel(id: 'tx_p4', type: 'expense', amount: 52800, categoryId: 'cat_shopping', subcategory: 'Electronics', accountId: 'acc_icici_cc', paymentMethod: 'Credit Card', date: getRelativeDateStr(-72), time: '15:30', notes: 'September Electronics & Home Expenses', tags: ['monthly'], recurring: false),
    ],
    budgets: const BudgetPlan(
      monthlyTotal: 75000,
      weeklyLimit: 18500,
      dailyLimit: 2500,
      categoryBudgets: {
        'cat_food': 12000,
        'cat_housing': 30000,
        'cat_transport': 6000,
        'cat_bills': 5500,
        'cat_shopping': 8000,
        'cat_health': 4000,
        'cat_entertainment': 3500,
        'cat_subscriptions': 2000,
        'cat_travel': 4000,
      },
    ),
    bills: [
      BillModel(id: 'bill_1', name: 'BESCOM Electricity Bill', categoryId: 'cat_bills', amount: 2340, dueDate: getRelativeDateStr(3), frequency: 'Monthly', status: 'unpaid', accountId: 'acc_gpay', autoPay: false),
      BillModel(id: 'bill_2', name: 'Netflix Ultra HD 4K', categoryId: 'cat_subscriptions', amount: 649, dueDate: getRelativeDateStr(6), frequency: 'Monthly', status: 'unpaid', accountId: 'acc_icici_cc', autoPay: true),
      BillModel(id: 'bill_3', name: 'HDFC Car Loan EMI', categoryId: 'cat_transport', amount: 14850, dueDate: getRelativeDateStr(9), frequency: 'Monthly', status: 'unpaid', accountId: 'acc_hdfc', autoPay: true),
      BillModel(id: 'bill_4', name: 'Airtel Postpaid Family', categoryId: 'cat_bills', amount: 999, dueDate: getRelativeDateStr(-2), frequency: 'Monthly', status: 'overdue', accountId: 'acc_gpay', autoPay: false),
      BillModel(id: 'bill_5', name: 'Spotify Duo India', categoryId: 'cat_subscriptions', amount: 149, dueDate: getRelativeDateStr(-5), frequency: 'Monthly', status: 'paid', accountId: 'acc_gpay', autoPay: true),
    ],
    goals: [
      GoalModel(id: 'goal_1', name: '6-Month Emergency Fund', description: 'Liquid safety net in high-yield SBI savings', targetAmount: 450000, currentAmount: 315000, targetDate: getRelativeDateStr(180), colorHex: 0xFF10B981, icon: 'ShieldCheck'),
      GoalModel(id: 'goal_2', name: 'MacBook Pro M4 Upgrade', description: 'Workstation upgrade for freelance projects', targetAmount: 185000, currentAmount: 112000, targetDate: getRelativeDateStr(95), colorHex: 0xFF6366F1, icon: 'Zap'),
      GoalModel(id: 'goal_3', name: 'Japan Cherry Blossom Trip', description: 'Tokyo & Kyoto 10-day vacation fund', targetAmount: 240000, currentAmount: 84000, targetDate: getRelativeDateStr(260), colorHex: 0xFFF43F5E, icon: 'Plane'),
    ],
    loans: const [
      LoanModel(id: 'loan_1', name: 'Hyundai Creta Car Loan', lender: 'HDFC Bank Auto', principal: 750000, annualRate: 8.85, tenureMonths: 60, paidMonths: 18, emi: 15515, startDate: '2025-06-05'),
      LoanModel(id: 'loan_2', name: 'Consumer Durable No-Cost EMI', lender: 'ICICI Bank', principal: 60000, annualRate: 0, tenureMonths: 12, paidMonths: 8, emi: 5000, startDate: '2026-04-10'),
    ],
    splitGroups: [
      SplitGroupModel(
        id: 'grp_1',
        name: 'Goa Weekend Escape',
        members: const ['You', 'Rohan', 'Priya', 'Kabir'],
        expenses: [
          SplitExpenseItem(id: 'sp_1', title: 'North Goa Villa (3 Nights)', amount: 24000, paidBy: 'You', splitType: 'equal', splits: const {'You': 6000, 'Rohan': 6000, 'Priya': 6000, 'Kabir': 6000}, date: getRelativeDateStr(-10)),
          SplitExpenseItem(id: 'sp_2', title: 'Thalassa Dinner & Drinks', amount: 8400, paidBy: 'Rohan', splitType: 'equal', splits: const {'You': 2100, 'Rohan': 2100, 'Priya': 2100, 'Kabir': 2100}, date: getRelativeDateStr(-9)),
          SplitExpenseItem(id: 'sp_3', title: 'Scooter Rentals & Fuel', amount: 3200, paidBy: 'Priya', splitType: 'equal', splits: const {'You': 800, 'Rohan': 800, 'Priya': 800, 'Kabir': 800}, date: getRelativeDateStr(-8)),
        ],
        settlements: [
          SplitSettlementItem(id: 'stl_1', from: 'Kabir', to: 'You', amount: 6000, date: getRelativeDateStr(-5)),
        ],
      ),
    ],
  );
}

ArthaAppData createEmptyData() {
  return const ArthaAppData(
    isDemo: false,
    settings: AppSettings(budgetRollover: false, dailyLimit: 2000),
    widgetOrder: kDefaultWidgetOrder,
    categories: kDefaultCategories,
    accounts: [
      AccountModel(id: 'acc_default_bank', name: 'Primary Bank Account', type: 'Bank Account', institution: 'Main Savings/Salary', openingBalance: 0, balance: 0, colorHex: 0xFF0284C7),
      AccountModel(id: 'acc_default_cash', name: 'Cash Wallet', type: 'Cash', institution: 'Physical Cash', openingBalance: 0, balance: 0, colorHex: 0xFF10B981),
    ],
    transactions: [],
    budgets: BudgetPlan(monthlyTotal: 50000, weeklyLimit: 12500, dailyLimit: 2000, categoryBudgets: {}),
    bills: [],
    goals: [],
    loans: [],
    splitGroups: [],
  );
}

class CategorySlice {
  final String id;
  final String name;
  final int colorHex;
  final double amount;
  const CategorySlice({required this.id, required this.name, required this.colorHex, required this.amount});
}

class MonthlyBarPoint {
  final String label;
  final double income;
  final double expense;
  const MonthlyBarPoint({required this.label, required this.income, required this.expense});
}

class SmartInsightItem {
  final String level; // 'good' | 'warn'
  final String text;
  const SmartInsightItem({required this.level, required this.text});
}

class DashboardAnalytics {
  final double netBalance;
  final double monthIncome;
  final double monthExpense;
  final int savingsRate;
  final double todayExpense;
  final double weekExpense;
  final Map<String, double> monthExpenseByCategory;
  final List<CategorySlice> categoryBreakdown;
  final List<MonthlyBarPoint> sixMonthSeries;
  final double totalGoalSaved;
  final List<SmartInsightItem> insights;

  const DashboardAnalytics({
    required this.netBalance,
    required this.monthIncome,
    required this.monthExpense,
    required this.savingsRate,
    required this.todayExpense,
    required this.weekExpense,
    required this.monthExpenseByCategory,
    required this.categoryBreakdown,
    required this.sixMonthSeries,
    required this.totalGoalSaved,
    required this.insights,
  });
}

