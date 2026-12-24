import 'dart:math' as math;
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../../notifications/app_notification_hub.dart';
import '../models/arthaflow_models.dart';
import '../utils/arthaflow_utils.dart';

class AppController extends ChangeNotifier {
  ArthaAppData _data = createEmptyData();
  final List<ToastMessage> _toasts = [];
  bool _loaded = false;

  StreamSubscription? _khataSub;
  StreamSubscription? _mandiSub;
  StreamSubscription? _calcSub;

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
      } else {
        _data = createEmptyData();
      }
    } catch (_) {}
    _loaded = true;
    _setupEventBusSubscriptions();
    notifyListeners();
  }

  void _setupEventBusSubscriptions() {
    _khataSub?.cancel();
    // KhataSettledEvent is already persisted to ArthaFlow by SutradhaarGlobalSyncEngine.

    _mandiSub?.cancel();
    _mandiSub = SutradhaarEventBus.instance.on<MandiGallaShiftClosedEvent>().listen((evt) {
      if (evt.netShiftBalance > 0) {
        final accId = _data.accounts.isNotEmpty ? _data.accounts.first.id : 'acc_cash';
        final catId = _data.categories.isNotEmpty ? _data.categories.first.id : 'cat_income';
        final now = DateTime.now();
        final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
        final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

        final tx = TransactionModel(
          id: 'tx_mandi_${now.millisecondsSinceEpoch}',
          type: 'income',
          amount: evt.netShiftBalance,
          categoryId: catId,
          subcategory: 'Mandi Business',
          accountId: accId,
          paymentMethod: 'Cash',
          date: dateStr,
          time: timeStr,
          notes: 'Mandi Galla shift net balance closing',
          tags: ['Mandi', 'ShiftClosing'],
          recurring: false,
        );
        saveTransaction(tx);
      }
    });

    _calcSub?.cancel();
    _calcSub = SutradhaarEventBus.instance.on<CalculatorResultDispatchedEvent>().listen((evt) {
      if (evt.targetTool == 'arthaflow') {
        final parsed = double.tryParse(evt.resultValue.replaceAll(',', ''));
        if (parsed != null && parsed > 0) {
          final txType = (evt.type != null && evt.type!.isNotEmpty) ? evt.type! : 'expense';

          // Resolve account ID
          String accId = '';
          if (evt.accountId != null && evt.accountId!.isNotEmpty) {
            final inputAcc = evt.accountId!;
            for (final a in _data.accounts) {
              if (a.id == inputAcc || a.name.toLowerCase() == inputAcc.toLowerCase() || a.name.toLowerCase().contains(inputAcc.toLowerCase())) {
                accId = a.id;
                break;
              }
            }
          }
          if (accId.isEmpty) {
            accId = _data.accounts.isNotEmpty ? _data.accounts.first.id : 'acc_cash';
          }

          // Resolve category ID
          String catId = '';
          if (evt.categoryId != null && evt.categoryId!.isNotEmpty) {
            final inputCat = evt.categoryId!;
            for (final c in _data.categories) {
              if (c.id.toLowerCase() == inputCat.toLowerCase() ||
                  c.name.toLowerCase() == inputCat.toLowerCase()) {
                catId = c.id;
                break;
              }
            }
          }
          if (catId.isEmpty) {
            final matchingCat = _data.categories.where((c) => c.type == txType).firstOrNull;
            catId = matchingCat?.id ?? (_data.categories.isNotEmpty ? _data.categories.first.id : (txType == 'income' ? 'cat_income' : 'cat_expense'));
          }

          final subCat = (evt.subcategory != null && evt.subcategory!.isNotEmpty)
              ? evt.subcategory!
              : 'Calculator Export';

          final now = DateTime.now();
          final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
          final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

          final customTitle = (evt.title != null && evt.title!.trim().isNotEmpty) ? evt.title!.trim() : '';
          final expr = evt.expressionOrUnit.trim();
          final String noteText;
          if (customTitle.isNotEmpty) {
            noteText = customTitle;
          } else if (expr.isNotEmpty) {
            noteText = 'Calculator: $expr = ${evt.resultValue}';
          } else {
            noteText = '';
          }

          final tx = TransactionModel(
            id: 'tx_calc_${now.microsecondsSinceEpoch}',
            type: txType,
            amount: parsed,
            categoryId: catId,
            subcategory: subCat,
            accountId: accId,
            paymentMethod: 'Cash',
            date: dateStr,
            time: timeStr,
            notes: noteText,
            tags: ['Calculator'],
            recurring: false,
          );
          saveTransaction(tx);
        }
      }
    });
  }

  @override
  void dispose() {
    _khataSub?.cancel();
    _mandiSub?.cancel();
    _calcSub?.cancel();
    super.dispose();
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
    unawaited(_checkBudgetAndBillNotifications());
  }

  Future<void> _checkBudgetAndBillNotifications() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleFinance);
    if (!enabled) return;

    double monthlyExpense = 0;
    final now = DateTime.now();
    final currentMonth = "${now.year}-${now.month.toString().padLeft(2, '0')}";

    for (final tx in _data.transactions) {
      if (tx.type == 'expense' && tx.date.startsWith(currentMonth)) {
        monthlyExpense += tx.amount;
      }
    }

    final totalBudget = _data.budgets.monthlyTotal > 0 ? _data.budgets.monthlyTotal : 2000.0;
    if (monthlyExpense >= (totalBudget * 0.8)) {
      final percent = ((monthlyExpense / totalBudget) * 100).round();
      await AppNotificationHub.instance.showNow(
        id: 990101,
        title: 'ArthaFlow Budget Alert ($percent%)',
        body: 'Total monthly expenses reached ₹${monthlyExpense.round()} (Budget: ₹${totalBudget.round()}).',
        channelId: AppNotificationHub.channelFinance,
        channelName: 'ArthaFlow Finance Alerts',
        payload: 'budget_limit_alert',
      );
    }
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
    _update(createEmptyData());
    notify('Budget data reset to empty!');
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

