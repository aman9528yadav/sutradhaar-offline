import 'package:flutter/material.dart';

const List<int> kStandardNoteDenominations = [2000, 500, 200, 100, 50, 20, 10];
const List<int> kStandardCoinDenominations = [20, 10, 5, 2, 1];

class DenomColorToken {
  final Color bg;
  final Color text;
  final Color border;

  const DenomColorToken({
    required this.bg,
    required this.text,
    required this.border,
  });
}

const Map<int, DenomColorToken> kDenomColorTokens = {
  2000: DenomColorToken(bg: Color(0xFFFCE7F3), text: Color(0xFFC026D3), border: Color(0xFFF5D0FE)),
  500: DenomColorToken(bg: Color(0xFFECFCCB), text: Color(0xFF4D7C0F), border: Color(0xFFD9F99D)),
  200: DenomColorToken(bg: Color(0xFFFFEDD5), text: Color(0xFFEA580C), border: Color(0xFFFED7AA)),
  100: DenomColorToken(bg: Color(0xFFF3E8FF), text: Color(0xFF9333EA), border: Color(0xFFE9D5FF)),
  50: DenomColorToken(bg: Color(0xFFE0F2FE), text: Color(0xFF0284C7), border: Color(0xFFBAE6FD)),
  20: DenomColorToken(bg: Color(0xFFFEF9C3), text: Color(0xFFCA8A04), border: Color(0xFFFEF08A)),
  10: DenomColorToken(bg: Color(0xFFFEF3C7), text: Color(0xFFD97706), border: Color(0xFFFDE68A)),
  5: DenomColorToken(bg: Color(0xFFF1F5F9), text: Color(0xFF475569), border: Color(0xFFE2E8F0)),
  2: DenomColorToken(bg: Color(0xFFF1F5F9), text: Color(0xFF475569), border: Color(0xFFE2E8F0)),
  1: DenomColorToken(bg: Color(0xFFF1F5F9), text: Color(0xFF475569), border: Color(0xFFE2E8F0)),
};

class CustomDenomItem {
  final String id;
  final int value;
  final int count;
  final bool isCoin;

  const CustomDenomItem({
    required this.id,
    required this.value,
    required this.count,
    this.isCoin = false,
  });

  CustomDenomItem copyWith({
    String? id,
    int? value,
    int? count,
    bool? isCoin,
  }) {
    return CustomDenomItem(
      id: id ?? this.id,
      value: value ?? this.value,
      count: count ?? this.count,
      isCoin: isCoin ?? this.isCoin,
    );
  }

  int get subtotal => value * count;

  Map<String, dynamic> toJson() => {
        'id': id,
        'value': value,
        'count': count,
        'isCoin': isCoin,
      };

  factory CustomDenomItem.fromJson(Map<String, dynamic> json) => CustomDenomItem(
        id: json['id'] as String? ?? '',
        value: (json['value'] as num?)?.toInt() ?? 0,
        count: (json['count'] as num?)?.toInt() ?? 0,
        isCoin: json['isCoin'] == true,
      );
}

class MoneyCounterModel {
  final Map<int, int> noteCounts; // Note Denom -> Count
  final Map<int, int> coinCounts; // Coin Denom -> Count
  final List<CustomDenomItem> customNotes;
  final List<CustomDenomItem> customCoins;
  final int looseCoins;
  final int targetAmount;
  final String note;

  const MoneyCounterModel({
    required this.noteCounts,
    required this.coinCounts,
    this.customNotes = const [],
    this.customCoins = const [],
    this.looseCoins = 0,
    this.targetAmount = 0,
    this.note = '',
  });

  int get totalNotesCount {
    int sum = 0;
    noteCounts.forEach((_, c) => sum += c);
    for (final cn in customNotes) {
      sum += cn.count;
    }
    return sum;
  }

  int get totalCoinsCount {
    int sum = 0;
    coinCounts.forEach((_, c) => sum += c);
    for (final cc in customCoins) {
      sum += cc.count;
    }
    return sum;
  }

  int get totalPieces => totalNotesCount + totalCoinsCount;

  int get totalNotesAmount {
    int sum = 0;
    noteCounts.forEach((denom, c) => sum += (denom * c));
    for (final cn in customNotes) {
      sum += cn.subtotal;
    }
    return sum;
  }

  int get totalCoinsAmount {
    int sum = looseCoins;
    coinCounts.forEach((denom, c) => sum += (denom * c));
    for (final cc in customCoins) {
      sum += cc.subtotal;
    }
    return sum;
  }

  int get totalAmount => totalNotesAmount + totalCoinsAmount;

  int get difference => totalAmount - targetAmount;

  bool get isExactMatch => targetAmount > 0 && totalAmount == targetAmount;

  String get targetStatusText {
    if (targetAmount <= 0) return '';
    final diff = difference;
    if (diff == 0) return '✓ EXACT MATCH (सटीक मिलान)';
    if (diff > 0) return '▲ ₹$diff MORE THAN TARGET (₹$diff ज्यादा हैं)';
    return '▼ ₹${diff.abs()} LESS THAN TARGET (₹${diff.abs()} कम हैं)';
  }

  double get notesRatio {
    final total = totalAmount;
    if (total <= 0) return 1.0;
    return (totalNotesAmount / total).clamp(0.0, 1.0);
  }

  String get amountInWordsEnglish {
    final amt = totalAmount;
    if (amt <= 0) return 'Zero Rupees Only';
    return '${_convertNumberToWordsEnglish(amt)} Rupees Only';
  }

  String get amountInWordsHindi {
    final amt = totalAmount;
    if (amt <= 0) return 'शून्य रुपये मात्र';
    return '${_convertNumberToWordsHindi(amt)} रुपये मात्र';
  }

  String generateBankDepositSlip() {
    final StringBuffer sb = StringBuffer();
    sb.writeln('=== SUTRADHAAR CASH DEPOSIT SLIP ===');
    sb.writeln('Date: ${DateTime.now().toString().split('.')[0]}');
    if (note.isNotEmpty) sb.writeln('Remarks: $note');
    if (targetAmount > 0) {
      sb.writeln('Target Amount: ₹$targetAmount');
      sb.writeln('Reconciliation: $targetStatusText');
    }
    sb.writeln('------------------------------------');
    sb.writeln('--- CURRENCY NOTES SECTION ---');
    sb.writeln('Denom   x   Count   =   Subtotal');
    sb.writeln('------------------------------------');
    for (final d in kStandardNoteDenominations) {
      final c = noteCounts[d] ?? 0;
      if (c > 0) {
        sb.writeln('₹${d.toString().padLeft(4)}   x   ${c.toString().padLeft(4)}    =   ₹${(c * d).toString().padLeft(7)}');
      }
    }
    for (final cn in customNotes) {
      if (cn.count > 0) {
        sb.writeln('₹${cn.value.toString().padLeft(4)}*  x   ${cn.count.toString().padLeft(4)}    =   ₹${cn.subtotal.toString().padLeft(7)}');
      }
    }
    sb.writeln('------------------------------------');
    sb.writeln('--- COINS & LOOSE CASH SECTION ---');
    sb.writeln('------------------------------------');
    for (final d in kStandardCoinDenominations) {
      final c = coinCounts[d] ?? 0;
      if (c > 0) {
        sb.writeln('₹${d.toString().padLeft(4)}   x   ${c.toString().padLeft(4)}    =   ₹${(c * d).toString().padLeft(7)}');
      }
    }
    for (final cc in customCoins) {
      if (cc.count > 0) {
        sb.writeln('₹${cc.value.toString().padLeft(4)}*  x   ${cc.count.toString().padLeft(4)}    =   ₹${cc.subtotal.toString().padLeft(7)}');
      }
    }
    if (looseCoins > 0) {
      sb.writeln('Loose Extra Coins       =   ₹${looseCoins.toString().padLeft(7)}');
    }
    sb.writeln('====================================');
    sb.writeln('TOTAL NOTES : $totalNotesCount');
    sb.writeln('TOTAL COINS : $totalCoinsCount');
    sb.writeln('TOTAL PIECES: $totalPieces');
    sb.writeln('NOTES VALUE : ₹$totalNotesAmount');
    sb.writeln('COINS VALUE : ₹$totalCoinsAmount');
    sb.writeln('GRAND TOTAL : ₹$totalAmount');
    sb.writeln('WORDS: $amountInWordsEnglish');
    sb.writeln('====================================');
    return sb.toString();
  }

  static String _convertNumberToWordsEnglish(int number) {
    if (number == 0) return 'Zero';
    const units = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    if (number < 20) return units[number];
    if (number < 100) return '${tens[number ~/ 10]}${number % 10 != 0 ? " ${units[number % 10]}" : ""}';
    if (number < 1000) return '${units[number ~/ 100]} Hundred${number % 100 != 0 ? " ${_convertNumberToWordsEnglish(number % 100)}" : ""}';
    if (number < 100000) return '${_convertNumberToWordsEnglish(number ~/ 1000)} Thousand${number % 1000 != 0 ? " ${_convertNumberToWordsEnglish(number % 1000)}" : ""}';
    if (number < 10000000) return '${_convertNumberToWordsEnglish(number ~/ 100000)} Lakh${number % 100000 != 0 ? " ${_convertNumberToWordsEnglish(number % 100000)}" : ""}';
    return '${_convertNumberToWordsEnglish(number ~/ 10000000)} Crore${number % 10000000 != 0 ? " ${_convertNumberToWordsEnglish(number % 10000000)}" : ""}';
  }

  static String _convertNumberToWordsHindi(int number) {
    if (number == 0) return 'शून्य';
    if (number < 1000) return '$number';
    if (number < 100000) return '${number ~/ 1000} हजार ${number % 1000 > 0 ? (number % 1000) : ""}';
    if (number < 10000000) return '${number ~/ 100000} लाख ${number % 100000 > 0 ? (number % 100000) : ""}';
    return '${number ~/ 10000000} करोड़ ${number % 10000000 > 0 ? (number % 10000000) : ""}';
  }
}
