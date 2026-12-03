import 'dart:math' as math;
import '../models/calc_models.dart';

class CalcEngine {
  const CalcEngine._();

  static const double sampleDiscountPrice = 2499.0;
  static const double sampleDiscountPercent = 20.0;
  static const double sampleExtraDiscountPercent = 5.0;
  static const double sampleDiscountTaxPercent = 0.0;

  static const double sampleLoanPrincipal = 500000.0;
  static const double sampleLoanRate = 8.5;
  static const int sampleLoanTenureYears = 5;
  static const int sampleLoanTenureMonths = 60;

  static const double sampleSplitBill = 1800.0;
  static const double sampleSplitTipPercent = 10.0;
  static const double sampleSplitTaxPercent = 5.0;
  static const int sampleSplitPeople = 4;

  static double parseSafeDouble(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0.0;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) return 0.0;
    return parsed < 0 ? 0.0 : parsed;
  }

  static int parseSafeInt(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0;
    final parsed = int.tryParse(cleaned);
    if (parsed == null) return 0;
    return parsed < 0 ? 0 : parsed;
  }

  static DiscountResult computeDiscount({
    required String priceInput,
    required String discountInput,
    required String extraDiscountInput,
    required String taxInput,
  }) {
    final bool isBlank = priceInput.trim().isEmpty &&
        discountInput.trim().isEmpty &&
        extraDiscountInput.trim().isEmpty &&
        taxInput.trim().isEmpty;

    final double price =
        isBlank ? sampleDiscountPrice : parseSafeDouble(priceInput);
    final double disc1 = (isBlank
            ? sampleDiscountPercent
            : parseSafeDouble(discountInput))
        .clamp(0.0, 100.0);
    final double disc2 = (isBlank
            ? sampleExtraDiscountPercent
            : parseSafeDouble(extraDiscountInput))
        .clamp(0.0, 100.0);
    final double tax = (isBlank
            ? sampleDiscountTaxPercent
            : parseSafeDouble(taxInput))
        .clamp(0.0, 100.0);

    final double firstSavings = price * (disc1 / 100.0);
    final double afterFirst = price - firstSavings;
    final double secondSavings = afterFirst * (disc2 / 100.0);
    final double subtotal = afterFirst - secondSavings;
    final double totalSavings = firstSavings + secondSavings;
    final double effectiveDiscount =
        price > 0 ? (totalSavings / price) * 100.0 : 0.0;
    final double taxAmount = subtotal * (tax / 100.0);
    final double finalPrice = subtotal + taxAmount;

    return DiscountResult(
      isSamplePreview: isBlank,
      originalPrice: price,
      discountPercent: disc1,
      extraDiscountPercent: disc2,
      taxPercent: tax,
      firstDiscountAmount: firstSavings,
      extraDiscountAmount: secondSavings,
      totalDiscountAmount: totalSavings,
      effectiveDiscountPercent: effectiveDiscount,
      discountedSubtotal: subtotal,
      taxAmount: taxAmount,
      finalPrice: finalPrice,
    );
  }

  static EmiResult computeEmi({
    required String principalInput,
    required String rateInput,
    required String tenureInput,
    required TenureUnit unit,
  }) {
    final bool isBlank = principalInput.trim().isEmpty &&
        rateInput.trim().isEmpty &&
        tenureInput.trim().isEmpty;

    final double principal =
        isBlank ? sampleLoanPrincipal : parseSafeDouble(principalInput);
    final double annualRate = (isBlank
            ? sampleLoanRate
            : parseSafeDouble(rateInput))
        .clamp(0.0, 100.0);

    final int rawTenure = isBlank
        ? (unit == TenureUnit.years
            ? sampleLoanTenureYears
            : sampleLoanTenureMonths)
        : parseSafeInt(tenureInput);

    final int totalMonths = (unit == TenureUnit.years ? rawTenure * 12 : rawTenure)
        .clamp(0, 600);

    if (principal <= 0 || totalMonths <= 0) {
      return EmiResult(
        isSamplePreview: isBlank,
        principal: principal,
        annualRate: annualRate,
        totalMonths: totalMonths,
        monthlyEmi: 0,
        totalInterest: 0,
        totalPayment: principal,
        principalRatio: principal > 0 ? 1.0 : 0.0,
        interestRatio: 0.0,
        yearlySchedule: const [],
      );
    }

    final double monthlyRate = annualRate / 12.0 / 100.0;
    final double emi;
    if (monthlyRate <= 0) {
      emi = principal / totalMonths;
    } else {
      final double factor = math.pow(1 + monthlyRate, totalMonths).toDouble();
      emi = (principal * monthlyRate * factor) / (factor - 1);
    }

    final double totalPayment = emi * totalMonths;
    final double totalInterest = math.max(0.0, totalPayment - principal);
    final double principalRatio =
        totalPayment > 0 ? (principal / totalPayment).clamp(0.0, 1.0) : 0.0;
    final double interestRatio =
        totalPayment > 0 ? (totalInterest / totalPayment).clamp(0.0, 1.0) : 0.0;

    final List<AmortizationYearRow> schedule = [];
    double balance = principal;
    double yearPrincipal = 0;
    double yearInterest = 0;

    for (int m = 1; m <= totalMonths; m++) {
      final double interestForMonth = monthlyRate > 0 ? balance * monthlyRate : 0.0;
      double principalForMonth = emi - interestForMonth;
      if (principalForMonth > balance) {
        principalForMonth = balance;
      }
      balance = math.max(0.0, balance - principalForMonth);
      yearPrincipal += principalForMonth;
      yearInterest += interestForMonth;

      if (m % 12 == 0 || m == totalMonths) {
        schedule.add(
          AmortizationYearRow(
            year: ((m - 1) ~/ 12) + 1,
            principalPaid: yearPrincipal,
            interestPaid: yearInterest,
            endingBalance: balance,
          ),
        );
        yearPrincipal = 0;
        yearInterest = 0;
      }
    }

    return EmiResult(
      isSamplePreview: isBlank,
      principal: principal,
      annualRate: annualRate,
      totalMonths: totalMonths,
      monthlyEmi: emi,
      totalInterest: totalInterest,
      totalPayment: totalPayment,
      principalRatio: principalRatio,
      interestRatio: interestRatio,
      yearlySchedule: schedule,
    );
  }

  static SplitBillResult computeSplitBill({
    required String billInput,
    required String tipInput,
    required String taxInput,
    required String peopleInput,
    required int participantListCount,
  }) {
    final bool isBlank = billInput.trim().isEmpty &&
        tipInput.trim().isEmpty &&
        taxInput.trim().isEmpty &&
        peopleInput.trim().isEmpty &&
        participantListCount == 0;

    final double bill = isBlank ? sampleSplitBill : parseSafeDouble(billInput);
    final double tipPercent = (isBlank
            ? sampleSplitTipPercent
            : parseSafeDouble(tipInput))
        .clamp(0.0, 200.0);
    final double taxPercent = (isBlank
            ? sampleSplitTaxPercent
            : parseSafeDouble(taxInput))
        .clamp(0.0, 100.0);

    int people;
    if (isBlank) {
      people = sampleSplitPeople;
    } else if (participantListCount > 0) {
      people = participantListCount;
    } else {
      final parsedPeople = parseSafeInt(peopleInput);
      people = parsedPeople > 0 ? parsedPeople : 1;
    }

    final double tipAmount = bill * (tipPercent / 100.0);
    final double taxAmount = bill * (taxPercent / 100.0);
    final double grandTotal = bill + tipAmount + taxAmount;

    return SplitBillResult(
      isSamplePreview: isBlank,
      billAmount: bill,
      tipPercent: tipPercent,
      taxPercent: taxPercent,
      peopleCount: people,
      tipAmount: tipAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      perPersonTotal: people > 0 ? grandTotal / people : 0.0,
      perPersonBase: people > 0 ? bill / people : 0.0,
      perPersonTip: people > 0 ? tipAmount / people : 0.0,
      perPersonTax: people > 0 ? taxAmount / people : 0.0,
    );
  }

  static String formatMoney(
    double value,
    CurrencyConfig currency, {
    int decimals = 2,
  }) {
    final bool isNegative = value < 0;
    final double absVal = value.abs();
    final String fixed = absVal.toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String intPart = parts[0];
    final String decPart = parts.length > 1 ? parts[1] : '';

    final String grouped = currency.useIndianGrouping
        ? _formatIndianGrouping(intPart)
        : _formatWesternGrouping(intPart);

    final String suffix =
        (decimals > 0 && decPart != '00') ? '.$decPart' : '';
    return '${isNegative ? '-' : ''}${currency.symbol}$grouped$suffix';
  }

  static String formatCompactMoney(double value, CurrencyConfig currency) {
    final double absVal = value.abs();
    final String sign = value < 0 ? '-' : '';
    if (currency.useIndianGrouping) {
      if (absVal >= 10000000) {
        return '$sign${currency.symbol}${(absVal / 10000000).toStringAsFixed(2)} Cr';
      }
      if (absVal >= 100000) {
        return '$sign${currency.symbol}${(absVal / 100000).toStringAsFixed(2)} L';
      }
      if (absVal >= 1000) {
        return '$sign${currency.symbol}${(absVal / 1000).toStringAsFixed(1)} K';
      }
    } else {
      if (absVal >= 1000000) {
        return '$sign${currency.symbol}${(absVal / 1000000).toStringAsFixed(2)} M';
      }
      if (absVal >= 1000) {
        return '$sign${currency.symbol}${(absVal / 1000).toStringAsFixed(1)} K';
      }
    }
    return formatMoney(value, currency, decimals: 0);
  }

  static String _formatWesternGrouping(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _formatIndianGrouping(String digits) {
    if (digits.length <= 3) return digits;
    final String lastThree = digits.substring(digits.length - 3);
    final String rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      final int remaining = rest.length - i;
      if (i > 0 && remaining % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(rest[i]);
    }
    return '${buffer.toString()},$lastThree';
  }
}
