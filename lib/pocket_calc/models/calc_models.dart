import 'package:flutter/foundation.dart';

enum CalcTab {
  discount,
  emi,
  splitBill,
}

enum AppCurrencyCode {
  inr,
  usd,
  eur,
}

class CurrencyConfig {
  final AppCurrencyCode code;
  final String label;
  final String symbol;
  final bool useIndianGrouping;

  const CurrencyConfig({
    required this.code,
    required this.label,
    required this.symbol,
    required this.useIndianGrouping,
  });

  static const Map<AppCurrencyCode, CurrencyConfig> all = {
    AppCurrencyCode.inr: CurrencyConfig(
      code: AppCurrencyCode.inr,
      label: 'INR',
      symbol: '₹',
      useIndianGrouping: true,
    ),
    AppCurrencyCode.usd: CurrencyConfig(
      code: AppCurrencyCode.usd,
      label: 'USD',
      symbol: '\$',
      useIndianGrouping: false,
    ),
    AppCurrencyCode.eur: CurrencyConfig(
      code: AppCurrencyCode.eur,
      label: 'EUR',
      symbol: '€',
      useIndianGrouping: false,
    ),
  };
}

enum TenureUnit {
  years,
  months,
}

@immutable
class DiscountResult {
  final bool isSamplePreview;
  final double originalPrice;
  final double discountPercent;
  final double extraDiscountPercent;
  final double taxPercent;
  final double firstDiscountAmount;
  final double extraDiscountAmount;
  final double totalDiscountAmount;
  final double effectiveDiscountPercent;
  final double discountedSubtotal;
  final double taxAmount;
  final double finalPrice;

  const DiscountResult({
    required this.isSamplePreview,
    required this.originalPrice,
    required this.discountPercent,
    required this.extraDiscountPercent,
    required this.taxPercent,
    required this.firstDiscountAmount,
    required this.extraDiscountAmount,
    required this.totalDiscountAmount,
    required this.effectiveDiscountPercent,
    required this.discountedSubtotal,
    required this.taxAmount,
    required this.finalPrice,
  });
}

@immutable
class AmortizationYearRow {
  final int year;
  final double principalPaid;
  final double interestPaid;
  final double endingBalance;

  const AmortizationYearRow({
    required this.year,
    required this.principalPaid,
    required this.interestPaid,
    required this.endingBalance,
  });
}

@immutable
class EmiResult {
  final bool isSamplePreview;
  final double principal;
  final double annualRate;
  final int totalMonths;
  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;
  final double principalRatio;
  final double interestRatio;
  final List<AmortizationYearRow> yearlySchedule;

  const EmiResult({
    required this.isSamplePreview,
    required this.principal,
    required this.annualRate,
    required this.totalMonths,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
    required this.principalRatio,
    required this.interestRatio,
    required this.yearlySchedule,
  });
}

@immutable
class SplitParticipant {
  final String id;
  final String name;
  final bool isSettled;

  const SplitParticipant({
    required this.id,
    required this.name,
    this.isSettled = false,
  });

  SplitParticipant copyWith({
    String? id,
    String? name,
    bool? isSettled,
  }) {
    return SplitParticipant(
      id: id ?? this.id,
      name: name ?? this.name,
      isSettled: isSettled ?? this.isSettled,
    );
  }
}

@immutable
class SplitBillResult {
  final bool isSamplePreview;
  final double billAmount;
  final double tipPercent;
  final double taxPercent;
  final int peopleCount;
  final double tipAmount;
  final double taxAmount;
  final double grandTotal;
  final double perPersonTotal;
  final double perPersonBase;
  final double perPersonTip;
  final double perPersonTax;

  const SplitBillResult({
    required this.isSamplePreview,
    required this.billAmount,
    required this.tipPercent,
    required this.taxPercent,
    required this.peopleCount,
    required this.tipAmount,
    required this.taxAmount,
    required this.grandTotal,
    required this.perPersonTotal,
    required this.perPersonBase,
    required this.perPersonTip,
    required this.perPersonTax,
  });
}
