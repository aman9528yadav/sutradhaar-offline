import 'dart:convert';

enum CalcMode {
  standard,
  scientific,
  programmer,
}

enum AngleUnit {
  deg,
  rad,
}

enum ProgBase {
  hex,
  dec,
  oct,
  bin,
}

enum KeyShape {
  squircle,
  pill,
  sharp,
}

enum KeyDensity {
  compact,
  spacious,
}

enum NumberGrouping {
  indian,
  international,
}

enum GstMode {
  add,
  remove,
}

enum TransactionType {
  expense,
  income,
}

const List<String> kDefaultCategories = [
  'Groceries',
  'Travel',
  'Food',
  'Bills',
  'Shopping',
  'Study',
  'Income',
  'General',
];

const List<String> kDefaultAccounts = [
  'Cash',
  'UPI',
  'Bank',
];

const List<String> kRepeatOptions = [
  'None',
  'Daily',
  'Weekly',
  'Monthly',
];

const List<int> kGstRates = [5, 12, 18, 28];
const List<int> kSplitWays = [2, 3, 4, 5];
const List<String> kDecimalOptions = ['auto', '2', '4', '6'];

class HistoryItem {
  final String id;
  final String expression;
  final String result;
  final String tag;
  final bool pinned;
  final String timestamp;

  const HistoryItem({
    required this.id,
    required this.expression,
    required this.result,
    this.tag = '',
    this.pinned = false,
    required this.timestamp,
  });

  HistoryItem copyWith({
    String? id,
    String? expression,
    String? result,
    String? tag,
    bool? pinned,
    String? timestamp,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      tag: tag ?? this.tag,
      pinned: pinned ?? this.pinned,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'tag': tag,
      'pinned': pinned,
      'timestamp': timestamp,
    };
  }

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id']?.toString() ?? '',
      expression: json['expression']?.toString() ?? '',
      result: json['result']?.toString() ?? '',
      tag: json['tag']?.toString() ?? '',
      pinned: json['pinned'] == true,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }

  static String encodeList(List<HistoryItem> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  static List<HistoryItem> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(HistoryItem.fromJson)
            .where((item) => item.id.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}

class BudgetTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final String category;
  final String account;
  final String date;
  final String repeat;
  final String tag;
  final double balanceAfter;

  const BudgetTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.category,
    required this.account,
    required this.date,
    this.repeat = 'None',
    this.tag = '',
    this.balanceAfter = 0.0,
  });

  BudgetTransaction copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? description,
    String? category,
    String? account,
    String? date,
    String? repeat,
    String? tag,
    double? balanceAfter,
  }) {
    return BudgetTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      account: account ?? this.account,
      date: date ?? this.date,
      repeat: repeat ?? this.repeat,
      tag: tag ?? this.tag,
      balanceAfter: balanceAfter ?? this.balanceAfter,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'description': description,
      'category': category,
      'account': account,
      'date': date,
      'repeat': repeat,
      'tag': tag,
      'balanceAfter': balanceAfter,
    };
  }

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type']?.toString();
    final txType = TransactionType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => TransactionType.expense,
    );
    final rawAmt = json['amount'];
    final parsedAmt = rawAmt is num
        ? rawAmt.toDouble()
        : double.tryParse(rawAmt?.toString() ?? '0') ?? 0.0;
    final rawBal = json['balanceAfter'];
    final parsedBal = rawBal is num
        ? rawBal.toDouble()
        : double.tryParse(rawBal?.toString() ?? '0') ?? 0.0;

    return BudgetTransaction(
      id: json['id']?.toString() ?? '',
      type: txType,
      amount: parsedAmt.isFinite ? parsedAmt : 0.0,
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      account: json['account']?.toString() ?? 'UPI',
      date: json['date']?.toString() ??
          '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
      repeat: json['repeat']?.toString() ?? 'None',
      tag: json['tag']?.toString() ?? '',
      balanceAfter: parsedBal.isFinite ? parsedBal : 0.0,
    );
  }

  static String encodeList(List<BudgetTransaction> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  static List<BudgetTransaction> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(BudgetTransaction.fromJson)
            .where((item) => item.id.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}

class UndoActionPayload {
  final HistoryItem historyItem;
  const UndoActionPayload.history(this.historyItem);
}

class NumberBounds {
  final int start;
  final int end;
  final String token;
  const NumberBounds({required this.start, required this.end, required this.token});
}
