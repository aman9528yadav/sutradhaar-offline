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

import 'models/arthaflow_models.dart';
import 'utils/arthaflow_utils.dart';
import 'state/arthaflow_controller.dart';
import 'widgets/arthaflow_widgets.dart';
import 'widgets/arthaflow_forms.dart';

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
                  final title = formatTransactionTitle(tx, cat);
                  final subTitleStr = formatTransactionSubtitle(tx, cat, st.settings.dateFormat);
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
                                subTitleStr,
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
    final mainTitle = formatTransactionTitle(tx, cat);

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
            final mainTitle = formatTransactionTitle(tx, cat);
            final subMeta = formatTransactionSubtitle(tx, cat, st.settings.dateFormat);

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
                              subMeta,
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
                const SizedBox(height: 6),
                Row(
                  children: [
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
                  ...txns.map((t) {
                    final cat = st.categories.where((c) => c.id == t.categoryId).firstOrNull;
                    final displayTitle = formatTransactionTitle(t, cat);
                    final displaySub = formatTransactionSubtitle(t, cat, st.settings.dateFormat);
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      title: Text(displayTitle, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: tokens.textPrimary)),
                      subtitle: Text(displaySub, style: TextStyle(fontSize: 11, color: tokens.textMuted)),
                      trailing: Text(formatMoney(t.amount, currency), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: tokens.textPrimary)),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        setState(() => _activeTab = 'transactions');
                      },
                    );
                  }),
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

String formatTransactionTitle(TransactionModel tx, CategoryModel? cat) {
  var note = tx.notes.trim();
  if (note.isEmpty) {
    return (tx.subcategory.isNotEmpty && tx.subcategory != 'Calculator Export')
        ? tx.subcategory
        : (tx.type == 'transfer' ? 'Account Transfer' : (cat?.name ?? 'Transaction'));
  }
  if (note.contains('• Calculator:')) {
    final parts = note.split('• Calculator:');
    if (parts.first.trim().isNotEmpty) {
      return parts.first.trim();
    }
  }
  if (note.startsWith('Calculator:')) {
    return (tx.subcategory.isNotEmpty && tx.subcategory != 'Calculator Export')
        ? tx.subcategory
        : (cat?.name ?? 'Calculator Export');
  }
  return note;
}

String formatTransactionSubtitle(TransactionModel tx, CategoryModel? cat, String dateFormat) {
  final catName = cat?.name ?? 'General';
  final sub = tx.subcategory.trim();
  final showSub = sub.isNotEmpty &&
      sub != 'Calculator Export' &&
      sub.toLowerCase() != catName.toLowerCase();
  final subPart = '$catName${showSub ? ' • $sub' : ''}';
  return '$subPart • ${formatDateDisplay(tx.date, dateFormat)}';
}
