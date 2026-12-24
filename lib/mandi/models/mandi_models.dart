class TrendPoint {
  final String day;
  final int price;

  const TrendPoint({required this.day, required this.price});

  Map<String, dynamic> toJson() => {'day': day, 'price': price};

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    return TrendPoint(
      day: (json['day'] ?? 'D1').toString(),
      price: (json['price'] as num?)?.round() ?? 0,
    );
  }
}

class MandiRateRecord {
  final String id;
  final String state;
  final String district;
  final String mandiNo;
  final String market;
  final String commodity;
  final String variety;
  final String category;
  final int minPrice;
  final int maxPrice;
  final int modalPrice;
  final int arrivalQtl;
  final List<TrendPoint> weeklyTrend;
  final String arrivalDate;
  final String arrivalIsoDate;
  final String changePct;
  final String trend;
  final String source;

  const MandiRateRecord({
    required this.id,
    required this.state,
    required this.district,
    required this.mandiNo,
    required this.market,
    required this.commodity,
    required this.variety,
    required this.category,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.arrivalQtl,
    required this.weeklyTrend,
    required this.arrivalDate,
    required this.arrivalIsoDate,
    required this.changePct,
    required this.trend,
    required this.source,
  });

  String get pairKey => '$commodity::$variety';

  MandiRateRecord copyWith({
    String? mandiNo,
    String? category,
    int? arrivalQtl,
    List<TrendPoint>? weeklyTrend,
  }) {
    return MandiRateRecord(
      id: id,
      state: state,
      district: district,
      mandiNo: mandiNo ?? this.mandiNo,
      market: market,
      commodity: commodity,
      variety: variety,
      category: category ?? this.category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      modalPrice: modalPrice,
      arrivalQtl: arrivalQtl ?? this.arrivalQtl,
      weeklyTrend: weeklyTrend ?? this.weeklyTrend,
      arrivalDate: arrivalDate,
      arrivalIsoDate: arrivalIsoDate,
      changePct: changePct,
      trend: trend,
      source: source,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'state': state,
        'district': district,
        'mandiNo': mandiNo,
        'market': market,
        'commodity': commodity,
        'variety': variety,
        'category': category,
        'minPrice': minPrice,
        'maxPrice': maxPrice,
        'modalPrice': modalPrice,
        'arrivalQtl': arrivalQtl,
        'weeklyTrend': weeklyTrend.map((e) => e.toJson()).toList(),
        'arrivalDate': arrivalDate,
        'arrivalIsoDate': arrivalIsoDate,
        'changePct': changePct,
        'trend': trend,
        'source': source,
      };

  factory MandiRateRecord.fromJson(Map<String, dynamic> json) {
    final rawTrend = json['weeklyTrend'];
    final trendList = rawTrend is List
        ? rawTrend
            .whereType<Map<String, dynamic>>()
            .map(TrendPoint.fromJson)
            .toList()
        : <TrendPoint>[];

    return MandiRateRecord(
      id: (json['id'] ?? '').toString(),
      state: (json['state'] ?? 'उत्तर प्रदेश').toString(),
      district: (json['district'] ?? 'मैनपुरी').toString(),
      mandiNo: (json['mandiNo'] ?? 'मंडी #101').toString(),
      market: (json['market'] ?? 'मुख्य मंडी').toString(),
      commodity: (json['commodity'] ?? 'धान').toString(),
      variety: (json['variety'] ?? 'सामान्य').toString(),
      category: (json['category'] ?? 'अनाज').toString(),
      minPrice: (json['minPrice'] as num?)?.round() ?? 2000,
      maxPrice: (json['maxPrice'] as num?)?.round() ?? 2300,
      modalPrice: (json['modalPrice'] as num?)?.round() ?? 2200,
      arrivalQtl: (json['arrivalQtl'] as num?)?.round() ?? 180,
      weeklyTrend: trendList,
      arrivalDate: (json['arrivalDate'] ?? '').toString(),
      arrivalIsoDate: (json['arrivalIsoDate'] ?? '').toString(),
      changePct: (json['changePct'] ?? '1.4').toString(),
      trend: (json['trend'] ?? 'up').toString(),
      source: (json['source'] ?? 'कैश / एगमार्कनेट').toString(),
    );
  }
}

class LocalBuyer {
  final String id;
  final String name;
  final String phone;
  final String cropFocus;
  final String district;
  final String subMandi;

  const LocalBuyer({
    required this.id,
    required this.name,
    required this.phone,
    required this.cropFocus,
    required this.district,
    required this.subMandi,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'cropFocus': cropFocus,
        'district': district,
        'subMandi': subMandi,
      };

  factory LocalBuyer.fromJson(Map<String, dynamic> json) {
    return LocalBuyer(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      cropFocus: (json['cropFocus'] ?? 'सभी फ़सलें').toString(),
      district: (json['district'] ?? '').toString(),
      subMandi: (json['subMandi'] ?? 'सभी मंडियाँ').toString(),
    );
  }
}

class GallaEntry {
  final String id;
  final String type;
  final double amount;
  final String note;
  final String mode;

  const GallaEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.note,
    required this.mode,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'note': note,
        'mode': mode,
      };

  factory GallaEntry.fromJson(Map<String, dynamic> json) {
    return GallaEntry(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'in').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      note: (json['note'] ?? '').toString(),
      mode: (json['mode'] ?? 'नकद').toString(),
    );
  }
}

class StatusBannerMessage {
  final String type;
  final String text;

  const StatusBannerMessage({required this.type, required this.text});
}

class WeighPrefillData {
  final String cropName;
  final String marketName;
  final String ratePerKg;
  final int timestamp;

  const WeighPrefillData({
    required this.cropName,
    required this.marketName,
    required this.ratePerKg,
    required this.timestamp,
  });
}

class DistrictOfficeContact {
  final String officeLabel;
  final String phone;
  final String note;

  const DistrictOfficeContact({
    required this.officeLabel,
    required this.phone,
    required this.note,
  });
}
