import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../notifications/app_notification_hub.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../../core/theme/theme_controller.dart';

import '../models/warranty_models.dart';
import '../services/feedback_service.dart';
import '../services/vault_storage_service.dart';
import '../theme/vault_theme.dart';

enum VaultTab { home, vault, alerts }

sealed class VaultEvent {
  const VaultEvent();
}

class NavigateTabEvent extends VaultEvent {
  const NavigateTabEvent(this.tab);
  final VaultTab tab;
}

class OpenDetailEvent extends VaultEvent {
  const OpenDetailEvent(this.id);
  final String id;
}

class CloseDetailEvent extends VaultEvent {
  const CloseDetailEvent();
}

class OpenAddFormEvent extends VaultEvent {
  const OpenAddFormEvent();
}

class OpenEditFormEvent extends VaultEvent {
  const OpenEditFormEvent(this.item);
  final WarrantyItem item;
}

class CloseFormEvent extends VaultEvent {
  const CloseFormEvent();
}

class SaveWarrantyEvent extends VaultEvent {
  const SaveWarrantyEvent(this.payload);
  final WarrantyItem payload;
}

class DeleteWarrantyEvent extends VaultEvent {
  const DeleteWarrantyEvent(this.id);
  final String id;
}

class ToggleClaimedEvent extends VaultEvent {
  const ToggleClaimedEvent(this.id);
  final String id;
}

class ToggleCoverageTypeEvent extends VaultEvent {
  const ToggleCoverageTypeEvent(this.id);
  final String id;
}

class AddClaimEntryEvent extends VaultEvent {
  const AddClaimEntryEvent({
    required this.warrantyId,
    required this.date,
    required this.ticketId,
    required this.status,
    required this.note,
  });
  final String warrantyId;
  final String date;
  final String ticketId;
  final String status;
  final String note;
}

class DeleteClaimEntryEvent extends VaultEvent {
  const DeleteClaimEntryEvent({
    required this.warrantyId,
    required this.claimId,
  });
  final String warrantyId;
  final String claimId;
}

class OpenClaimSheetEvent extends VaultEvent {
  const OpenClaimSheetEvent(this.id);
  final String id;
}

class CloseClaimSheetEvent extends VaultEvent {
  const CloseClaimSheetEvent();
}

class SetSearchEvent extends VaultEvent {
  const SetSearchEvent(this.query);
  final String query;
}

class SetCategoryEvent extends VaultEvent {
  const SetCategoryEvent(this.category);
  final String category;
}

class SetStatusEvent extends VaultEvent {
  const SetStatusEvent(this.status);
  final String status;
}

class ResetFiltersEvent extends VaultEvent {
  const ResetFiltersEvent();
}

class SetCadenceEvent extends VaultEvent {
  const SetCadenceEvent(this.days);
  final int days;
}

class ToggleDarkModeEvent extends VaultEvent {
  const ToggleDarkModeEvent();
}

class ResetDemoDataEvent extends VaultEvent {
  const ResetDemoDataEvent();
}

class ImportWarrantiesEvent extends VaultEvent {
  const ImportWarrantiesEvent(this.items);
  final List<WarrantyItem> items;
}

class CopySerialEvent extends VaultEvent {
  const CopySerialEvent({required this.serial, required this.id});
  final String serial;
  final String id;
}

class ShareWarrantyEvent extends VaultEvent {
  const ShareWarrantyEvent(this.item);
  final WarrantyItem item;
}

class ExportDataEvent extends VaultEvent {
  const ExportDataEvent({required this.asCsv});
  final bool asCsv;
}

class VaultController extends ChangeNotifier {
  VaultController({VaultStorageService? storage})
      : _storage = storage ?? const VaultStorageService();

  final VaultStorageService _storage;

  List<WarrantyItem> _warranties = buildInitialWarranties();
  VaultPrefs _prefs = const VaultPrefs(darkMode: false, reminderCadenceDays: 30);

  VaultTab _activeTab = VaultTab.home;
  String? _selectedWarrantyId;
  bool _isFormOpen = false;
  WarrantyItem? _editingWarranty;
  String? _claimSheetWarrantyId;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  String? _toastMessage;
  String? _copiedSerialId;

  Timer? _toastTimer;
  Timer? _copyTimer;

  List<WarrantyItem> get warranties => _warranties;
  VaultPrefs get prefs => _prefs;
  VaultThemeTokens get tokens =>
      ThemeController.instance.darkMode
          ? VaultThemeTokens.dark
          : VaultThemeTokens.light;
  bool get darkMode => ThemeController.instance.darkMode;
  int get reminderCadenceDays => _prefs.reminderCadenceDays;

  VaultTab get activeTab => _activeTab;
  String? get selectedWarrantyId => _selectedWarrantyId;
  bool get isFormOpen => _isFormOpen;
  WarrantyItem? get editingWarranty => _editingWarranty;
  String? get claimSheetWarrantyId => _claimSheetWarrantyId;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  String? get toastMessage => _toastMessage;
  String? get copiedSerialId => _copiedSerialId;

  Future<void> initialize() async {
    _warranties = await _storage.loadWarranties();
    _prefs = await _storage.loadPrefs();
    await ThemeController.instance.load();
    ThemeController.instance.addListener(_onThemeChanged);
    notifyListeners();
  }

  void _onThemeChanged() {
    notifyListeners();
  }

  List<EnrichedWarrantyItem> get enrichedWarranties {
    return _warranties
        .map(
          (WarrantyItem item) => EnrichedWarrantyItem(
            item: item,
            metrics: getWarrantyMetrics(
              item,
              referenceDateStr: kReferenceDateStr,
              cadenceDays: _prefs.reminderCadenceDays,
            ),
          ),
        )
        .toList();
  }

  VaultSummaryStats get summaryStats {
    final List<EnrichedWarrantyItem> list = enrichedWarranties;
    final double totalProtectedValue = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status != WarrantyStatus.expired)
        .fold<double>(
            0.0, (double acc, EnrichedWarrantyItem w) => acc + w.item.price);

    final int activeCount = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.active ||
            w.metrics.status == WarrantyStatus.expiringSoon)
        .length;

    final int expiringSoonCount = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.expiringSoon)
        .length;

    final int expiredCount = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.expired)
        .length;

    final int claimedCount =
        list.where((EnrichedWarrantyItem w) => w.item.isClaimed).length;

    return VaultSummaryStats(
      totalProtectedValue: totalProtectedValue,
      activeCount: activeCount,
      expiringSoonCount: expiringSoonCount,
      expiredCount: expiredCount,
      claimedCount: claimedCount,
    );
  }

  List<EnrichedWarrantyItem> get spotlightItems {
    final List<EnrichedWarrantyItem> list = enrichedWarranties;
    final List<EnrichedWarrantyItem> expiring = list
        .where((EnrichedWarrantyItem i) =>
            i.metrics.status == WarrantyStatus.expiringSoon)
        .toList();
    final List<EnrichedWarrantyItem> active = list
        .where(
            (EnrichedWarrantyItem i) => i.metrics.status == WarrantyStatus.active)
        .toList()
      ..sort((EnrichedWarrantyItem a, EnrichedWarrantyItem b) =>
          b.item.purchaseDate.compareTo(a.item.purchaseDate));
    final List<EnrichedWarrantyItem> expired = list
        .where((EnrichedWarrantyItem i) =>
            i.metrics.status == WarrantyStatus.expired)
        .toList();

    return <EnrichedWarrantyItem>[...expiring, ...active, ...expired]
        .take(4)
        .toList();
  }

  List<EnrichedWarrantyItem> get filteredWarranties {
    final String q = _searchQuery.trim().toLowerCase();
    return enrichedWarranties.where((EnrichedWarrantyItem ew) {
      final WarrantyItem item = ew.item;
      final bool matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;

      bool matchesStatus = true;
      if (_selectedStatus == 'Claimed') {
        matchesStatus = item.isClaimed;
      } else if (_selectedStatus != 'All') {
        matchesStatus = ew.metrics.status.label == _selectedStatus;
      }

      final bool matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.brand.toLowerCase().contains(q) ||
          item.retailer.toLowerCase().contains(q) ||
          item.serialNumber.toLowerCase().contains(q) ||
          item.modelNumber.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);

      return matchesCategory && matchesStatus && matchesQuery;
    }).toList();
  }

  AlertBuckets get alertItems {
    final List<EnrichedWarrantyItem> list = enrichedWarranties;
    final List<EnrichedWarrantyItem> urgent = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.expiringSoon)
        .toList()
      ..sort((EnrichedWarrantyItem a, EnrichedWarrantyItem b) =>
          a.metrics.remainingDays.compareTo(b.metrics.remainingDays));

    final List<EnrichedWarrantyItem> upcoming60 = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.active &&
            w.metrics.remainingDays > _prefs.reminderCadenceDays &&
            w.metrics.remainingDays <= 60)
        .toList()
      ..sort((EnrichedWarrantyItem a, EnrichedWarrantyItem b) =>
          a.metrics.remainingDays.compareTo(b.metrics.remainingDays));

    final List<EnrichedWarrantyItem> expired = list
        .where((EnrichedWarrantyItem w) =>
            w.metrics.status == WarrantyStatus.expired)
        .toList()
      ..sort((EnrichedWarrantyItem a, EnrichedWarrantyItem b) =>
          b.metrics.remainingDays.compareTo(a.metrics.remainingDays));

    return AlertBuckets(
      urgent: urgent,
      upcoming60: upcoming60,
      expired: expired,
    );
  }

  int get totalAlertsBadge {
    final AlertBuckets buckets = alertItems;
    return buckets.urgent.length + buckets.expired.length;
  }

  EnrichedWarrantyItem? get selectedWarranty {
    if (_selectedWarrantyId == null) return null;
    for (final EnrichedWarrantyItem ew in enrichedWarranties) {
      if (ew.item.id == _selectedWarrantyId) return ew;
    }
    return null;
  }

  EnrichedWarrantyItem? get claimSheetWarranty {
    if (_claimSheetWarrantyId == null) return null;
    for (final EnrichedWarrantyItem ew in enrichedWarranties) {
      if (ew.item.id == _claimSheetWarrantyId) return ew;
    }
    return null;
  }

  void showToast(String msg) {
    _toastTimer?.cancel();
    _toastMessage = msg;
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      _toastMessage = null;
      notifyListeners();
    });
  }

  void dispatch(VaultEvent event) {
    switch (event) {
      case NavigateTabEvent(:final tab):
        VaultFeedback.selection();
        _activeTab = tab;
        notifyListeners();

      case OpenDetailEvent(:final id):
        VaultFeedback.light();
        _selectedWarrantyId = id;
        notifyListeners();

      case CloseDetailEvent():
        VaultFeedback.light();
        _selectedWarrantyId = null;
        notifyListeners();

      case OpenAddFormEvent():
        VaultFeedback.light();
        _isFormOpen = true;
        _editingWarranty = null;
        notifyListeners();

      case OpenEditFormEvent(:final item):
        VaultFeedback.light();
        _isFormOpen = true;
        _editingWarranty = item;
        _selectedWarrantyId = null;
        notifyListeners();

      case CloseFormEvent():
        VaultFeedback.light();
        _isFormOpen = false;
        _editingWarranty = null;
        notifyListeners();

      case SaveWarrantyEvent(:final payload):
        final String computedExp = calculateExpirationDate(
          payload.purchaseDate,
          payload.durationMonths,
        );
        if (_editingWarranty != null) {
          final String editId = _editingWarranty!.id;
          _warranties = _warranties.map((WarrantyItem item) {
            if (item.id == editId) {
              return payload.copyWith(
                id: editId,
                expirationDate: computedExp,
                claims: item.claims,
              );
            }
            return item;
          }).toList();
          VaultFeedback.success();
          showToast('Warranty updated in Vault');
        } else {
          final WarrantyItem newItem = payload.copyWith(
            id: 'wv-${DateTime.now().millisecondsSinceEpoch}',
            expirationDate: computedExp,
            claims: const <ClaimEntry>[],
          );
          _warranties = <WarrantyItem>[newItem, ..._warranties];
          VaultFeedback.success();
          showToast('New warranty added to Vault');
          final DateTime? pDate = DateTime.tryParse(newItem.purchaseDate);
          final DateTime? eDate = DateTime.tryParse(newItem.expirationDate);
          if (pDate != null && eDate != null) {
            SutradhaarEventBus.instance.emit(
              WarrantyAddedEvent(
                itemId: newItem.id,
                title: newItem.name,
                brand: newItem.brand,
                purchaseDate: pDate,
                expiryDate: eDate,
              ),
            );
          }
        }
        _isFormOpen = false;
        _editingWarranty = null;
        _storage.saveWarranties(_warranties);
        unawaited(_rescheduleWarrantyReminders());
        notifyListeners();

      case DeleteWarrantyEvent(:final id):
        _warranties =
            _warranties.where((WarrantyItem item) => item.id != id).toList();
        if (_selectedWarrantyId == id) {
          _selectedWarrantyId = null;
        }
        _storage.saveWarranties(_warranties);
        unawaited(_rescheduleWarrantyReminders());
        VaultFeedback.alert();
        showToast('Warranty archived/deleted');

      case ToggleClaimedEvent(:final id):
        bool nextClaimedState = false;
        _warranties = _warranties.map((WarrantyItem item) {
          if (item.id == id) {
            nextClaimedState = !item.isClaimed;
            return item.copyWith(isClaimed: nextClaimedState);
          }
          return item;
        }).toList();
        _storage.saveWarranties(_warranties);
        VaultFeedback.medium();
        showToast(
          nextClaimedState ? 'Marked as Claimed' : 'Unmarked Claimed status',
        );

      case ToggleCoverageTypeEvent(:final id):
        _warranties = _warranties.map((WarrantyItem item) {
          if (item.id == id) {
            final String nextType = item.coverageType == 'Extended / AMC'
                ? 'Standard Manufacturer'
                : 'Extended / AMC';
            return item.copyWith(coverageType: nextType);
          }
          return item;
        }).toList();
        _storage.saveWarranties(_warranties);
        VaultFeedback.medium();
        showToast('Coverage plan type toggled');

      case AddClaimEntryEvent(
          :final warrantyId,
          :final date,
          :final ticketId,
          :final status,
          :final note,
        ):
        final int randNum = 1000 + (DateTime.now().millisecondsSinceEpoch % 9000);
        final String finalTicket =
            ticketId.trim().isNotEmpty ? ticketId.trim() : 'TKT-$randNum';
        final ClaimEntry entry = ClaimEntry(
          id: 'clm-${DateTime.now().millisecondsSinceEpoch}',
          date: date.isNotEmpty ? date : kReferenceDateStr,
          ticketId: finalTicket,
          status: status.isNotEmpty ? status : 'Open',
          note: note.trim().isNotEmpty ? note.trim() : 'Service / claim logged',
        );
        _warranties = _warranties.map((WarrantyItem item) {
          if (item.id == warrantyId) {
            return item.copyWith(
              isClaimed: true,
              claims: <ClaimEntry>[entry, ...item.claims],
            );
          }
          return item;
        }).toList();
        _storage.saveWarranties(_warranties);
        VaultFeedback.success();
        showToast('Claim ${entry.ticketId} added to history');

      case DeleteClaimEntryEvent(:final warrantyId, :final claimId):
        _warranties = _warranties.map((WarrantyItem item) {
          if (item.id == warrantyId) {
            return item.copyWith(
              claims: item.claims
                  .where((ClaimEntry c) => c.id != claimId)
                  .toList(),
            );
          }
          return item;
        }).toList();
        _storage.saveWarranties(_warranties);
        unawaited(_rescheduleWarrantyReminders());
        VaultFeedback.alert();
        showToast('Claim entry removed');

      case OpenClaimSheetEvent(:final id):
        VaultFeedback.light();
        _claimSheetWarrantyId = id;
        notifyListeners();

      case CloseClaimSheetEvent():
        VaultFeedback.light();
        _claimSheetWarrantyId = null;
        notifyListeners();

      case SetSearchEvent(:final query):
        _searchQuery = query;
        notifyListeners();

      case SetCategoryEvent(:final category):
        VaultFeedback.selection();
        _selectedCategory = category;
        notifyListeners();

      case SetStatusEvent(:final status):
        VaultFeedback.selection();
        _selectedStatus = status;
        notifyListeners();

      case ResetFiltersEvent():
        VaultFeedback.selection();
        _searchQuery = '';
        _selectedCategory = 'All';
        _selectedStatus = 'All';
        notifyListeners();

      case SetCadenceEvent(:final days):
        VaultFeedback.selection();
        _prefs = _prefs.copyWith(reminderCadenceDays: days);
        _storage.savePrefs(_prefs);
        showToast('Expiry alert window set to $days days');

      case ToggleDarkModeEvent():
        VaultFeedback.selection();
        ThemeController.instance.setDarkMode(
            !ThemeController.instance.darkMode);
        showToast(ThemeController.instance.darkMode
            ? 'Dark mode enabled'
            : 'Emerald light mode enabled');

      case ResetDemoDataEvent():
        VaultFeedback.medium();
        _warranties = buildInitialWarranties();
        _storage.saveWarranties(_warranties);
        showToast('Demo warranties restored');

      case ImportWarrantiesEvent(:final items):
        if (items.isEmpty) {
          VaultFeedback.alert();
          showToast('No valid warranties found in file');
          break;
        }
        final Set<String> existingIds =
            _warranties.map((WarrantyItem p) => p.id).toSet();
        final List<WarrantyItem> normalized = <WarrantyItem>[];
        for (int idx = 0; idx < items.length; idx++) {
          final WarrantyItem raw = items[idx];
          final String pDate =
              raw.purchaseDate.isNotEmpty ? raw.purchaseDate : '2026-11-01';
          final int dur = raw.durationMonths > 0 ? raw.durationMonths : 12;
          final String candidateId = raw.id.isNotEmpty
              ? raw.id
              : 'wv-imp-${DateTime.now().millisecondsSinceEpoch}-$idx';
          normalized.add(
            raw.copyWith(
              id: existingIds.contains(candidateId)
                  ? '$candidateId-$idx'
                  : candidateId,
              purchaseDate: pDate,
              durationMonths: dur,
              expirationDate: raw.expirationDate.isNotEmpty
                  ? raw.expirationDate
                  : calculateExpirationDate(pDate, dur),
            ),
          );
        }
        _warranties = <WarrantyItem>[...normalized, ..._warranties];
        _storage.saveWarranties(_warranties);
        VaultFeedback.success();
        showToast('Imported ${items.length} warranties');

      case CopySerialEvent(:final serial, :final id):
        if (serial.isEmpty) break;
        Clipboard.setData(ClipboardData(text: serial));
        VaultFeedback.light();
        _copyTimer?.cancel();
        _copiedSerialId = id;
        showToast('Serial number copied');
        _copyTimer = Timer(const Duration(milliseconds: 1800), () {
          if (_copiedSerialId == id) {
            _copiedSerialId = null;
            notifyListeners();
          }
        });

      case ShareWarrantyEvent(:final item):
        VaultFeedback.light();
        final String summaryText =
            '${item.name} (${item.brand}) • S/N: ${item.serialNumber.isNotEmpty ? item.serialNumber : 'N/A'} • Expires ${formatDisplayDate(item.expirationDate)} • ${item.coverageType}';
        _shareText(summaryText, title: 'Warranty: ${item.name}');

      case ExportDataEvent(:final asCsv):
        VaultFeedback.light();
        _exportData(asCsv: asCsv);
    }
  }

  Future<void> _shareText(String text, {required String title}) async {
    try {
      await Share.share(text, subject: title);
      showToast('Warranty details shared');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      showToast('Warranty summary copied to clipboard');
    }
  }

  Future<void> _exportData({required bool asCsv}) async {
    final String content = asCsv
        ? warrantiesToCsv(_warranties)
        : const JsonEncoder.withIndent('  ')
            .convert(_warranties.map((WarrantyItem e) => e.toJson()).toList());
    final String todayStr = DateTime.now().toIso8601String().split('T')[0];
    final String fileName = asCsv
        ? 'warranty-vault-$todayStr.csv'
        : 'warranty-vault-$todayStr.json';
    try {
      if (kIsWeb) {
        await Clipboard.setData(ClipboardData(text: content));
        showToast('${asCsv ? 'CSV' : 'JSON'} copied to clipboard');
        return;
      }
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/$fileName');
      await file.writeAsString(content);
      await Share.shareXFiles(
        <XFile>[XFile(file.path)],
        subject: 'WarrantyVault Backup ($fileName)',
      );
      showToast('Exported $fileName');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: content));
      showToast('${asCsv ? 'CSV' : 'JSON'} copied to clipboard');
    }
  }

  Future<void> _rescheduleWarrantyReminders() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleWarranty);
    if (!enabled) return;
    final now = DateTime.now();
    const offsets = [30, 7, 1];
    for (final w in _warranties) {
      final expiry = DateTime.tryParse(w.expirationDate);
      for (var i = 0; i < offsets.length; i++) {
        final nid = 400000 + ((w.id.hashCode.abs() + i) % 80000);
        if (w.isClaimed || expiry == null) {
          await AppNotificationHub.instance.cancel(nid);
          continue;
        }
        final daysBefore = offsets[i];
        final trigger = DateTime(expiry.year, expiry.month, expiry.day, 9, 0)
            .subtract(Duration(days: daysBefore));
        if (trigger.isAfter(now)) {
          await AppNotificationHub.instance.scheduleExact(
            id: nid,
            title: 'Warranty Expiring: ${w.name}',
            body: daysBefore == 1
                ? 'Expires tomorrow!'
                : 'Expires in $daysBefore days',
            scheduledTime: trigger,
            channelId: AppNotificationHub.channelWarranty,
            channelName: 'Warranty Alerts',
            payload: 'warranty:${w.id}',
          );
        }
      }
    }
  }

  @override
  void dispose() {
    ThemeController.instance.removeListener(_onThemeChanged);
    _toastTimer?.cancel();
    _copyTimer?.cancel();
    super.dispose();
  }
}
