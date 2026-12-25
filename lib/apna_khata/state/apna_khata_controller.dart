import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../../notifications/app_notification_hub.dart';
import '../models/apna_khata_models.dart';
import '../utils/apna_khata_utils.dart';
class KhataController extends ChangeNotifier {
  KhataThemeMode _themeMode = KhataThemeMode.emeraldLight;
  bool _themeFading = false;
  Timer? _themeFadeTimer;

  MainTab _activeTab = MainTab.parties;
  PartyType _partySegment = PartyType.customer;
  PartyFilter _partyFilter = PartyFilter.all;
  String _searchQuery = '';
  String? _selectedPartyId;
  ReportPeriod _reportPeriod = ReportPeriod.d30;
  PaymentMode? _cashFilterMode;

  BusinessProfile _business = const BusinessProfile();
  List<Party> _parties = const [];
  List<LedgerEntry> _entries = const [];
  List<CashbookEntry> _cashbook = const [];
  List<StaffMember> _staff = const [];

  DeletedSnapshot? _deletedSnapshot;
  final List<ToastMessage> _toasts = [];
  int _toastCounter = 1;
  final Map<int, Timer> _toastTimers = {};

  KhataThemeMode get themeMode => _themeMode;
  bool get themeFading => _themeFading;
  MainTab get activeTab => _activeTab;
  PartyType get partySegment => _partySegment;
  PartyFilter get partyFilter => _partyFilter;
  String get searchQuery => _searchQuery;
  String? get selectedPartyId => _selectedPartyId;
  ReportPeriod get reportPeriod => _reportPeriod;
  PaymentMode? get cashFilterMode => _cashFilterMode;

  BusinessProfile get business => _business;
  List<Party> get parties => List.unmodifiable(_parties);
  List<LedgerEntry> get entries => List.unmodifiable(_entries);
  List<CashbookEntry> get cashbook => List.unmodifiable(_cashbook);
  List<StaffMember> get staff => List.unmodifiable(_staff);

  DeletedSnapshot? get deletedSnapshot => _deletedSnapshot;
  List<ToastMessage> get toasts => List.unmodifiable(_toasts);

  Future<void> loadFromStorage() async {
    try {
      final box = Hive.box('apna_khata_box');
      final raw = box.get(kKhataStorageKey) as String?;
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      if (decoded['business'] is Map<String, dynamic>) {
        _business = BusinessProfile.fromJson(decoded['business'] as Map<String, dynamic>);
      }
      if (decoded['parties'] is List) {
        _parties = (decoded['parties'] as List)
            .whereType<Map<String, dynamic>>()
            .map(Party.fromJson)
            .toList();
      }
      if (decoded['entries'] is List) {
        _entries = (decoded['entries'] as List)
            .whereType<Map<String, dynamic>>()
            .map(LedgerEntry.fromJson)
            .toList();
      }
      if (decoded['cashbook'] is List) {
        _cashbook = (decoded['cashbook'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CashbookEntry.fromJson)
            .toList();
      }
      if (decoded['staff'] is List) {
        _staff = (decoded['staff'] as List)
            .whereType<Map<String, dynamic>>()
            .map(StaffMember.fromJson)
            .toList();
      }
      final prefs = await SharedPreferences.getInstance();
      final globalRaw = prefs.getString('sutradhaar_settings_v1');
      if (globalRaw != null && globalRaw.isNotEmpty) {
        final g = jsonDecode(globalRaw);
        if (g is Map && g['colorMode'] != null) {
          _themeMode = g['colorMode'] == 'dark'
              ? KhataThemeMode.emeraldDark
              : KhataThemeMode.emeraldLight;
        }
      } else if (decoded['themeMode']?.toString() == 'emeraldDark') {
        _themeMode = KhataThemeMode.emeraldDark;
      } else if (decoded['themeMode']?.toString() == 'emeraldLight') {
        _themeMode = KhataThemeMode.emeraldLight;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistToStorage() async {
    try {
      final box = Hive.box('apna_khata_box');
      final payload = jsonEncode({
        'business': _business.toJson(),
        'parties': _parties.map((p) => p.toJson()).toList(),
        'entries': _entries.map((e) => e.toJson()).toList(),
        'cashbook': _cashbook.map((c) => c.toJson()).toList(),
        'staff': _staff.map((s) => s.toJson()).toList(),
        'themeMode': _themeMode.name,
      });
      await box.put(kKhataStorageKey, payload);
    } catch (_) {}
  }

  void pushToast(String text, {ToastTone tone = ToastTone.success}) {
    final id = _toastCounter++;
    final updated = [..._toasts];
    if (updated.length >= 3) {
      final removed = updated.removeAt(0);
      _toastTimers.remove(removed.id)?.cancel();
    }
    updated.add(ToastMessage(id: id, text: text, tone: tone));
    _toasts
      ..clear()
      ..addAll(updated);
    notifyListeners();

    _toastTimers[id] = Timer(kToastDuration, () {
      _toastTimers.remove(id);
      _toasts.removeWhere((item) => item.id == id);
      notifyListeners();
    });
  }

  void _triggerUndoSnapshot(String label) {
    _deletedSnapshot = DeletedSnapshot(
      label: label,
      entries: List<LedgerEntry>.from(_entries),
      cashbook: List<CashbookEntry>.from(_cashbook),
      parties: List<Party>.from(_parties),
    );
  }

  void undoDelete() {
    final snap = _deletedSnapshot;
    if (snap == null) return;
    _entries = List<LedgerEntry>.from(snap.entries);
    _cashbook = List<CashbookEntry>.from(snap.cashbook);
    _parties = List<Party>.from(snap.parties);
    _deletedSnapshot = null;
    KhataFeedback.success();
    pushToast('Restored: ${snap.label}', tone: ToastTone.info);
    _persistToStorage();
    notifyListeners();
  }

  void toggleTheme() {
    KhataFeedback.success();
    _themeFading = true;
    _themeMode = _themeMode == KhataThemeMode.emeraldLight
        ? KhataThemeMode.emeraldDark
        : KhataThemeMode.emeraldLight;
    notifyListeners();
    _persistToStorage();

    _themeFadeTimer?.cancel();
    _themeFadeTimer = Timer(kThemeTransitionDuration, () {
      _themeFading = false;
      notifyListeners();
    });
  }

  void setActiveTab(MainTab tab) {
    KhataFeedback.tapSelection();
    _activeTab = tab;
    notifyListeners();
  }

  void setPartySegment(PartyType segment) {
    KhataFeedback.tapSelection();
    _partySegment = segment;
    _partyFilter = PartyFilter.all;
    notifyListeners();
  }

  void setPartyFilter(PartyFilter filter) {
    KhataFeedback.tapSelection();
    _partyFilter = filter;
    notifyListeners();
  }

  void toggleSummaryFilter({required PartyType targetSegment, required PartyFilter filter}) {
    KhataFeedback.tapLight();
    _partySegment = targetSegment;
    _partyFilter = _partyFilter == filter ? PartyFilter.all : filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectParty(String? partyId) {
    KhataFeedback.tapLight();
    _selectedPartyId = partyId;
    notifyListeners();
  }

  void setReportPeriod(ReportPeriod period) {
    KhataFeedback.tapSelection();
    _reportPeriod = period;
    notifyListeners();
  }

  void setCashFilterMode(PaymentMode? mode) {
    KhataFeedback.tapSelection();
    _cashFilterMode = mode;
    notifyListeners();
  }

  Map<String, PartyBalanceInfo> get partyBalances {
    final map = <String, PartyBalanceInfo>{};
    final gaveMap = <String, double>{};
    final gotMap = <String, double>{};
    final lastDateMap = <String, String>{};
    final overdueMap = <String, double>{};
    final nextDueMap = <String, String?>{};

    for (final p in _parties) {
      gaveMap[p.id] = 0;
      gotMap[p.id] = 0;
      lastDateMap[p.id] = p.createdAt;
      overdueMap[p.id] = 0;
      nextDueMap[p.id] = null;
    }

    final partyById = {for (final p in _parties) p.id: p};

    for (final e in _entries) {
      if (!partyById.containsKey(e.partyId)) continue;
      if (e.type == EntryType.gave) {
        gaveMap[e.partyId] = (gaveMap[e.partyId] ?? 0) + e.amount;
      } else {
        gotMap[e.partyId] = (gotMap[e.partyId] ?? 0) + e.amount;
      }

      final prevLast = lastDateMap[e.partyId] ?? '';
      if (e.date.compareTo(prevLast) >= 0) {
        lastDateMap[e.partyId] = e.date;
      }

      if (e.dueDate != null && !e.settled) {
        final diff = KhataFormatters.daysDiffFromToday(e.dueDate);
        if (diff != null && diff < 0) {
          overdueMap[e.partyId] = (overdueMap[e.partyId] ?? 0) + e.amount;
        }
        final currentNext = nextDueMap[e.partyId];
        if (currentNext == null || e.dueDate!.compareTo(currentNext) < 0) {
          nextDueMap[e.partyId] = e.dueDate;
        }
      }
    }

    for (final p in _parties) {
      final gave = gaveMap[p.id] ?? 0;
      final got = gotMap[p.id] ?? 0;
      final net = p.type == PartyType.customer ? (gave - got) : (got - gave);
      map[p.id] = PartyBalanceInfo(
        net: net,
        gaveTotal: gave,
        gotTotal: got,
        lastEntryDate: lastDateMap[p.id] ?? p.createdAt,
        overdueAmount: overdueMap[p.id] ?? 0,
        nextDueDate: nextDueMap[p.id],
      );
    }

    return map;
  }

  SummaryStats get summaryStats {
    final balances = partyBalances;
    double toReceive = 0;
    double toPay = 0;
    int overdueCount = 0;

    for (final p in _parties) {
      final info = balances[p.id];
      final bal = info?.net ?? 0;
      if (p.type == PartyType.customer) {
        if (bal > 0) {
          toReceive += bal;
        } else if (bal < 0) {
          toPay += bal.abs();
        }
      } else {
        if (bal > 0) {
          toPay += bal;
        } else if (bal < 0) {
          toReceive += bal.abs();
        }
      }
      if ((info?.overdueAmount ?? 0) > 0 && bal != 0) {
        overdueCount += 1;
      }
    }

    double cashInTotal = 0;
    double cashOutTotal = 0;
    double todayIn = 0;
    double todayOut = 0;
    final today = KhataFormatters.todayIso();

    for (final c in _cashbook) {
      if (c.type == 'in') {
        cashInTotal += c.amount;
        if (c.date == today) todayIn += c.amount;
      } else {
        cashOutTotal += c.amount;
        if (c.date == today) todayOut += c.amount;
      }
    }

    return SummaryStats(
      toReceive: toReceive,
      toPay: toPay,
      overdueCount: overdueCount,
      cashInTotal: cashInTotal,
      cashOutTotal: cashOutTotal,
      netCashInHand: cashInTotal - cashOutTotal,
      todayIn: todayIn,
      todayOut: todayOut,
    );
  }

  List<Party> get filteredParties {
    final balances = partyBalances;
    final q = _searchQuery.trim().toLowerCase();

    final list = _parties.where((p) {
      if (p.type != _partySegment) return false;
      final bal = balances[p.id]?.net ?? 0;
      final overdue = balances[p.id]?.overdueAmount ?? 0;

      if (_partyFilter == PartyFilter.receivable && !(bal > 0)) return false;
      if (_partyFilter == PartyFilter.payable && !(bal < 0)) return false;
      if (_partyFilter == PartyFilter.settled && bal != 0) return false;
      if (_partyFilter == PartyFilter.overdue && !(overdue > 0 && bal != 0)) {
        return false;
      }

      if (q.isNotEmpty) {
        final matchName = p.name.toLowerCase().contains(q);
        final matchPhone = p.phone.contains(q);
        final matchAddr = p.address?.toLowerCase().contains(q) ?? false;
        if (!matchName && !matchPhone && !matchAddr) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final balA = (balances[a.id]?.net ?? 0).abs();
      final balB = (balances[b.id]?.net ?? 0).abs();
      return balB.compareTo(balA);
    });
    return list;
  }

  Party? get selectedParty {
    final id = _selectedPartyId;
    if (id == null) return null;
    for (final p in _parties) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<LedgerEntry> get selectedPartyEntries {
    final id = _selectedPartyId;
    if (id == null) return const [];
    final items = _entries.where((e) => e.partyId == id).toList();
    items.sort((a, b) => '${b.date} ${b.time}'.compareTo('${a.date} ${a.time}'));
    return items;
  }

  List<CashbookEntry> get filteredCashbook {
    final mode = _cashFilterMode;
    if (mode == null) return cashbook;
    return _cashbook.where((c) => c.mode == mode).toList();
  }

  void saveParty({
    required String name,
    required String phone,
    required PartyType type,
    String? address,
    String? gstin,
    double? creditLimit,
    String? existingId,
  }) {
    KhataFeedback.success();
    if (existingId != null) {
      _parties = _parties
          .map(
            (p) => p.id == existingId
                ? p.copyWith(
                    name: name,
                    phone: phone,
                    type: type,
                    address: address,
                    gstin: gstin,
                    creditLimit: creditLimit,
                  )
                : p,
          )
          .toList();
      pushToast('Party details updated');
    } else {
      final created = Party(
        id: 'p-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        phone: phone,
        type: type,
        address: address,
        gstin: gstin,
        creditLimit: creditLimit,
        createdAt: KhataFormatters.todayIso(),
      );
      _parties = [created, ..._parties];
      _partySegment = created.type;
      pushToast(
        '${created.name} added to ${created.type == PartyType.customer ? 'Customers' : 'Suppliers'}',
      );
    }
    _persistToStorage();
    notifyListeners();
  }

  void deleteParty(String partyId) {
    Party? target;
    for (final p in _parties) {
      if (p.id == partyId) {
        target = p;
        break;
      }
    }
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot(target?.name ?? 'Party');
    _parties = _parties.where((p) => p.id != partyId).toList();
    _entries = _entries.where((e) => e.partyId != partyId).toList();
    if (_selectedPartyId == partyId) {
      _selectedPartyId = null;
    }
    pushToast('Party removed', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void saveLedgerEntry({
    required String partyId,
    required EntryType type,
    required double amount,
    required String note,
    required String date,
    required PaymentMode mode,
    String? billNo,
    String? dueDate,
    bool syncCashbook = false,
    String? editingId,
  }) {
    Party? party;
    for (final p in _parties) {
      if (p.id == partyId) {
        party = p;
        break;
      }
    }

    KhataFeedback.success();
    if (editingId != null) {
      _entries = _entries
          .map(
            (e) => e.id == editingId
                ? e.copyWith(
                    type: type,
                    amount: amount,
                    note: note,
                    date: date,
                    mode: mode,
                    billNo: billNo,
                    dueDate: dueDate,
                  )
                : e,
          )
          .toList();
      pushToast('Entry updated');
    } else {
      final timeNow = KhataFormatters.nowTimeFormatted();
      final trimmedNote = note.trim().isNotEmpty
          ? note.trim()
          : (type == EntryType.gave
              ? 'Udhaar / Payment given'
              : 'Payment / Goods received');

      final newEntry = LedgerEntry(
        id: 'e-${DateTime.now().millisecondsSinceEpoch}',
        partyId: partyId,
        type: type,
        amount: amount,
        note: trimmedNote,
        date: date,
        time: timeNow,
        mode: mode,
        billNo: billNo?.trim().isNotEmpty == true ? billNo!.trim() : null,
        dueDate: dueDate?.isNotEmpty == true ? dueDate : null,
      );
      _entries = [newEntry, ..._entries];

      if (syncCashbook && party != null) {
        final isCashIn = (party.type == PartyType.customer && type == EntryType.got) ||
            (party.type == PartyType.supplier && type == EntryType.gave);
        final cbEntry = CashbookEntry(
          id: 'c-${DateTime.now().millisecondsSinceEpoch + 1}',
          type: isCashIn ? 'in' : 'out',
          amount: amount,
          category: party.type == PartyType.customer
              ? 'Party Collection'
              : 'Supplier Payment',
          note: '${party.name}${note.trim().isNotEmpty ? ' — ${note.trim()}' : ''}',
          date: date,
          time: timeNow,
          mode: mode,
          partyName: party.name,
        );
        _cashbook = [cbEntry, ..._cashbook];
      }

      pushToast('${KhataFormatters.formatInr(amount)} recorded for ${party?.name ?? 'Party'}');
      if (newEntry.dueDate != null && newEntry.dueDate!.isNotEmpty) {
        unawaited(_scheduleKhataDueNotifications(newEntry, party?.name ?? 'Party'));
      }
      SutradhaarEventBus.instance.emit(
        KhataSettledEvent(
          partyId: partyId,
          partyName: party?.name ?? 'Party',
          amount: amount,
          isGot: type == EntryType.got,
          paymentMode: mode.label,
          note: trimmedNote,
        ),
      );
    }

    _persistToStorage();
    notifyListeners();
  }

  Future<void> _scheduleKhataDueNotifications(LedgerEntry entry, String partyName) async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleKhata);
    if (!enabled) return;

    final dueDt = DateTime.tryParse(entry.dueDate!);
    if (dueDt == null) return;

    final nidBase = (entry.id.hashCode.abs() % 400000) + 700000;

    final dayBefore = dueDt.subtract(const Duration(days: 1));
    final triggerDayBefore = DateTime(dayBefore.year, dayBefore.month, dayBefore.day, 9, 0);

    if (triggerDayBefore.isAfter(DateTime.now())) {
      await AppNotificationHub.instance.scheduleExact(
        id: nidBase,
        title: 'Upcoming Khata Due Tomorrow',
        body: '₹${entry.amount} from $partyName is due tomorrow.',
        scheduledTime: triggerDayBefore,
        channelId: AppNotificationHub.channelKhata,
        channelName: 'Apna Khata Reminders',
        payload: 'khata_due_tomorrow',
      );
    }

    final triggerOnDue = DateTime(dueDt.year, dueDt.month, dueDt.day, 9, 0);
    if (triggerOnDue.isAfter(DateTime.now())) {
      await AppNotificationHub.instance.scheduleExact(
        id: nidBase + 1,
        title: 'Khata Payment Due Today',
        body: '₹${entry.amount} from $partyName is due today.',
        scheduledTime: triggerOnDue,
        channelId: AppNotificationHub.channelKhata,
        channelName: 'Apna Khata Reminders',
        payload: 'khata_due_today',
      );
    }
  }

  void deleteLedgerEntry(String entryId) {
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot('Ledger Entry');
    _entries = _entries.where((e) => e.id != entryId).toList();
    pushToast('Entry deleted', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void addCashEntry({
    required String type,
    required double amount,
    required String category,
    required String note,
    required String date,
    required PaymentMode mode,
    String? partyName,
  }) {
    KhataFeedback.success();
    final entry = CashbookEntry(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      category: category,
      note: note.trim().isNotEmpty ? note.trim() : category,
      date: date,
      time: KhataFormatters.nowTimeFormatted(),
      mode: mode,
      partyName: partyName,
    );
    _cashbook = [entry, ..._cashbook];
    pushToast(
      '${type == 'in' ? 'Cash In' : 'Cash Out'} of ${KhataFormatters.formatInr(amount)} saved',
    );
    _persistToStorage();
    notifyListeners();
  }

  void deleteCashEntry(String id) {
    KhataFeedback.warningOrDelete();
    _triggerUndoSnapshot('Cashbook Entry');
    _cashbook = _cashbook.where((c) => c.id != id).toList();
    pushToast('Cash entry deleted', tone: ToastTone.warning);
    _persistToStorage();
    notifyListeners();
  }

  void saveBusinessProfile(BusinessProfile updated) {
    KhataFeedback.success();
    _business = updated;
    pushToast('Business profile saved');
    _persistToStorage();
    notifyListeners();
  }

  void toggleStaffActive(String id) {
    KhataFeedback.tapLight();
    _staff = _staff
        .map((s) => s.id == id ? s.copyWith(active: !s.active) : s)
        .toList();
    pushToast('Staff status updated');
    _persistToStorage();
    notifyListeners();
  }

  void addStaffMember({
    required String name,
    required String phone,
    required String role,
  }) {
    KhataFeedback.success();
    final member = StaffMember(
      id: 's-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      phone: phone,
      role: role,
      active: true,
    );
    _staff = [..._staff, member];
    pushToast('$name added');
    _persistToStorage();
    notifyListeners();
  }

  Future<void> exportLedgerCsv() async {
    KhataFeedback.success();
    final partyNames = {for (final p in _parties) p.id: p.name};
    final buffer = StringBuffer();
    buffer.writeln('Date,Time,Party,Type,Mode,Amount,BillNo,Note');

    for (final e in _entries) {
      final pName = partyNames[e.partyId] ?? 'Unknown';
      final row = [
        KhataFormatters.csvEscape(e.date),
        KhataFormatters.csvEscape(e.time),
        KhataFormatters.csvEscape(pName),
        KhataFormatters.csvEscape(e.type.name),
        KhataFormatters.csvEscape(e.mode.label),
        e.amount.toString(),
        KhataFormatters.csvEscape(e.billNo ?? ''),
        KhataFormatters.csvEscape(e.note),
      ].join(',');
      buffer.writeln(row);
    }

    final baseName = (_business.businessName.trim().isNotEmpty
            ? _business.businessName.trim()
            : 'Apna_Khata')
        .replaceAll(RegExp(r'\s+'), '_');
    final fileName = '${baseName}_khata_${KhataFormatters.todayIso()}.csv';

    try {
      if (!kIsWeb) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsString(buffer.toString(), flush: true);
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/csv', name: fileName)],
          subject: fileName,
        );
      } else {
        await Clipboard.setData(ClipboardData(text: buffer.toString()));
      }
      pushToast('Ledger CSV exported');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: buffer.toString()));
      pushToast('Ledger CSV copied to clipboard', tone: ToastTone.info);
    }
  }

  @override
  void dispose() {
    _themeFadeTimer?.cancel();
    for (final t in _toastTimers.values) {
      t.cancel();
    }
    _toastTimers.clear();
    super.dispose();
  }
}

