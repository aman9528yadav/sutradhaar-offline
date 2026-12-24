import 'dart:convert';

const String kStorageKey = 'warranty_vault_items_v2';
const String kPrefsStorageKey = 'warranty_vault_prefs_v1';
const String kReferenceDateStr = '2026-11-26';

const List<String> kCategories = <String>[
  'All',
  'Electronics',
  'Appliances',
  'Home & Living',
  'Automotive',
  'Tools',
];

const List<String> kFormCategories = <String>[
  'Electronics',
  'Appliances',
  'Home & Living',
  'Automotive',
  'Tools',
];

const List<String> kStatusFilters = <String>[
  'All',
  'Active',
  'Expiring Soon',
  'Expired',
  'Claimed',
];

const List<int> kDurationsMonths = <int>[6, 12, 18, 24, 36, 60];
const List<int> kCadenceOptions = <int>[90, 30, 7];

enum WarrantyStatus {
  active('Active'),
  expiringSoon('Expiring Soon'),
  expired('Expired');

  const WarrantyStatus(this.label);
  final String label;
}

class ClaimEntry {
  const ClaimEntry({
    required this.id,
    required this.date,
    required this.ticketId,
    required this.status,
    required this.note,
  });

  final String id;
  final String date;
  final String ticketId;
  final String status; // 'Open' | 'In Repair' | 'Resolved' | 'Rejected'
  final String note;

  factory ClaimEntry.fromJson(Map<String, dynamic> json) {
    return ClaimEntry(
      id: (json['id'] ?? '').toString(),
      date: (json['date'] ?? kReferenceDateStr).toString(),
      ticketId: (json['ticketId'] ?? '').toString(),
      status: (json['status'] ?? 'Open').toString(),
      note: (json['note'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'ticketId': ticketId,
        'status': status,
        'note': note,
      };
}

class WarrantyItem {
  const WarrantyItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.retailer,
    required this.category,
    required this.purchaseDate,
    required this.durationMonths,
    required this.expirationDate,
    required this.serialNumber,
    required this.modelNumber,
    required this.price,
    required this.coverageType,
    required this.returnWindowDays,
    required this.isClaimed,
    required this.supportPhone,
    required this.supportEmail,
    required this.supportUrl,
    required this.invoiceNumber,
    required this.hasReceiptPhoto,
    required this.receiptLabel,
    required this.receiptDataUrl,
    required this.notes,
    required this.claims,
  });

  final String id;
  final String name;
  final String brand;
  final String retailer;
  final String category;
  final String purchaseDate;
  final int durationMonths;
  final String expirationDate;
  final String serialNumber;
  final String modelNumber;
  final double price;
  final String coverageType; // 'Standard Manufacturer' | 'Extended / AMC'
  final int returnWindowDays;
  final bool isClaimed;
  final String supportPhone;
  final String supportEmail;
  final String supportUrl;
  final String invoiceNumber;
  final bool hasReceiptPhoto;
  final String receiptLabel;
  final String? receiptDataUrl;
  final String notes;
  final List<ClaimEntry> claims;

  WarrantyItem copyWith({
    String? id,
    String? name,
    String? brand,
    String? retailer,
    String? category,
    String? purchaseDate,
    int? durationMonths,
    String? expirationDate,
    String? serialNumber,
    String? modelNumber,
    double? price,
    String? coverageType,
    int? returnWindowDays,
    bool? isClaimed,
    String? supportPhone,
    String? supportEmail,
    String? supportUrl,
    String? invoiceNumber,
    bool? hasReceiptPhoto,
    String? receiptLabel,
    String? receiptDataUrl,
    bool clearReceiptDataUrl = false,
    String? notes,
    List<ClaimEntry>? claims,
  }) {
    return WarrantyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      retailer: retailer ?? this.retailer,
      category: category ?? this.category,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      durationMonths: durationMonths ?? this.durationMonths,
      expirationDate: expirationDate ?? this.expirationDate,
      serialNumber: serialNumber ?? this.serialNumber,
      modelNumber: modelNumber ?? this.modelNumber,
      price: price ?? this.price,
      coverageType: coverageType ?? this.coverageType,
      returnWindowDays: returnWindowDays ?? this.returnWindowDays,
      isClaimed: isClaimed ?? this.isClaimed,
      supportPhone: supportPhone ?? this.supportPhone,
      supportEmail: supportEmail ?? this.supportEmail,
      supportUrl: supportUrl ?? this.supportUrl,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      hasReceiptPhoto: hasReceiptPhoto ?? this.hasReceiptPhoto,
      receiptLabel: receiptLabel ?? this.receiptLabel,
      receiptDataUrl:
          clearReceiptDataUrl ? null : (receiptDataUrl ?? this.receiptDataUrl),
      notes: notes ?? this.notes,
      claims: claims ?? this.claims,
    );
  }

  factory WarrantyItem.fromJson(Map<String, dynamic> json) {
    final String pDate = (json['purchaseDate'] ?? '2026-11-01').toString();
    final int dur = int.tryParse((json['durationMonths'] ?? 12).toString()) ?? 12;
    final String rawExp = (json['expirationDate'] ?? '').toString();
    final String expDate =
        rawExp.isNotEmpty ? rawExp : calculateExpirationDate(pDate, dur);

    final List<dynamic> rawClaims =
        json['claims'] is List ? json['claims'] as List<dynamic> : <dynamic>[];

    return WarrantyItem(
      id: (json['id'] ?? 'wv-${DateTime.now().millisecondsSinceEpoch}').toString(),
      name: (json['name'] ?? '').toString(),
      brand: (json['brand'] ?? 'Generic').toString(),
      retailer: (json['retailer'] ?? 'Direct Store').toString(),
      category: kFormCategories.contains(json['category'])
          ? json['category'].toString()
          : 'Electronics',
      purchaseDate: pDate,
      durationMonths: dur,
      expirationDate: expDate,
      serialNumber: (json['serialNumber'] ?? '').toString(),
      modelNumber: (json['modelNumber'] ?? '').toString(),
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0,
      coverageType: json['coverageType'] == 'Extended / AMC'
          ? 'Extended / AMC'
          : 'Standard Manufacturer',
      returnWindowDays:
          int.tryParse((json['returnWindowDays'] ?? 0).toString()) ?? 0,
      isClaimed: json['isClaimed'] == true ||
          json['isClaimed'].toString().toLowerCase() == 'true',
      supportPhone: (json['supportPhone'] ?? '').toString(),
      supportEmail: (json['supportEmail'] ?? '').toString(),
      supportUrl: (json['supportUrl'] ?? '').toString(),
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      hasReceiptPhoto: json['hasReceiptPhoto'] == true,
      receiptLabel: (json['receiptLabel'] ?? '').toString(),
      receiptDataUrl: json['receiptDataUrl']?.toString(),
      notes: (json['notes'] ?? '').toString(),
      claims: rawClaims
          .whereType<Map<String, dynamic>>()
          .map(ClaimEntry.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'brand': brand,
        'retailer': retailer,
        'category': category,
        'purchaseDate': purchaseDate,
        'durationMonths': durationMonths,
        'expirationDate': expirationDate,
        'serialNumber': serialNumber,
        'modelNumber': modelNumber,
        'price': price,
        'coverageType': coverageType,
        'returnWindowDays': returnWindowDays,
        'isClaimed': isClaimed,
        'supportPhone': supportPhone,
        'supportEmail': supportEmail,
        'supportUrl': supportUrl,
        'invoiceNumber': invoiceNumber,
        'hasReceiptPhoto': hasReceiptPhoto,
        'receiptLabel': receiptLabel,
        'receiptDataUrl': receiptDataUrl,
        'notes': notes,
        'claims': claims.map((c) => c.toJson()).toList(),
      };
}

class WarrantyMetrics {
  const WarrantyMetrics({
    required this.totalDays,
    required this.remainingDays,
    required this.progressPercent,
    required this.status,
    required this.returnDaysLeft,
    required this.hasActiveReturnWindow,
  });

  final int totalDays;
  final int remainingDays;
  final double progressPercent;
  final WarrantyStatus status;
  final int returnDaysLeft;
  final bool hasActiveReturnWindow;
}

class EnrichedWarrantyItem {
  const EnrichedWarrantyItem({
    required this.item,
    required this.metrics,
  });

  final WarrantyItem item;
  final WarrantyMetrics metrics;
}

class VaultPrefs {
  const VaultPrefs({
    required this.darkMode,
    required this.reminderCadenceDays,
  });

  final bool darkMode;
  final int reminderCadenceDays;

  VaultPrefs copyWith({
    bool? darkMode,
    int? reminderCadenceDays,
  }) {
    return VaultPrefs(
      darkMode: darkMode ?? this.darkMode,
      reminderCadenceDays: reminderCadenceDays ?? this.reminderCadenceDays,
    );
  }

  factory VaultPrefs.fromJson(Map<String, dynamic> json) {
    final int rawCadence =
        int.tryParse((json['reminderCadenceDays'] ?? 30).toString()) ?? 30;
    return VaultPrefs(
      darkMode: json['darkMode'] == true,
      reminderCadenceDays:
          kCadenceOptions.contains(rawCadence) ? rawCadence : 30,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'darkMode': darkMode,
        'reminderCadenceDays': reminderCadenceDays,
      };
}

class VaultSummaryStats {
  const VaultSummaryStats({
    required this.totalProtectedValue,
    required this.activeCount,
    required this.expiringSoonCount,
    required this.expiredCount,
    required this.claimedCount,
  });

  final double totalProtectedValue;
  final int activeCount;
  final int expiringSoonCount;
  final int expiredCount;
  final int claimedCount;
}

class AlertBuckets {
  const AlertBuckets({
    required this.urgent,
    required this.upcoming60,
    required this.expired,
  });

  final List<EnrichedWarrantyItem> urgent;
  final List<EnrichedWarrantyItem> upcoming60;
  final List<EnrichedWarrantyItem> expired;
}

String calculateExpirationDate(String purchaseDateStr, int durationMonths) {
  if (purchaseDateStr.isEmpty) return '';
  final List<String> parts = purchaseDateStr.split('-');
  if (parts.length != 3) return purchaseDateStr;

  final int? year = int.tryParse(parts[0]);
  final int? month = int.tryParse(parts[1]);
  final int? day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return purchaseDateStr;

  final int targetMonthIndex = (month - 1) + durationMonths;
  final int targetYear = year + (targetMonthIndex / 12).floor();
  final int normalizedMonth = ((targetMonthIndex % 12) + 12) % 12;

  final int maxDayInMonth = DateTime(targetYear, normalizedMonth + 2, 0).day;
  final int clampedDay = day > maxDayInMonth ? maxDayInMonth : day;

  final String yyyy = targetYear.toString().padLeft(4, '0');
  final String mm = (normalizedMonth + 1).toString().padLeft(2, '0');
  final String dd = clampedDay.toString().padLeft(2, '0');
  return '$yyyy-$mm-$dd';
}

DateTime _parseIsoDate(String dateStr) {
  final List<String> p = dateStr.split('-');
  if (p.length == 3) {
    final int y = int.tryParse(p[0]) ?? 2026;
    final int m = int.tryParse(p[1]) ?? 11;
    final int d = int.tryParse(p[2]) ?? 26;
    return DateTime(y, m, d);
  }
  return DateTime(2026, 11, 26);
}

WarrantyMetrics getWarrantyMetrics(
  WarrantyItem item, {
  String? referenceDateStr,
  int cadenceDays = 30,
}) {
  final DateTime start = _parseIsoDate(item.purchaseDate);
  final DateTime end = _parseIsoDate(item.expirationDate);
  final String refStr = (referenceDateStr != null && referenceDateStr.isNotEmpty)
      ? referenceDateStr
      : DateTime.now().toIso8601String().split('T')[0];
  final DateTime now = _parseIsoDate(refStr);

  final int rawTotalDays = end.difference(start).inDays;
  final int totalDays = rawTotalDays < 1 ? 1 : rawTotalDays;
  final int remainingDays = end.difference(now).inDays;
  final int elapsedDays = totalDays - remainingDays;
  final double progressPercent =
      ((elapsedDays / totalDays) * 100.0).clamp(0.0, 100.0);

  final int rawElapsedPurchase = now.difference(start).inDays;
  final int elapsedSincePurchaseDays =
      rawElapsedPurchase < 0 ? 0 : rawElapsedPurchase;
  final int returnDaysLeft = item.returnWindowDays - elapsedSincePurchaseDays;

  WarrantyStatus status = WarrantyStatus.active;
  if (remainingDays < 0) {
    status = WarrantyStatus.expired;
  } else if (remainingDays <= cadenceDays) {
    status = WarrantyStatus.expiringSoon;
  }

  return WarrantyMetrics(
    totalDays: totalDays,
    remainingDays: remainingDays,
    progressPercent: progressPercent,
    status: status,
    returnDaysLeft: returnDaysLeft,
    hasActiveReturnWindow: item.returnWindowDays > 0 && returnDaysLeft >= 0,
  );
}

String formatDisplayDate(String dateStr) {
  if (dateStr.isEmpty) return '—';
  final List<String> parts = dateStr.split('-');
  if (parts.length != 3) return dateStr;
  final int? y = int.tryParse(parts[0]);
  final int? m = int.tryParse(parts[1]);
  final int? d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null || m < 1 || m > 12) return dateStr;

  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String dd = d.toString().padLeft(2, '0');
  return '$dd ${months[m - 1]} $y';
}

String formatINR(num amount) {
  final int rounded = amount.round();
  final bool isNegative = rounded < 0;
  final String digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${isNegative ? '-' : ''}₹$digits';
  }
  final String lastThree = digits.substring(digits.length - 3);
  String remaining = digits.substring(0, digits.length - 3);
  final List<String> groups = <String>[];
  while (remaining.length > 2) {
    groups.insert(0, remaining.substring(remaining.length - 2));
    remaining = remaining.substring(0, remaining.length - 2);
  }
  if (remaining.isNotEmpty) {
    groups.insert(0, remaining);
  }
  return '${isNegative ? '-' : ''}₹${groups.join(',')},$lastThree';
}

String _escapeCsvField(Object? val) {
  final String str = (val ?? '').toString();
  if (str.contains('"') || str.contains(',') || str.contains('\n')) {
    return '"${str.replaceAll('"', '""')}"';
  }
  return str;
}

String warrantiesToCsv(List<WarrantyItem> items) {
  const List<String> headers = <String>[
    'id',
    'name',
    'brand',
    'retailer',
    'category',
    'purchaseDate',
    'durationMonths',
    'expirationDate',
    'serialNumber',
    'modelNumber',
    'price',
    'coverageType',
    'returnWindowDays',
    'isClaimed',
    'supportPhone',
    'supportEmail',
    'supportUrl',
    'invoiceNumber',
    'notes',
    'claimsCount',
  ];

  final List<String> rows = items.map((WarrantyItem w) {
    final Map<String, Object?> map = w.toJson();
    return headers.map((String h) {
      if (h == 'claimsCount') return _escapeCsvField(w.claims.length);
      if (h == 'price') return _escapeCsvField(w.price.round());
      return _escapeCsvField(map[h]);
    }).join(',');
  }).toList();

  return <String>[headers.join(','), ...rows].join('\n');
}

List<WarrantyItem> parseCsvToWarranties(String csvText) {
  final List<String> lines = const LineSplitter()
      .convert(csvText)
      .map((String l) => l.trim())
      .where((String l) => l.isNotEmpty)
      .toList();
  if (lines.length < 2) return <WarrantyItem>[];

  List<String> splitRow(String line) {
    final List<String> result = <String>[];
    final StringBuffer cur = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final String ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          cur.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(cur.toString());
        cur.clear();
      } else {
        cur.write(ch);
      }
    }
    result.add(cur.toString());
    return result;
  }

  final List<String> headers = splitRow(lines[0]);
  final List<WarrantyItem> parsed = <WarrantyItem>[];

  for (int idx = 0; idx < lines.length - 1; idx++) {
    final List<String> cols = splitRow(lines[idx + 1]);
    final Map<String, String> obj = <String, String>{};
    for (int i = 0; i < headers.length; i++) {
      obj[headers[i]] = i < cols.length ? cols[i] : '';
    }
    final String pDate =
        (obj['purchaseDate'] ?? '').isNotEmpty ? obj['purchaseDate']! : '2026-11-01';
    final int dur = int.tryParse(obj['durationMonths'] ?? '') ?? 12;
    final String inv = (obj['invoiceNumber'] ?? '').isNotEmpty
        ? obj['invoiceNumber']!
        : 'IMP-${idx + 100}';

    parsed.add(
      WarrantyItem(
        id: (obj['id'] ?? '').isNotEmpty
            ? obj['id']!
            : 'wv-imp-${DateTime.now().millisecondsSinceEpoch}-$idx',
        name: (obj['name'] ?? '').isNotEmpty
            ? obj['name']!
            : 'Imported Item ${idx + 1}',
        brand: (obj['brand'] ?? '').isNotEmpty ? obj['brand']! : 'Generic',
        retailer:
            (obj['retailer'] ?? '').isNotEmpty ? obj['retailer']! : 'Imported Store',
        category: kFormCategories.contains(obj['category'])
            ? obj['category']!
            : 'Electronics',
        purchaseDate: pDate,
        durationMonths: dur,
        expirationDate: (obj['expirationDate'] ?? '').isNotEmpty
            ? obj['expirationDate']!
            : calculateExpirationDate(pDate, dur),
        serialNumber: obj['serialNumber'] ?? '',
        modelNumber: obj['modelNumber'] ?? '',
        price: double.tryParse(obj['price'] ?? '') ?? 0,
        coverageType: obj['coverageType'] == 'Extended / AMC'
            ? 'Extended / AMC'
            : 'Standard Manufacturer',
        returnWindowDays: int.tryParse(obj['returnWindowDays'] ?? '') ?? 7,
        isClaimed: (obj['isClaimed'] ?? '').toLowerCase() == 'true',
        supportPhone: (obj['supportPhone'] ?? '').isNotEmpty
            ? obj['supportPhone']!
            : '1800-100-2000',
        supportEmail: (obj['supportEmail'] ?? '').isNotEmpty
            ? obj['supportEmail']!
            : 'support@brand.example.com',
        supportUrl: (obj['supportUrl'] ?? '').isNotEmpty
            ? obj['supportUrl']!
            : 'https://support.example.com',
        invoiceNumber: inv,
        hasReceiptPhoto: false,
        receiptLabel: inv.isNotEmpty ? '$inv.pdf' : '',
        receiptDataUrl: null,
        notes: obj['notes'] ?? '',
        claims: const <ClaimEntry>[],
      ),
    );
  }
  return parsed;
}

List<WarrantyItem> buildInitialWarranties() {
  return <WarrantyItem>[];
}
