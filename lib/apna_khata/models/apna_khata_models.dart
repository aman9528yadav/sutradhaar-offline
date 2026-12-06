import 'package:flutter/material.dart';
import '../utils/apna_khata_utils.dart';
enum PartyType { customer, supplier }

enum EntryType { gave, got }

enum PaymentMode { cash, upi, bank, cheque }

extension PaymentModeX on PaymentMode {
  String get label {
    switch (this) {
      case PaymentMode.cash:
        return 'Cash';
      case PaymentMode.upi:
        return 'UPI';
      case PaymentMode.bank:
        return 'Bank';
      case PaymentMode.cheque:
        return 'Cheque';
    }
  }

  static PaymentMode fromLabel(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'upi':
        return PaymentMode.upi;
      case 'bank':
        return PaymentMode.bank;
      case 'cheque':
        return PaymentMode.cheque;
      case 'cash':
      default:
        return PaymentMode.cash;
    }
  }
}

enum MainTab { parties, cashbook, reports, more }

enum PartyFilter { all, receivable, payable, settled, overdue }

enum ReportPeriod { d7, d30, all }

enum KhataThemeMode { emeraldLight, emeraldDark }

enum ToastTone { success, info, warning }

class LedgerEntry {
  final String id;
  final String partyId;
  final EntryType type;
  final double amount;
  final String note;
  final String date;
  final String time;
  final PaymentMode mode;
  final String? billNo;
  final String? dueDate;
  final bool settled;

  const LedgerEntry({
    required this.id,
    required this.partyId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    required this.time,
    required this.mode,
    this.billNo,
    this.dueDate,
    this.settled = false,
  });

  LedgerEntry copyWith({
    String? id,
    String? partyId,
    EntryType? type,
    double? amount,
    String? note,
    String? date,
    String? time,
    PaymentMode? mode,
    String? billNo,
    String? dueDate,
    bool? settled,
  }) {
    return LedgerEntry(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      time: time ?? this.time,
      mode: mode ?? this.mode,
      billNo: billNo ?? this.billNo,
      dueDate: dueDate ?? this.dueDate,
      settled: settled ?? this.settled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'partyId': partyId,
        'type': type.name,
        'amount': amount,
        'note': note,
        'date': date,
        'time': time,
        'mode': mode.label,
        if (billNo != null) 'billNo': billNo,
        if (dueDate != null) 'dueDate': dueDate,
        'settled': settled,
      };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: (json['id'] ?? '').toString(),
      partyId: (json['partyId'] ?? '').toString(),
      type: (json['type']?.toString() == 'got') ? EntryType.got : EntryType.gave,
      amount: ((json['amount'] ?? 0) as num).toDouble(),
      note: (json['note'] ?? '').toString(),
      date: (json['date'] ?? KhataFormatters.todayIso()).toString(),
      time: (json['time'] ?? KhataFormatters.nowTimeFormatted()).toString(),
      mode: PaymentModeX.fromLabel(json['mode']?.toString()),
      billNo: json['billNo']?.toString(),
      dueDate: json['dueDate']?.toString(),
      settled: json['settled'] == true,
    );
  }
}

class Party {
  final String id;
  final String name;
  final String phone;
  final PartyType type;
  final String? gstin;
  final String? address;
  final double? creditLimit;
  final String createdAt;

  const Party({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.gstin,
    this.address,
    this.creditLimit,
    required this.createdAt,
  });

  Party copyWith({
    String? id,
    String? name,
    String? phone,
    PartyType? type,
    String? gstin,
    String? address,
    double? creditLimit,
    String? createdAt,
  }) {
    return Party(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      creditLimit: creditLimit ?? this.creditLimit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'type': type.name,
        if (gstin != null) 'gstin': gstin,
        if (address != null) 'address': address,
        if (creditLimit != null) 'creditLimit': creditLimit,
        'createdAt': createdAt,
      };

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      type: (json['type']?.toString() == 'supplier')
          ? PartyType.supplier
          : PartyType.customer,
      gstin: json['gstin']?.toString(),
      address: json['address']?.toString(),
      creditLimit:
          json['creditLimit'] != null ? ((json['creditLimit'] as num)).toDouble() : null,
      createdAt: (json['createdAt'] ?? KhataFormatters.todayIso()).toString(),
    );
  }
}

class CashbookEntry {
  final String id;
  final String type;
  final double amount;
  final String category;
  final String note;
  final String date;
  final String time;
  final PaymentMode mode;
  final String? partyName;

  const CashbookEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.time,
    required this.mode,
    this.partyName,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'category': category,
        'note': note,
        'date': date,
        'time': time,
        'mode': mode.label,
        if (partyName != null) 'partyName': partyName,
      };

  factory CashbookEntry.fromJson(Map<String, dynamic> json) {
    return CashbookEntry(
      id: (json['id'] ?? '').toString(),
      type: (json['type']?.toString() == 'out') ? 'out' : 'in',
      amount: ((json['amount'] ?? 0) as num).toDouble(),
      category: (json['category'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      date: (json['date'] ?? KhataFormatters.todayIso()).toString(),
      time: (json['time'] ?? KhataFormatters.nowTimeFormatted()).toString(),
      mode: PaymentModeX.fromLabel(json['mode']?.toString()),
      partyName: json['partyName']?.toString(),
    );
  }
}

class BusinessProfile {
  final String businessName;
  final String ownerName;
  final String phone;
  final String upiId;
  final String gstin;
  final String address;
  final String currency;
  final int defaultReminderDays;

  const BusinessProfile({
    this.businessName = '',
    this.ownerName = '',
    this.phone = '',
    this.upiId = '',
    this.gstin = '',
    this.address = '',
    this.currency = '₹',
    this.defaultReminderDays = 7,
  });

  BusinessProfile copyWith({
    String? businessName,
    String? ownerName,
    String? phone,
    String? upiId,
    String? gstin,
    String? address,
    String? currency,
    int? defaultReminderDays,
  }) {
    return BusinessProfile(
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      upiId: upiId ?? this.upiId,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      currency: currency ?? this.currency,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'ownerName': ownerName,
        'phone': phone,
        'upiId': upiId,
        'gstin': gstin,
        'address': address,
        'currency': currency,
        'defaultReminderDays': defaultReminderDays,
      };

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      businessName: (json['businessName'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      upiId: (json['upiId'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      currency: (json['currency'] ?? '₹').toString(),
      defaultReminderDays: (json['defaultReminderDays'] as num?)?.toInt() ?? 7,
    );
  }
}

class StaffMember {
  final String id;
  final String name;
  final String role;
  final String phone;
  final bool active;

  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.active,
  });

  StaffMember copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    bool? active,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'phone': phone,
        'active': active,
      };

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role']?.toString() == 'Manager') ? 'Manager' : 'Staff',
      phone: (json['phone'] ?? '').toString(),
      active: json['active'] != false,
    );
  }
}

class PartyBalanceInfo {
  final double net;
  final double gaveTotal;
  final double gotTotal;
  final String lastEntryDate;
  final double overdueAmount;
  final String? nextDueDate;

  const PartyBalanceInfo({
    required this.net,
    required this.gaveTotal,
    required this.gotTotal,
    required this.lastEntryDate,
    required this.overdueAmount,
    this.nextDueDate,
  });
}

class SummaryStats {
  final double toReceive;
  final double toPay;
  final int overdueCount;
  final double cashInTotal;
  final double cashOutTotal;
  final double netCashInHand;
  final double todayIn;
  final double todayOut;

  const SummaryStats({
    required this.toReceive,
    required this.toPay,
    required this.overdueCount,
    required this.cashInTotal,
    required this.cashOutTotal,
    required this.netCashInHand,
    required this.todayIn,
    required this.todayOut,
  });
}

class DeletedSnapshot {
  final String label;
  final List<LedgerEntry> entries;
  final List<CashbookEntry> cashbook;
  final List<Party> parties;

  const DeletedSnapshot({
    required this.label,
    required this.entries,
    required this.cashbook,
    required this.parties,
  });
}

class ToastMessage {
  final int id;
  final String text;
  final ToastTone tone;

  const ToastMessage({
    required this.id,
    required this.text,
    this.tone = ToastTone.success,
  });
}

// ============================================================================
// FORMATTING & DATE HELPERS
// ============================================================================

