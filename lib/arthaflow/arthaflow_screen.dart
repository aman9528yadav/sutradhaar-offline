import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// 1. CONSTANTS, CURRENCIES & DATA MODELS
// ============================================================================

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

class AppController extends ChangeNotifier {
  ArthaAppData _data = createDemoData();
  final List<ToastMessage> _toasts = [];
  bool _loaded = false;

  ArthaAppData get state => _data;
  List<ToastMessage> get toasts => List.unmodifiable(_toasts);
  bool get isLoaded => _loaded;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(kStorageKey);
      if (saved != null && saved.isNotEmpty) {
        final parsed = ArthaAppData.fromJsonString(saved);
        if (parsed.accounts.isNotEmpty) {
          _data = parsed;
        }
      }
    } catch (_) {}
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kStorageKey, _data.toJsonString());
    } catch (_) {}
  }

  void _update(ArthaAppData next) {
    _data = next;
    notifyListeners();
    _persist();
  }

  void notify(String message, [String type = 'success']) {
    if (type == 'error') {
      FeedbackService.error();
    } else if (type == 'warning') {
      FeedbackService.warningOrDelete();
    } else {
      FeedbackService.success();
    }
    final id = '${DateTime.now().microsecondsSinceEpoch}_${math.Random().nextInt(999)}';
    _toasts.add(ToastMessage(id: id, message: message, type: type));
    if (_toasts.length > 3) _toasts.removeAt(0);
    notifyListeners();
    Timer(const Duration(milliseconds: 3500), () {
      removeToast(id);
    });
  }

  void removeToast(String id) {
    _toasts.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  List<AccountModel> _applyTxEffect(List<AccountModel> accounts, TransactionModel tx, double multiplier) {
    final amt = tx.amount * multiplier;
    return accounts.map((acc) {
      if (tx.type == 'income' && acc.id == tx.accountId) {
        return acc.copyWith(balance: acc.balance + amt);
      }
      if (tx.type == 'expense' && acc.id == tx.accountId) {
        return acc.copyWith(balance: acc.balance - amt);
      }
      if (tx.type == 'transfer') {
        if (acc.id == tx.accountId) return acc.copyWith(balance: acc.balance - amt);
        if (acc.id == tx.toAccountId) return acc.copyWith(balance: acc.balance + amt);
      }
      return acc;
    }).toList();
  }

  void saveTransaction(TransactionModel txData, {bool isEdit = false}) {
    var nextAccounts = List<AccountModel>.from(_data.accounts);
    var nextTxns = List<TransactionModel>.from(_data.transactions);

    if (isEdit && txData.id.isNotEmpty) {
      final idx = nextTxns.indexWhere((t) => t.id == txData.id);
      if (idx != -1) {
        nextAccounts = _applyTxEffect(nextAccounts, nextTxns[idx], -1);
        nextAccounts = _applyTxEffect(nextAccounts, txData, 1);
        nextTxns[idx] = txData;
      }
    } else {
      final newTx = txData.copyWith(id: 'tx_${DateTime.now().millisecondsSinceEpoch}');
      nextAccounts = _applyTxEffect(nextAccounts, newTx, 1);
      nextTxns.insert(0, newTx);
    }

    _update(_data.copyWith(accounts: nextAccounts, transactions: nextTxns));
    notify(isEdit ? 'Transaction updated!' : 'Transaction recorded!');
  }

  void deleteTransactions(List<String> ids) {
    var nextAccounts = List<AccountModel>.from(_data.accounts);
    for (final id in ids) {
      final idx = _data.transactions.indexWhere((t) => t.id == id);
      if (idx != -1) {
        nextAccounts = _applyTxEffect(nextAccounts, _data.transactions[idx], -1);
      }
    }
    final nextTxns = _data.transactions.where((t) => !ids.contains(t.id)).toList();
    _update(_data.copyWith(accounts: nextAccounts, transactions: nextTxns));
    notify('Permanently deleted ${ids.length} transaction(s).');
  }

  void duplicateTransaction(String id) {
    final idx = _data.transactions.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final orig = _data.transactions[idx];
    saveTransaction(
      orig.copyWith(
        id: '',
        date: getRelativeDateStr(0),
        notes: '${orig.notes.isEmpty ? 'Copy' : orig.notes} (Copy)',
      ),
      isEdit: false,
    );
  }

  void bulkUpdateCategory(List<String> ids, String categoryId) {
    final nextTxns = _data.transactions
        .map((t) => ids.contains(t.id) ? t.copyWith(categoryId: categoryId) : t)
        .toList();
    _update(_data.copyWith(transactions: nextTxns));
    notify('Updated category for ${ids.length} transaction(s).');
  }

  CategoryModel addCustomCategory({
    required String name,
    required String type,
    String bucket = 'wants',
    List<String> subs = const ['General'],
  }) {
    final created = CategoryModel(
      id: 'cat_custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: type,
      icon: 'Tag',
      colorHex: 0xFF6366F1,
      subs: subs.isEmpty ? ['General'] : subs,
      bucket: type == 'expense' ? bucket : null,
    );
    _update(_data.copyWith(categories: [..._data.categories, created]));
    notify('Category "$name" added.');
    return created;
  }

  void updateCategory(String id, {String? name, String? bucket, List<String>? subs}) {
    final nextCats = _data.categories.map((c) {
      if (c.id != id) return c;
      return c.copyWith(name: name, bucket: bucket, subs: subs);
    }).toList();
    _update(_data.copyWith(categories: nextCats));
    notify('Category updated.');
  }

  void deleteCategory(String id) {
    final targetIdx = _data.categories.indexWhere((c) => c.id == id);
    if (targetIdx == -1) return;
    final target = _data.categories[targetIdx];
    final fallback = _data.categories.where((c) => c.id != id && c.type == target.type).firstOrNull;
    final nextCats = _data.categories.where((c) => c.id != id).toList();
    final nextTxns = fallback != null
        ? _data.transactions.map((t) => t.categoryId == id ? t.copyWith(categoryId: fallback.id) : t).toList()
        : _data.transactions;
    _update(_data.copyWith(categories: nextCats, transactions: nextTxns));
    notify('Category permanently deleted.');
  }

  void addAccount({
    required String name,
    required String type,
    required String institution,
    required double openingBalance,
  }) {
    final created = AccountModel(
      id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: type,
      institution: institution,
      openingBalance: openingBalance,
      balance: openingBalance,
      colorHex: 0xFF0EA5E9,
    );
    _update(_data.copyWith(accounts: [..._data.accounts, created]));
    notify('Account "$name" created.');
  }

  void reconcileAccount(String accountId, double actualBalance) {
    final acc = _data.accounts.where((a) => a.id == accountId).firstOrNull;
    if (acc == null) return;
    final diff = actualBalance - acc.balance;
    if (diff.abs() < 0.01) {
      notify('Balance already matches statement!');
      return;
    }
    saveTransaction(
      TransactionModel(
        id: '',
        type: diff > 0 ? 'income' : 'expense',
        amount: diff.abs(),
        categoryId: diff > 0 ? 'cat_rental' : 'cat_personal',
        subcategory: 'Balance Reconciliation',
        accountId: accountId,
        paymentMethod: 'NetBanking',
        date: getRelativeDateStr(0),
        time: '12:00',
        notes: 'Statement Balance Reconciliation',
        tags: const ['reconciliation'],
        recurring: false,
      ),
    );
  }

  void deleteAccount(String id) {
    _update(_data.copyWith(accounts: _data.accounts.where((a) => a.id != id).toList()));
    notify('Account permanently deleted.');
  }

  void addBill({
    required String name,
    required double amount,
    required String dueDate,
    required String categoryId,
    required String frequency,
    required String accountId,
  }) {
    final bill = BillModel(
      id: 'bill_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      categoryId: categoryId,
      amount: amount,
      dueDate: dueDate,
      frequency: frequency,
      status: 'unpaid',
      accountId: accountId,
    );
    _update(_data.copyWith(bills: [bill, ..._data.bills]));
    notify('Recurring bill added.');
  }

  void payBill(String billId) {
    final bill = _data.bills.where((b) => b.id == billId).firstOrNull;
    if (bill == null) return;
    saveTransaction(
      TransactionModel(
        id: '',
        type: 'expense',
        amount: bill.amount,
        categoryId: bill.categoryId,
        subcategory: 'Bill Payment',
        accountId: bill.accountId.isNotEmpty ? bill.accountId : (_data.accounts.firstOrNull?.id ?? ''),
        paymentMethod: 'UPI',
        date: getRelativeDateStr(0),
        time: '12:00',
        notes: 'Paid: ${bill.name}',
        tags: const ['bill-paid'],
        recurring: true,
      ),
    );
    final nextBills = _data.bills.map((b) => b.id == billId ? b.copyWith(status: 'paid') : b).toList();
    _update(_data.copyWith(bills: nextBills));
  }

  void deleteBill(String billId) {
    _update(_data.copyWith(bills: _data.bills.where((b) => b.id != billId).toList()));
    notify('Bill permanently deleted.');
  }

  void addGoal({
    required String name,
    required String description,
    required double targetAmount,
    required String targetDate,
  }) {
    final goal = GoalModel(
      id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      targetAmount: targetAmount,
      currentAmount: 0,
      targetDate: targetDate,
      colorHex: 0xFF10B981,
    );
    _update(_data.copyWith(goals: [..._data.goals, goal]));
    notify('Financial goal created!');
  }

  void contributeGoal(String goalId, double delta) {
    final nextGoals = _data.goals.map((g) {
      if (g.id != goalId) return g;
      return g.copyWith(currentAmount: math.max(0.0, g.currentAmount + delta));
    }).toList();
    _update(_data.copyWith(goals: nextGoals));
    notify(delta > 0 ? 'Goal contribution added!' : 'Funds withdrawn from goal.');
  }

  void deleteGoal(String goalId) {
    _update(_data.copyWith(goals: _data.goals.where((g) => g.id != goalId).toList()));
    notify('Goal permanently deleted.');
  }

  void addLoan({
    required String name,
    required String lender,
    required double principal,
    required double annualRate,
    required int tenureMonths,
    required double emi,
  }) {
    final loan = LoanModel(
      id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      lender: lender,
      principal: principal,
      annualRate: annualRate,
      tenureMonths: tenureMonths,
      paidMonths: 0,
      emi: emi,
      startDate: getRelativeDateStr(0),
    );
    _update(_data.copyWith(loans: [..._data.loans, loan]));
    notify('Loan added to EMI tracker.');
  }

  void recordLoanPayment(String loanId) {
    final loan = _data.loans.where((l) => l.id == loanId).firstOrNull;
    if (loan == null) return;
    saveTransaction(
      TransactionModel(
        id: '',
        type: 'expense',
        amount: loan.emi,
        categoryId: 'cat_bills',
        subcategory: 'Loan EMI',
        accountId: _data.accounts.firstOrNull?.id ?? '',
        paymentMethod: 'Auto-Debit / NACH',
        date: getRelativeDateStr(0),
        time: '10:00',
        notes: 'EMI Payment: ${loan.name}',
        tags: const ['emi'],
        recurring: true,
      ),
    );
    final nextLoans = _data.loans
        .map((l) => l.id == loanId ? l.copyWith(paidMonths: math.min(l.tenureMonths, l.paidMonths + 1)) : l)
        .toList();
    _update(_data.copyWith(loans: nextLoans));
  }

  void deleteLoan(String loanId) {
    _update(_data.copyWith(loans: _data.loans.where((l) => l.id != loanId).toList()));
    notify('Loan permanently deleted.');
  }

  SplitGroupModel createSplitGroup(String name, List<String> members) {
    final created = SplitGroupModel(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      members: members,
      expenses: const [],
      settlements: const [],
    );
    _update(_data.copyWith(splitGroups: [..._data.splitGroups, created]));
    notify('Split group "$name" created.');
    return created;
  }

  void addSplitExpense(String groupId, SplitExpenseItem exp) {
    final item = SplitExpenseItem(
      id: 'sp_${DateTime.now().millisecondsSinceEpoch}',
      title: exp.title,
      amount: exp.amount,
      paidBy: exp.paidBy,
      splitType: exp.splitType,
      splits: exp.splits,
      date: exp.date,
    );
    final nextGroups = _data.splitGroups
        .map((g) => g.id == groupId ? g.copyWith(expenses: [item, ...g.expenses]) : g)
        .toList();
    _update(_data.copyWith(splitGroups: nextGroups));
    notify('Shared expense added.');
  }

  void settleSplitDebt(String groupId, String from, String to, double amount) {
    final stl = SplitSettlementItem(
      id: 'stl_${DateTime.now().millisecondsSinceEpoch}',
      from: from,
      to: to,
      amount: amount,
      date: getRelativeDateStr(0),
    );
    final nextGroups = _data.splitGroups
        .map((g) => g.id == groupId ? g.copyWith(settlements: [...g.settlements, stl]) : g)
        .toList();
    _update(_data.copyWith(splitGroups: nextGroups));
    notify('Recorded settlement from $from to $to.');
  }

  void deleteSplitGroup(String groupId) {
    _update(_data.copyWith(splitGroups: _data.splitGroups.where((g) => g.id != groupId).toList()));
    notify('Split group permanently deleted.');
  }

  void updateBudgets(BudgetPlan budgets) {
    _update(_data.copyWith(budgets: budgets));
    notify('Budget plan saved!');
  }

  void updateWidgetOrder(List<DashboardWidgetConfig> widgetOrder) {
    _update(_data.copyWith(widgetOrder: widgetOrder));
  }

  void updateSettings({String? currency, String? dateFormat, String? theme}) {
    _update(_data.copyWith(
      settings: _data.settings.copyWith(currency: currency, dateFormat: dateFormat, theme: theme),
    ));
  }

  String generateCsvString() {
    const headers = 'ID,Date,Time,Type,Amount,Category,Subcategory,Account,PaymentMethod,Notes';
    final rows = _data.transactions.map((t) {
      final cat = _data.categories.where((c) => c.id == t.categoryId).firstOrNull?.name ?? '';
      final acc = _data.accounts.where((a) => a.id == t.accountId).firstOrNull?.name ?? '';
      final safeNotes = t.notes.replaceAll('"', '""');
      return '${t.id},${t.date},${t.time},${t.type},${t.amount},"$cat","${t.subcategory}","$acc",${t.paymentMethod},"$safeNotes"';
    });
    return '$headers\n${rows.join('\n')}';
  }

  void resetDemoData() {
    _update(createDemoData());
    notify('Sample Indian demo data restored!');
  }

  void clearAllData() {
    _update(createEmptyData());
    notify('All demo data cleared. Starting fresh!');
  }

  DashboardAnalytics computeAnalytics() {
    final now = DateTime.now();
    final curMonthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final todayStr = getRelativeDateStr(0);
    final weekAgoStr = getRelativeDateStr(-7);

    final netBalance = _data.accounts.fold<double>(0, (s, a) => s + a.balance);
    final monthTxns = _data.transactions.where((t) => t.date.startsWith(curMonthPrefix)).toList();
    final monthIncome = monthTxns.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount);
    final monthExpense = monthTxns.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount);
    final savingsRate = monthIncome > 0
        ? math.max(0, (((monthIncome - monthExpense) / monthIncome) * 100).round())
        : 0;

    final todayExpense = _data.transactions
        .where((t) => t.type == 'expense' && t.date == todayStr)
        .fold<double>(0, (s, t) => s + t.amount);
    final weekExpense = _data.transactions
        .where((t) => t.type == 'expense' && t.date.compareTo(weekAgoStr) >= 0)
        .fold<double>(0, (s, t) => s + t.amount);

    final monthExpenseByCategory = <String, double>{};
    for (final t in monthTxns.where((t) => t.type == 'expense')) {
      monthExpenseByCategory[t.categoryId] = (monthExpenseByCategory[t.categoryId] ?? 0) + t.amount;
    }

    final categoryBreakdown = monthExpenseByCategory.entries.map((e) {
      final cat = _data.categories.where((c) => c.id == e.key).firstOrNull;
      return CategorySlice(
        id: e.key,
        name: cat?.name ?? 'Other',
        colorHex: cat?.colorHex ?? 0xFF64748B,
        amount: e.value,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final sixMonthSeries = <MonthlyBarPoint>[];
    for (int i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final prefix = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      final mTx = _data.transactions.where((t) => t.date.startsWith(prefix)).toList();
      sixMonthSeries.add(MonthlyBarPoint(
        label: monthNames[d.month - 1],
        income: mTx.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount),
        expense: mTx.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount),
      ));
    }

    final totalGoalSaved = _data.goals.fold<double>(0, (s, g) => s + g.currentAmount);

    final insights = <SmartInsightItem>[];
    if (categoryBreakdown.isNotEmpty && monthExpense > 0) {
      final topPct = ((categoryBreakdown.first.amount / monthExpense) * 100).round();
      insights.add(SmartInsightItem(
        level: topPct > 45 ? 'warn' : 'good',
        text: 'Top spending category this month is ${categoryBreakdown.first.name} ($topPct% of monthly expenses).',
      ));
    }
    if (monthIncome > 0) {
      insights.add(SmartInsightItem(
        level: savingsRate >= 20 ? 'good' : 'warn',
        text: savingsRate >= 20
            ? 'Strong savings rate of $savingsRate% this month—exceeding the 20% benchmark.'
            : 'Current savings rate is $savingsRate%. Trimming discretionary wants can push you past 20%.',
      ));
    }
    final overdueCount = _data.bills.where((b) => b.status == 'overdue').length;
    if (overdueCount > 0) {
      insights.add(SmartInsightItem(
        level: 'warn',
        text: 'You have $overdueCount overdue bill(s) requiring attention to avoid late fees.',
      ));
    }

    return DashboardAnalytics(
      netBalance: netBalance,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      savingsRate: savingsRate,
      todayExpense: todayExpense,
      weekExpense: weekExpense,
      monthExpenseByCategory: monthExpenseByCategory,
      categoryBreakdown: categoryBreakdown,
      sixMonthSeries: sixMonthSeries,
      totalGoalSaved: totalGoalSaved,
      insights: insights,
    );
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}

// ============================================================================
// 6. LUCIDE ICON REGISTRY + MATERIAL FALLBACK
// ============================================================================

class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const AppIcon(
    this.name, {
    super.key,
    this.size = 18,
    required this.color,
  });

  static IconData _resolveLucide(String name) {
    switch (name) {
      case 'Home':
        return LucideIcons.house;
      case 'ArrowLeftRight':
        return LucideIcons.arrowLeftRight;
      case 'PieChart':
        return LucideIcons.chartPie;
      case 'BarChart3':
        return LucideIcons.chartBar;
      case 'Layers':
        return LucideIcons.layers;
      case 'Search':
        return LucideIcons.search;
      case 'Bell':
        return LucideIcons.bell;
      case 'Sun':
        return LucideIcons.sun;
      case 'Moon':
        return LucideIcons.moon;
      case 'Plus':
        return LucideIcons.plus;
      case 'X':
        return LucideIcons.x;
      case 'ChevronRight':
        return LucideIcons.chevronRight;
      case 'ChevronLeft':
        return LucideIcons.chevronLeft;
      case 'SlidersHorizontal':
        return LucideIcons.slidersHorizontal;
      case 'ArrowUpRight':
        return LucideIcons.arrowUpRight;
      case 'ArrowDownLeft':
        return LucideIcons.arrowDownLeft;
      case 'CheckCircle2':
        return LucideIcons.circleCheck;
      case 'AlertTriangle':
        return LucideIcons.triangleAlert;
      case 'AlertCircle':
        return LucideIcons.circleAlert;
      case 'Sparkles':
        return LucideIcons.sparkles;
      case 'Download':
        return LucideIcons.download;
      case 'Trash2':
        return LucideIcons.trash2;
      case 'Edit3':
        return LucideIcons.penLine;
      case 'Copy':
        return LucideIcons.copy;
      case 'Eye':
        return LucideIcons.eye;
      case 'EyeOff':
        return LucideIcons.eyeOff;
      case 'Repeat':
        return LucideIcons.repeat;
      case 'Tag':
        return LucideIcons.tag;
      case 'Image':
      case 'ImageIcon':
        return LucideIcons.image;
      case 'Award':
        return LucideIcons.award;
      case 'CheckSquare':
        return LucideIcons.squareCheck;
      case 'Square':
        return LucideIcons.square;
      case 'RefreshCw':
        return LucideIcons.refreshCw;
      case 'Wallet':
        return LucideIcons.wallet;
      case 'CreditCard':
        return LucideIcons.creditCard;
      case 'Smartphone':
        return LucideIcons.smartphone;
      case 'Landmark':
        return LucideIcons.landmark;
      case 'Banknote':
        return LucideIcons.banknote;
      case 'TrendingUp':
        return LucideIcons.trendingUp;
      case 'Target':
        return LucideIcons.target;
      case 'Receipt':
        return LucideIcons.receipt;
      case 'Calendar':
        return LucideIcons.calendar;
      case 'Calculator':
        return LucideIcons.calculator;
      case 'Users':
        return LucideIcons.users;
      case 'ShieldCheck':
        return LucideIcons.shieldCheck;
      case 'Building2':
        return LucideIcons.building2;
      case 'Percent':
        return LucideIcons.percent;
      case 'Briefcase':
        return LucideIcons.briefcase;
      case 'HeartPulse':
        return LucideIcons.heartPulse;
      case 'ShoppingBag':
        return LucideIcons.shoppingBag;
      case 'Utensils':
        return LucideIcons.utensils;
      case 'Car':
        return LucideIcons.car;
      case 'GraduationCap':
        return LucideIcons.graduationCap;
      case 'Film':
        return LucideIcons.film;
      case 'Plane':
        return LucideIcons.plane;
      case 'Tv':
        return LucideIcons.tv;
      case 'User':
        return LucideIcons.user;
      case 'Zap':
        return LucideIcons.zap;
      default:
        return LucideIcons.tag;
    }
  }

  static IconData resolveFallbackMaterial(String name) {
    switch (name) {
      case 'Home':
        return Icons.home_rounded;
      case 'ArrowLeftRight':
        return Icons.swap_horiz_rounded;
      case 'PieChart':
        return Icons.pie_chart_rounded;
      case 'BarChart3':
        return Icons.bar_chart_rounded;
      case 'Layers':
        return Icons.layers_rounded;
      case 'Search':
        return Icons.search_rounded;
      case 'Bell':
        return Icons.notifications_rounded;
      case 'Sun':
        return Icons.light_mode_rounded;
      case 'Moon':
        return Icons.dark_mode_rounded;
      case 'Plus':
        return Icons.add_rounded;
      case 'X':
        return Icons.close_rounded;
      case 'ChevronRight':
        return Icons.chevron_right_rounded;
      case 'ChevronLeft':
        return Icons.chevron_left_rounded;
      case 'SlidersHorizontal':
        return Icons.tune_rounded;
      case 'ArrowUpRight':
        return Icons.north_east_rounded;
      case 'ArrowDownLeft':
        return Icons.south_west_rounded;
      case 'CheckCircle2':
        return Icons.check_circle_rounded;
      case 'AlertTriangle':
      case 'AlertCircle':
        return Icons.warning_amber_rounded;
      case 'Sparkles':
        return Icons.auto_awesome_rounded;
      case 'Download':
        return Icons.download_rounded;
      case 'Trash2':
        return Icons.delete_outline_rounded;
      case 'Edit3':
        return Icons.edit_rounded;
      case 'Copy':
        return Icons.copy_rounded;
      case 'Eye':
        return Icons.visibility_rounded;
      case 'EyeOff':
        return Icons.visibility_off_rounded;
      case 'Repeat':
        return Icons.repeat_rounded;
      case 'Image':
      case 'ImageIcon':
        return Icons.image_rounded;
      case 'Award':
        return Icons.emoji_events_rounded;
      case 'CheckSquare':
        return Icons.check_box_rounded;
      case 'Square':
        return Icons.check_box_outline_blank_rounded;
      case 'RefreshCw':
        return Icons.refresh_rounded;
      case 'Wallet':
        return Icons.account_balance_wallet_rounded;
      case 'CreditCard':
        return Icons.credit_card_rounded;
      case 'Smartphone':
        return Icons.smartphone_rounded;
      case 'Landmark':
        return Icons.account_balance_rounded;
      case 'Banknote':
        return Icons.payments_rounded;
      case 'TrendingUp':
        return Icons.trending_up_rounded;
      case 'Target':
        return Icons.track_changes_rounded;
      case 'Receipt':
        return Icons.receipt_long_rounded;
      case 'Calendar':
        return Icons.calendar_today_rounded;
      case 'Calculator':
        return Icons.calculate_rounded;
      case 'Users':
        return Icons.groups_rounded;
      case 'ShieldCheck':
        return Icons.verified_user_rounded;
      case 'Building2':
        return Icons.business_rounded;
      case 'Percent':
        return Icons.percent_rounded;
      case 'Briefcase':
        return Icons.work_rounded;
      case 'HeartPulse':
        return Icons.favorite_rounded;
      case 'ShoppingBag':
        return Icons.shopping_bag_rounded;
      case 'Utensils':
        return Icons.restaurant_rounded;
      case 'Car':
        return Icons.directions_car_rounded;
      case 'GraduationCap':
        return Icons.school_rounded;
      case 'Film':
        return Icons.movie_rounded;
      case 'Plane':
        return Icons.flight_rounded;
      case 'Tv':
        return Icons.tv_rounded;
      case 'User':
        return Icons.person_rounded;
      case 'Zap':
        return Icons.bolt_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      final iconData = _resolveLucide(name);
      return Icon(iconData, size: size, color: color);
    } catch (_) {
      return Icon(resolveFallbackMaterial(name), size: size, color: color);
    }
  }
}

// ============================================================================
// 7. PICKERS, ANIMATED OVERLAYS, SHEETS & CONFIRMATION DIALOGS
// ============================================================================

Future<String?> pickAppDate(
  BuildContext context, {
  required String currentDateStr,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  FeedbackService.selection();
  final tokens = context.tokens;
  final initial = parseDateSafe(currentDateStr);
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: firstDate ?? DateTime(2015, 1, 1),
    lastDate: lastDate ?? DateTime(2040, 12, 31),
    builder: (ctx, child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: tokens.accent,
                onPrimary: tokens.onAccent,
                surface: tokens.cardBg,
                onSurface: tokens.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );
  if (picked == null) return null;
  FeedbackService.tapLight();
  return DateFormat('yyyy-MM-dd').format(picked);
}

Future<String?> pickAppTime(
  BuildContext context, {
  required String currentTimeStr,
}) async {
  FeedbackService.selection();
  final tokens = context.tokens;
  int hour = 12;
  int minute = 0;
  final parts = currentTimeStr.split(':');
  if (parts.length == 2) {
    hour = int.tryParse(parts[0]) ?? 12;
    minute = int.tryParse(parts[1]) ?? 0;
  }

  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59)),
    builder: (ctx, child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: tokens.accent,
                onPrimary: tokens.onAccent,
                surface: tokens.cardBg,
                onSurface: tokens.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );
  if (picked == null) return null;
  FeedbackService.tapLight();
  return '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
}

class PressScaleCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const PressScaleCard({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.98,
  });

  @override
  State<PressScaleCard> createState() => _PressScaleCardState();
}

class _PressScaleCardState extends State<PressScaleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class ToastOverlay extends StatelessWidget {
  final List<ToastMessage> toasts;
  final ValueChanged<String> onDismiss;

  const ToastOverlay({
    super.key,
    required this.toasts,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (toasts.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.of(context).padding.top + 54,
      left: 16,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: toasts.map((t) {
          final isError = t.type == 'error';
          final isWarn = t.type == 'warning';
          final bgColor = isError
              ? tokens.expenseSoft
              : isWarn
                  ? tokens.warningSoft
                  : tokens.cardBg;
          final borderColor = isError
              ? tokens.expense
              : isWarn
                  ? tokens.warning
                  : tokens.accent;
          final textColor = isError
              ? tokens.expense
              : isWarn
                  ? tokens.warning
                  : tokens.textPrimary;

          return TweenAnimationBuilder<double>(
            key: ValueKey(t.id),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Opacity(
                opacity: val,
                child: Transform.translate(
                  offset: Offset(0, (1 - val) * -12),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  AppIcon(
                    isError
                        ? 'AlertCircle'
                        : isWarn
                            ? 'AlertTriangle'
                            : 'CheckCircle2',
                    size: 18,
                    color: borderColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t.message,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => onDismiss(t.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: AppIcon('X', size: 15, color: tokens.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
}) {
  FeedbackService.tapLight();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99020617),
    builder: (ctx) {
      final tokens = ctx.tokens;
      final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
      final safeBottom = MediaQuery.of(ctx).padding.bottom;

      return Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 430,
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: tokens.border),
                left: BorderSide(color: tokens.border),
                right: BorderSide(color: tokens.border),
              ),
            ),
            padding: EdgeInsets.only(bottom: bottomInset > 0 ? bottomInset : safeBottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: tokens.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: tokens.textPrimary,
                              ),
                            ),
                            if (subtitle != null && subtitle.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          FeedbackService.tapLight();
                          Navigator.of(ctx).pop();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tokens.elevatedCardBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon('X', size: 16, color: tokens.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: tokens.border),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    child: builder(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<bool> showConfirmDeleteDialog({
  required BuildContext context,
  String title = 'Confirm Permanent Deletion',
  required String message,
  String confirmLabel = 'Delete Permanently',
}) async {
  FeedbackService.warningOrDelete();
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: const Color(0x99020617),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, anim, secondaryAnim) {
      final tokens = ctx.tokens;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Material(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(26),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tokens.cardBg,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: tokens.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tokens.expenseSoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: AppIcon('AlertTriangle', size: 22, color: tokens.expense),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: tokens.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                message,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            FeedbackService.tapLight();
                            Navigator.of(ctx).pop(false);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            FeedbackService.warningOrDelete();
                            Navigator.of(ctx).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tokens.expense,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            confirmLabel,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? false;
}

// ============================================================================
// 8. INTERACTIVE BAR & DONUT CHARTS
// ============================================================================

class IncomeExpenseBarChart extends StatefulWidget {
  final List<MonthlyBarPoint> data;
  final String currency;

  const IncomeExpenseBarChart({
    super.key,
    required this.data,
    required this.currency,
  });

  @override
  State<IncomeExpenseBarChart> createState() => _IncomeExpenseBarChartState();
}

class _IncomeExpenseBarChartState extends State<IncomeExpenseBarChart> {
  int? _selectedIdx;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final maxVal = math.max(
      1000.0,
      widget.data.fold<double>(0, (m, d) => math.max(m, math.max(d.income, d.expense))),
    );

    final activePoint = (_selectedIdx != null && _selectedIdx! < widget.data.length)
        ? widget.data[_selectedIdx!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _LegendDot(color: tokens.income, label: 'Income'),
                const SizedBox(width: 14),
                _LegendDot(color: tokens.expense, label: 'Expense'),
              ],
            ),
            if (activePoint != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.elevatedCardBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${activePoint.label}: +${formatMoney(activePoint.income, widget.currency, true)} / -${formatMoney(activePoint.expense, widget.currency, true)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          height: 164,
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: tokens.border)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(widget.data.length, (idx) {
              final item = widget.data[idx];
              final incFrac = item.income == 0 ? 0.03 : math.max(0.05, item.income / maxVal);
              final expFrac = item.expense == 0 ? 0.03 : math.max(0.05, item.expense / maxVal);
              final isSelected = _selectedIdx == idx;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    FeedbackService.selection();
                    setState(() => _selectedIdx = idx);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _AnimatedBar(
                                fraction: incFrac,
                                colors: const [Color(0xFF10B981), Color(0xFF2DD4BF)],
                                highlighted: isSelected,
                              ),
                              const SizedBox(width: 4),
                              _AnimatedBar(
                                fraction: expFrac,
                                colors: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
                                highlighted: isSelected,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                          color: isSelected ? tokens.accent : tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double fraction;
  final List<Color> colors;
  final bool highlighted;

  const _AnimatedBar({
    required this.fraction,
    required this.colors,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: fraction.clamp(0.03, 1.0)),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return FractionallySizedBox(
          heightFactor: val,
          child: Container(
            width: highlighted ? 14 : 12,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: colors,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: tokens.textSecondary,
          ),
        ),
      ],
    );
  }
}

class CategoryDonutChart extends StatefulWidget {
  final List<CategorySlice> items;
  final String currency;

  const CategoryDonutChart({
    super.key,
    required this.items,
    required this.currency,
  });

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final total = widget.items.fold<double>(0, (s, item) => s + item.amount);

    if (total <= 0 || widget.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            'No expense data available for this period.',
            style: TextStyle(fontSize: 13, color: tokens.textMuted),
          ),
        ),
      );
    }

    final safeIdx = _selectedIdx.clamp(0, widget.items.length - 1);
    final activeItem = widget.items[safeIdx];
    final activePct = ((activeItem.amount / total) * 100).round();

    return Column(
      children: [
        SizedBox(
          width: 148,
          height: 148,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTapDown: (details) {
                  final center = const Offset(74, 74);
                  final dx = details.localPosition.dx - center.dx;
                  final dy = details.localPosition.dy - center.dy;
                  var angle = math.atan2(dy, dx) + math.pi / 2;
                  if (angle < 0) angle += 2 * math.pi;
                  final targetFrac = angle / (2 * math.pi);

                  double acc = 0;
                  for (int i = 0; i < widget.items.length; i++) {
                    acc += widget.items[i].amount / total;
                    if (targetFrac <= acc) {
                      FeedbackService.selection();
                      setState(() => _selectedIdx = i);
                      break;
                    }
                  }
                },
                child: CustomPaint(
                  size: const Size(148, 148),
                  painter: _DonutRingPainter(
                    items: widget.items,
                    total: total,
                    selectedIdx: safeIdx,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeItem.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatMoney(activeItem.amount, widget.currency, true),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      '$activePct%',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(math.min(6, widget.items.length), (idx) {
          final item = widget.items[idx];
          final pct = ((item.amount / total) * 100).round();
          final selected = idx == safeIdx;

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () {
                FeedbackService.selection();
                setState(() => _selectedIdx = idx);
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? tokens.elevatedCardBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(item.colorHex),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      formatMoney(item.amount, widget.currency),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '$pct%',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 11, color: tokens.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DonutRingPainter extends CustomPainter {
  final List<CategorySlice> items;
  final double total;
  final int selectedIdx;

  _DonutRingPainter({
    required this.items,
    required this.total,
    required this.selectedIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 56.0;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < items.length; i++) {
      final sweep = (items[i].amount / total) * 2 * math.pi;
      final paint = Paint()
        ..color = Color(items[i].colorHex)
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == selectedIdx ? 18.0 : 14.0
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) =>
      oldDelegate.selectedIdx != selectedIdx ||
      oldDelegate.total != total ||
      oldDelegate.items != items;
}

// ============================================================================
// 9. RECORD / EDIT TRANSACTION MODAL SHEET
// ============================================================================

Future<void> showTransactionModal(
  BuildContext context, {
  String defaultType = 'expense',
  TransactionModel? initialTx,
}) {
  return showAppBottomSheet(
    context: context,
    title: initialTx != null ? 'Edit Transaction' : 'Record Transaction',
    subtitle: 'Automatically updates balances, budgets & analytics',
    builder: (ctx) => _TransactionFormBody(
      defaultType: defaultType,
      initialTx: initialTx,
    ),
  );
}

class _TransactionFormBody extends StatefulWidget {
  final String defaultType;
  final TransactionModel? initialTx;

  const _TransactionFormBody({
    required this.defaultType,
    this.initialTx,
  });

  @override
  State<_TransactionFormBody> createState() => _TransactionFormBodyState();
}

class _TransactionFormBodyState extends State<_TransactionFormBody> {
  late String _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _notesCtrl;
  late TextEditingController _tagsCtrl;
  late TextEditingController _newCatCtrl;

  String _categoryId = '';
  String _subcategory = '';
  String _accountId = '';
  String _toAccountId = '';
  String _paymentMethod = 'UPI';
  String _date = getRelativeDateStr(0);
  String _time = '12:00';
  bool _recurring = false;
  String? _receiptBase64;
  bool _showNewCat = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    _tagsCtrl = TextEditingController();
    _newCatCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final init = widget.initialTx;

    if (init != null) {
      _type = init.type;
      _amountCtrl.text = init.amount % 1 == 0 ? init.amount.toStringAsFixed(0) : init.amount.toString();
      _categoryId = init.categoryId;
      _subcategory = init.subcategory;
      _accountId = init.accountId.isNotEmpty ? init.accountId : (st.accounts.firstOrNull?.id ?? '');
      _toAccountId = init.toAccountId ?? (st.accounts.length > 1 ? st.accounts[1].id : _accountId);
      _paymentMethod = init.paymentMethod;
      _date = init.date.isNotEmpty ? init.date : getRelativeDateStr(0);
      _time = init.time.isNotEmpty ? init.time : '12:00';
      _notesCtrl.text = init.notes;
      _tagsCtrl.text = init.tags.join(', ');
      _recurring = init.recurring;
      _receiptBase64 = init.receiptBase64;
    } else {
      _type = widget.defaultType;
      final validCats = st.categories.where((c) => c.type == (_type == 'income' ? 'income' : 'expense')).toList();
      _categoryId = validCats.firstOrNull?.id ?? '';
      _subcategory = validCats.firstOrNull?.subs.firstOrNull ?? 'General';
      _accountId = st.accounts.firstOrNull?.id ?? '';
      _toAccountId = st.accounts.length > 1 ? st.accounts[1].id : _accountId;
      _paymentMethod = 'UPI';
      _date = getRelativeDateStr(0);
      _time = DateFormat('HH:mm').format(DateTime.now());
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    _tagsCtrl.dispose();
    _newCatCtrl.dispose();
    super.dispose();
  }

  void _handleTypeSwitch(String nextType) {
    FeedbackService.selection();
    final st = AppScope.of(context).state;
    final validCats = st.categories.where((c) => c.type == (nextType == 'income' ? 'income' : 'expense')).toList();
    setState(() {
      _type = nextType;
      if (validCats.isNotEmpty) {
        _categoryId = validCats.first.id;
        _subcategory = validCats.first.subs.firstOrNull ?? 'General';
      }
    });
  }

  void _handleNotesChange(String val) {
    final st = AppScope.of(context).state;
    if (!st.settings.smartInsights || _type == 'transfer' || widget.initialTx != null) return;
    final lower = val.toLowerCase();
    String? suggested;
    if (lower.contains('swiggy') || lower.contains('zomato') || lower.contains('grocery') || lower.contains('dinner')) {
      suggested = 'cat_food';
    } else if (lower.contains('uber') || lower.contains('petrol') || lower.contains('metro') || lower.contains('fuel')) {
      suggested = 'cat_transport';
    } else if (lower.contains('electricity') || lower.contains('recharge') || lower.contains('wifi') || lower.contains('bill')) {
      suggested = 'cat_bills';
    } else if (lower.contains('rent')) {
      suggested = 'cat_housing';
    } else if (lower.contains('salary') && _type == 'income') {
      suggested = 'cat_salary';
    }
    if (suggested != null && st.categories.any((c) => c.id == suggested)) {
      final cat = st.categories.firstWhere((c) => c.id == suggested);
      setState(() {
        _categoryId = cat.id;
        _subcategory = cat.subs.firstOrNull ?? 'General';
      });
    }
  }

  Future<void> _pickReceipt() async {
    FeedbackService.tapLight();
    final ctrl = AppScope.of(context);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 75);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 1.5 * 1024 * 1024) {
        ctrl.notify('Receipt image must be under 1.5MB for local storage.', 'warning');
        return;
      }
      setState(() => _receiptBase64 = base64Encode(bytes));
    } catch (_) {
      ctrl.notify('Unable to open image gallery on this device.', 'warning');
    }
  }

  void _createCustomCategory() {
    final name = _newCatCtrl.text.trim();
    if (name.isEmpty) return;
    final ctrl = AppScope.of(context);
    final created = ctrl.addCustomCategory(
      name: name,
      type: _type == 'income' ? 'income' : 'expense',
    );
    setState(() {
      _categoryId = created.id;
      _subcategory = 'General';
      _newCatCtrl.clear();
      _showNewCat = false;
    });
  }

  void _submit() {
    final ctrl = AppScope.of(context);
    final numAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (numAmount <= 0) {
      ctrl.notify('Please enter a valid positive amount.', 'error');
      return;
    }
    if (_accountId.isEmpty) {
      ctrl.notify('Please select an account.', 'error');
      return;
    }
    if (_type == 'transfer' && (_toAccountId.isEmpty || _toAccountId == _accountId)) {
      ctrl.notify('Please select a different destination account for transfer.', 'error');
      return;
    }

    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toList();

    ctrl.saveTransaction(
      TransactionModel(
        id: widget.initialTx?.id ?? '',
        type: _type,
        amount: numAmount,
        categoryId: _type == 'transfer' ? 'cat_investments' : _categoryId,
        subcategory: _type == 'transfer' ? 'Account Transfer' : _subcategory,
        accountId: _accountId,
        toAccountId: _type == 'transfer' ? _toAccountId : null,
        paymentMethod: _paymentMethod,
        date: _date,
        time: _time,
        notes: _notesCtrl.text.trim(),
        tags: tags,
        recurring: _recurring,
        receiptBase64: _receiptBase64,
      ),
      isEdit: widget.initialTx != null,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final st = AppScope.of(context).state;
    final currency = st.settings.currency;
    final currSymbol = kCurrencies[currency]?.symbol ?? '₹';

    final filteredCategories = st.categories
        .where((c) => c.type == (_type == 'income' ? 'income' : 'expense'))
        .toList();
    final selectedCat = st.categories.where((c) => c.id == _categoryId).firstOrNull;
    final subs = selectedCat?.subs.isNotEmpty == true ? selectedCat!.subs : ['General'];
    if (!subs.contains(_subcategory)) {
      _subcategory = subs.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.elevatedCardBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _TypeTab(
                label: 'Expense',
                active: _type == 'expense',
                activeColor: tokens.expense,
                onTap: () => _handleTypeSwitch('expense'),
              ),
              _TypeTab(
                label: 'Income',
                active: _type == 'income',
                activeColor: tokens.accent,
                onTap: () => _handleTypeSwitch('income'),
              ),
              _TypeTab(
                label: 'Transfer',
                active: _type == 'transfer',
                activeColor: tokens.indigo,
                onTap: () => _handleTypeSwitch('transfer'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.elevatedCardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AMOUNT ($currSymbol)',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: tokens.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    currSymbol,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: tokens.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      autofocus: true,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: TextStyle(color: tokens.textMuted),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_type == 'transfer') ...[
          _FieldLabel('From Account'),
          DropdownButtonFormField<String>(
            initialValue: st.accounts.any((a) => a.id == _accountId) ? _accountId : st.accounts.firstOrNull?.id,
            isExpanded: true,
            items: st.accounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.name} (${formatMoney(a.balance, currency)})', overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v ?? _accountId),
          ),
          const SizedBox(height: 12),
          _FieldLabel('To Account'),
          DropdownButtonFormField<String>(
            initialValue: st.accounts.any((a) => a.id == _toAccountId) ? _toAccountId : st.accounts.firstOrNull?.id,
            isExpanded: true,
            items: st.accounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.name} (${formatMoney(a.balance, currency)})', overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _toAccountId = v ?? _toAccountId),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _FieldLabel('Category'),
              GestureDetector(
                onTap: () => setState(() => _showNewCat = !_showNewCat),
                child: Text(
                  _showNewCat ? 'Cancel' : '+ Custom',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.accent,
                  ),
                ),
              ),
            ],
          ),
          if (_showNewCat)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCatCtrl,
                    decoration: const InputDecoration(hintText: 'Category name'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _createCustomCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accent,
                    foregroundColor: tokens.onAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            )
          else
            DropdownButtonFormField<String>(
              initialValue: filteredCategories.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : filteredCategories.firstOrNull?.id,
              isExpanded: true,
              items: filteredCategories
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                final found = st.categories.firstWhere((c) => c.id == v);
                setState(() {
                  _categoryId = v;
                  _subcategory = found.subs.firstOrNull ?? 'General';
                });
              },
            ),
          const SizedBox(height: 12),
          _FieldLabel('Subcategory'),
          DropdownButtonFormField<String>(
            initialValue: _subcategory,
            isExpanded: true,
            items: subs.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _subcategory = v ?? _subcategory),
          ),
          const SizedBox(height: 12),
          _FieldLabel('Account'),
          DropdownButtonFormField<String>(
            initialValue: st.accounts.any((a) => a.id == _accountId) ? _accountId : st.accounts.firstOrNull?.id,
            isExpanded: true,
            items: st.accounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.name} (${formatMoney(a.balance, currency)})', overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v ?? _accountId),
          ),
        ],
        const SizedBox(height: 12),

        _FieldLabel('Payment Mode'),
        DropdownButtonFormField<String>(
          initialValue: _paymentMethod,
          isExpanded: true,
          items: kPaymentMethods.map((pm) => DropdownMenuItem(value: pm, child: Text(pm))).toList(),
          onChanged: (v) => setState(() => _paymentMethod = v ?? _paymentMethod),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel('Date'),
                  InkWell(
                    onTap: () async {
                      final picked = await pickAppDate(context, currentDateStr: _date);
                      if (picked != null) setState(() => _date = picked);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                      decoration: BoxDecoration(
                        color: tokens.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Row(
                        children: [
                          AppIcon('Calendar', size: 15, color: tokens.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              formatDateDisplay(_date, st.settings.dateFormat),
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: tokens.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel('Time'),
                  InkWell(
                    onTap: () async {
                      final picked = await pickAppTime(context, currentTimeStr: _time);
                      if (picked != null) setState(() => _time = picked);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                      decoration: BoxDecoration(
                        color: tokens.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 16, color: tokens.accent),
                          const SizedBox(width: 8),
                          Text(
                            _time,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: tokens.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        _FieldLabel(
          st.settings.smartInsights
              ? 'Title / Merchant Notes (Auto-categorizes)'
              : 'Title / Merchant Notes',
        ),
        TextField(
          controller: _notesCtrl,
          onChanged: _handleNotesChange,
          decoration: const InputDecoration(
            hintText: 'e.g. Swiggy lunch, HDFC Salary, Petrol...',
          ),
        ),
        const SizedBox(height: 12),

        _FieldLabel('Tags (comma separated)'),
        TextField(
          controller: _tagsCtrl,
          decoration: const InputDecoration(
            hintText: 'e.g. weekend, office, tax',
          ),
        ),
        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                FeedbackService.selection();
                setState(() => _recurring = !_recurring);
              },
              borderRadius: BorderRadius.circular(10),
              child: Row(
                children: [
                  AppIcon(
                    _recurring ? 'CheckSquare' : 'Square',
                    size: 18,
                    color: _recurring ? tokens.accent : tokens.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Recurring Monthly',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: _pickReceipt,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.elevatedCardBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    AppIcon('ImageIcon', size: 15, color: tokens.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      _receiptBase64 != null ? 'Change Receipt' : 'Attach Receipt',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        if (_receiptBase64 != null && _receiptBase64!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(_receiptBase64!),
                  height: 84,
                  width: 84,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => setState(() => _receiptBase64 = null),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: tokens.expense, shape: BoxShape.circle),
                    child: const AppIcon('X', size: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),

        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: tokens.accent,
            foregroundColor: tokens.onAccent,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(
            widget.initialTx != null
                ? 'Update Transaction'
                : 'Save ${_type[0].toUpperCase()}${_type.substring(1)}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: tokens.textSecondary,
        ),
      ),
    );
  }
}

// ============================================================================
// 10. HOME SCREEN (DASHBOARD + CUSTOMIZE WIDGETS SHEET)
// ============================================================================

class HomeScreen extends StatefulWidget {
  final ValueChanged<String> onNavigate;
  final void Function(String type, [TransactionModel? tx]) onOpenTxModal;
  final ValueChanged<String> onOpenTool;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenTxModal,
    required this.onOpenTool,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showBalance = true;

  void _openCustomizeSheet(BuildContext context) {
    final ctrl = AppScope.of(context);
    showAppBottomSheet(
      context: context,
      title: 'Customize Dashboard',
      subtitle: 'Toggle visibility and reorder cards',
      builder: (ctx) {
        return AnimatedBuilder(
          animation: ctrl,
          builder: (context, _) {
            final tokens = context.tokens;
            final list = ctrl.state.widgetOrder;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(list.length, (idx) {
                final w = list[idx];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: tokens.elevatedCardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            FeedbackService.selection();
                            final next = list
                                .map((item) => item.id == w.id ? item.copyWith(visible: !item.visible) : item)
                                .toList();
                            ctrl.updateWidgetOrder(next);
                          },
                          child: Row(
                            children: [
                              AppIcon(
                                w.visible ? 'CheckSquare' : 'Square',
                                size: 20,
                                color: w.visible ? tokens.accent : tokens.textMuted,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  w.label,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: w.visible ? tokens.textPrimary : tokens.textMuted,
                                    decoration: w.visible ? null : TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: idx == 0
                            ? null
                            : () {
                                FeedbackService.selection();
                                final next = List<DashboardWidgetConfig>.from(list);
                                final tmp = next[idx - 1];
                                next[idx - 1] = next[idx];
                                next[idx] = tmp;
                                ctrl.updateWidgetOrder(next);
                              },
                        icon: Icon(
                          Icons.arrow_upward_rounded,
                          size: 16,
                          color: idx == 0 ? tokens.textMuted.withValues(alpha: 0.3) : tokens.textPrimary,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                      ),
                      IconButton(
                        onPressed: idx == list.length - 1
                            ? null
                            : () {
                                FeedbackService.selection();
                                final next = List<DashboardWidgetConfig>.from(list);
                                final tmp = next[idx + 1];
                                next[idx + 1] = next[idx];
                                next[idx] = tmp;
                                ctrl.updateWidgetOrder(next);
                              },
                        icon: Icon(
                          Icons.arrow_downward_rounded,
                          size: 16,
                          color: idx == list.length - 1
                              ? tokens.textMuted.withValues(alpha: 0.3)
                              : tokens.textPrimary,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                      ),
                    ],
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }

  Widget? _buildWidget(String id, AppController ctrl, DashboardAnalytics analytics) {
    final tokens = context.tokens;
    final st = ctrl.state;
    final currency = st.settings.currency;

    switch (id) {
      case 'quick_actions':
        final actions = [
          (label: '+ Expense', icon: 'ArrowUpRight', color: tokens.expense, bg: tokens.expenseSoft, onTap: () => widget.onOpenTxModal('expense')),
          (label: '+ Income', icon: 'ArrowDownLeft', color: tokens.income, bg: tokens.incomeSoft, onTap: () => widget.onOpenTxModal('income')),
          (label: 'Transfer', icon: 'ArrowLeftRight', color: tokens.indigo, bg: tokens.indigoSoft, onTap: () => widget.onOpenTxModal('transfer')),
          (label: 'Bills', icon: 'Receipt', color: tokens.warning, bg: tokens.warningSoft, onTap: () => widget.onOpenTool('bills')),
          (label: 'All Tools', icon: 'Layers', color: const Color(0xFF9333EA), bg: const Color(0xFFF3E8FF), onTap: () => widget.onOpenTool('hub')),
        ];
        return Row(
          key: const ValueKey('quick_actions'),
          children: List.generate(actions.length, (i) {
            final act = actions[i];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == actions.length - 1 ? 0 : 6),
                child: PressScaleCard(
                  onTap: () {
                    FeedbackService.tapLight();
                    act.onTap();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    decoration: BoxDecoration(
                      color: act.bg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: act.color.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        AppIcon(act.icon, size: 19, color: act.color),
                        const SizedBox(height: 6),
                        Text(
                          act.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: act.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );

      case 'cashflow_chart':
        return _DashboardCard(
          key: const ValueKey('cashflow_chart'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cash Flow Overview', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      Text('6-Month Income vs Expenses', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate('analytics'),
                    child: Row(
                      children: [
                        Text('Full Report', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent)),
                        const SizedBox(width: 2),
                        AppIcon('ChevronRight', size: 14, color: tokens.accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              IncomeExpenseBarChart(data: analytics.sixMonthSeries, currency: currency),
            ],
          ),
        );

      case 'budget_overview':
        final budgetPct = st.budgets.monthlyTotal > 0
            ? math.min(100, ((analytics.monthExpense / st.budgets.monthlyTotal) * 100).round())
            : 0;
        final barColors = budgetPct >= 100
            ? [const Color(0xFFF43F5E), const Color(0xFFDC2626)]
            : budgetPct >= 80
                ? [const Color(0xFFFBBF24), const Color(0xFFF97316)]
                : [const Color(0xFF10B981), const Color(0xFF14B8A6)];
        return _DashboardCard(
          key: const ValueKey('budget_overview'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Budget & Pace', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        const SizedBox(height: 2),
                        Text(
                          'Today: ${formatMoney(analytics.todayExpense, currency)} • Week: ${formatMoney(analytics.weekExpense, currency)}',
                          style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate('budget'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: tokens.elevatedCardBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('Plan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spent ${formatMoney(analytics.monthExpense, currency)} of ${formatMoney(st.budgets.monthlyTotal, currency)}',
                    style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                  ),
                  Text(
                    '$budgetPct% used',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: budgetPct >= 100
                          ? tokens.expense
                          : budgetPct >= 80
                              ? tokens.warning
                              : tokens.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 11,
                  width: double.infinity,
                  color: tokens.elevatedCardBg,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: budgetPct / 100.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: val,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: barColors),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Available: ${formatMoney(math.max(0.0, st.budgets.monthlyTotal - analytics.monthExpense), currency)}',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: tokens.accent),
                  ),
                  Text(
                    'Daily Cap: ${formatMoney(st.budgets.dailyLimit, currency)}',
                    style: TextStyle(fontSize: 11.5, color: tokens.textMuted),
                  ),
                ],
              ),
            ],
          ),
        );

      case 'smart_insights':
        if (!st.settings.smartInsights || analytics.insights.isEmpty) return null;
        return Container(
          key: const ValueKey('smart_insights'),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tokens.indigoSoft, tokens.accentSoft],
            ),
            border: Border.all(color: tokens.indigo.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: tokens.indigo, borderRadius: BorderRadius.circular(10)),
                    child: const AppIcon('Sparkles', size: 15, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text('Smart Financial Insights', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                ],
              ),
              const SizedBox(height: 10),
              ...analytics.insights.map((ins) => Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: tokens.cardBg.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: ins.level == 'warn' ? tokens.warning : tokens.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            ins.text,
                            style: TextStyle(fontSize: 12, height: 1.4, color: tokens.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        );

      case 'category_donut':
        return _DashboardCard(
          key: const ValueKey('category_donut'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Spending by Category', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      Text('Current month distribution', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate('transactions'),
                    child: Text('Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CategoryDonutChart(items: analytics.categoryBreakdown, currency: currency),
            ],
          ),
        );

      case 'goals_preview':
        return _DashboardCard(
          key: const ValueKey('goals_preview'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Savings & Goals', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      Text(
                        'Saved ${formatMoney(analytics.totalGoalSaved, currency)} across ${st.goals.length} goals',
                        style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onOpenTool('goals'),
                    child: Row(
                      children: [
                        Text('Manage', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent)),
                        AppIcon('ChevronRight', size: 14, color: tokens.accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (st.goals.isEmpty)
                Text('No savings goals yet. Tap Manage to create your first milestone.', style: TextStyle(fontSize: 12, color: tokens.textMuted))
              else
                ...st.goals.take(2).map((g) {
                  final pct = math.min(100, ((g.currentAmount / math.max(1.0, g.targetAmount)) * 100).round());
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: tokens.elevatedCardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(g.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary))),
                            Text('$pct%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.accent)),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: pct / 100.0,
                            minHeight: 7,
                            backgroundColor: tokens.border,
                            valueColor: AlwaysStoppedAnimation(Color(g.colorHex)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(formatMoney(g.currentAmount, currency), style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                            Text('Target: ${formatMoney(g.targetAmount, currency)}', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );

      case 'upcoming_bills':
        final unpaidBills = st.bills.where((b) => b.status != 'paid').toList();
        return _DashboardCard(
          key: const ValueKey('upcoming_bills'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Upcoming Bills & EMIs', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      Text('${unpaidBills.length} pending payments', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onOpenTool('bills'),
                    child: Row(
                      children: [
                        Text('View All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent)),
                        AppIcon('ChevronRight', size: 14, color: tokens.accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (unpaidBills.isEmpty)
                Text('All bills paid! Zero upcoming dues.', style: TextStyle(fontSize: 12, color: tokens.textMuted))
              else
                ...unpaidBills.take(3).map((bill) {
                  final overdue = bill.status == 'overdue';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: tokens.elevatedCardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: overdue ? tokens.expenseSoft : tokens.warningSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon('Calendar', size: 16, color: overdue ? tokens.expense : tokens.warning),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(bill.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                              Text('Due ${formatDateDisplay(bill.dueDate, st.settings.dateFormat)}', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatMoney(bill.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                            Text(
                              bill.status.toUpperCase(),
                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: overdue ? tokens.expense : tokens.warning),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );

      case 'recent_txns':
        return _DashboardCard(
          key: const ValueKey('recent_txns'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent Transactions', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      Text('Latest account activity', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate('transactions'),
                    child: Row(
                      children: [
                        Text('See All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent)),
                        AppIcon('ChevronRight', size: 14, color: tokens.accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (st.transactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Column(
                      children: [
                        Text('No transactions yet', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                        const SizedBox(height: 4),
                        Text('Tap + to record your first income or expense.', style: TextStyle(fontSize: 12, color: tokens.textMuted)),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () => widget.onOpenTxModal('expense'),
                          style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white),
                          child: const Text('+ Add Transaction', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...List.generate(math.min(5, st.transactions.length), (idx) {
                  final tx = st.transactions[idx];
                  final cat = st.categories.where((c) => c.id == tx.categoryId).firstOrNull;
                  final title = tx.notes.isNotEmpty
                      ? tx.notes
                      : (tx.type == 'transfer' ? 'Account Transfer' : (cat?.name ?? 'Transaction'));
                  final amtColor = tx.type == 'income'
                      ? tokens.income
                      : tx.type == 'transfer'
                          ? tokens.transfer
                          : tokens.expense;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      border: idx == 0 ? null : Border(top: BorderSide(color: tokens.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: tokens.textPrimary, height: 1.3),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatDateDisplay(tx.date, st.settings.dateFormat),
                                style: TextStyle(fontSize: 11, color: tokens.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${tx.type == 'income' ? '+' : tx.type == 'expense' ? '-' : ''}${formatMoney(tx.amount, currency)}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: amtColor),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );

      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final analytics = ctrl.computeAnalytics();
    final currency = st.settings.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (st.isDemo)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: tokens.warningSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.warning.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                AppIcon('Sparkles', size: 16, color: tokens.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Exploring with sample Indian finance data.',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: tokens.textPrimary),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    FeedbackService.tapLight();
                    ctrl.clearAllData();
                  },
                  child: Text(
                    'Clear Demo',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.warning, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF064E3B), Color(0xFF115E59)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF064E3B).withValues(alpha: 0.32),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'NET WORTH / TOTAL BALANCE',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                color: const Color(0xFFA7F3D0).withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () {
                                FeedbackService.tapLight();
                                setState(() => _showBalance = !_showBalance);
                              },
                              child: AppIcon(_showBalance ? 'Eye' : 'EyeOff', size: 15, color: const Color(0xFFA7F3D0)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showBalance ? formatMoney(analytics.netBalance, currency) : '••••••••',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(fontSize: 11, color: const Color(0xFFA7F3D0).withValues(alpha: 0.78)),
                            children: [
                              TextSpan(text: 'Across ${st.accounts.length} accounts • Savings Rate: '),
                              TextSpan(
                                text: '${analytics.savingsRate}%',
                                style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF6EE7B7)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openCustomizeSheet(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const AppIcon('SlidersHorizontal', size: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
                ),
                child: Row(
                  children: [
                    _HeroMetricTile(
                      icon: 'ArrowDownLeft',
                      label: 'Income',
                      labelColor: const Color(0xFF6EE7B7),
                      value: _showBalance ? formatMoney(analytics.monthIncome, currency, true) : '••••',
                    ),
                    const SizedBox(width: 8),
                    _HeroMetricTile(
                      icon: 'ArrowUpRight',
                      label: 'Expense',
                      labelColor: const Color(0xFFFDA4AF),
                      value: _showBalance ? formatMoney(analytics.monthExpense, currency, true) : '••••',
                    ),
                    const SizedBox(width: 8),
                    _HeroMetricTile(
                      icon: 'Target',
                      label: 'Net Saved',
                      labelColor: const Color(0xFF7DD3FC),
                      value: _showBalance ? formatMoney(analytics.monthIncome - analytics.monthExpense, currency, true) : '••••',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ...st.widgetOrder.where((w) => w.visible).map((w) {
          final widgetNode = _buildWidget(w.id, ctrl, analytics);
          if (widgetNode == null) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.only(bottom: 14), child: widgetNode);
        }),
      ],
    );
  }
}

class _HeroMetricTile extends StatelessWidget {
  final String icon;
  final String label;
  final Color labelColor;
  final String value;

  const _HeroMetricTile({
    required this.icon,
    required this.label,
    required this.labelColor,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppIcon(icon, size: 13, color: labelColor),
                const SizedBox(width: 4),
                Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: labelColor))),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final Widget child;
  const _DashboardCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.border),
      ),
      child: child,
    );
  }
}

// ============================================================================
// 11. TRANSACTIONS SCREEN (3-FIELD CARDS + TAP-TO-OPEN DETAILS SHEET)
// ============================================================================

class TransactionsScreen extends StatefulWidget {
  final void Function(String type, [TransactionModel? tx]) onOpenTxModal;

  const TransactionsScreen({super.key, required this.onOpenTxModal});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _search = '';
  String _typeFilter = 'all';
  String _catFilter = 'all';
  String _accFilter = 'all';
  String _sortBy = 'date_desc';
  bool _showFilters = false;
  bool _selectMode = false;
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetailsSheet(BuildContext context, TransactionModel tx) {
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;
    final cat = st.categories.where((c) => c.id == tx.categoryId).firstOrNull;
    final acc = st.accounts.where((a) => a.id == tx.accountId).firstOrNull;
    final toAcc = tx.toAccountId != null ? st.accounts.where((a) => a.id == tx.toAccountId).firstOrNull : null;
    final mainTitle = tx.notes.isNotEmpty
        ? tx.notes
        : (tx.type == 'transfer' ? 'Account Transfer' : (cat?.name ?? 'Transaction'));

    showAppBottomSheet(
      context: context,
      title: 'Transaction Details',
      subtitle: formatDateDisplay(tx.date, st.settings.dateFormat),
      builder: (ctx) {
        final tokens = ctx.tokens;
        final amtColor = tx.type == 'income'
            ? tokens.income
            : tx.type == 'transfer'
                ? tokens.transfer
                : tokens.expense;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tokens.elevatedCardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: tokens.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: tokens.cardBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: tokens.border),
                        ),
                        child: Text(
                          tx.type.toUpperCase(),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tokens.textSecondary),
                        ),
                      ),
                      Text(
                        '${tx.type == 'income' ? '+' : tx.type == 'expense' ? '-' : ''}${formatMoney(tx.amount, currency)}',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: amtColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    mainTitle,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: tokens.textPrimary, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _DetailCell(
                    label: 'Category & Subcategory',
                    value: tx.type == 'transfer'
                        ? 'Account Transfer'
                        : '${cat?.name ?? 'General'}${tx.subcategory.isNotEmpty ? ' • ${tx.subcategory}' : ''}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DetailCell(
                    label: tx.type == 'transfer' ? 'From → To Account' : 'Account',
                    value: tx.type == 'transfer' ? '${acc?.name ?? ''} → ${toAcc?.name ?? ''}' : (acc?.name ?? 'N/A'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DetailCell(label: 'Payment Mode', value: tx.paymentMethod),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DetailCell(
                    label: 'Date & Time',
                    value: '${formatDateDisplay(tx.date, st.settings.dateFormat)}${tx.time.isNotEmpty ? ' • ${tx.time}' : ''}',
                  ),
                ),
              ],
            ),

            if (tx.recurring || tx.tags.isNotEmpty || (tx.receiptBase64 != null && tx.receiptBase64!.isNotEmpty)) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (tx.recurring)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: tokens.indigoSoft, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon('Repeat', size: 13, color: tokens.indigo),
                          const SizedBox(width: 5),
                          Text('Recurring Monthly', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: tokens.indigo)),
                        ],
                      ),
                    ),
                  ...tx.tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(12)),
                        child: Text('#$tag', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: tokens.textSecondary)),
                      )),
                  if (tx.receiptBase64 != null && tx.receiptBase64!.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        showAppBottomSheet(
                          context: ctx,
                          title: 'Attached Receipt',
                          builder: (_) => ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(base64Decode(tx.receiptBase64!), fit: BoxFit.contain),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: tokens.accentSoft, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon('ImageIcon', size: 13, color: tokens.accent),
                            const SizedBox(width: 5),
                            Text('View Receipt', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: tokens.accent)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],

            const SizedBox(height: 16),
            Divider(height: 1, color: tokens.border),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _ActionPillButton(
                    icon: 'Edit3',
                    label: 'Edit',
                    bg: tokens.elevatedCardBg,
                    fg: tokens.textPrimary,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      widget.onOpenTxModal(tx.type, tx);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionPillButton(
                    icon: 'Copy',
                    label: 'Duplicate',
                    bg: tokens.indigoSoft,
                    fg: tokens.indigo,
                    onTap: () {
                      ctrl.duplicateTransaction(tx.id);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionPillButton(
                    icon: 'Trash2',
                    label: 'Delete',
                    bg: tokens.expenseSoft,
                    fg: tokens.expense,
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final ok = await showConfirmDeleteDialog(
                        context: context,
                        message: 'Are you sure you want to permanently delete this transaction? This action cannot be undone and will revert its impact on your account balances.',
                      );
                      if (ok) ctrl.deleteTransactions([tx.id]);
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;

    final q = _search.trim().toLowerCase();
    final filtered = st.transactions.where((tx) {
      if (_typeFilter != 'all' && tx.type != _typeFilter) return false;
      if (_catFilter != 'all' && tx.categoryId != _catFilter) return false;
      if (_accFilter != 'all' && tx.accountId != _accFilter && tx.toAccountId != _accFilter) return false;
      if (q.isNotEmpty) {
        final cat = st.categories.where((c) => c.id == tx.categoryId).firstOrNull;
        final acc = st.accounts.where((a) => a.id == tx.accountId).firstOrNull;
        final hay = '${tx.notes} ${cat?.name ?? ''} ${tx.subcategory} ${acc?.name ?? ''} ${tx.tags.join(' ')}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (_sortBy == 'date_desc') return '${b.date}${b.time}'.compareTo('${a.date}${a.time}');
        if (_sortBy == 'date_asc') return '${a.date}${a.time}'.compareTo('${b.date}${b.time}');
        if (_sortBy == 'amount_desc') return b.amount.compareTo(a.amount);
        if (_sortBy == 'amount_asc') return a.amount.compareTo(b.amount);
        return 0;
      });

    double inflow = 0;
    double outflow = 0;
    for (final tx in filtered) {
      if (tx.type == 'income') inflow += tx.amount;
      if (tx.type == 'expense') outflow += tx.amount;
    }
    final net = inflow - outflow;
    final activeFilterCount = [_catFilter != 'all', _accFilter != 'all', _sortBy != 'date_desc'].where((e) => e).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF064E3B)],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FILTERED NET CASHFLOW',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${net >= 0 ? '+' : ''}${formatMoney(net, currency)}',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: net >= 0 ? const Color(0xFF34D399) : const Color(0xFFFB7185),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _MiniFlowBox(label: 'Inflow', color: const Color(0xFF6EE7B7), val: formatMoney(inflow, currency, true)),
                  const SizedBox(width: 8),
                  _MiniFlowBox(label: 'Outflow', color: const Color(0xFFFDA4AF), val: formatMoney(outflow, currency, true)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _search = v),
                      style: TextStyle(fontSize: 13, color: tokens.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search title, category, #tag...',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(11),
                          child: AppIcon('Search', size: 16, color: tokens.textMuted),
                        ),
                        suffixIcon: _search.isNotEmpty
                            ? IconButton(
                                icon: AppIcon('X', size: 15, color: tokens.textMuted),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _search = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() => _showFilters = !_showFilters);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: (_showFilters || activeFilterCount > 0) ? tokens.accentSoft : tokens.elevatedCardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: (_showFilters || activeFilterCount > 0) ? tokens.accent.withValues(alpha: 0.4) : tokens.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          AppIcon('SlidersHorizontal', size: 15, color: (_showFilters || activeFilterCount > 0) ? tokens.accent : tokens.textPrimary),
                          const SizedBox(width: 5),
                          Text(
                            'Filter',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: (_showFilters || activeFilterCount > 0) ? tokens.accent : tokens.textPrimary,
                            ),
                          ),
                          if (activeFilterCount > 0) ...[
                            const SizedBox(width: 5),
                            Container(
                              width: 16,
                              height: 16,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: tokens.accent, shape: BoxShape.circle),
                              child: Text('$activeFilterCount', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() {
                        _selectMode = !_selectMode;
                        _selectedIds.clear();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
                      decoration: BoxDecoration(
                        color: _selectMode ? const Color(0xFFF59E0B) : tokens.elevatedCardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _selectMode ? const Color(0xFFF59E0B) : tokens.border),
                      ),
                      child: Text(
                        _selectMode ? 'Done' : 'Select',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _selectMode ? const Color(0xFF0F172A) : tokens.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final pill in [('all', 'All'), ('expense', 'Expense'), ('income', 'Income'), ('transfer', 'Transfer')])
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: GestureDetector(
                                onTap: () {
                                  FeedbackService.selection();
                                  setState(() => _typeFilter = pill.$1);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: _typeFilter == pill.$1 ? tokens.textPrimary : tokens.elevatedCardBg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    pill.$2,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: _typeFilter == pill.$1 ? tokens.cardBg : tokens.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'item' : 'items'}',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: tokens.textMuted),
                  ),
                ],
              ),

              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: !_showFilters
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: _catFilter,
                              isExpanded: true,
                              items: [
                                const DropdownMenuItem(value: 'all', child: Text('Category: All')),
                                ...st.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                              ],
                              onChanged: (v) => setState(() => _catFilter = v ?? 'all'),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _accFilter,
                              isExpanded: true,
                              items: [
                                const DropdownMenuItem(value: 'all', child: Text('Account: All')),
                                ...st.accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
                              ],
                              onChanged: (v) => setState(() => _accFilter = v ?? 'all'),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _sortBy,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(value: 'date_desc', child: Text('Sort: Newest First')),
                                DropdownMenuItem(value: 'date_asc', child: Text('Sort: Oldest First')),
                                DropdownMenuItem(value: 'amount_desc', child: Text('Sort: Highest Amount')),
                                DropdownMenuItem(value: 'amount_asc', child: Text('Sort: Lowest Amount')),
                              ],
                              onChanged: (v) => setState(() => _sortBy = v ?? 'date_desc'),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_selectedIds.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Text('${_selectedIds.length} selected', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                const Spacer(),
                GestureDetector(
                  onTap: () async {
                    final ok = await showConfirmDeleteDialog(
                      context: context,
                      message: 'Are you sure you want to permanently delete ${_selectedIds.length} transaction(s)? This action cannot be undone.',
                    );
                    if (ok) {
                      ctrl.deleteTransactions(_selectedIds.toList());
                      setState(() {
                        _selectedIds.clear();
                        _selectMode = false;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: tokens.expense, borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      children: [
                        AppIcon('Trash2', size: 14, color: Colors.white),
                        SizedBox(width: 5),
                        Text('Delete', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() {
                    _selectedIds.clear();
                    _selectMode = false;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: const Text('Cancel', style: TextStyle(fontSize: 12, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                  child: AppIcon('Receipt', size: 24, color: tokens.textMuted),
                ),
                const SizedBox(height: 12),
                Text('No transactions found', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 4),
                Text('Try adjusting filters or tap + to add a new transaction.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: tokens.textMuted)),
              ],
            ),
          )
        else
          ...filtered.map((tx) {
            final cat = st.categories.where((c) => c.id == tx.categoryId).firstOrNull;
            final isSelected = _selectedIds.contains(tx.id);
            final mainTitle = tx.notes.isNotEmpty
                ? tx.notes
                : (tx.type == 'transfer' ? 'Account Transfer' : (cat?.name ?? 'Transaction'));

            final pillBg = tx.type == 'income'
                ? tokens.incomeSoft
                : tx.type == 'transfer'
                    ? tokens.transferSoft
                    : tokens.expenseSoft;
            final pillFg = tx.type == 'income'
                ? tokens.income
                : tx.type == 'transfer'
                    ? tokens.transfer
                    : tokens.expense;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressScaleCard(
                onTap: () {
                  FeedbackService.tapLight();
                  if (_selectMode) {
                    setState(() {
                      if (isSelected) {
                        _selectedIds.remove(tx.id);
                      } else {
                        _selectedIds.add(tx.id);
                      }
                    });
                  } else {
                    _openDetailsSheet(context, tx);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? tokens.accentSoft.withValues(alpha: 0.4) : tokens.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? tokens.accent : tokens.border,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectMode)
                        Padding(
                          padding: const EdgeInsets.only(right: 10, top: 2),
                          child: AppIcon(
                            isSelected ? 'CheckSquare' : 'Square',
                            size: 19,
                            color: isSelected ? tokens.accent : tokens.textMuted,
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mainTitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: tokens.textPrimary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatDateDisplay(tx.date, st.settings.dateFormat),
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: tokens.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: pillFg.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          '${tx.type == 'income' ? '+' : tx.type == 'expense' ? '-' : ''}${formatMoney(tx.amount, currency)}',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: pillFg),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MiniFlowBox extends StatelessWidget {
  final String label;
  final Color color;
  final String val;
  const _MiniFlowBox({required this.label, required this.color, required this.val});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          Text(val, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }
}

class _DetailCell extends StatelessWidget {
  final String label;
  final String value;
  const _DetailCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10.5, color: tokens.textMuted)),
          const SizedBox(height: 3),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
        ],
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 12. BUDGET PLANNER SCREEN
// ============================================================================

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late TextEditingController _monthlyCtrl;
  late TextEditingController _weeklyCtrl;
  late TextEditingController _dailyCtrl;
  Map<String, double> _catBudgets = {};
  bool _synced = false;

  @override
  void initState() {
    super.initState();
    _monthlyCtrl = TextEditingController();
    _weeklyCtrl = TextEditingController();
    _dailyCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_synced) return;
    _synced = true;
    final b = AppScope.of(context).state.budgets;
    _monthlyCtrl.text = b.monthlyTotal.toStringAsFixed(0);
    _weeklyCtrl.text = b.weeklyLimit.toStringAsFixed(0);
    _dailyCtrl.text = b.dailyLimit.toStringAsFixed(0);
    _catBudgets = Map<String, double>.from(b.categoryBudgets);
  }

  @override
  void dispose() {
    _monthlyCtrl.dispose();
    _weeklyCtrl.dispose();
    _dailyCtrl.dispose();
    super.dispose();
  }

  void _apply503020() {
    FeedbackService.success();
    final ctrl = AppScope.of(context);
    final analytics = ctrl.computeAnalytics();
    final expenseCats = ctrl.state.categories.where((c) => c.type == 'expense').toList();
    final baseIncome = analytics.monthIncome > 0 ? analytics.monthIncome : 100000.0;
    final needsTotal = (baseIncome * 0.5).roundToDouble();
    final wantsTotal = (baseIncome * 0.3).roundToDouble();
    final spendable = needsTotal + wantsTotal;

    final needsCats = expenseCats.where((c) => c.bucket == 'needs').toList();
    final wantsCats = expenseCats.where((c) => c.bucket != 'needs').toList();
    final next = <String, double>{};
    for (final c in needsCats) {
      next[c.id] = (needsTotal / math.max(1, needsCats.length)).roundToDouble();
    }
    for (final c in wantsCats) {
      next[c.id] = (wantsTotal / math.max(1, wantsCats.length)).roundToDouble();
    }

    setState(() {
      _monthlyCtrl.text = spendable.toStringAsFixed(0);
      _weeklyCtrl.text = (spendable / 4).round().toString();
      _dailyCtrl.text = (spendable / 30).round().toString();
      _catBudgets = next;
    });
    ctrl.notify('Applied 50/30/20 rule based on ${formatMoney(baseIncome, ctrl.state.settings.currency)} income.');
  }

  void _applyZeroBased() {
    FeedbackService.success();
    final ctrl = AppScope.of(context);
    final total = double.tryParse(_monthlyCtrl.text) ?? 0;
    if (total <= 0) return;
    const weights = {
      'cat_housing': 0.35,
      'cat_food': 0.18,
      'cat_bills': 0.10,
      'cat_transport': 0.10,
      'cat_shopping': 0.10,
      'cat_health': 0.06,
      'cat_subscriptions': 0.04,
      'cat_entertainment': 0.07,
    };
    final next = <String, double>{};
    for (final c in ctrl.state.categories.where((c) => c.type == 'expense')) {
      next[c.id] = (total * (weights[c.id] ?? 0)).roundToDouble();
    }
    setState(() => _catBudgets = next);
    ctrl.notify('Zero-Based Budget allocated 100% of your monthly budget.');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final analytics = ctrl.computeAnalytics();
    final currency = st.settings.currency;
    final currSymbol = kCurrencies[currency]?.symbol ?? '₹';

    final expenseCats = st.categories.where((c) => c.type == 'expense').toList();
    final allocated = _catBudgets.values.fold<double>(0, (s, v) => s + v);
    final totalNum = double.tryParse(_monthlyCtrl.text) ?? 0;
    final unallocated = totalNum - allocated;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Smart Budget Planner', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        Text(
                          st.settings.budgetRollover ? 'Rollover Active: Unspent carries forward' : 'Standard monthly reset cycle',
                          style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _apply503020,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: tokens.indigoSoft, borderRadius: BorderRadius.circular(12)),
                        child: Text('50/30/20 Rule', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.indigo)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: _applyZeroBased,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: tokens.accentSoft, borderRadius: BorderRadius.circular(12)),
                        child: Text('Zero-Based', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.accent)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _LimitBox(label: 'MONTHLY LIMIT', ctrl: _monthlyCtrl, onChanged: () => setState(() {}))),
                  const SizedBox(width: 8),
                  Expanded(child: _LimitBox(label: 'WEEKLY LIMIT', ctrl: _weeklyCtrl)),
                  const SizedBox(width: 8),
                  Expanded(child: _LimitBox(label: 'DAILY LIMIT', ctrl: _dailyCtrl)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Allocated: ${formatMoney(allocated, currency)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: tokens.textSecondary)),
                    Text(
                      unallocated < 0
                          ? 'Over by ${formatMoney(unallocated.abs(), currency)}'
                          : 'Unallocated: ${formatMoney(unallocated, currency)}',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: unallocated < 0 ? tokens.expense : tokens.accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ctrl.updateBudgets(BudgetPlan(
                      monthlyTotal: math.max(0.0, double.tryParse(_monthlyCtrl.text) ?? 0),
                      weeklyLimit: math.max(0.0, double.tryParse(_weeklyCtrl.text) ?? 0),
                      dailyLimit: math.max(0.0, double.tryParse(_dailyCtrl.text) ?? 0),
                      categoryBudgets: _catBudgets,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Save Budget Plan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('Category Budgets & Alerts', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
        ),
        ...expenseCats.map((cat) {
          final limit = _catBudgets[cat.id] ?? 0;
          final spent = analytics.monthExpenseByCategory[cat.id] ?? 0;
          final pct = limit > 0 ? math.min(100, ((spent / limit) * 100).round()) : 0;
          final isOver = limit > 0 && spent > limit;
          final isWarn = limit > 0 && spent >= limit * 0.8 && !isOver;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isOver
                    ? tokens.expense
                    : isWarn
                        ? tokens.warning
                        : tokens.border,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(cat.colorHex).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: AppIcon(cat.icon, size: 17, color: Color(cat.colorHex))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                              ),
                              if (isOver)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: tokens.expenseSoft, borderRadius: BorderRadius.circular(6)),
                                  child: Text('Exceeded', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: tokens.expense)),
                                ),
                              if (isWarn)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: tokens.warningSoft, borderRadius: BorderRadius.circular(6)),
                                  child: Text('80%+ Alert', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: tokens.warning)),
                                ),
                            ],
                          ),
                          Text(
                            'Spent ${formatMoney(spent, currency)}${limit > 0 ? ' • Left ${formatMoney(math.max(0.0, limit - spent), currency)}' : ''}',
                            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 96,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: tokens.elevatedCardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Row(
                        children: [
                          Text(currSymbol, style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                          Expanded(
                            child: TextFormField(
                              initialValue: limit > 0 ? limit.toStringAsFixed(0) : '',
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.textPrimary),
                              decoration: const InputDecoration(
                                hintText: 'No cap',
                                filled: false,
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 4),
                              ),
                              onChanged: (v) {
                                setState(() {
                                  _catBudgets[cat.id] = double.tryParse(v) ?? 0;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (limit > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: pct / 100.0,
                      minHeight: 7,
                      backgroundColor: tokens.elevatedCardBg,
                      valueColor: AlwaysStoppedAnimation(
                        isOver ? tokens.expense : isWarn ? tokens.warning : tokens.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _LimitBox extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final VoidCallback? onChanged;
  const _LimitBox({required this.label, required this.ctrl, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: tokens.textMuted)),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => onChanged?.call(),
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary),
            decoration: const InputDecoration(
              filled: false,
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 4),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 13. FINANCIAL ANALYTICS SCREEN
// ============================================================================

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'this_month';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final analytics = ctrl.computeAnalytics();
    final currency = st.settings.currency;
    final fyInfo = getIndianFinancialYearRange();

    final now = DateTime.now();
    final curMonthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final threeMonthsAgo = getRelativeDateStr(-90);

    final txns = st.transactions.where((tx) {
      if (_period == 'this_month') return tx.date.startsWith(curMonthPrefix);
      if (_period == 'last_3m') return tx.date.compareTo(threeMonthsAgo) >= 0;
      if (_period == 'fy') return tx.date.compareTo(fyInfo.start) >= 0 && tx.date.compareTo(fyInfo.end) <= 0;
      return true;
    }).toList();

    final income = txns.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount);
    final expense = txns.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount);
    final savings = income - expense;
    final rate = income > 0 ? ((savings / income) * 100).round() : 0;

    final byCat = <String, double>{};
    final byAcc = <String, double>{};
    for (final t in txns.where((t) => t.type == 'expense')) {
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
      byAcc[t.accountId] = (byAcc[t.accountId] ?? 0) + t.amount;
    }

    final catList = byCat.entries.map((e) {
      final cat = st.categories.where((c) => c.id == e.key).firstOrNull;
      return CategorySlice(id: e.key, name: cat?.name ?? 'Other', colorHex: cat?.colorHex ?? 0xFF64748B, amount: e.value);
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final topExpenses = txns.where((t) => t.type == 'expense').toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    int score = 50;
    if (rate >= 30) {
      score += 25;
    } else if (rate >= 15) {
      score += 15;
    } else if (rate > 0) {
      score += 8;
    }
    if (analytics.netBalance > 0) score += 15;
    if (st.goals.isNotEmpty) score += 10;
    score = score.clamp(10, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Financial Analytics', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        Text('Deep insights & Indian FY reporting', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      final csv = ctrl.generateCsvString();
                      Clipboard.setData(ClipboardData(text: csv));
                      ctrl.notify('CSV Report copied to clipboard (${st.transactions.length} rows)!');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          AppIcon('Download', size: 14, color: tokens.textPrimary),
                          const SizedBox(width: 5),
                          Text('CSV Report', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in [('this_month', 'This Month'), ('last_3m', 'Last 3 Months'), ('fy', fyInfo.label), ('all', 'All Time')])
                    GestureDetector(
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _period = p.$1);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                        decoration: BoxDecoration(
                          color: _period == p.$1 ? tokens.accent : tokens.elevatedCardBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          p.$2,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: _period == p.$1 ? Colors.white : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(child: _KpiTile(label: 'TOTAL INCOME', val: formatMoney(income, currency), valColor: tokens.income)),
            const SizedBox(width: 8),
            Expanded(child: _KpiTile(label: 'TOTAL EXPENSE', val: formatMoney(expense, currency), valColor: tokens.expense)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _KpiTile(label: 'NET CASHFLOW', val: formatMoney(savings, currency), valColor: tokens.textPrimary)),
            const SizedBox(width: 8),
            Expanded(child: _KpiTile(label: 'HEALTH SCORE', val: '$score / 100', valColor: tokens.indigo)),
          ],
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('6-Month Income vs Expense', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
              Text('Monthly cashflow comparison', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
              const SizedBox(height: 10),
              IncomeExpenseBarChart(data: analytics.sixMonthSeries, currency: currency),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Category Distribution', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
              Text('Selected period breakdown', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
              const SizedBox(height: 12),
              CategoryDonutChart(items: catList, currency: currency),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account-Wise Outflow', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
              const SizedBox(height: 12),
              ...st.accounts.map((acc) {
                final spent = byAcc[acc.id] ?? 0;
                final pct = expense > 0 ? ((spent / expense) * 100).round() : 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(acc.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: tokens.textPrimary)),
                          Text('${formatMoney(spent, currency)} ($pct%)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: pct / 100.0,
                          minHeight: 7,
                          backgroundColor: tokens.elevatedCardBg,
                          valueColor: AlwaysStoppedAnimation(Color(acc.colorHex)),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: tokens.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Highest Single Expenses', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
              const SizedBox(height: 10),
              if (topExpenses.isEmpty)
                Text('No expenses recorded in this period.', style: TextStyle(fontSize: 12, color: tokens.textMuted))
              else
                ...topExpenses.take(math.min(4, topExpenses.length)).map((tx) {
                  final cat = st.categories.where((c) => c.id == tx.categoryId).firstOrNull;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tx.notes.isNotEmpty ? tx.notes : (cat?.name ?? 'Expense'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                              Text(formatDateDisplay(tx.date, st.settings.dateFormat), style: TextStyle(fontSize: 11, color: tokens.textMuted)),
                            ],
                          ),
                        ),
                        Text(formatMoney(tx.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.expense)),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String val;
  final Color valColor;
  const _KpiTile({required this.label, required this.val, required this.valColor});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: tokens.textMuted)),
          const SizedBox(height: 5),
          Text(val, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: valColor)),
        ],
      ),
    );
  }
}

// ============================================================================
// 14. TOOLS HUB & 7 SPECIALIZED MODULES
// ============================================================================

class ToolsScreen extends StatelessWidget {
  final String activeTool;
  final ValueChanged<String> setActiveTool;
  final void Function(String type, [TransactionModel? tx]) onOpenTxModal;

  const ToolsScreen({
    super.key,
    required this.activeTool,
    required this.setActiveTool,
    required this.onOpenTxModal,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final analytics = ctrl.computeAnalytics();
    final currency = st.settings.currency;

    final unpaidBillsCount = st.bills.where((b) => b.status != 'paid').length;
    final activeLoansCount = st.loans.where((l) => l.paidMonths < l.tenureMonths).length;

    const toolTitles = {
      'categories': 'Manage Categories',
      'accounts': 'Accounts & Wallets',
      'bills': 'Bills & Subscriptions',
      'goals': 'Savings Goals',
      'loans': 'Loans & EMI Manager',
      'splits': 'Split Expenses',
      'calculators': 'Financial Calculators',
    };

    final gridTools = [
      (
        id: 'accounts',
        title: 'Accounts',
        subtitle: 'Banks, UPI & Cards',
        stat: '${st.accounts.length} Active',
        icon: 'Wallet',
        badgeBg: const Color(0xFFE0F2FE),
        badgeFg: const Color(0xFF0369A1),
        grad: const [Color(0xFF0EA5E9), Color(0xFF2563EB)],
      ),
      (
        id: 'bills',
        title: 'Bills & Subs',
        subtitle: 'Utilities & OTT',
        stat: unpaidBillsCount > 0 ? '$unpaidBillsCount Due' : 'All Paid',
        icon: 'Receipt',
        badgeBg: unpaidBillsCount > 0 ? const Color(0xFFFEF3C7) : const Color(0xFFD1FAE5),
        badgeFg: unpaidBillsCount > 0 ? const Color(0xFFB45309) : const Color(0xFF047857),
        grad: const [Color(0xFFF59E0B), Color(0xFFF97316)],
      ),
      (
        id: 'goals',
        title: 'Savings Goals',
        subtitle: 'Targets & Funds',
        stat: formatMoney(analytics.totalGoalSaved, currency, true),
        icon: 'Target',
        badgeBg: const Color(0xFFD1FAE5),
        badgeFg: const Color(0xFF047857),
        grad: const [Color(0xFF10B981), Color(0xFF0D9488)],
      ),
      (
        id: 'loans',
        title: 'Loans & EMI',
        subtitle: 'Debt & Prepay',
        stat: '$activeLoansCount Active',
        icon: 'Landmark',
        badgeBg: const Color(0xFFE0E7FF),
        badgeFg: const Color(0xFF4338CA),
        grad: const [Color(0xFF6366F1), Color(0xFF7C3AED)],
      ),
      (
        id: 'splits',
        title: 'Split Bills',
        subtitle: 'Trips & Flatmates',
        stat: '${st.splitGroups.length} Groups',
        icon: 'Users',
        badgeBg: const Color(0xFFFFE4E6),
        badgeFg: const Color(0xFFBE123C),
        grad: const [Color(0xFFF43F5E), Color(0xFFDB2777)],
      ),
      (
        id: 'categories',
        title: 'Categories',
        subtitle: 'Tags & Sub-items',
        stat: '${st.categories.length} Total',
        icon: 'Tag',
        badgeBg: const Color(0xFFCCFBF1),
        badgeFg: const Color(0xFF0F766E),
        grad: const [Color(0xFF14B8A6), Color(0xFF0891B2)],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (activeTool != 'hub') ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    FeedbackService.tapLight();
                    setActiveTool('hub');
                  },
                  child: Row(
                    children: [
                      AppIcon('ChevronLeft', size: 17, color: tokens.textSecondary),
                      const SizedBox(width: 4),
                      Text('All Tools', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textSecondary)),
                    ],
                  ),
                ),
                Text(
                  (toolTitles[activeTool] ?? '').toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: tokens.accent),
                ),
              ],
            ),
          ),
        ],

        if (activeTool == 'hub') ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridTools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 11,
              mainAxisSpacing: 11,
              mainAxisExtent: 144,
            ),
            itemBuilder: (context, idx) {
              final tool = gridTools[idx];
              return PressScaleCard(
                onTap: () {
                  FeedbackService.tapLight();
                  setActiveTool(tool.id);
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: tokens.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: tool.grad),
                            ),
                            child: Center(child: AppIcon(tool.icon, size: 20, color: Colors.white)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: tool.badgeBg, borderRadius: BorderRadius.circular(8)),
                            child: Text(tool.stat, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tool.badgeFg)),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tool.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                          const SizedBox(height: 2),
                          Text(tool.subtitle, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: tokens.textMuted)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          PressScaleCard(
            onTap: () {
              FeedbackService.tapLight();
              setActiveTool('calculators');
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF3B0764)],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: const Center(child: AppIcon('Calculator', size: 22, color: Color(0xFFD8B4FE))),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Financial Calculators', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFFA855F7).withValues(alpha: 0.3), borderRadius: BorderRadius.circular(6)),
                              child: const Text('6 Tools', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFE9D5FF))),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        const Text('EMI, SIP, Indian GST, Income Tax & FX', style: TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1))),
                      ],
                    ),
                  ),
                  const AppIcon('ChevronRight', size: 19, color: Color(0xFFCBD5E1)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: tokens.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('DATA', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: tokens.textMuted)),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        FeedbackService.tapLight();
                        ctrl.resetDemoData();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(11)),
                        child: Row(
                          children: [
                            AppIcon('RefreshCw', size: 13, color: tokens.textPrimary),
                            const SizedBox(width: 5),
                            Text('Demo Data', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () async {
                        final ok = await showConfirmDeleteDialog(
                          context: context,
                          message: 'Are you sure you want to permanently clear all transactions, bills, goals, and custom accounts? This action cannot be undone.',
                        );
                        if (ok) ctrl.clearAllData();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(color: tokens.expenseSoft, borderRadius: BorderRadius.circular(11)),
                        child: Row(
                          children: [
                            AppIcon('Trash2', size: 13, color: tokens.expense),
                            const SizedBox(width: 5),
                            Text('Clear All', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.expense)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        if (activeTool == 'categories') const _CategoriesModule(),
        if (activeTool == 'accounts') _AccountsModule(onOpenTxModal: onOpenTxModal),
        if (activeTool == 'bills') const _BillsModule(),
        if (activeTool == 'goals') const _GoalsModule(),
        if (activeTool == 'loans') const _LoansModule(),
        if (activeTool == 'splits') const _SplitExpensesModule(),
        if (activeTool == 'calculators') const _CalculatorsModule(),
      ],
    );
  }
}

class _CategoriesModule extends StatefulWidget {
  const _CategoriesModule();

  @override
  State<_CategoriesModule> createState() => _CategoriesModuleState();
}

class _CategoriesModuleState extends State<_CategoriesModule> {
  String _tabType = 'expense';

  void _openCategorySheet(BuildContext context, [CategoryModel? editing]) {
    final ctrl = AppScope.of(context);
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final subsCtrl = TextEditingController(text: editing != null ? editing.subs.join(', ') : 'General');
    String type = editing?.type ?? _tabType;
    String bucket = editing?.bucket ?? 'needs';

    showAppBottomSheet(
      context: context,
      title: editing != null ? 'Edit Category' : 'Add New Category',
      subtitle: 'Customize category name, type & subcategories',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final tokens = ctx.tokens;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (editing == null) ...[
                Text('Category Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: ['expense', 'income'].map((t) => Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() => type = t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: type == t ? tokens.cardBg : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                t[0].toUpperCase() + t.substring(1),
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: type == t ? tokens.textPrimary : tokens.textMuted),
                              ),
                            ),
                          ),
                        )).toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text('Category Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
              const SizedBox(height: 5),
              TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'e.g. Pet Care, Side Hustle')),
              const SizedBox(height: 12),
              if (type == 'expense') ...[
                Text('50/30/20 Budget Classification', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
                const SizedBox(height: 5),
                DropdownButtonFormField<String>(
                  initialValue: bucket,
                  items: const [
                    DropdownMenuItem(value: 'needs', child: Text('Needs (50% Essential)')),
                    DropdownMenuItem(value: 'wants', child: Text('Wants (30% Lifestyle)')),
                  ],
                  onChanged: (v) => setModalState(() => bucket = v ?? 'needs'),
                ),
                const SizedBox(height: 12),
              ],
              Text('Subcategories (comma separated)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
              const SizedBox(height: 5),
              TextField(controller: subsCtrl, decoration: const InputDecoration(hintText: 'e.g. Groceries, Dining Out')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final subs = subsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                  if (editing != null) {
                    ctrl.updateCategory(editing.id, name: nameCtrl.text.trim(), bucket: type == 'expense' ? bucket : null, subs: subs);
                  } else {
                    ctrl.addCustomCategory(name: nameCtrl.text.trim(), type: type, bucket: bucket, subs: subs);
                  }
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: Text(editing != null ? 'Update Category' : 'Create Category', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final visibleCats = st.categories.where((c) => c.type == _tabType).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Manage Categories', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        Text('Organize categories & subcategories', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openCategorySheet(context),
                    icon: const AppIcon('Plus', size: 15, color: Colors.white),
                    label: const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [('expense', 'Expense Categories'), ('income', 'Income Categories')].map((t) => Expanded(
                        child: GestureDetector(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() => _tabType = t.$1);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _tabType == t.$1 ? tokens.cardBg : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(t.$2, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _tabType == t.$1 ? tokens.textPrimary : tokens.textMuted)),
                          ),
                        ),
                      )).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...visibleCats.map((cat) {
          final usage = st.transactions.where((t) => t.categoryId == cat.id).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: tokens.border)),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Color(cat.colorHex).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
                  child: Center(child: AppIcon(cat.icon, size: 18, color: Color(cat.colorHex))),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(cat.name, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: tokens.textPrimary))),
                          if (cat.type == 'expense' && cat.bucket != null)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(6)),
                              child: Text(cat.bucket!.toUpperCase(), style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: tokens.textMuted)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(cat.subs.join(' • '), style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                      Text('$usage transaction(s)', style: TextStyle(fontSize: 10.5, color: tokens.textMuted)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openCategorySheet(context, cat),
                  icon: AppIcon('Edit3', size: 16, color: tokens.textSecondary),
                ),
                if (visibleCats.length > 1)
                  IconButton(
                    onPressed: () async {
                      final ok = await showConfirmDeleteDialog(
                        context: context,
                        message: 'Are you sure you want to permanently delete "${cat.name}"? Existing transactions will be reassigned.',
                      );
                      if (ok) ctrl.deleteCategory(cat.id);
                    },
                    icon: AppIcon('Trash2', size: 16, color: tokens.expense),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _AccountsModule extends StatelessWidget {
  final void Function(String type, [TransactionModel? tx]) onOpenTxModal;
  const _AccountsModule({required this.onOpenTxModal});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Connected Accounts', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    Text('Cash, Bank, UPI, Cards & Wallets', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => onOpenTxModal('transfer'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(color: tokens.indigoSoft, borderRadius: BorderRadius.circular(11)),
                  child: Text('Transfer', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.indigo)),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  final nameCtrl = TextEditingController();
                  final instCtrl = TextEditingController();
                  final balCtrl = TextEditingController();
                  String type = 'Bank Account';
                  showAppBottomSheet(
                    context: context,
                    title: 'Add Financial Account',
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setS) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Account Name')),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            initialValue: type,
                            items: ['Bank Account', 'Savings Account', 'UPI Account', 'Credit Card', 'Debit Card', 'Cash', 'Digital Wallet']
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: (v) => setS(() => type = v ?? type),
                          ),
                          const SizedBox(height: 10),
                          TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Bank / UPI Handle / Last 4 Digits')),
                          const SizedBox(height: 10),
                          TextField(controller: balCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Opening Balance')),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () {
                              if (nameCtrl.text.trim().isEmpty) return;
                              ctrl.addAccount(
                                name: nameCtrl.text.trim(),
                                type: type,
                                institution: instCtrl.text.trim().isEmpty ? type : instCtrl.text.trim(),
                                openingBalance: double.tryParse(balCtrl.text) ?? 0,
                              );
                              Navigator.of(ctx).pop();
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                            child: const Text('Create Account', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(color: tokens.accent, borderRadius: BorderRadius.circular(11)),
                  child: const Row(
                    children: [
                      AppIcon('Plus', size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Account', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...st.accounts.map((acc) {
          final txCount = st.transactions.where((t) => t.accountId == acc.id || t.toAccountId == acc.id).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(8)),
                      child: Text(acc.type, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
                    ),
                    if (st.accounts.length > 1)
                      GestureDetector(
                        onTap: () async {
                          final ok = await showConfirmDeleteDialog(
                            context: context,
                            message: 'Are you sure you want to permanently delete "${acc.name}"?',
                          );
                          if (ok) ctrl.deleteAccount(acc.id);
                        },
                        child: AppIcon('Trash2', size: 16, color: tokens.textMuted),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(acc.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                Text(acc.institution, style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                const SizedBox(height: 10),
                Text(
                  formatMoney(acc.balance, currency),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: acc.balance < 0 ? tokens.expense : tokens.textPrimary),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: tokens.border),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$txCount transactions', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                    GestureDetector(
                      onTap: () {
                        final balCtrl = TextEditingController(text: acc.balance.toStringAsFixed(0));
                        showAppBottomSheet(
                          context: context,
                          title: 'Balance Reconciliation',
                          subtitle: acc.name,
                          builder: (ctx) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Enter your actual statement balance. ArthaFlow will log an adjustment transaction automatically.', style: TextStyle(fontSize: 12, color: tokens.textSecondary)),
                              const SizedBox(height: 12),
                              TextField(controller: balCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Actual Statement Balance')),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                onPressed: () {
                                  ctrl.reconcileAccount(acc.id, double.tryParse(balCtrl.text) ?? acc.balance);
                                  Navigator.of(ctx).pop();
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                child: const Text('Reconcile & Adjust', style: TextStyle(fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Text('Reconcile Balance', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.accent)),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _BillsModule extends StatelessWidget {
  const _BillsModule();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;
    final totalCommitment = st.bills.fold<double>(0, (s, b) => s + b.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bills & Subscriptions', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    Text('Monthly Commitment: ${formatMoney(totalCommitment, currency)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: tokens.textSecondary)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final nameCtrl = TextEditingController();
                  final amtCtrl = TextEditingController();
                  String dueDate = getRelativeDateStr(5);
                  String catId = 'cat_bills';
                  String freq = 'Monthly';
                  showAppBottomSheet(
                    context: context,
                    title: 'Add Bill or Subscription',
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setS) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Bill / Subscription Name')),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount'))),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    final picked = await pickAppDate(ctx, currentDateStr: dueDate);
                                    if (picked != null) setS(() => dueDate = picked);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                    decoration: BoxDecoration(color: tokens.inputBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: tokens.border)),
                                    child: Text(formatDateDisplay(dueDate, st.settings.dateFormat), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: catId,
                                  items: const [
                                    DropdownMenuItem(value: 'cat_bills', child: Text('Utility Bill')),
                                    DropdownMenuItem(value: 'cat_subscriptions', child: Text('Subscription')),
                                    DropdownMenuItem(value: 'cat_housing', child: Text('Rent')),
                                  ],
                                  onChanged: (v) => setS(() => catId = v ?? catId),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: freq,
                                  items: ['Monthly', 'Quarterly', 'Yearly'].map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                                  onChanged: (v) => setS(() => freq = v ?? freq),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () {
                              final amt = double.tryParse(amtCtrl.text) ?? 0;
                              if (nameCtrl.text.trim().isEmpty || amt <= 0) return;
                              ctrl.addBill(
                                name: nameCtrl.text.trim(),
                                amount: amt,
                                dueDate: dueDate,
                                categoryId: catId,
                                frequency: freq,
                                accountId: st.accounts.firstOrNull?.id ?? '',
                              );
                              Navigator.of(ctx).pop();
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                            child: const Text('Save Recurring Bill', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                icon: const AppIcon('Plus', size: 15, color: Colors.white),
                label: const Text('Add Bill', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...st.bills.map((bill) {
          final isPaid = bill.status == 'paid';
          final isOverdue = bill.status == 'overdue';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: tokens.border)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(bill.name, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: tokens.textPrimary))),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isPaid ? tokens.incomeSoft : isOverdue ? tokens.expenseSoft : tokens.warningSoft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              bill.status.toUpperCase(),
                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: isPaid ? tokens.income : isOverdue ? tokens.expense : tokens.warning),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('Due: ${formatDateDisplay(bill.dueDate, st.settings.dateFormat)} • ${bill.frequency}', style: TextStyle(fontSize: 11, color: tokens.textMuted)),
                    ],
                  ),
                ),
                Text(formatMoney(bill.amount, currency), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                if (!isPaid) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => ctrl.payBill(bill.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(color: tokens.accent, borderRadius: BorderRadius.circular(10)),
                      child: const Text('Pay', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
                ],
                IconButton(
                  onPressed: () async {
                    final ok = await showConfirmDeleteDialog(
                      context: context,
                      message: 'Are you sure you want to permanently delete "${bill.name}"?',
                    );
                    if (ok) ctrl.deleteBill(bill.id);
                  },
                  icon: AppIcon('Trash2', size: 15, color: tokens.textMuted),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _GoalsModule extends StatelessWidget {
  const _GoalsModule();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Financial Goals', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    Text('Build emergency funds & milestones', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final nameCtrl = TextEditingController();
                  final descCtrl = TextEditingController();
                  final targetCtrl = TextEditingController();
                  String targetDate = getRelativeDateStr(180);
                  showAppBottomSheet(
                    context: context,
                    title: 'Create Savings Goal',
                    builder: (ctx) => StatefulBuilder(
                      builder: (ctx, setS) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Goal Name')),
                          const SizedBox(height: 10),
                          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target Amount'))),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    final picked = await pickAppDate(ctx, currentDateStr: targetDate);
                                    if (picked != null) setS(() => targetDate = picked);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                    decoration: BoxDecoration(color: tokens.inputBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: tokens.border)),
                                    child: Text(formatDateDisplay(targetDate, st.settings.dateFormat), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () {
                              final tAmt = double.tryParse(targetCtrl.text) ?? 0;
                              if (nameCtrl.text.trim().isEmpty || tAmt <= 0) return;
                              ctrl.addGoal(name: nameCtrl.text.trim(), description: descCtrl.text.trim(), targetAmount: tAmt, targetDate: targetDate);
                              Navigator.of(ctx).pop();
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                            child: const Text('Create Goal', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                icon: const AppIcon('Plus', size: 15, color: Colors.white),
                label: const Text('New Goal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...st.goals.map((g) {
          final pct = math.min(100, ((g.currentAmount / math.max(1.0, g.targetAmount)) * 100).round());
          final completed = g.currentAmount >= g.targetAmount;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(child: Text(g.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary))),
                              if (completed) ...[
                                const SizedBox(width: 6),
                                const AppIcon('Award', size: 16, color: Color(0xFFF59E0B)),
                              ],
                            ],
                          ),
                          Text(
                            g.description.isNotEmpty ? g.description : 'Target by ${formatDateDisplay(g.targetDate, st.settings.dateFormat)}',
                            style: TextStyle(fontSize: 11.5, color: tokens.textMuted),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final ok = await showConfirmDeleteDialog(
                          context: context,
                          message: 'Are you sure you want to permanently delete the goal "${g.name}"?',
                        );
                        if (ok) ctrl.deleteGoal(g.id);
                      },
                      child: AppIcon('Trash2', size: 16, color: tokens.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatMoney(g.currentAmount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.accent)),
                    Text('$pct% of ${formatMoney(g.targetAmount, currency)}', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(value: pct / 100.0, minHeight: 9, backgroundColor: tokens.elevatedCardBg, valueColor: AlwaysStoppedAnimation(Color(g.colorHex))),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _openFundSheet(context, ctrl, g, true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: tokens.accentSoft, borderRadius: BorderRadius.circular(12)),
                          child: Text('+ Contribute', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.accent)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _openFundSheet(context, ctrl, g, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(12)),
                        child: Text('Withdraw', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: tokens.textSecondary)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _openFundSheet(BuildContext context, AppController ctrl, GoalModel goal, bool isAdd) {
    final amtCtrl = TextEditingController();
    showAppBottomSheet(
      context: context,
      title: isAdd ? 'Add Contribution' : 'Withdraw Funds',
      subtitle: goal.name,
      builder: (ctx) {
        final tokens = ctx.tokens;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: amtCtrl, autofocus: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(amtCtrl.text) ?? 0;
                if (val <= 0) return;
                ctrl.contributeGoal(goal.id, isAdd ? val : -val);
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text(isAdd ? 'Confirm Deposit' : 'Confirm Withdrawal', style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }
}

class _LoansModule extends StatefulWidget {
  const _LoansModule();

  @override
  State<_LoansModule> createState() => _LoansModuleState();
}

class _LoansModuleState extends State<_LoansModule> {
  double _extraPrepay = 5000;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Loans & EMI Tracker', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    Text('Track balances & prepayments', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final nameCtrl = TextEditingController();
                  final lenderCtrl = TextEditingController();
                  final pCtrl = TextEditingController();
                  final rCtrl = TextEditingController(text: '9.5');
                  final nCtrl = TextEditingController(text: '36');
                  showAppBottomSheet(
                    context: context,
                    title: 'Add Loan / EMI',
                    builder: (ctx) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Loan Name')),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: pCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Principal'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: rCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Rate (% p.a.)'))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: nCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tenure (Months)'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: lenderCtrl, decoration: const InputDecoration(labelText: 'Lender / Bank'))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: () {
                            final p = double.tryParse(pCtrl.text) ?? 0;
                            final r = double.tryParse(rCtrl.text) ?? 0;
                            final n = int.tryParse(nCtrl.text) ?? 0;
                            if (nameCtrl.text.trim().isEmpty || p <= 0 || n <= 0) return;
                            final emiRes = calculateEMI(p, r, n);
                            ctrl.addLoan(
                              name: nameCtrl.text.trim(),
                              lender: lenderCtrl.text.trim().isEmpty ? 'Bank Loan' : lenderCtrl.text.trim(),
                              principal: p,
                              annualRate: r,
                              tenureMonths: n,
                              emi: emiRes.emi.roundToDouble(),
                            );
                            Navigator.of(ctx).pop();
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          child: const Text('Add Loan', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const AppIcon('Plus', size: 15, color: Colors.white),
                label: const Text('Add Loan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...st.loans.map((loan) {
          final calc = calculateEMI(loan.principal, loan.annualRate, loan.tenureMonths);
          final remMonths = math.max(0, loan.tenureMonths - loan.paidMonths);
          final outstanding = ((loan.principal / loan.tenureMonths) * remMonths).roundToDouble();
          final pctPaid = math.min(100, ((loan.paidMonths / loan.tenureMonths) * 100).round());

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(loan.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                          Text('${loan.lender} • ${loan.annualRate}% p.a. • ${loan.tenureMonths} mo', style: TextStyle(fontSize: 11, color: tokens.textMuted)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final ok = await showConfirmDeleteDialog(
                          context: context,
                          message: 'Are you sure you want to permanently delete "${loan.name}"?',
                        );
                        if (ok) ctrl.deleteLoan(loan.id);
                      },
                      child: AppIcon('Trash2', size: 16, color: tokens.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(child: _LoanStat(label: 'Monthly EMI', val: formatMoney(loan.emi, currency), color: tokens.textPrimary)),
                      Expanded(child: _LoanStat(label: 'Outstanding', val: formatMoney(outstanding, currency), color: tokens.expense)),
                      Expanded(child: _LoanStat(label: 'Total Interest', val: formatMoney(calc.totalInterest, currency), color: tokens.textPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${loan.paidMonths} of ${loan.tenureMonths} EMIs paid', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                    Text('$pctPaid%', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.accent)),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(value: pctPaid / 100.0, minHeight: 7, backgroundColor: tokens.elevatedCardBg, valueColor: AlwaysStoppedAnimation(tokens.indigo)),
                ),
                if (remMonths > 0) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => ctrl.recordLoanPayment(loan.id),
                      style: ElevatedButton.styleFrom(backgroundColor: tokens.indigoSoft, foregroundColor: tokens.indigo, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: Text('Record Monthly EMI (${formatMoney(loan.emi, currency)})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
        if (st.loans.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.accentSoft,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: tokens.accent.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Early Prepayment Impact Estimator', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  'Adding ${formatMoney(_extraPrepay, currency)}/mo extra reduces interest by approx. ${formatMoney((_extraPrepay * 12 * (st.loans.first.annualRate / 100) * 1.8).roundToDouble(), currency)} and closes ~${math.max(1, ((_extraPrepay / math.max(1.0, st.loans.first.emi)) * 6).round())} months early.',
                  style: TextStyle(fontSize: 11.5, height: 1.4, color: tokens.textSecondary),
                ),
                Slider(
                  value: _extraPrepay,
                  min: 1000,
                  max: 25000,
                  divisions: 24,
                  activeColor: tokens.accent,
                  onChanged: (v) {
                    FeedbackService.selection();
                    setState(() => _extraPrepay = v);
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LoanStat extends StatelessWidget {
  final String label;
  final String val;
  final Color color;
  const _LoanStat({required this.label, required this.val, required this.color});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: tokens.textMuted)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}

class _SplitExpensesModule extends StatefulWidget {
  const _SplitExpensesModule();

  @override
  State<_SplitExpensesModule> createState() => _SplitExpensesModuleState();
}

class _SplitExpensesModuleState extends State<_SplitExpensesModule> {
  String _selectedGroupId = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final currency = st.settings.currency;

    final activeGroup = st.splitGroups.where((g) => g.id == _selectedGroupId).firstOrNull ?? st.splitGroups.firstOrNull;
    final summary = activeGroup != null ? calculateSplitBalances(activeGroup) : const SplitBalanceSummary(balances: {}, simplified: []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Split Expenses', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                    Text('Group bills & automated settlement', style: TextStyle(fontSize: 11.5, color: tokens.textMuted)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final nameCtrl = TextEditingController();
                  final membersCtrl = TextEditingController(text: 'You, Friend 1, Friend 2');
                  showAppBottomSheet(
                    context: context,
                    title: 'New Split Group',
                    builder: (ctx) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Group Name')),
                        const SizedBox(height: 10),
                        TextField(controller: membersCtrl, decoration: const InputDecoration(labelText: 'Participants (comma separated)')),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: () {
                            final members = membersCtrl.text.split(',').map((m) => m.trim()).where((m) => m.isNotEmpty).toList();
                            if (nameCtrl.text.trim().isEmpty || members.length < 2) {
                              ctrl.notify('Enter a group name and at least 2 participants.', 'error');
                              return;
                            }
                            final created = ctrl.createSplitGroup(nameCtrl.text.trim(), members);
                            setState(() => _selectedGroupId = created.id);
                            Navigator.of(ctx).pop();
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          child: const Text('Create Group', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const AppIcon('Plus', size: 15, color: Colors.white),
                label: const Text('Group', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
        ),
        if (st.splitGroups.isNotEmpty) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: st.splitGroups.map((g) {
                final active = activeGroup?.id == g.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() => _selectedGroupId = g.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? tokens.textPrimary : tokens.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(
                        '${g.name} (${g.members.length})',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: active ? tokens.cardBg : tokens.textSecondary),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (activeGroup != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text('Who Owes Whom', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () async {
                            final ok = await showConfirmDeleteDialog(
                              context: context,
                              message: 'Are you sure you want to permanently delete the split group "${activeGroup.name}" and all its shared expenses?',
                            );
                            if (ok) {
                              ctrl.deleteSplitGroup(activeGroup.id);
                              setState(() => _selectedGroupId = '');
                            }
                          },
                          child: AppIcon('Trash2', size: 15, color: tokens.textMuted),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _openAddSplitExpense(context, ctrl, activeGroup),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(color: tokens.indigo, borderRadius: BorderRadius.circular(11)),
                        child: const Text('+ Add Shared Bill', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (summary.simplified.isEmpty)
                  Text('All settled up in ${activeGroup.name}!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tokens.accent))
                else
                  ...summary.simplified.map((debt) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                                  children: [
                                    TextSpan(text: debt.from, style: TextStyle(fontWeight: FontWeight.w800, color: tokens.expense)),
                                    const TextSpan(text: ' owes '),
                                    TextSpan(text: debt.to, style: TextStyle(fontWeight: FontWeight.w800, color: tokens.accent)),
                                  ],
                                ),
                              ),
                            ),
                            Text(formatMoney(debt.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => ctrl.settleSplitDebt(activeGroup.id, debt.from, debt.to, debt.amount),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(color: tokens.accent, borderRadius: BorderRadius.circular(8)),
                                child: const Text('Settle', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Group Expenses', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 8),
                ...activeGroup.expenses.map((exp) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: tokens.border))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(exp.title, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                                Text('Paid by ${exp.paidBy} • ${exp.splitType} split', style: TextStyle(fontSize: 11, color: tokens.textMuted)),
                              ],
                            ),
                          ),
                          Text(formatMoney(exp.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _openAddSplitExpense(BuildContext context, AppController ctrl, SplitGroupModel group) {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String paidBy = group.members.first;
    String splitType = 'equal';
    final customCtrls = {
      for (final m in group.members)
        m: TextEditingController(text: (100 / group.members.length).round().toString()),
    };

    showAppBottomSheet(
      context: context,
      title: 'Add Shared Expense',
      subtitle: group.name,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final tokens = ctx.tokens;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Amount'))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: paidBy,
                      items: group.members.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setS(() => paidBy = v ?? paidBy),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: ['equal', 'percentage', 'exact'].map((st) => Expanded(
                        child: GestureDetector(
                          onTap: () => setS(() => splitType = st),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(color: splitType == st ? tokens.cardBg : Colors.transparent, borderRadius: BorderRadius.circular(9)),
                            child: Text(st[0].toUpperCase() + st.substring(1), textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: splitType == st ? tokens.textPrimary : tokens.textMuted)),
                          ),
                        ),
                      )).toList(),
                ),
              ),
              if (splitType != 'equal') ...[
                const SizedBox(height: 10),
                ...group.members.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(m, style: TextStyle(fontSize: 12.5, color: tokens.textPrimary))),
                          SizedBox(
                            width: 96,
                            child: TextField(
                              controller: customCtrls[m],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              decoration: InputDecoration(hintText: splitType == 'percentage' ? '%' : 'Amt'),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  final amt = double.tryParse(amtCtrl.text) ?? 0;
                  if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                  final splits = <String, double>{};
                  if (splitType == 'equal') {
                    final share = amt / group.members.length;
                    for (final m in group.members) {
                      splits[m] = share;
                    }
                  } else if (splitType == 'percentage') {
                    final sum = group.members.fold<double>(0, (s, m) => s + (double.tryParse(customCtrls[m]!.text) ?? 0));
                    if ((sum - 100).abs() > 1) {
                      ctrl.notify('Percentages must total 100%.', 'error');
                      return;
                    }
                    for (final m in group.members) {
                      splits[m] = (amt * (double.tryParse(customCtrls[m]!.text) ?? 0)) / 100;
                    }
                  } else {
                    final sum = group.members.fold<double>(0, (s, m) => s + (double.tryParse(customCtrls[m]!.text) ?? 0));
                    if ((sum - amt).abs() > 1) {
                      ctrl.notify('Exact shares must equal total amount.', 'error');
                      return;
                    }
                    for (final m in group.members) {
                      splits[m] = double.tryParse(customCtrls[m]!.text) ?? 0;
                    }
                  }
                  ctrl.addSplitExpense(
                    group.id,
                    SplitExpenseItem(
                      id: '',
                      title: titleCtrl.text.trim(),
                      amount: amt,
                      paidBy: paidBy,
                      splitType: splitType,
                      splits: splits,
                      date: getRelativeDateStr(0),
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: tokens.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Save Shared Expense', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CalculatorsModule extends StatefulWidget {
  const _CalculatorsModule();

  @override
  State<_CalculatorsModule> createState() => _CalculatorsModuleState();
}

class _CalculatorsModuleState extends State<_CalculatorsModule> {
  String _tab = 'emi';
  double _loanP = 1000000;
  double _loanR = 8.75;
  int _loanN = 60;

  double _sipMonthly = 15000;
  double _sipRate = 12;
  int _sipYears = 10;

  double _gstBase = 10000;
  int _gstRate = 18;
  String _gstMode = 'exclusive';

  double _annualIncome = 1500000;

  double _convAmt = 1000;
  String _fromCurr = 'USD';
  String _toCurr = 'INR';

  double _origPrice = 4999;
  double _discPct = 25;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final currency = AppScope.of(context).state.settings.currency;

    final emiRes = calculateEMI(_loanP, _loanR, _loanN);

    final rSip = _sipRate / 12 / 100;
    final nSip = _sipYears * 12;
    final sipInvested = _sipMonthly * nSip;
    final sipFV = rSip == 0 ? sipInvested : _sipMonthly * ((math.pow(1 + rSip, nSip) - 1) / rSip) * (1 + rSip);

    final gstNet = _gstMode == 'exclusive' ? _gstBase : _gstBase / (1 + _gstRate / 100);
    final gstAmt = _gstMode == 'exclusive' ? (_gstBase * _gstRate) / 100 : _gstBase - gstNet;
    final gstTotal = _gstMode == 'exclusive' ? _gstBase + gstAmt : _gstBase;

    final taxable = math.max(0.0, _annualIncome - 75000);
    double tax = 0;
    if (taxable > 1200000) {
      const slabs = [
        [400000.0, 0.0],
        [400000.0, 0.05],
        [400000.0, 0.10],
        [400000.0, 0.15],
        [400000.0, 0.20],
        [400000.0, 0.25],
        [double.infinity, 0.30],
      ];
      double rem = taxable;
      for (final s in slabs) {
        if (rem <= 0) break;
        final chunk = math.min(rem, s[0]);
        tax += chunk * s[1];
        rem -= chunk;
      }
    }
    final totalTax = tax * 1.04;

    final fxInINR = _convAmt * (kCurrencies[_fromCurr]?.rateToINR ?? 1);
    final fxOut = fxInINR / (kCurrencies[_toCurr]?.rateToINR ?? 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final t in [
                ('emi', 'EMI Loan'),
                ('sip', 'SIP / Compound'),
                ('gst', 'Indian GST'),
                ('tax', 'Income Tax (IN)'),
                ('fx', 'Currency FX'),
                ('discount', 'Discount %'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() => _tab = t.$1);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                      decoration: BoxDecoration(
                        color: _tab == t.$1 ? tokens.accent : tokens.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(t.$2, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _tab == t.$1 ? Colors.white : tokens.textSecondary)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: tokens.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: tokens.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_tab == 'emi') ...[
                Text('EMI & Loan Calculator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                _CalcField(label: 'Loan Amount', initial: _loanP.toStringAsFixed(0), onChanged: (v) => setState(() => _loanP = double.tryParse(v) ?? 0)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _CalcField(label: 'Interest (% p.a.)', initial: _loanR.toString(), onChanged: (v) => setState(() => _loanR = double.tryParse(v) ?? 0))),
                    const SizedBox(width: 8),
                    Expanded(child: _CalcField(label: 'Tenure (Months)', initial: _loanN.toString(), onChanged: (v) => setState(() => _loanN = int.tryParse(v) ?? 1))),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.accentSoft, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(child: _CalcResult(label: 'Monthly EMI', val: formatMoney(emiRes.emi, currency), color: tokens.accent)),
                      Expanded(child: _CalcResult(label: 'Interest', val: formatMoney(emiRes.totalInterest, currency), color: tokens.expense)),
                      Expanded(child: _CalcResult(label: 'Payable', val: formatMoney(emiRes.totalPayment, currency), color: tokens.textPrimary)),
                    ],
                  ),
                ),
              ],
              if (_tab == 'sip') ...[
                Text('SIP & Compound Wealth Calculator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                _CalcField(label: 'Monthly SIP', initial: _sipMonthly.toStringAsFixed(0), onChanged: (v) => setState(() => _sipMonthly = double.tryParse(v) ?? 0)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _CalcField(label: 'Return (% p.a.)', initial: _sipRate.toString(), onChanged: (v) => setState(() => _sipRate = double.tryParse(v) ?? 0))),
                    const SizedBox(width: 8),
                    Expanded(child: _CalcField(label: 'Years', initial: _sipYears.toString(), onChanged: (v) => setState(() => _sipYears = int.tryParse(v) ?? 1))),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.indigoSoft, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(child: _CalcResult(label: 'Invested', val: formatMoney(sipInvested, currency, true), color: tokens.textPrimary)),
                      Expanded(child: _CalcResult(label: 'Est. Gains', val: formatMoney(sipFV - sipInvested, currency, true), color: tokens.accent)),
                      Expanded(child: _CalcResult(label: 'Maturity', val: formatMoney(sipFV, currency, true), color: tokens.indigo)),
                    ],
                  ),
                ),
              ],
              if (_tab == 'gst') ...[
                Text('Indian GST Calculator (CGST + SGST)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                _CalcField(label: 'Amount (₹)', initial: _gstBase.toStringAsFixed(0), onChanged: (v) => setState(() => _gstBase = double.tryParse(v) ?? 0)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _gstRate,
                        items: [5, 12, 18, 28].map((r) => DropdownMenuItem(value: r, child: Text('$r% GST'))).toList(),
                        onChanged: (v) => setState(() => _gstRate = v ?? 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _gstMode,
                        items: const [
                          DropdownMenuItem(value: 'exclusive', child: Text('Exclusive (+ GST)')),
                          DropdownMenuItem(value: 'inclusive', child: Text('Inclusive (Extract)')),
                        ],
                        onChanged: (v) => setState(() => _gstMode = v ?? 'exclusive'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.warningSoft, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(child: _CalcResult(label: 'Base Price', val: '₹${gstNet.toStringAsFixed(2)}', color: tokens.textPrimary)),
                      Expanded(child: _CalcResult(label: 'GST (${_gstRate / 2}%+${_gstRate / 2}%)', val: '₹${gstAmt.toStringAsFixed(2)}', color: tokens.warning)),
                      Expanded(child: _CalcResult(label: 'Invoice', val: '₹${gstTotal.toStringAsFixed(2)}', color: tokens.textPrimary)),
                    ],
                  ),
                ),
              ],
              if (_tab == 'tax') ...[
                Text('Indian Income Tax Estimator (New Regime)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                _CalcField(label: 'Gross Annual Income (₹)', initial: _annualIncome.toStringAsFixed(0), onChanged: (v) => setState(() => _annualIncome = double.tryParse(v) ?? 0)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(child: _CalcResult(label: 'Net Taxable', val: formatMoney(taxable, 'INR'), color: tokens.textPrimary)),
                      Expanded(child: _CalcResult(label: 'Est. Annual Tax', val: formatMoney(totalTax.roundToDouble(), 'INR'), color: tokens.expense)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  taxable <= 1200000
                      ? 'Eligible for Sec 87A rebate up to ₹12L taxable income (New Regime estimate).'
                      : 'Includes ₹75,000 Standard Deduction + 4% Health & Education Cess (Estimate only).',
                  style: TextStyle(fontSize: 11, color: tokens.textMuted),
                ),
              ],
              if (_tab == 'fx') ...[
                Text('Currency Converter', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                _CalcField(label: 'Amount', initial: _convAmt.toStringAsFixed(0), onChanged: (v) => setState(() => _convAmt = double.tryParse(v) ?? 0)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _fromCurr,
                        items: kCurrencies.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _fromCurr = v ?? 'USD'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _toCurr,
                        items: kCurrencies.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _toCurr = v ?? 'INR'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.accentSoft, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      Text('$_convAmt $_fromCurr equals', style: TextStyle(fontSize: 11.5, color: tokens.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        '${kCurrencies[_toCurr]?.symbol}${fxOut.toStringAsFixed(2)} $_toCurr',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: tokens.accent),
                      ),
                    ],
                  ),
                ),
              ],
              if (_tab == 'discount') ...[
                Text('Discount & Savings Calculator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _CalcField(label: 'Original MRP', initial: _origPrice.toStringAsFixed(0), onChanged: (v) => setState(() => _origPrice = double.tryParse(v) ?? 0))),
                    const SizedBox(width: 8),
                    Expanded(child: _CalcField(label: 'Discount (%)', initial: _discPct.toStringAsFixed(0), onChanged: (v) => setState(() => _discPct = double.tryParse(v) ?? 0))),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CalcResult(label: 'Final Payable', val: formatMoney(_origPrice * (1 - _discPct / 100), currency), color: tokens.textPrimary),
                      _CalcResult(label: 'You Save', val: formatMoney(_origPrice * (_discPct / 100), currency), color: tokens.accent),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CalcField extends StatelessWidget {
  final String label;
  final String initial;
  final ValueChanged<String> onChanged;
  const _CalcField({required this.label, required this.initial, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initial,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _CalcResult extends StatelessWidget {
  final String label;
  final String val;
  final Color color;
  const _CalcResult({required this.label, required this.val, required this.color});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: tokens.textMuted)),
        const SizedBox(height: 3),
        Text(val, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}

// ============================================================================
// 15. MAIN ENTRY POINT & MOBILE SHELL
// ============================================================================

class ArthaFlowScreen extends StatefulWidget {
  final bool darkMode;
  const ArthaFlowScreen({super.key, this.darkMode = false});

  @override
  State<ArthaFlowScreen> createState() => _ArthaFlowScreenState();
}

class _ArthaFlowScreenState extends State<ArthaFlowScreen> {
  final AppController _controller = AppController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    await _controller.init();
    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Theme(
        data: buildArthaTheme(widget.darkMode),
        child: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final isDark = _controller.state.settings.theme == 'dark' || widget.darkMode;
          return Theme(
            data: buildArthaTheme(isDark),
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const _ArthaMobileShell(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ArthaMobileShell extends StatefulWidget {
  const _ArthaMobileShell();

  @override
  State<_ArthaMobileShell> createState() => _ArthaMobileShellState();
}

class _ArthaMobileShellState extends State<_ArthaMobileShell> {
  String _activeTab = 'home'; // home | transactions | budget | analytics | tools
  String _activeTool = 'hub';

  void _openGlobalSearch(BuildContext context) {
    final ctrl = AppScope.of(context);
    final queryCtrl = TextEditingController();

    showAppBottomSheet(
      context: context,
      title: 'Global Search',
      subtitle: 'Search transactions, accounts, bills & goals',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final tokens = ctx.tokens;
          final st = ctrl.state;
          final currency = st.settings.currency;
          final q = queryCtrl.text.trim().toLowerCase();

          final accounts = q.isEmpty
              ? <AccountModel>[]
              : st.accounts.where((a) => '${a.name} ${a.institution} ${a.type}'.toLowerCase().contains(q)).toList();
          final bills = q.isEmpty
              ? <BillModel>[]
              : st.bills.where((b) => b.name.toLowerCase().contains(q)).toList();
          final goals = q.isEmpty
              ? <GoalModel>[]
              : st.goals.where((g) => '${g.name} ${g.description}'.toLowerCase().contains(q)).toList();
          final txns = q.isEmpty
              ? <TransactionModel>[]
              : st.transactions
                  .where((t) => '${t.notes} ${t.subcategory} ${t.tags.join(' ')}'.toLowerCase().contains(q))
                  .take(5)
                  .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: queryCtrl,
                autofocus: true,
                onChanged: (_) => setS(() {}),
                decoration: InputDecoration(
                  hintText: 'Type anything... e.g. HDFC, Rent, Swiggy',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(11),
                    child: AppIcon('Search', size: 16, color: tokens.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (q.isNotEmpty) ...[
                if (accounts.isNotEmpty) ...[
                  Text('ACCOUNTS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tokens.textMuted)),
                  ...accounts.map((a) => ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        title: Text(a.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                        trailing: Text(formatMoney(a.balance, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          setState(() {
                            _activeTool = 'accounts';
                            _activeTab = 'tools';
                          });
                        },
                      )),
                ],
                if (bills.isNotEmpty) ...[
                  Text('BILLS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tokens.textMuted)),
                  ...bills.map((b) => ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        title: Text(b.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                        trailing: Text(formatMoney(b.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          setState(() {
                            _activeTool = 'bills';
                            _activeTab = 'tools';
                          });
                        },
                      )),
                ],
                if (goals.isNotEmpty) ...[
                  Text('GOALS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tokens.textMuted)),
                  ...goals.map((g) => ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        title: Text(g.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                        trailing: Text('${formatMoney(g.currentAmount, currency)} / ${formatMoney(g.targetAmount, currency)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: tokens.accent)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          setState(() {
                            _activeTool = 'goals';
                            _activeTab = 'tools';
                          });
                        },
                      )),
                ],
                if (txns.isNotEmpty) ...[
                  Text('TRANSACTIONS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: tokens.textMuted)),
                  ...txns.map((t) => ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        title: Text(t.notes.isNotEmpty ? t.notes : t.subcategory, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                        trailing: Text(formatMoney(t.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          setState(() => _activeTab = 'transactions');
                        },
                      )),
                ],
                if (accounts.isEmpty && bills.isEmpty && goals.isEmpty && txns.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('No matching items found.', style: TextStyle(fontSize: 12.5, color: tokens.textMuted))),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openNotificationsSheet(BuildContext context) {
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final analytics = ctrl.computeAnalytics();
    final unpaid = st.bills.where((b) => b.status != 'paid').toList();

    showAppBottomSheet(
      context: context,
      title: 'Alerts & Reminders',
      subtitle: 'Live budget & bill notifications',
      builder: (ctx) {
        final tokens = ctx.tokens;
        if (unpaid.isEmpty && analytics.insights.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('All caught up! No urgent alerts.', style: TextStyle(fontSize: 12.5, color: tokens.textMuted))),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...unpaid.map((b) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tokens.warningSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: tokens.warning.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                            Text('Due ${formatDateDisplay(b.dueDate, st.settings.dateFormat)}', style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          setState(() {
                            _activeTool = 'bills';
                            _activeTab = 'tools';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(color: tokens.warning, borderRadius: BorderRadius.circular(11)),
                          child: Text('Pay ${formatMoney(b.amount, st.settings.currency)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                )),
            ...analytics.insights.map((ins) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: tokens.elevatedCardBg, borderRadius: BorderRadius.circular(16)),
                  child: Text(ins.text, style: TextStyle(fontSize: 12, color: tokens.textPrimary)),
                )),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ctrl = AppScope.of(context);
    final st = ctrl.state;
    final unpaidCount = st.bills.where((b) => b.status != 'paid').length;

    final tabTitle = _activeTab[0].toUpperCase() + _activeTab.substring(1);

    return Scaffold(
      backgroundColor: tokens.outerBg,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 430),
          decoration: BoxDecoration(
            color: tokens.scaffoldBg,
            border: Border.symmetric(vertical: BorderSide(color: tokens.border)),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 8,
                      bottom: 10,
                      left: 16,
                      right: 16,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.scaffoldBg.withValues(alpha: 0.96),
                      border: Border(bottom: BorderSide(color: tokens.border)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF0D9488)]),
                          ),
                          child: const Text('₹', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tabTitle,
                            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: tokens.textPrimary),
                          ),
                        ),
                        _HeaderIconButton(
                          icon: 'Search',
                          onTap: () => _openGlobalSearch(context),
                        ),
                        const SizedBox(width: 6),
                        Stack(
                          children: [
                            _HeaderIconButton(
                              icon: 'Bell',
                              onTap: () => _openNotificationsSheet(context),
                            ),
                            if (unpaidCount > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(color: tokens.expense, shape: BoxShape.circle),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 6),
                        _HeaderIconButton(
                          icon: st.settings.theme == 'dark' ? 'Sun' : 'Moon',
                          onTap: () {
                            FeedbackService.tapLight();
                            ctrl.updateSettings(theme: st.settings.theme == 'dark' ? 'light' : 'dark');
                          },
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeInOut,
                      child: SingleChildScrollView(
                        key: ValueKey('$_activeTab-$_activeTool'),
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                        child: _buildBody(),
                      ),
                    ),
                  ),
                ],
              ),

              ToastOverlay(toasts: ctrl.toasts, onDismiss: ctrl.removeToast),

              Positioned(
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 72,
                child: PressScaleCard(
                  onTap: () => showTransactionModal(context, defaultType: 'expense'),
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF10B981), Color(0xFF0D9488)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF059669).withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(child: AppIcon('Plus', size: 24, color: Colors.white)),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.only(
                    top: 6,
                    bottom: MediaQuery.of(context).padding.bottom + 6,
                    left: 6,
                    right: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.cardBg.withValues(alpha: 0.96),
                    border: Border(top: BorderSide(color: tokens.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final nav in [
                        ('home', 'Home', 'Home'),
                        ('transactions', 'Txns', 'ArrowLeftRight'),
                        ('budget', 'Budget', 'PieChart'),
                        ('analytics', 'Analytics', 'BarChart3'),
                        ('tools', 'Tools', 'Layers'),
                      ])
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              FeedbackService.tapLight();
                              setState(() {
                                _activeTab = nav.$1;
                                if (nav.$1 == 'tools') _activeTool = 'hub';
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    nav.$3,
                                    size: 20,
                                    color: _activeTab == nav.$1 ? tokens.accent : tokens.textMuted,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    nav.$2,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: _activeTab == nav.$1 ? tokens.accent : tokens.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_activeTab) {
      case 'home':
        return HomeScreen(
          onNavigate: (tab) => setState(() => _activeTab = tab),
          onOpenTxModal: (type, [tx]) => showTransactionModal(context, defaultType: type, initialTx: tx),
          onOpenTool: (toolId) => setState(() {
            _activeTool = toolId;
            _activeTab = 'tools';
          }),
        );
      case 'transactions':
        return TransactionsScreen(
          onOpenTxModal: (type, [tx]) => showTransactionModal(context, defaultType: type, initialTx: tx),
        );
      case 'budget':
        return const BudgetScreen();
      case 'analytics':
        return const AnalyticsScreen();
      case 'tools':
        return ToolsScreen(
          activeTool: _activeTool,
          setActiveTool: (t) => setState(() => _activeTool = t),
          onOpenTxModal: (type, [tx]) => showTransactionModal(context, defaultType: type, initialTx: tx),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _HeaderIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokens.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.border),
        ),
        child: AppIcon(icon, size: 16, color: tokens.textSecondary),
      ),
    );
  }
}
