import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../models/arthaflow_models.dart';
import '../utils/arthaflow_utils.dart';
import '../state/arthaflow_controller.dart';
import 'arthaflow_widgets.dart';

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

