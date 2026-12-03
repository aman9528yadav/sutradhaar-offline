import 'dart:math' as math;
import '../data/mandi_seed_data.dart';
import '../models/mandi_models.dart';

const List<String> _kMonthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String getCurrentLocalIsoDate([DateTime? refDate]) {
  final d = refDate ?? DateTime.now();
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String formatIsoToDisplayDate(String? isoDateStr, [DateTime? fallbackDate]) {
  final target =
      (isoDateStr != null && isoDateStr.trim().isNotEmpty)
          ? isoDateStr.trim()
          : getCurrentLocalIsoDate(fallbackDate);
  final parts = target.split('-');
  if (parts.length != 3) {
    final now = fallbackDate ?? DateTime.now();
    return '${now.day.toString().padLeft(2, '0')} ${_kMonthsShort[now.month - 1]} ${now.year}';
  }
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null || m < 1 || m > 12 || d < 1 || d > 31) {
    final now = fallbackDate ?? DateTime.now();
    return '${now.day.toString().padLeft(2, '0')} ${_kMonthsShort[now.month - 1]} ${now.year}';
  }
  return '${d.toString().padLeft(2, '0')} ${_kMonthsShort[m - 1]} $y';
}

String formatCurrentDisplayTime([DateTime? dateObj]) {
  final d = dateObj ?? DateTime.now();
  final hour24 = d.hour;
  final ampm = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final min = d.minute.toString().padLeft(2, '0');
  return '${hour12.toString().padLeft(2, '0')}:$min $ampm';
}

String formatLiveHeaderStamp([DateTime? now]) {
  final dt = now ?? DateTime.now();
  return '${formatIsoToDisplayDate(getCurrentLocalIsoDate(dt), dt)} • ${formatCurrentDisplayTime(dt)}';
}

String resolveLatestAvailableIsoDate([String? candidateIsoDate]) {
  final todayIso = getCurrentLocalIsoDate();
  if (candidateIsoDate == null || candidateIsoDate.trim().isEmpty) {
    return todayIso;
  }
  final trimmed = candidateIsoDate.trim();
  return trimmed.compareTo(todayIso) > 0 ? trimmed : todayIso;
}

String parseApiDateToIso(dynamic rawDate) {
  if (rawDate == null) return '';
  final str = rawDate.toString().trim();
  final isoMatch = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(str);
  if (isoMatch != null) {
    return '${isoMatch.group(1)}-${isoMatch.group(2)}-${isoMatch.group(3)}';
  }
  final dmyMatch = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})').firstMatch(str);
  if (dmyMatch != null) {
    final y = dmyMatch.group(3)!;
    final m = dmyMatch.group(2)!.padLeft(2, '0');
    final d = dmyMatch.group(1)!.padLeft(2, '0');
    return '$y-$m-$d';
  }
  final parsed = DateTime.tryParse(str);
  if (parsed != null) {
    return getCurrentLocalIsoDate(parsed);
  }
  return '';
}

int getDateSeedOffset(String? isoDateStr) {
  final clean =
      (isoDateStr != null && isoDateStr.isNotEmpty) ? isoDateStr : getCurrentLocalIsoDate();
  int hash = 0;
  for (int i = 0; i < clean.length; i++) {
    hash = (hash * 31 + clean.codeUnitAt(i)) % 997;
  }
  final parts = clean.split('-');
  final dayNum = parts.length == 3 ? (int.tryParse(parts[2]) ?? 1) : 1;
  return (((hash + dayNum * 7) % 9) - 4) * 15;
}

String formatINR(num value) {
  if (!value.isFinite) return '₹0';
  final isNegative = value < 0;
  final absVal = value.abs();
  final isWhole = (absVal - absVal.roundToDouble()).abs() < 0.005;

  String formattedNumber;
  if (isWhole) {
    formattedNumber = _formatIndianInteger(absVal.round());
  } else {
    final fixed = absVal.toStringAsFixed(2);
    final split = fixed.split('.');
    final intPart = _formatIndianInteger(int.parse(split[0]));
    var decPart = split[1];
    if (decPart.endsWith('0')) {
      decPart = decPart.substring(0, 1);
    }
    formattedNumber = '$intPart.$decPart';
  }

  return '${isNegative ? '-' : ''}₹$formattedNumber';
}

String _formatIndianInteger(int n) {
  final s = n.toString();
  if (s.length <= 3) return s;
  final lastThree = s.substring(s.length - 3);
  final rest = s.substring(0, s.length - 3);
  final buffer = StringBuffer();
  for (int i = 0; i < rest.length; i++) {
    final remaining = rest.length - i;
    buffer.write(rest[i]);
    if (remaining > 1 && remaining % 2 == 1) {
      buffer.write(',');
    }
  }
  return '${buffer.toString()},$lastThree';
}

String formatRateValue(int modalPerQtl, String unit) {
  if (unit == 'kg') {
    final val = modalPerQtl / 100.0;
    final cleanStr = val == val.roundToDouble()
        ? val.round().toString()
        : double.parse(val.toStringAsFixed(2)).toString();
    return '₹$cleanStr / kg';
  }
  return '${formatINR(modalPerQtl)} / Qtl';
}

String normalizeCommodityName(dynamic rawName) {
  final str = (rawName ?? '').toString().trim();
  final lower = str.toLowerCase();
  if (str.isEmpty) return 'अन्य फ़सल';
  if (lower.contains('basmati')) return 'बासमती धान';
  if (lower.contains('paddy') || lower.contains('dhan') || str.contains('धान')) {
    return 'धान';
  }
  if (lower.contains('wheat') || str.contains('गेहूँ')) return 'गेहूँ';
  if (lower.contains('maize') || str.contains('मक्का')) return 'मक्का';
  if (lower.contains('bajra') || str.contains('बाजरा')) return 'बाजरा';
  if (lower.contains('mustard') || str.contains('सरसों')) return 'सरसों';
  if (lower.contains('potato') || str.contains('आलू')) return 'आलू';
  if (lower.contains('garlic') || str.contains('लहसुन')) return 'लहसुन';
  if (lower.contains('onion') || str.contains('प्याज़')) return 'प्याज़';
  if (lower.contains('chilli') || str.contains('मिर्च')) return 'हरी मिर्च';
  return str;
}

String inferCategory(String cropName) {
  if (['धान', 'बासमती धान', 'गेहूँ', 'मक्का', 'बाजरा'].contains(cropName)) {
    return 'अनाज';
  }
  if (cropName == 'सरसों') return 'तिलहन';
  if (['आलू', 'प्याज़', 'हरी मिर्च'].contains(cropName)) return 'सब्ज़ी';
  if (cropName == 'लहसुन') return 'मसाला';
  return 'अनाज';
}

String buildCanonicalMandiKey(MandiRateRecord rec) {
  return [
    rec.state.trim().toLowerCase(),
    rec.district.trim().toLowerCase(),
    rec.market.trim().toLowerCase(),
    rec.commodity.trim().toLowerCase(),
    rec.variety.trim().toLowerCase(),
  ].join('::');
}

List<MandiRateRecord> mergeLiveWithBaseline(
  List<MandiRateRecord> liveRecords,
  List<MandiRateRecord> baselineRecords,
  String targetIsoDate,
) {
  final map = <String, MandiRateRecord>{};
  for (final baseRow in baselineRecords) {
    map[buildCanonicalMandiKey(baseRow)] = baseRow;
  }
  for (final liveRow in liveRecords) {
    if (targetIsoDate.isNotEmpty &&
        liveRow.arrivalIsoDate.isNotEmpty &&
        liveRow.arrivalIsoDate != targetIsoDate) {
      continue;
    }
    final key = buildCanonicalMandiKey(liveRow);
    final existing = map[key];
    map[key] = liveRow.copyWith(
      mandiNo: existing?.mandiNo ?? getDistrictMandiNo(liveRow.district),
      category: existing?.category ?? liveRow.category,
      arrivalQtl:
          liveRow.arrivalQtl > 0 ? liveRow.arrivalQtl : (existing?.arrivalQtl ?? 220),
      weeklyTrend: liveRow.weeklyTrend.isNotEmpty
          ? liveRow.weeklyTrend
          : (existing?.weeklyTrend ?? const []),
    );
  }
  return map.values.toList();
}

List<MandiRateRecord> normalizeApiRecords(
  dynamic payload,
  String fallbackState,
  String fallbackIsoDate,
) {
  final latestIso = resolveLatestAvailableIsoDate(fallbackIsoDate);
  List<dynamic> rawList = const [];
  if (payload is List) {
    rawList = payload;
  } else if (payload is Map) {
    if (payload['records'] is List) {
      rawList = payload['records'] as List;
    } else if (payload['data'] is List) {
      rawList = payload['data'] as List;
    }
  }

  final out = <MandiRateRecord>[];
  for (int idx = 0; idx < rawList.length; idx++) {
    final row = rawList[idx];
    if (row is! Map) continue;

    final commodity = normalizeCommodityName(
      row['commodity'] ?? row['crop'] ?? row['commodity_name'] ?? 'अन्य फ़सल',
    );
    final variety =
        (row['variety'] ?? row['variety_name'] ?? row['grade'] ?? 'सामान्य / लोकल')
            .toString()
            .trim();
    final rawModal = _toNum(
      row['modal_price'] ?? row['modalPrice'] ?? row['price'] ?? row['max_price'],
    );
    final modalPrice = rawModal > 0 ? rawModal.round() : 2200;
    final rawMin = _toNum(row['min_price'] ?? row['minPrice']);
    final rawMax = _toNum(row['max_price'] ?? row['maxPrice']);
    final minPrice = rawMin > 0 ? rawMin.round() : (modalPrice * 0.94).round();
    final maxPrice = rawMax > 0 ? rawMax.round() : (modalPrice * 1.05).round();
    final rawArrival =
        _toNum(row['arrival_qtl'] ?? row['arrivals'] ?? row['arrivalQtl']);
    final arrivalQtl =
        rawArrival > 0 ? rawArrival.round() : 180 + ((idx * 29) % 260);
    final parsedIso = parseApiDateToIso(row['arrival_date'] ?? row['date']);
    final candidateIso = parsedIso.isNotEmpty ? parsedIso : latestIso;
    final resolvedIso =
        candidateIso.compareTo(latestIso) > 0 ? candidateIso : latestIso;
    final arrivalDate = formatIsoToDisplayDate(resolvedIso);
    final district =
        (row['district'] ?? row['district_name'] ?? 'मैनपुरी').toString().trim();
    final state =
        (row['state'] ?? row['state_name'] ?? fallbackState).toString().trim();
    final market =
        (row['market'] ?? row['market_name'] ?? 'मुख्य मंडी').toString().trim();

    if (commodity.isEmpty || modalPrice <= 0) continue;

    final trendSteps = [-3, -2, -1, -2, 0, 1, 1];
    final weeklyTrend = List<TrendPoint>.generate(trendSteps.length, (tIdx) {
      return TrendPoint(
        day: 'D${tIdx + 1}',
        price: math.max(500, modalPrice + trendSteps[tIdx] * 25),
      );
    });

    out.add(
      MandiRateRecord(
        id: (row['id'] ?? 'live-$idx-$commodity-$variety').toString(),
        state: state.isNotEmpty ? state : 'उत्तर प्रदेश',
        district: district.isNotEmpty ? district : 'मैनपुरी',
        mandiNo: getDistrictMandiNo(district.isNotEmpty ? district : 'मैनपुरी'),
        market: market.isNotEmpty ? market : 'मुख्य मंडी',
        commodity: commodity,
        variety: variety,
        category: inferCategory(commodity),
        minPrice: minPrice,
        maxPrice: maxPrice,
        modalPrice: modalPrice,
        arrivalQtl: arrivalQtl,
        weeklyTrend: weeklyTrend,
        arrivalDate: arrivalDate,
        arrivalIsoDate: resolvedIso,
        changePct: '1.4',
        trend: modalPrice >= (minPrice + maxPrice) / 2 ? 'up' : 'down',
        source: 'लाइव मंडी API',
      ),
    );
  }
  return out;
}

double _toNum(dynamic val) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString().trim()) ?? 0.0;
}
