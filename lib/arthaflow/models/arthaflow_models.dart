import 'dart:convert';
import 'package:flutter/material.dart';

const String kStorageKey = 'arthaflow_fintech_flutter_v1';

class CurrencyInfo {
  final String symbol;
  final String code;
  final String name;
  final String locale;
  final double rateToINR;

  const CurrencyInfo({
    required this.symbol,
    required this.code,
    required this.name,
    required this.locale,
    required this.rateToINR,
  });
}

const Map<String, CurrencyInfo> kCurrencies = {
  'INR': CurrencyInfo(symbol: '₹', code: 'INR', name: 'Indian Rupee', locale: 'en_IN', rateToINR: 1.0),
  'USD': CurrencyInfo(symbol: '\$', code: 'USD', name: 'US Dollar', locale: 'en_US', rateToINR: 84.2),
  'EUR': CurrencyInfo(symbol: '€', code: 'EUR', name: 'Euro', locale: 'de_DE', rateToINR: 91.5),
  'GBP': CurrencyInfo(symbol: '£', code: 'GBP', name: 'British Pound', locale: 'en_GB', rateToINR: 107.1),
  'AED': CurrencyInfo(symbol: 'د.إ', code: 'AED', name: 'UAE Dirham', locale: 'en_AE', rateToINR: 22.9),
  'SGD': CurrencyInfo(symbol: 'S\$', code: 'SGD', name: 'Singapore Dollar', locale: 'en_SG', rateToINR: 62.8),
};

const List<String> kPaymentMethods = [
  'UPI',
  'Debit Card',
  'Credit Card',
  'NetBanking',
  'Cash',
  'Auto-Debit / NACH',
];

class AppSettings {
  final String currency;
  final String dateFormat;
  final String theme; // 'light' | 'dark'
  final bool smartInsights;
  final bool budgetRollover;
  final double dailyLimit;

  const AppSettings({
    this.currency = 'INR',
    this.dateFormat = 'DD MMM YYYY',
    this.theme = 'light',
    this.smartInsights = true,
    this.budgetRollover = true,
    this.dailyLimit = 2500,
  });

  AppSettings copyWith({
    String? currency,
    String? dateFormat,
    String? theme,
    bool? smartInsights,
    bool? budgetRollover,
    double? dailyLimit,
  }) {
    return AppSettings(
      currency: currency ?? this.currency,
      dateFormat: dateFormat ?? this.dateFormat,
      theme: theme ?? this.theme,
      smartInsights: smartInsights ?? this.smartInsights,
      budgetRollover: budgetRollover ?? this.budgetRollover,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'dateFormat': dateFormat,
        'theme': theme,
        'smartInsights': smartInsights,
        'budgetRollover': budgetRollover,
        'dailyLimit': dailyLimit,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        currency: json['currency'] as String? ?? 'INR',
        dateFormat: json['dateFormat'] as String? ?? 'DD MMM YYYY',
        theme: json['theme'] as String? ?? 'light',
        smartInsights: json['smartInsights'] as bool? ?? true,
        budgetRollover: json['budgetRollover'] as bool? ?? true,
        dailyLimit: (json['dailyLimit'] as num?)?.toDouble() ?? 2500,
      );
}

class DashboardWidgetConfig {
  final String id;
  final String label;
  final bool visible;

  const DashboardWidgetConfig({
    required this.id,
    required this.label,
    required this.visible,
  });

  DashboardWidgetConfig copyWith({String? id, String? label, bool? visible}) {
    return DashboardWidgetConfig(
      id: id ?? this.id,
      label: label ?? this.label,
      visible: visible ?? this.visible,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'visible': visible};

  factory DashboardWidgetConfig.fromJson(Map<String, dynamic> json) => DashboardWidgetConfig(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        visible: json['visible'] as bool? ?? true,
      );
}

class CategoryModel {
  final String id;
  final String name;
  final String type; // 'expense' | 'income'
  final String icon;
  final int colorHex;
  final List<String> subs;
  final String? bucket; // 'needs' | 'wants'

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.colorHex,
    required this.subs,
    this.bucket,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    String? type,
    String? icon,
    int? colorHex,
    List<String>? subs,
    String? bucket,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      subs: subs ?? this.subs,
      bucket: bucket ?? this.bucket,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'icon': icon,
        'colorHex': colorHex,
        'subs': subs,
        if (bucket != null) 'bucket': bucket,
      };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Category',
        type: json['type'] as String? ?? 'expense',
        icon: json['icon'] as String? ?? 'Tag',
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF6366F1,
        subs: (json['subs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['General'],
        bucket: json['bucket'] as String?,
      );
}

class AccountModel {
  final String id;
  final String name;
  final String type;
  final String institution;
  final double openingBalance;
  final double balance;
  final double? creditLimit;
  final int colorHex;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.institution,
    required this.openingBalance,
    required this.balance,
    this.creditLimit,
    required this.colorHex,
  });

  AccountModel copyWith({
    String? id,
    String? name,
    String? type,
    String? institution,
    double? openingBalance,
    double? balance,
    double? creditLimit,
    int? colorHex,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      institution: institution ?? this.institution,
      openingBalance: openingBalance ?? this.openingBalance,
      balance: balance ?? this.balance,
      creditLimit: creditLimit ?? this.creditLimit,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'institution': institution,
        'openingBalance': openingBalance,
        'balance': balance,
        if (creditLimit != null) 'creditLimit': creditLimit,
        'colorHex': colorHex,
      };

  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Account',
        type: json['type'] as String? ?? 'Bank Account',
        institution: json['institution'] as String? ?? '',
        openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0,
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
        creditLimit: (json['creditLimit'] as num?)?.toDouble(),
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF0284C7,
      );
}

class TransactionModel {
  final String id;
  final String type; // 'expense' | 'income' | 'transfer'
  final double amount;
  final String categoryId;
  final String subcategory;
  final String accountId;
  final String? toAccountId;
  final String paymentMethod;
  final String date; // YYYY-MM-DD
  final String time; // HH:mm
  final String notes;
  final List<String> tags;
  final bool recurring;
  final String? receiptBase64;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.subcategory,
    required this.accountId,
    this.toAccountId,
    required this.paymentMethod,
    required this.date,
    required this.time,
    required this.notes,
    required this.tags,
    required this.recurring,
    this.receiptBase64,
  });

  TransactionModel copyWith({
    String? id,
    String? type,
    double? amount,
    String? categoryId,
    String? subcategory,
    String? accountId,
    String? toAccountId,
    String? paymentMethod,
    String? date,
    String? time,
    String? notes,
    List<String>? tags,
    bool? recurring,
    String? receiptBase64,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      subcategory: subcategory ?? this.subcategory,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      time: time ?? this.time,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      recurring: recurring ?? this.recurring,
      receiptBase64: receiptBase64 ?? this.receiptBase64,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'categoryId': categoryId,
        'subcategory': subcategory,
        'accountId': accountId,
        if (toAccountId != null) 'toAccountId': toAccountId,
        'paymentMethod': paymentMethod,
        'date': date,
        'time': time,
        'notes': notes,
        'tags': tags,
        'recurring': recurring,
        if (receiptBase64 != null && receiptBase64!.isNotEmpty) 'receiptBase64': receiptBase64,
      };

  factory TransactionModel.fromJson(Map<String, dynamic> json) => TransactionModel(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? 'expense',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        categoryId: json['categoryId'] as String? ?? '',
        subcategory: json['subcategory'] as String? ?? '',
        accountId: json['accountId'] as String? ?? '',
        toAccountId: json['toAccountId'] as String?,
        paymentMethod: json['paymentMethod'] as String? ?? 'UPI',
        date: json['date'] as String? ?? '',
        time: json['time'] as String? ?? '12:00',
        notes: json['notes'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        recurring: json['recurring'] as bool? ?? false,
        receiptBase64: json['receiptBase64'] as String?,
      );
}

class BudgetPlan {
  final double monthlyTotal;
  final double weeklyLimit;
  final double dailyLimit;
  final Map<String, double> categoryBudgets;

  const BudgetPlan({
    required this.monthlyTotal,
    required this.weeklyLimit,
    required this.dailyLimit,
    required this.categoryBudgets,
  });

  BudgetPlan copyWith({
    double? monthlyTotal,
    double? weeklyLimit,
    double? dailyLimit,
    Map<String, double>? categoryBudgets,
  }) {
    return BudgetPlan(
      monthlyTotal: monthlyTotal ?? this.monthlyTotal,
      weeklyLimit: weeklyLimit ?? this.weeklyLimit,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
    );
  }

  Map<String, dynamic> toJson() => {
        'monthlyTotal': monthlyTotal,
        'weeklyLimit': weeklyLimit,
        'dailyLimit': dailyLimit,
        'categoryBudgets': categoryBudgets,
      };

  factory BudgetPlan.fromJson(Map<String, dynamic> json) {
    final rawMap = json['categoryBudgets'] as Map<String, dynamic>? ?? {};
    return BudgetPlan(
      monthlyTotal: (json['monthlyTotal'] as num?)?.toDouble() ?? 50000,
      weeklyLimit: (json['weeklyLimit'] as num?)?.toDouble() ?? 12500,
      dailyLimit: (json['dailyLimit'] as num?)?.toDouble() ?? 2000,
      categoryBudgets: rawMap.map((k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0)),
    );
  }
}

class BillModel {
  final String id;
  final String name;
  final String categoryId;
  final double amount;
  final String dueDate;
  final String frequency;
  final String status; // 'unpaid' | 'overdue' | 'paid'
  final String accountId;
  final bool autoPay;

  const BillModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.amount,
    required this.dueDate,
    required this.frequency,
    required this.status,
    required this.accountId,
    this.autoPay = false,
  });

  BillModel copyWith({
    String? id,
    String? name,
    String? categoryId,
    double? amount,
    String? dueDate,
    String? frequency,
    String? status,
    String? accountId,
    bool? autoPay,
  }) {
    return BillModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      frequency: frequency ?? this.frequency,
      status: status ?? this.status,
      accountId: accountId ?? this.accountId,
      autoPay: autoPay ?? this.autoPay,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'amount': amount,
        'dueDate': dueDate,
        'frequency': frequency,
        'status': status,
        'accountId': accountId,
        'autoPay': autoPay,
      };

  factory BillModel.fromJson(Map<String, dynamic> json) => BillModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? 'cat_bills',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        dueDate: json['dueDate'] as String? ?? '',
        frequency: json['frequency'] as String? ?? 'Monthly',
        status: json['status'] as String? ?? 'unpaid',
        accountId: json['accountId'] as String? ?? '',
        autoPay: json['autoPay'] as bool? ?? false,
      );
}

class GoalModel {
  final String id;
  final String name;
  final String description;
  final double targetAmount;
  final double currentAmount;
  final String targetDate;
  final int colorHex;
  final String icon;

  const GoalModel({
    required this.id,
    required this.name,
    required this.description,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.colorHex,
    this.icon = 'Target',
  });

  GoalModel copyWith({
    String? id,
    String? name,
    String? description,
    double? targetAmount,
    double? currentAmount,
    String? targetDate,
    int? colorHex,
    String? icon,
  }) {
    return GoalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      colorHex: colorHex ?? this.colorHex,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'targetDate': targetDate,
        'colorHex': colorHex,
        'icon': icon,
      };

  factory GoalModel.fromJson(Map<String, dynamic> json) => GoalModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0,
        currentAmount: (json['currentAmount'] as num?)?.toDouble() ?? 0,
        targetDate: json['targetDate'] as String? ?? '',
        colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF10B981,
        icon: json['icon'] as String? ?? 'Target',
      );
}

class LoanModel {
  final String id;
  final String name;
  final String lender;
  final double principal;
  final double annualRate;
  final int tenureMonths;
  final int paidMonths;
  final double emi;
  final String startDate;

  const LoanModel({
    required this.id,
    required this.name,
    required this.lender,
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
    required this.paidMonths,
    required this.emi,
    required this.startDate,
  });

  LoanModel copyWith({
    String? id,
    String? name,
    String? lender,
    double? principal,
    double? annualRate,
    int? tenureMonths,
    int? paidMonths,
    double? emi,
    String? startDate,
  }) {
    return LoanModel(
      id: id ?? this.id,
      name: name ?? this.name,
      lender: lender ?? this.lender,
      principal: principal ?? this.principal,
      annualRate: annualRate ?? this.annualRate,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      paidMonths: paidMonths ?? this.paidMonths,
      emi: emi ?? this.emi,
      startDate: startDate ?? this.startDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'lender': lender,
        'principal': principal,
        'annualRate': annualRate,
        'tenureMonths': tenureMonths,
        'paidMonths': paidMonths,
        'emi': emi,
        'startDate': startDate,
      };

  factory LoanModel.fromJson(Map<String, dynamic> json) => LoanModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        lender: json['lender'] as String? ?? '',
        principal: (json['principal'] as num?)?.toDouble() ?? 0,
        annualRate: (json['annualRate'] as num?)?.toDouble() ?? 0,
        tenureMonths: (json['tenureMonths'] as num?)?.toInt() ?? 12,
        paidMonths: (json['paidMonths'] as num?)?.toInt() ?? 0,
        emi: (json['emi'] as num?)?.toDouble() ?? 0,
        startDate: json['startDate'] as String? ?? '',
      );
}

class SplitExpenseItem {
  final String id;
  final String title;
  final double amount;
  final String paidBy;
  final String splitType; // 'equal' | 'percentage' | 'exact'
  final Map<String, double> splits;
  final String date;

  const SplitExpenseItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.splitType,
    required this.splits,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'paidBy': paidBy,
        'splitType': splitType,
        'splits': splits,
        'date': date,
      };

  factory SplitExpenseItem.fromJson(Map<String, dynamic> json) {
    final raw = json['splits'] as Map<String, dynamic>? ?? {};
    return SplitExpenseItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidBy: json['paidBy'] as String? ?? '',
      splitType: json['splitType'] as String? ?? 'equal',
      splits: raw.map((k, v) => MapEntry(k, (v as num?)?.toDouble() ?? 0)),
      date: json['date'] as String? ?? '',
    );
  }
}

class SplitSettlementItem {
  final String id;
  final String from;
  final String to;
  final double amount;
  final String date;

  const SplitSettlementItem({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'amount': amount,
        'date': date,
      };

  factory SplitSettlementItem.fromJson(Map<String, dynamic> json) => SplitSettlementItem(
        id: json['id'] as String? ?? '',
        from: json['from'] as String? ?? '',
        to: json['to'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        date: json['date'] as String? ?? '',
      );
}

class SplitGroupModel {
  final String id;
  final String name;
  final List<String> members;
  final List<SplitExpenseItem> expenses;
  final List<SplitSettlementItem> settlements;

  const SplitGroupModel({
    required this.id,
    required this.name,
    required this.members,
    required this.expenses,
    required this.settlements,
  });

  SplitGroupModel copyWith({
    String? id,
    String? name,
    List<String>? members,
    List<SplitExpenseItem>? expenses,
    List<SplitSettlementItem>? settlements,
  }) {
    return SplitGroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      members: members ?? this.members,
      expenses: expenses ?? this.expenses,
      settlements: settlements ?? this.settlements,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'members': members,
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'settlements': settlements.map((e) => e.toJson()).toList(),
      };

  factory SplitGroupModel.fromJson(Map<String, dynamic> json) => SplitGroupModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        members: (json['members'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        expenses: (json['expenses'] as List<dynamic>?)
                ?.map((e) => SplitExpenseItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        settlements: (json['settlements'] as List<dynamic>?)
                ?.map((e) => SplitSettlementItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class ToastMessage {
  final String id;
  final String message;
  final String type; // 'success' | 'warning' | 'error'

  const ToastMessage({
    required this.id,
    required this.message,
    this.type = 'success',
  });
}

class ArthaAppData {
  final bool isDemo;
  final AppSettings settings;
  final List<DashboardWidgetConfig> widgetOrder;
  final List<CategoryModel> categories;
  final List<AccountModel> accounts;
  final List<TransactionModel> transactions;
  final BudgetPlan budgets;
  final List<BillModel> bills;
  final List<GoalModel> goals;
  final List<LoanModel> loans;
  final List<SplitGroupModel> splitGroups;

  const ArthaAppData({
    required this.isDemo,
    required this.settings,
    required this.widgetOrder,
    required this.categories,
    required this.accounts,
    required this.transactions,
    required this.budgets,
    required this.bills,
    required this.goals,
    required this.loans,
    required this.splitGroups,
  });

  ArthaAppData copyWith({
    bool? isDemo,
    AppSettings? settings,
    List<DashboardWidgetConfig>? widgetOrder,
    List<CategoryModel>? categories,
    List<AccountModel>? accounts,
    List<TransactionModel>? transactions,
    BudgetPlan? budgets,
    List<BillModel>? bills,
    List<GoalModel>? goals,
    List<LoanModel>? loans,
    List<SplitGroupModel>? splitGroups,
  }) {
    return ArthaAppData(
      isDemo: isDemo ?? this.isDemo,
      settings: settings ?? this.settings,
      widgetOrder: widgetOrder ?? this.widgetOrder,
      categories: categories ?? this.categories,
      accounts: accounts ?? this.accounts,
      transactions: transactions ?? this.transactions,
      budgets: budgets ?? this.budgets,
      bills: bills ?? this.bills,
      goals: goals ?? this.goals,
      loans: loans ?? this.loans,
      splitGroups: splitGroups ?? this.splitGroups,
    );
  }

  String toJsonString() => jsonEncode({
        'isDemo': isDemo,
        'settings': settings.toJson(),
        'widgetOrder': widgetOrder.map((w) => w.toJson()).toList(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'accounts': accounts.map((a) => a.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'budgets': budgets.toJson(),
        'bills': bills.map((b) => b.toJson()).toList(),
        'goals': goals.map((g) => g.toJson()).toList(),
        'loans': loans.map((l) => l.toJson()).toList(),
        'splitGroups': splitGroups.map((s) => s.toJson()).toList(),
      });

  factory ArthaAppData.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return ArthaAppData(
      isDemo: map['isDemo'] as bool? ?? false,
      settings: AppSettings.fromJson(map['settings'] as Map<String, dynamic>? ?? {}),
      widgetOrder: (map['widgetOrder'] as List<dynamic>?)
              ?.map((e) => DashboardWidgetConfig.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      categories: (map['categories'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      accounts: (map['accounts'] as List<dynamic>?)
              ?.map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      transactions: (map['transactions'] as List<dynamic>?)
              ?.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      budgets: BudgetPlan.fromJson(map['budgets'] as Map<String, dynamic>? ?? {}),
      bills: (map['bills'] as List<dynamic>?)
              ?.map((e) => BillModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      goals: (map['goals'] as List<dynamic>?)
              ?.map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      loans: (map['loans'] as List<dynamic>?)
              ?.map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      splitGroups: (map['splitGroups'] as List<dynamic>?)
              ?.map((e) => SplitGroupModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

