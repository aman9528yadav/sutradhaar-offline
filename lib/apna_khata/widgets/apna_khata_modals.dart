import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/apna_khata_models.dart';
import '../utils/apna_khata_utils.dart';
import '../state/apna_khata_controller.dart';
import 'apna_khata_widgets.dart';
class PartyFormModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party? initialParty;
  final PartyType defaultType;

  const PartyFormModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    this.initialParty,
    required this.defaultType,
  });

  @override
  State<PartyFormModalSheet> createState() => _PartyFormModalSheetState();
}

class _PartyFormModalSheetState extends State<PartyFormModalSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _creditLimitCtrl;
  late PartyType _type;

  @override
  void initState() {
    super.initState();
    final p = widget.initialParty;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _addressCtrl = TextEditingController(text: p?.address ?? '');
    _gstinCtrl = TextEditingController(text: p?.gstin ?? '');
    _creditLimitCtrl = TextEditingController(
      text: p?.creditLimit != null && p!.creditLimit! > 0
          ? (p.creditLimit! % 1 == 0
              ? p.creditLimit!.round().toString()
              : p.creditLimit!.toString())
          : '',
    );
    _type = p?.type ?? widget.defaultType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _gstinCtrl.dispose();
    _creditLimitCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final limitVal = double.tryParse(_creditLimitCtrl.text.trim());
    widget.controller.saveParty(
      name: name,
      phone: _phoneCtrl.text.trim(),
      type: _type,
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim().isEmpty
          ? null
          : _gstinCtrl.text.trim().toUpperCase(),
      creditLimit: (limitVal != null && limitVal > 0) ? limitVal : null,
      existingId: widget.initialParty?.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isEdit = widget.initialParty != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEdit ? 'Edit Party' : 'Add New Party',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: PartyType.values.map((pt) {
                final active = _type == pt;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _type = pt);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? t.surfaceCard : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        pt.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? t.textPrimary : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Party Name *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration('e.g. Gupta Provision Store'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phone Number',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('98XXXXXXXX'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Credit Limit (₹)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _creditLimitCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Optional'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Area / Address',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _addressCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Market / Street'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GSTIN (Optional)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _gstinCtrl,
                      textCapitalization: TextCapitalization.characters,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('22AAAAA0000A1Z5'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (isEdit) ...[
                GestureDetector(
                  onTap: () {
                    widget.controller.deleteParty(widget.initialParty!.id);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: t.negativeSoftBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KhataIcon(name: 'Trash2', size: 14, color: t.negativeSoftText),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.negativeSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: KhataPressScale(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isEdit ? 'Save Changes' : 'Save Party',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LedgerEntryModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final String initialPartyId;
  final EntryType initialType;
  final LedgerEntry? editingEntry;
  final int defaultReminderDays;

  const LedgerEntryModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.initialPartyId,
    required this.initialType,
    this.editingEntry,
    required this.defaultReminderDays,
  });

  @override
  State<LedgerEntryModalSheet> createState() => _LedgerEntryModalSheetState();
}

class _LedgerEntryModalSheetState extends State<LedgerEntryModalSheet> {
  late String _partyId;
  late EntryType _type;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _billNoCtrl;
  late String _date;
  late String _dueDate;
  late PaymentMode _mode;
  late bool _syncCashbook;

  @override
  void initState() {
    super.initState();
    final e = widget.editingEntry;
    _partyId = e?.partyId ??
        (widget.initialPartyId.isNotEmpty
            ? widget.initialPartyId
            : (widget.controller.parties.isNotEmpty
                ? widget.controller.parties.first.id
                : ''));
    _type = e?.type ?? widget.initialType;
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount % 1 == 0 ? e.amount.round().toString() : e.amount.toString())
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _billNoCtrl = TextEditingController(text: e?.billNo ?? '');
    _date = e?.date ?? KhataFormatters.todayIso();
    _dueDate = e?.dueDate ??
        (widget.initialType == EntryType.gave
            ? KhataFormatters.daysAheadIso(widget.defaultReminderDays)
            : '');
    _mode = e?.mode ?? PaymentMode.cash;
    _syncCashbook = e == null;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _billNoCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final amt = double.tryParse(_amountCtrl.text.trim());
    if (amt == null || amt <= 0 || _partyId.isEmpty) return;
    widget.controller.saveLedgerEntry(
      partyId: _partyId,
      type: _type,
      amount: amt,
      note: _noteCtrl.text,
      date: _date,
      mode: _mode,
      billNo: _billNoCtrl.text,
      dueDate: _dueDate.isEmpty ? null : _dueDate,
      syncCashbook: _syncCashbook,
      editingId: widget.editingEntry?.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    Party? party;
    for (final p in widget.controller.parties) {
      if (p.id == _partyId) {
        party = p;
        break;
      }
    }
    final isCustomer = (party?.type ?? PartyType.customer) == PartyType.customer;
    final isEditing = widget.editingEntry != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEditing ? 'Edit Entry' : 'Record Ledger Entry',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    KhataFeedback.tapSelection();
                    setState(() => _type = EntryType.gave);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _type == EntryType.gave
                          ? t.negativeText
                          : (t.isDark ? t.surfaceMuted : t.negativeSoftBg.withOpacity(0.65)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _type == EntryType.gave ? t.negativeText : t.borderSubtle,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isCustomer ? 'You Gave (Udhaar)' : 'You Paid (Payment)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _type == EntryType.gave ? Colors.white : t.negativeSoftText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    KhataFeedback.tapSelection();
                    setState(() => _type = EntryType.got);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _type == EntryType.got
                          ? t.accentPrimary
                          : (t.isDark ? t.surfaceMuted : t.accentSoftBg),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _type == EntryType.got ? t.accentPrimary : t.borderSubtle,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isCustomer ? 'You Got (Payment)' : 'You Got (Purchase)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _type == EntryType.got ? t.onAccent : t.accentSoftText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Amount (₹) *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: t.textPrimary,
            ),
            decoration: _fieldDecoration('0'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description / Items',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _noteCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Items, bill note...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill #',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _billNoCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Opt'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _date,
                          helpText: 'Select entry date',
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _date,
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                            KhataIcon(
                              name: 'Calendar',
                              size: 14,
                              color: t.textSecondary,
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
                    Text(
                      'Due Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _dueDate.isEmpty ? _date : _dueDate,
                          helpText: 'Select payment due date',
                        );
                        if (picked != null) {
                          setState(() => _dueDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _dueDate.isEmpty ? 'Optional' : _dueDate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _dueDate.isEmpty
                                      ? t.textMuted.withOpacity(0.65)
                                      : t.textPrimary,
                                ),
                              ),
                            ),
                            if (_dueDate.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  KhataFeedback.tapSelection();
                                  setState(() => _dueDate = '');
                                },
                                child: KhataIcon(
                                  name: 'X',
                                  size: 13,
                                  color: t.textSecondary,
                                ),
                              )
                            else
                              KhataIcon(
                                name: 'Calendar',
                                size: 14,
                                color: t.textSecondary,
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
          const SizedBox(height: 10),
          Text(
            'Payment Mode',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: PaymentMode.values.map((m) {
              final active = _mode == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == PaymentMode.cheque ? 0 : 6),
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _mode = m);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? t.accentPrimary : t.inputBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active ? t.accentPrimary : t.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (!isEditing) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                KhataFeedback.tapSelection();
                setState(() => _syncCashbook = !_syncCashbook);
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _syncCashbook,
                      activeColor: t.accentPrimary,
                      checkColor: t.onAccent,
                      onChanged: (val) {
                        KhataFeedback.tapSelection();
                        setState(() => _syncCashbook = val ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Also record in Cashbook',
                    style: TextStyle(
                      fontSize: 12,
                      color: t.textPrimary.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (isEditing) ...[
                GestureDetector(
                  onTap: () {
                    widget.controller.deleteLedgerEntry(widget.editingEntry!.id);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: t.negativeSoftBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KhataIcon(name: 'Trash2', size: 14, color: t.negativeSoftText),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.negativeSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: KhataPressScale(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      isEditing ? 'Update Entry' : 'Save Entry',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CashbookModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final String type;

  const CashbookModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.type,
  });

  @override
  State<CashbookModalSheet> createState() => _CashbookModalSheetState();
}

class _CashbookModalSheetState extends State<CashbookModalSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late String _category;
  late String _date;
  PaymentMode _mode = PaymentMode.cash;

  List<String> get _categories => widget.type == 'in'
      ? const ['Counter Sales', 'Party Collection', 'Advance', 'Other In']
      : const [
          'Shop Expense',
          'Supplier Payment',
          'Salary / Wages',
          'Transport',
          'Other Out',
        ];

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController();
    _noteCtrl = TextEditingController();
    _category = widget.type == 'in' ? 'Counter Sales' : 'Shop Expense';
    _date = KhataFormatters.todayIso();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _submit() {
    final amt = double.tryParse(_amountCtrl.text.trim());
    if (amt == null || amt <= 0) return;
    widget.controller.addCashEntry(
      type: widget.type,
      amount: amt,
      category: _category,
      note: _noteCtrl.text,
      date: _date,
      mode: _mode,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isIn = widget.type == 'in';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isIn ? 'Add Cash In' : 'Add Cash Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Amount (₹) *',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: t.textPrimary,
            ),
            decoration: _fieldDecoration('0'),
          ),
          const SizedBox(height: 10),
          Text(
            'Category',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _categories.map((cat) {
              final active = _category == cat;
              return GestureDetector(
                onTap: () {
                  KhataFeedback.tapSelection();
                  setState(() => _category = cat);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: active ? t.accentPrimary : t.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? t.accentPrimary : t.borderSubtle,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: active ? t.onAccent : t.accentSoftText,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Note',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _noteCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration('Details...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickKhataDate(
                          context: context,
                          tokens: t,
                          currentIso: _date,
                          helpText: 'Select cashbook date',
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: t.inputBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _date,
                              style: TextStyle(fontSize: 12, color: t.textPrimary),
                            ),
                            KhataIcon(
                              name: 'Calendar',
                              size: 14,
                              color: t.textSecondary,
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
          const SizedBox(height: 10),
          Text(
            'Mode',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: PaymentMode.values.map((m) {
              final active = _mode == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == PaymentMode.cheque ? 0 : 6),
                  child: GestureDetector(
                    onTap: () {
                      KhataFeedback.tapSelection();
                      setState(() => _mode = m);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? t.accentPrimary : t.inputBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active ? t.accentPrimary : t.borderSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          KhataPressScale(
            onTap: _submit,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isIn ? t.accentPrimary : t.negativeText,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                isIn ? 'Save Cash In' : 'Save Cash Out',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UpiQrModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final double? amount;
  final String? partyName;

  const UpiQrModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    this.amount,
    this.partyName,
  });

  @override
  State<UpiQrModalSheet> createState() => _UpiQrModalSheetState();
}

class _UpiQrModalSheetState extends State<UpiQrModalSheet> {
  late final TextEditingController _amountCtrl;

  @override
  void initState() {
    super.initState();
    final amt = widget.amount;
    _amountCtrl = TextEditingController(
      text: amt != null && amt > 0
          ? (amt % 1 == 0 ? amt.round().toString() : amt.toString())
          : '',
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  String _buildUpiUri(BusinessProfile b) {
    final pa = Uri.encodeComponent(b.upiId.isNotEmpty ? b.upiId : 'merchant@upi');
    final pn = Uri.encodeComponent(
      b.businessName.trim().isNotEmpty ? b.businessName.trim() : 'Apna Khata Pro',
    );
    final parsed = double.tryParse(_amountCtrl.text.trim());
    final amPart = (parsed != null && parsed > 0) ? '&am=$parsed' : '';
    return 'upi://pay?pa=$pa&pn=$pn$amPart&cu=INR';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final b = widget.controller.business;
    final parsedAmt = double.tryParse(_amountCtrl.text.trim());
    final hasAmt = parsedAmt != null && parsedAmt > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Collect Payment via UPI',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    widget.partyName ??
                        (b.businessName.trim().isNotEmpty
                            ? b.businessName.trim()
                            : 'Apna Khata Pro'),
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.borderSubtle),
            ),
            child: Column(
              children: [
                Container(
                  width: 144,
                  height: 144,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD1FAE5)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      KhataIcon(
                        name: 'QrCode',
                        size: 96,
                        color: Color(0xFF022C22),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'SCAN TO PAY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  b.upiId,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                if (hasAmt) ...[
                  const SizedBox(height: 4),
                  Text(
                    KhataFormatters.formatInr(parsedAmt),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: t.positiveText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Request Amount (₹)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter amount (optional)',
              hintStyle: TextStyle(
                color: t.textMuted.withOpacity(0.65),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              isDense: true,
              filled: true,
              fillColor: t.inputBackground,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _buildUpiUri(b)));
                    widget.controller.pushToast('UPI payment link copied');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderStrong),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Copy', size: 14, color: t.accentSoftText),
                        const SizedBox(width: 6),
                        Text(
                          'Copy UPI Link',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KhataPressScale(
                  onTap: () async {
                    KhataFeedback.success();
                    final bizName = b.businessName.trim().isNotEmpty
                        ? b.businessName.trim()
                        : 'Apna Khata Pro';
                    final amtText = hasAmt ? KhataFormatters.formatInr(parsedAmt) : 'balance';
                    await Clipboard.setData(
                      ClipboardData(text: 'Pay $amtText to $bizName via UPI: ${b.upiId}'),
                    );
                    widget.controller.pushToast('Payment details copied to share');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Share2', size: 14, color: t.onAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Share Request',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReminderModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party party;
  final double balance;

  const ReminderModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
    required this.party,
    required this.balance,
  });

  @override
  State<ReminderModalSheet> createState() => _ReminderModalSheetState();
}

class _ReminderModalSheetState extends State<ReminderModalSheet> {
  late final TextEditingController _msgCtrl;

  @override
  void initState() {
    super.initState();
    final biz = widget.controller.business.businessName;
    final upi = widget.controller.business.upiId;
    final formattedBal = KhataFormatters.formatInr(widget.balance.abs());
    _msgCtrl = TextEditingController(
      text:
          'Namaste ${widget.party.name}, a friendly reminder from $biz: your pending balance is $formattedBal. UPI: $upi',
    );
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send Payment Reminder',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    '${widget.party.name} • ${widget.party.phone.isNotEmpty ? widget.party.phone : 'No phone'}',
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _msgCtrl,
            maxLines: 4,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: t.inputBackground,
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _msgCtrl.text));
                    widget.controller.pushToast('Reminder copied to clipboard');
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderStrong),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Copy', size: 14, color: t.accentSoftText),
                        const SizedBox(width: 6),
                        Text(
                          'Copy Text',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KhataPressScale(
                  onTap: () async {
                    KhataFeedback.success();
                    await Clipboard.setData(ClipboardData(text: _msgCtrl.text));
                    widget.controller.pushToast(
                      widget.party.phone.isNotEmpty
                          ? 'Opening WhatsApp reminder'
                          : 'Reminder copied',
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(
                          name: 'MessageSquare',
                          size: 14,
                          color: t.onAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.party.phone.isNotEmpty ? 'WhatsApp' : 'Copy Reminder',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BusinessProfileModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const BusinessProfileModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
  });

  @override
  State<BusinessProfileModalSheet> createState() => _BusinessProfileModalSheetState();
}

class _BusinessProfileModalSheetState extends State<BusinessProfileModalSheet> {
  late final TextEditingController _bizNameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _dueDaysCtrl;
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final b = widget.controller.business;
    _bizNameCtrl = TextEditingController(text: b.businessName);
    _ownerCtrl = TextEditingController(text: b.ownerName);
    _phoneCtrl = TextEditingController(text: b.phone);
    _upiCtrl = TextEditingController(text: b.upiId);
    _dueDaysCtrl = TextEditingController(text: b.defaultReminderDays.toString());
    _addressCtrl = TextEditingController(text: b.address);
  }

  @override
  void dispose() {
    _bizNameCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _upiCtrl.dispose();
    _dueDaysCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration() {
    final t = widget.tokens;
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  void _save() {
    final name = _bizNameCtrl.text.trim();
    if (name.isEmpty) return;
    final days = int.tryParse(_dueDaysCtrl.text.trim());
    final clampedDays = (days == null || days <= 0) ? 7 : days.clamp(1, 365);
    widget.controller.saveBusinessProfile(
      widget.controller.business.copyWith(
        businessName: name,
        ownerName: _ownerCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        upiId: _upiCtrl.text.trim(),
        defaultReminderDays: clampedDays,
        address: _addressCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business Profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Business / Shop Name',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _bizNameCtrl,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner Name',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _ownerCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phone',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPI ID',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _upiCtrl,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Default Due Days',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _dueDaysCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 12, color: t.textPrimary),
                      decoration: _fieldDecoration(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Address',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _addressCtrl,
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: _fieldDecoration(),
          ),
          const SizedBox(height: 16),
          KhataPressScale(
            onTap: _save,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: t.accentPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'Save Business Profile',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StaffModalSheet extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const StaffModalSheet({
    super.key,
    required this.tokens,
    required this.controller,
  });

  @override
  State<StaffModalSheet> createState() => _StaffModalSheetState();
}

class _StaffModalSheetState extends State<StaffModalSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _role = 'Staff';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  InputDecoration _miniField(String hint) {
    final t = widget.tokens;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: t.textMuted.withOpacity(0.65), fontSize: 12),
      isDense: true,
      filled: true,
      fillColor: t.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final staffList = widget.controller.staff;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Staff & Roles',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  KhataFeedback.tapSelection();
                  Navigator.of(context).pop();
                },
                icon: KhataIcon(name: 'X', size: 16, color: t.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 176),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: staffList.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: t.borderSubtle.withOpacity(0.6),
              ),
              itemBuilder: (context, index) {
                final s = staffList[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            '${s.role} • ${s.phone}',
                            style: TextStyle(fontSize: 11, color: t.textSecondary),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          widget.controller.toggleStaffActive(s.id);
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: s.active ? t.accentSoftBg : t.surfaceMuted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.active ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: s.active ? t.accentSoftText : t.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: t.borderSubtle),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  style: TextStyle(fontSize: 12, color: t.textPrimary),
                  decoration: _miniField('Staff name'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 12, color: t.textPrimary),
                  decoration: _miniField('Phone'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: t.inputBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _role,
                    dropdownColor: t.surfaceCard,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    items: const [
                      DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                      DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        KhataFeedback.tapSelection();
                        setState(() => _role = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    final n = _nameCtrl.text.trim();
                    if (n.isEmpty) return;
                    widget.controller.addStaffMember(
                      name: n,
                      phone: _phoneCtrl.text.trim(),
                      role: _role,
                    );
                    _nameCtrl.clear();
                    _phoneCtrl.clear();
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '+ Add Member',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ENTRY POINT & SCREENS
// ============================================================================

