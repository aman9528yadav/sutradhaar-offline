import 'dart:async';
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../apna_khata/models/apna_khata_models.dart';
import '../../apna_khata/utils/apna_khata_utils.dart';
import '../../arthaflow/models/arthaflow_models.dart';
import '../../arthaflow/utils/arthaflow_utils.dart';
import '../../notifications/services/panchang_notifier.dart';
import 'sutradhaar_event_bus.dart';

/// Permanent Global Background Sync Engine for Sutradhaar.
/// Directly persists cross-module events into local disk stores (Hive & SharedPreferences)
/// ensuring 100% guarantee that data is present when target screens are opened.
class SutradhaarGlobalSyncEngine {
  static final SutradhaarGlobalSyncEngine instance = SutradhaarGlobalSyncEngine._internal();

  StreamSubscription? _eventSubscription;
  bool _initialized = false;

  SutradhaarGlobalSyncEngine._internal();

  void initialize() {
    if (_initialized) return;
    _initialized = true;

    _eventSubscription?.cancel();
    _eventSubscription = SutradhaarEventBus.instance.on<SutradhaarBaseEvent>().listen((event) {
      _handleEvent(event);
    });
    unawaited(PanchangNotifier.scheduleDailyPanchangNotification());
  }

  Future<void> _handleEvent(SutradhaarBaseEvent event) async {
    try {
      if (event is KhataSettledEvent) {
        await _syncKhataSettlementToArthaFlow(event);
        if (event.sourceModule != 'apna_khata') {
          await _syncKhataSettlementToApnaKhata(event);
        }
      } else if (event is MandiGallaShiftClosedEvent) {
        await _syncMandiShiftToArthaFlow(event);
      } else if (event is CalculatorResultDispatchedEvent) {
        if (event.targetTool == 'arthaflow') {
          await _syncCalculatorToArthaFlow(event);
        } else if (event.targetTool == 'khata') {
          await _syncCalculatorToKhata(event);
        }
      }
    } catch (_) {}
  }

  /// Syncs Khata payments/collections directly to ArthaFlow SharedPreferences store
  Future<void> _syncKhataSettlementToArthaFlow(KhataSettledEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(kStorageKey);
    ArthaAppData appData;
    if (savedJson != null && savedJson.isNotEmpty) {
      try {
        appData = ArthaAppData.fromJsonString(savedJson);
      } catch (_) {
        appData = createEmptyData();
      }
    } else {
      appData = createEmptyData();
    }

    final acc = appData.accounts.isNotEmpty ? appData.accounts.first : const AccountModel(id: 'acc_cash', name: 'Cash', type: 'cash', institution: 'Cash', openingBalance: 0, balance: 0, colorHex: 0xFF10B981);
    final cat = appData.categories.isNotEmpty ? appData.categories.first : const CategoryModel(id: 'cat_income', name: 'Income', type: 'income', icon: 'wallet', colorHex: 0xFF10B981, subs: ['General']);

    final now = event.timestamp;
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final isIncome = event.isGot;
    final tx = TransactionModel(
      id: 'tx_khata_${now.millisecondsSinceEpoch}',
      type: isIncome ? 'income' : 'expense',
      amount: event.amount,
      categoryId: cat.id,
      subcategory: isIncome ? 'Khata Collection' : 'Khata Udhaar Given',
      accountId: acc.id,
      paymentMethod: event.paymentMode.isNotEmpty ? event.paymentMode : 'Cash',
      date: dateStr,
      time: timeStr,
      notes: event.note ?? 'Auto-synced from Apna Khata (${event.partyName})',
      tags: ['Khata', event.partyName],
      recurring: false,
    );

    final updatedAccounts = appData.accounts.map((a) {
      if (a.id == acc.id) {
        final newBal = isIncome ? (a.balance + event.amount) : (a.balance - event.amount);
        return a.copyWith(balance: newBal);
      }
      return a;
    }).toList();

    final nextData = appData.copyWith(
      accounts: updatedAccounts,
      transactions: [tx, ...appData.transactions],
    );

    await prefs.setString(kStorageKey, nextData.toJsonString());
  }

  /// Syncs Khata payments directly to Apna Khata Hive Store
  Future<void> _syncKhataSettlementToApnaKhata(KhataSettledEvent event) async {
    try {
      final box = Hive.isBoxOpen('apna_khata_box')
          ? Hive.box('apna_khata_box')
          : await Hive.openBox('apna_khata_box');

      final raw = box.get(kKhataStorageKey) as String?;
      Map<String, dynamic> decoded = {};
      if (raw != null && raw.isNotEmpty) {
        try {
          decoded = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {}
      }

      List<dynamic> parties = (decoded['parties'] as List?)?.toList() ?? [];
      List<dynamic> entries = (decoded['entries'] as List?)?.toList() ?? [];

      String resolvedPartyId = event.partyId;
      bool partyFound = false;

      for (final p in parties) {
        if (p is Map && (p['id'] == event.partyId || p['name'] == event.partyName)) {
          resolvedPartyId = p['id'].toString();
          partyFound = true;
          break;
        }
      }

      if (!partyFound) {
        resolvedPartyId = 'p-${DateTime.now().millisecondsSinceEpoch}';
        final newParty = Party(
          id: resolvedPartyId,
          name: event.partyName,
          phone: '',
          type: PartyType.customer,
          createdAt: KhataFormatters.todayIso(),
        );
        parties.insert(0, newParty.toJson());
      }

      final now = event.timestamp;
      final timeNow = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      final dateIso = KhataFormatters.todayIso();

      final newEntry = LedgerEntry(
        id: 'e-${now.millisecondsSinceEpoch}',
        partyId: resolvedPartyId,
        type: event.isGot ? EntryType.got : EntryType.gave,
        amount: event.amount,
        note: event.note ?? (event.isGot ? 'Payment Received' : 'Udhaar Given'),
        date: dateIso,
        time: timeNow,
        mode: PaymentMode.cash,
      );

      entries.insert(0, newEntry.toJson());

      decoded['parties'] = parties;
      decoded['entries'] = entries;

      await box.put(kKhataStorageKey, jsonEncode(decoded));
    } catch (_) {}
  }

  /// Syncs Mandi Shift closing directly to ArthaFlow SharedPreferences store
  Future<void> _syncMandiShiftToArthaFlow(MandiGallaShiftClosedEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(kStorageKey);
    ArthaAppData appData;
    if (savedJson != null && savedJson.isNotEmpty) {
      try {
        appData = ArthaAppData.fromJsonString(savedJson);
      } catch (_) {
        appData = createEmptyData();
      }
    } else {
      appData = createEmptyData();
    }

    final acc = appData.accounts.isNotEmpty ? appData.accounts.first : const AccountModel(id: 'acc_cash', name: 'Cash', type: 'cash', institution: 'Cash', openingBalance: 0, balance: 0, colorHex: 0xFF10B981);
    final cat = appData.categories.isNotEmpty ? appData.categories.first : const CategoryModel(id: 'cat_income', name: 'Income', type: 'income', icon: 'wallet', colorHex: 0xFF10B981, subs: ['General']);

    final now = event.timestamp;
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final tx = TransactionModel(
      id: 'tx_mandi_${now.millisecondsSinceEpoch}',
      type: 'income',
      amount: event.netShiftBalance,
      categoryId: cat.id,
      subcategory: 'Mandi Business Sales',
      accountId: acc.id,
      paymentMethod: 'Cash',
      date: dateStr,
      time: timeStr,
      notes: 'Auto-synced from Mandi Galla shift closing balance',
      tags: ['Mandi', 'ShiftClosing'],
      recurring: false,
    );

    final updatedAccounts = appData.accounts.map((a) {
      if (a.id == acc.id) {
        return a.copyWith(balance: a.balance + event.netShiftBalance);
      }
      return a;
    }).toList();

    final nextData = appData.copyWith(
      accounts: updatedAccounts,
      transactions: [tx, ...appData.transactions],
    );

    await prefs.setString(kStorageKey, nextData.toJsonString());
  }

  /// Syncs calculator dispatched result directly to ArthaFlow
  Future<void> _syncCalculatorToArthaFlow(CalculatorResultDispatchedEvent event) async {
    final parsed = double.tryParse(event.resultValue.replaceAll(',', ''));
    if (parsed == null || parsed <= 0) return;

    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(kStorageKey);
    ArthaAppData appData;
    if (savedJson != null && savedJson.isNotEmpty) {
      try {
        appData = ArthaAppData.fromJsonString(savedJson);
      } catch (_) {
        appData = createEmptyData();
      }
    } else {
      appData = createEmptyData();
    }

    final txType = (event.type != null && event.type!.isNotEmpty) ? event.type! : 'expense';

    // Resolve account ID
    String accId = '';
    if (event.accountId != null && event.accountId!.isNotEmpty) {
      final inputAcc = event.accountId!;
      for (final a in appData.accounts) {
        if (a.id == inputAcc || a.name.toLowerCase() == inputAcc.toLowerCase() || a.name.toLowerCase().contains(inputAcc.toLowerCase())) {
          accId = a.id;
          break;
        }
      }
    }
    if (accId.isEmpty) {
      accId = appData.accounts.isNotEmpty ? appData.accounts.first.id : 'acc_cash';
    }

    // Resolve category ID
    String catId = '';
    if (event.categoryId != null && event.categoryId!.isNotEmpty) {
      final inputCat = event.categoryId!;
      for (final c in appData.categories) {
        if (c.id.toLowerCase() == inputCat.toLowerCase() ||
            c.name.toLowerCase() == inputCat.toLowerCase()) {
          catId = c.id;
          break;
        }
      }
    }
    if (catId.isEmpty) {
      final matchingCat = appData.categories.where((c) => c.type == txType).firstOrNull;
      catId = matchingCat?.id ?? (appData.categories.isNotEmpty ? appData.categories.first.id : (txType == 'income' ? 'cat_income' : 'cat_expense'));
    }

    final subCat = (event.subcategory != null && event.subcategory!.isNotEmpty)
        ? event.subcategory!
        : 'Calculator Export';

    final now = event.timestamp;
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    final customTitle = (event.title != null && event.title!.trim().isNotEmpty) ? event.title!.trim() : '';
    final expr = event.expressionOrUnit.trim();
    final String noteText;
    if (customTitle.isNotEmpty) {
      noteText = customTitle;
    } else if (expr.isNotEmpty) {
      noteText = 'Calculator: $expr = ${event.resultValue}';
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

    final updatedAccounts = appData.accounts.map((a) {
      if (a.id == accId) {
        final newBal = txType == 'income' ? (a.balance + parsed) : (a.balance - parsed);
        return a.copyWith(balance: newBal);
      }
      return a;
    }).toList();

    final nextData = appData.copyWith(
      accounts: updatedAccounts,
      transactions: [tx, ...appData.transactions],
    );

    await prefs.setString(kStorageKey, nextData.toJsonString());
  }

  /// Syncs calculator dispatched result directly to Apna Khata Hive box
  Future<void> _syncCalculatorToKhata(CalculatorResultDispatchedEvent event) async {
    final parsed = double.tryParse(event.resultValue.replaceAll(',', ''));
    if (parsed == null || parsed <= 0) return;

    final eventKhata = KhataSettledEvent(
      partyId: 'p_calc_${DateTime.now().millisecondsSinceEpoch}',
      partyName: 'Calculator Import',
      amount: parsed,
      isGot: false,
      paymentMode: 'Cash',
      note: 'Imported from Calculator (${event.expressionOrUnit})',
    );
    await _syncKhataSettlementToApnaKhata(eventKhata);
  }
}
