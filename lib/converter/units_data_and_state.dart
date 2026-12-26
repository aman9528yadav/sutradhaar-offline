// Part 2/6: units_data_and_state.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_and_primitives.dart';
import '../../core/theme/theme_controller.dart';
// ============================================================================
// 1. IMMUTABLE DATA MODELS
// ============================================================================

class CategoryItem {
  final String id;
  final String name;
  final String icon;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class SystemItem {
  final String id;
  final String name;

  const SystemItem({
    required this.id,
    required this.name,
  });
}

class IndianStateLand {
  final String id;
  final String name;
  final double bighaSqm;
  final double biswaSqm;
  final double kathaSqm;
  final double marlaSqm;
  final double kanalSqm;
  final double groundSqm;
  final double ankanamSqm;
  final double lechaSqm;

  const IndianStateLand({
    required this.id,
    required this.name,
    required this.bighaSqm,
    required this.biswaSqm,
    required this.kathaSqm,
    required this.marlaSqm,
    required this.kanalSqm,
    required this.groundSqm,
    required this.ankanamSqm,
    required this.lechaSqm,
  });
}

class GoldKaratItem {
  final String id;
  final String label;
  final double purity;
  final String note;

  const GoldKaratItem({
    required this.id,
    required this.label,
    required this.purity,
    required this.note,
  });
}

class CookingIngredient {
  final String id;
  final String name;
  final double densityGPerMl;
  final String note;

  const CookingIngredient({
    required this.id,
    required this.name,
    required this.densityGPerMl,
    required this.note,
  });
}

class UnitItem {
  final String id;
  final String name;
  final String symbol;
  final double factor;
  final List<String> systems;
  final String? kind;
  final bool isCustom;
  final bool isManualRate;
  final bool isLiveRate;

  const UnitItem({
    required this.id,
    required this.name,
    required this.symbol,
    this.factor = 1.0,
    required this.systems,
    this.kind,
    this.isCustom = false,
    this.isManualRate = false,
    this.isLiveRate = false,
  });

  UnitItem copyWith({
    String? name,
    String? symbol,
    double? factor,
    List<String>? systems,
    String? kind,
    bool? isCustom,
    bool? isManualRate,
    bool? isLiveRate,
  }) {
    return UnitItem(
      id: id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      factor: factor ?? this.factor,
      systems: systems ?? this.systems,
      kind: kind ?? this.kind,
      isCustom: isCustom ?? this.isCustom,
      isManualRate: isManualRate ?? this.isManualRate,
      isLiveRate: isLiveRate ?? this.isLiveRate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbol': symbol,
        'factor': factor,
        'systems': systems,
        if (kind != null) 'kind': kind,
        'isCustom': isCustom,
      };

  factory UnitItem.fromJson(Map<String, dynamic> map) {
    return UnitItem(
      id: map['id']?.toString() ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: map['name']?.toString() ?? 'Custom Unit',
      symbol: map['symbol']?.toString() ?? 'u',
      factor: (map['factor'] is num) ? (map['factor'] as num).toDouble() : 1.0,
      systems: (map['systems'] is List)
          ? (map['systems'] as List).map((e) => e.toString()).toList()
          : const ['international', 'indian', 'scientific'],
      kind: map['kind']?.toString(),
      isCustom: map['isCustom'] == true,
    );
  }
}

class FavoritePair {
  final String id;
  final String category;
  final String from;
  final String to;
  final String label;

  const FavoritePair({
    required this.id,
    required this.category,
    required this.from,
    required this.to,
    required this.label,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'from': from,
        'to': to,
        'label': label,
      };

  factory FavoritePair.fromJson(Map<String, dynamic> map) {
    return FavoritePair(
      id: map['id']?.toString() ?? '',
      category: map['category']?.toString() ?? 'length',
      from: map['from']?.toString() ?? 'm',
      to: map['to']?.toString() ?? 'km',
      label: map['label']?.toString() ?? '',
    );
  }
}

class HistoryEntry {
  final String key;
  final String fromVal;
  final String fromSymbol;
  final String toVal;
  final String toName;
  final String toSymbol;
  final String category;
  final String fromId;
  final String toId;

  const HistoryEntry({
    required this.key,
    required this.fromVal,
    required this.fromSymbol,
    required this.toVal,
    required this.toName,
    required this.toSymbol,
    required this.category,
    required this.fromId,
    required this.toId,
  });

  Map<String, dynamic> toJson() => {
        'key': key,
        'fromVal': fromVal,
        'fromSymbol': fromSymbol,
        'toVal': toVal,
        'toName': toName,
        'toSymbol': toSymbol,
        'category': category,
        'fromId': fromId,
        'toId': toId,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> map) {
    return HistoryEntry(
      key: map['key']?.toString() ?? '',
      fromVal: map['fromVal']?.toString() ?? '1',
      fromSymbol: map['fromSymbol']?.toString() ?? '',
      toVal: map['toVal']?.toString() ?? '',
      toName: map['toName']?.toString() ?? '',
      toSymbol: map['toSymbol']?.toString() ?? '',
      category: map['category']?.toString() ?? 'length',
      fromId: map['fromId']?.toString() ?? 'm',
      toId: map['toId']?.toString() ?? 'km',
    );
  }
}

class ConvertedUnitItem {
  final UnitItem unit;
  final double numeric;
  final String formatted;

  const ConvertedUnitItem({
    required this.unit,
    required this.numeric,
    required this.formatted,
  });
}

class BulkResultRow {
  final String rawToken;
  final String formatted;

  const BulkResultRow({
    required this.rawToken,
    required this.formatted,
  });
}

class GoldPurityStats {
  final GoldKaratItem karatObj;
  final double grossGrams;
  final double fineGrams;
  final double fineTolas;
  final double estimatedInr;

  const GoldPurityStats({
    required this.karatObj,
    required this.grossGrams,
    required this.fineGrams,
    required this.fineTolas,
    required this.estimatedInr,
  });
}

class FuelTripStats {
  final double kmlVal;
  final double litersNeeded;
  final double totalCost;

  const FuelTripStats({
    required this.kmlVal,
    required this.litersNeeded,
    required this.totalCost,
  });
}

// ============================================================================
// 2. STATIC DATASETS (16 CATEGORIES, 3 SYSTEMS, 14 STATES, KARATS, DENSITIES)
// ============================================================================

const List<CategoryItem> kCategories = [
  CategoryItem(id: 'length', name: 'Length', icon: 'ruler'),
  CategoryItem(id: 'area', name: 'Area / Land', icon: 'maximize'),
  CategoryItem(id: 'weight', name: 'Weight / Mass', icon: 'scale'),
  CategoryItem(id: 'volume', name: 'Volume', icon: 'maximize'),
  CategoryItem(id: 'temperature', name: 'Temperature', icon: 'thermometer'),
  CategoryItem(id: 'time', name: 'Time & Duration', icon: 'clock'),
  CategoryItem(id: 'cooking', name: 'Cooking / Kitchen', icon: 'utensils'),
  CategoryItem(id: 'numbering', name: 'Numbering (Lakh / Cr)', icon: 'hash'),
  CategoryItem(id: 'energy', name: 'Energy & Power', icon: 'activity'),
  CategoryItem(id: 'fuel', name: 'Fuel Economy', icon: 'fuel'),
  CategoryItem(id: 'pressure', name: 'Pressure', icon: 'activity'),
  CategoryItem(id: 'storage', name: 'Data', icon: 'hardDrive'),
  CategoryItem(id: 'transfer', name: 'Data Transfer', icon: 'hardDrive'),
  CategoryItem(id: 'speed', name: 'Speed', icon: 'gauge'),
  CategoryItem(id: 'angle', name: 'Angle', icon: 'ruler'),
  CategoryItem(id: 'currency', name: 'Currency (Live + Offline)', icon: 'coins'),
];

const List<SystemItem> kSystems = [
  SystemItem(id: 'international', name: 'International'),
  SystemItem(id: 'indian', name: 'Indian Regional'),
  SystemItem(id: 'scientific', name: 'Scientific (SI)'),
];

const List<IndianStateLand> kIndianStates = [
  IndianStateLand(id: 'up', name: 'Uttar Pradesh', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'wb', name: 'West Bengal', bighaSqm: 1337.804, biswaSqm: 66.89, kathaSqm: 66.89, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'gj', name: 'Gujarat', bighaSqm: 1618.742, biswaSqm: 80.937, kathaSqm: 80.937, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'rj', name: 'Rajasthan', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'mh', name: 'Maharashtra', bighaSqm: 1618.742, biswaSqm: 80.937, kathaSqm: 80.937, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'br', name: 'Bihar', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'mp', name: 'Madhya Pradesh', bighaSqm: 1111.5, biswaSqm: 55.575, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'pb', name: 'Punjab', bighaSqm: 836.127, biswaSqm: 41.806, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'hr', name: 'Haryana', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'uk', name: 'Uttarakhand', bighaSqm: 800.0, biswaSqm: 40.0, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'tn', name: 'Tamil Nadu', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'kl', name: 'Kerala', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'ap', name: 'Andhra / Telangana', bighaSqm: 2529.285, biswaSqm: 126.464, kathaSqm: 126.464, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
  IndianStateLand(id: 'as', name: 'Assam', bighaSqm: 1337.804, biswaSqm: 66.89, kathaSqm: 267.56, marlaSqm: 25.2929, kanalSqm: 505.857, groundSqm: 222.967, ankanamSqm: 6.689, lechaSqm: 13.378),
];

const List<GoldKaratItem> kGoldKarats = [
  GoldKaratItem(id: '24k', label: '24K', purity: 0.999, note: '99.9% Pure'),
  GoldKaratItem(id: '22k', label: '22K (916)', purity: 0.916, note: '91.6% Hallmark'),
  GoldKaratItem(id: '18k', label: '18K (750)', purity: 0.75, note: '75.0% Studded'),
  GoldKaratItem(id: '14k', label: '14K (585)', purity: 0.585, note: '58.5% Everyday'),
];

const List<CookingIngredient> kCookingIngredients = [
  CookingIngredient(id: 'water', name: 'Water / Milk', densityGPerMl: 1.0, note: '1 cup (240 ml) ${AppSymbols.approx} 240 g'),
  CookingIngredient(id: 'maida', name: 'Maida / Flour', densityGPerMl: 0.52, note: '1 cup (240 ml) ${AppSymbols.approx} 125 g'),
  CookingIngredient(id: 'sugar', name: 'Sugar', densityGPerMl: 0.85, note: '1 cup (240 ml) ${AppSymbols.approx} 204 g'),
  CookingIngredient(id: 'ghee', name: 'Ghee / Oil', densityGPerMl: 0.91, note: '1 cup (240 ml) ${AppSymbols.approx} 218 g'),
  CookingIngredient(id: 'rice', name: 'Rice', densityGPerMl: 0.78, note: '1 cup (240 ml) ${AppSymbols.approx} 187 g'),
];

const Map<String, List<UnitItem>> kUnitsData = {
  'length': [
    UnitItem(id: 'm', name: 'Meters', symbol: 'm', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'km', name: 'Kilometers', symbol: 'km', factor: 1000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'cm', name: 'Centimeters', symbol: 'cm', factor: 0.01, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'mm', name: 'Millimeters', symbol: 'mm', factor: 0.001, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'um', name: 'Micrometers', symbol: 'um', factor: 1e-6, systems: ['scientific', 'international']),
    UnitItem(id: 'nm', name: 'Nanometers', symbol: 'nm', factor: 1e-9, systems: ['scientific', 'international']),
    UnitItem(id: 'mi', name: 'Miles', symbol: 'mi', factor: 1609.344, systems: ['international']),
    UnitItem(id: 'yd', name: 'Yards', symbol: 'yd', factor: 0.9144, systems: ['international']),
    UnitItem(id: 'gaj', name: 'Gaj', symbol: 'gaj', factor: 0.9144, systems: ['indian', 'international']),
    UnitItem(id: 'ft', name: 'Feet', symbol: 'ft', factor: 0.3048, systems: ['international', 'indian']),
    UnitItem(id: 'in', name: 'Inches', symbol: 'in', factor: 0.0254, systems: ['international', 'indian']),
    UnitItem(id: 'nmi', name: 'Nautical Miles', symbol: 'nmi', factor: 1852, systems: ['international', 'scientific']),
  ],
  'area': [
    UnitItem(id: 'sqm', name: 'Square Meters', symbol: 'm${AppSymbols.sup2}', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'sqft', name: 'Square Feet', symbol: 'sq ft', factor: 0.09290304, systems: ['international', 'indian']),
    UnitItem(id: 'sqyd', name: 'Square Yards / Gaj', symbol: 'sq yd', factor: 0.83612736, systems: ['international', 'indian']),
    UnitItem(id: 'acre', name: 'Acres', symbol: 'ac', factor: 4046.8564224, systems: ['international', 'indian']),
    UnitItem(id: 'hectare', name: 'Hectares', symbol: 'ha', factor: 10000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'sqkm', name: 'Square Kilometers', symbol: 'km${AppSymbols.sup2}', factor: 1e6, systems: ['international', 'scientific']),
    UnitItem(id: 'bigha', name: 'Bigha (UP)', symbol: 'bigha', factor: 2529.285, systems: ['indian']),
    UnitItem(id: 'biswa', name: 'Biswa (UP)', symbol: 'biswa', factor: 126.464, systems: ['indian']),
    UnitItem(id: 'katha', name: 'Katha', symbol: 'katha', factor: 126.464, systems: ['indian']),
    UnitItem(id: 'guntha', name: 'Guntha', symbol: 'guntha', factor: 101.1714, systems: ['indian']),
    UnitItem(id: 'marla', name: 'Marla', symbol: 'marla', factor: 25.2929, systems: ['indian']),
    UnitItem(id: 'kanal', name: 'Kanal', symbol: 'kanal', factor: 505.857, systems: ['indian']),
    UnitItem(id: 'decimal', name: 'Decimal', symbol: 'dec', factor: 40.4686, systems: ['indian']),
    UnitItem(id: 'cent', name: 'Cent', symbol: 'cent', factor: 40.4686, systems: ['indian']),
    UnitItem(id: 'ground', name: 'Ground (TN)', symbol: 'ground', factor: 222.967, systems: ['indian']),
    UnitItem(id: 'ankanam', name: 'Ankanam (AP/TS)', symbol: 'ankanam', factor: 6.689, systems: ['indian']),
    UnitItem(id: 'lecha', name: 'Lecha (Assam)', symbol: 'lecha', factor: 13.378, systems: ['indian']),
    UnitItem(id: 'are', name: 'Are', symbol: 'are', factor: 100, systems: ['scientific', 'international', 'indian']),
  ],
  'weight': [
    UnitItem(id: 'kg', name: 'Kilograms', symbol: 'kg', factor: 1000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'g', name: 'Grams', symbol: 'g', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'mg', name: 'Milligrams', symbol: 'mg', factor: 0.001, systems: ['international', 'scientific']),
    UnitItem(id: 'lb', name: 'Pounds', symbol: 'lb', factor: 453.59237, systems: ['international']),
    UnitItem(id: 'oz', name: 'Ounces', symbol: 'oz', factor: 28.349523125, systems: ['international']),
    UnitItem(id: 'tola', name: 'Tola (Gold)', symbol: 'tola', factor: 11.6638038, systems: ['indian']),
    UnitItem(id: 'ratti', name: 'Ratti', symbol: 'ratti', factor: 0.121497956, systems: ['indian']),
    UnitItem(id: 'pao', name: 'Pao', symbol: 'pao', factor: 250, systems: ['indian']),
    UnitItem(id: 'chhataank', name: 'Chhataank', symbol: 'chhataank', factor: 58.319, systems: ['indian']),
    UnitItem(id: 'seer', name: 'Seer', symbol: 'seer', factor: 933.104, systems: ['indian']),
    UnitItem(id: 'quintal', name: 'Quintal', symbol: 'q', factor: 100000, systems: ['indian', 'international']),
    UnitItem(id: 'ton', name: 'Metric Tonnes', symbol: 't', factor: 1e6, systems: ['international', 'indian', 'scientific']),
  ],
  'volume': [
    UnitItem(id: 'l_vol', name: 'Liters', symbol: 'L', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'ml_vol', name: 'Milliliters', symbol: 'ml', factor: 0.001, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'cum', name: 'Cubic Meters', symbol: 'm${AppSymbols.sup3}', factor: 1000, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'cuft', name: 'Cubic Feet', symbol: 'ft${AppSymbols.sup3}', factor: 28.316846592, systems: ['international', 'indian']),
    UnitItem(id: 'gal_us', name: 'Gallons (US)', symbol: 'gal US', factor: 3.785411784, systems: ['international']),
    UnitItem(id: 'gal_uk', name: 'Gallons (UK)', symbol: 'gal UK', factor: 4.54609, systems: ['international']),
    UnitItem(id: 'floz_vol', name: 'Fluid Ounces', symbol: 'fl oz', factor: 0.02957352956, systems: ['international']),
  ],
  'temperature': [
    UnitItem(id: 'c', name: 'Celsius', symbol: '${AppSymbols.degree}C', systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'f', name: 'Fahrenheit', symbol: '${AppSymbols.degree}F', systems: ['international', 'indian']),
    UnitItem(id: 'k', name: 'Kelvin', symbol: 'K', systems: ['scientific', 'international']),
  ],
  'time': [
    UnitItem(id: 'sec', name: 'Seconds', symbol: 's', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'min', name: 'Minutes', symbol: 'min', factor: 60, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'hr', name: 'Hours', symbol: 'hr', factor: 3600, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'day', name: 'Days', symbol: 'd', factor: 86400, systems: ['international', 'indian']),
    UnitItem(id: 'wk', name: 'Weeks', symbol: 'wk', factor: 604800, systems: ['international', 'indian']),
    UnitItem(id: 'mo', name: 'Months (30d)', symbol: 'mo', factor: 2592000, systems: ['international', 'indian']),
    UnitItem(id: 'yr', name: 'Years (365d)', symbol: 'yr', factor: 31536000, systems: ['international', 'indian', 'scientific']),
  ],
  'cooking': [
    UnitItem(id: 'ml', name: 'Milliliters', symbol: 'ml', factor: 1, kind: 'vol', systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'l', name: 'Liters', symbol: 'L', factor: 1000, kind: 'vol', systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'tsp', name: 'Teaspoon (US)', symbol: 'tsp', factor: 4.92892, kind: 'vol', systems: ['international', 'indian']),
    UnitItem(id: 'tbsp', name: 'Tablespoon (US)', symbol: 'tbsp', factor: 14.7868, kind: 'vol', systems: ['international', 'indian']),
    UnitItem(id: 'cup', name: 'Cup (Standard)', symbol: 'cup', factor: 240, kind: 'vol', systems: ['international', 'indian']),
    UnitItem(id: 'katori', name: 'Katori (Medium)', symbol: 'katori', factor: 150, kind: 'vol', systems: ['indian']),
    UnitItem(id: 'floz', name: 'Fluid Ounce', symbol: 'fl oz', factor: 29.5735, kind: 'vol', systems: ['international']),
    UnitItem(id: 'g_cook', name: 'Grams (by density)', symbol: 'g', factor: 1, kind: 'mass', systems: ['international', 'indian', 'scientific']),
  ],
  'numbering': [
    UnitItem(id: 'ones', name: 'Ones / Units', symbol: '1', factor: 1, systems: ['indian', 'international', 'scientific']),
    UnitItem(id: 'hundreds', name: 'Hundreds', symbol: '100', factor: 100, systems: ['indian', 'international']),
    UnitItem(id: 'thousands', name: 'Thousands', symbol: 'K', factor: 1000, systems: ['indian', 'international', 'scientific']),
    UnitItem(id: 'lakhs', name: 'Lakhs (10${AppSymbols.sup5})', symbol: 'Lakh', factor: 100000, systems: ['indian']),
    UnitItem(id: 'millions', name: 'Millions (10${AppSymbols.sup6})', symbol: 'M', factor: 1000000, systems: ['international', 'scientific']),
    UnitItem(id: 'crores', name: 'Crores (10${AppSymbols.sup7})', symbol: 'Cr', factor: 10000000, systems: ['indian']),
    UnitItem(id: 'billions', name: 'Billions (10${AppSymbols.sup9})', symbol: 'B', factor: 1000000000, systems: ['international', 'scientific']),
    UnitItem(id: 'arab', name: 'Arab (100 Cr)', symbol: 'Arab', factor: 1000000000, systems: ['indian']),
    UnitItem(id: 'kharab', name: 'Kharab (100 Arab)', symbol: 'Kharab', factor: 100000000000, systems: ['indian']),
    UnitItem(id: 'trillions', name: 'Trillions (10${AppSymbols.sup12})', symbol: 'T', factor: 1000000000000, systems: ['international', 'scientific']),
  ],
  'energy': [
    UnitItem(id: 'j', name: 'Joules', symbol: 'J', factor: 1, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'kj', name: 'Kilojoules', symbol: 'kJ', factor: 1000, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'kwh', name: 'Kilowatt-hours', symbol: 'kWh', factor: 3600000, systems: ['international', 'indian']),
    UnitItem(id: 'kcal', name: 'Kilocalories', symbol: 'kcal', factor: 4184, systems: ['international', 'indian']),
    UnitItem(id: 'w', name: 'Watts', symbol: 'W', factor: 1, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'kw', name: 'Kilowatts', symbol: 'kW', factor: 1000, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'hp', name: 'Horsepower', symbol: 'hp', factor: 745.699872, systems: ['international', 'indian']),
  ],
  'fuel': [
    UnitItem(id: 'kml', name: 'Kilometers per Liter', symbol: 'km/L', systems: ['indian', 'international']),
    UnitItem(id: 'l100km', name: 'Liters per 100 km', symbol: 'L/100km', systems: ['international', 'scientific']),
    UnitItem(id: 'mpg_us', name: 'Miles per Gallon (US)', symbol: 'MPG', systems: ['international']),
    UnitItem(id: 'mpg_uk', name: 'Miles per Gallon (UK)', symbol: 'MPG (UK)', systems: ['international']),
  ],
  'pressure': [
    UnitItem(id: 'pa', name: 'Pascal', symbol: 'Pa', factor: 1, systems: ['scientific', 'international']),
    UnitItem(id: 'kpa', name: 'Kilopascal', symbol: 'kPa', factor: 1000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'bar', name: 'Bar', symbol: 'bar', factor: 100000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'psi', name: 'PSI (lb/in${AppSymbols.sup2})', symbol: 'PSI', factor: 6894.757, systems: ['international', 'indian']),
    UnitItem(id: 'atm', name: 'Atmosphere', symbol: 'atm', factor: 101325, systems: ['scientific', 'international']),
  ],
  'storage': [
    UnitItem(id: 'b', name: 'Bytes', symbol: 'B', factor: 1, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'kb', name: 'Kilobytes', symbol: 'KB', factor: 1024, systems: ['international', 'indian']),
    UnitItem(id: 'mb', name: 'Megabytes', symbol: 'MB', factor: 1048576, systems: ['international', 'indian']),
    UnitItem(id: 'gb', name: 'Gigabytes', symbol: 'GB', factor: 1073741824, systems: ['international', 'indian']),
    UnitItem(id: 'tb', name: 'Terabytes', symbol: 'TB', factor: 1099511627776, systems: ['international', 'indian']),
    UnitItem(id: 'pb', name: 'Petabytes', symbol: 'PB', factor: 1125899906842624, systems: ['scientific', 'international']),
  ],
  'transfer': [
    UnitItem(id: 'mbps', name: 'Megabits / sec (Dec)', symbol: 'Mbps', factor: 125000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'gbps', name: 'Gigabits / sec (Dec)', symbol: 'Gbps', factor: 125000000, systems: ['international', 'indian', 'scientific']),
    UnitItem(id: 'mbs', name: 'Megabytes / sec (Dec)', symbol: 'MB/s', factor: 1000000, systems: ['international', 'indian']),
    UnitItem(id: 'gbs', name: 'Gigabytes / sec (Dec)', symbol: 'GB/s', factor: 1000000000, systems: ['international', 'indian']),
    UnitItem(id: 'kibs', name: 'Kibibytes / sec (Bin)', symbol: 'KiB/s', factor: 1024, systems: ['scientific', 'international']),
    UnitItem(id: 'mibs', name: 'Mebibytes / sec (Bin)', symbol: 'MiB/s', factor: 1048576, systems: ['scientific', 'international']),
  ],
  'speed': [
    UnitItem(id: 'mps', name: 'Meters / sec', symbol: 'm/s', factor: 1, systems: ['scientific', 'international', 'indian']),
    UnitItem(id: 'kmph', name: 'Kilometers / hr', symbol: 'km/h', factor: 1000 / 3600, systems: ['international', 'indian']),
    UnitItem(id: 'mph', name: 'Miles / hr', symbol: 'mph', factor: 1609.344 / 3600, systems: ['international']),
    UnitItem(id: 'knot', name: 'Knots', symbol: 'kn', factor: 1852 / 3600, systems: ['international', 'scientific']),
  ],
  'angle': [
    UnitItem(id: 'deg', name: 'Degrees', symbol: AppSymbols.degree, factor: 1, systems: ['international', 'indian']),
    UnitItem(id: 'rad', name: 'Radians', symbol: 'rad', factor: 180 / math.pi, systems: ['scientific', 'international']),
    UnitItem(id: 'grad', name: 'Gradians', symbol: 'grad', factor: 0.9, systems: ['scientific', 'international']),
    UnitItem(id: 'arcmin', name: 'Arcminutes', symbol: AppSymbols.prime, factor: 1 / 60, systems: ['scientific', 'international']),
    UnitItem(id: 'arcsec', name: 'Arcseconds', symbol: AppSymbols.doublePrime, factor: 1 / 3600, systems: ['scientific', 'international']),
  ],
  'currency': [
    UnitItem(id: 'inr', name: 'Indian Rupee', symbol: 'INR', factor: 1, systems: ['indian', 'international']),
    UnitItem(id: 'usd', name: 'US Dollar', symbol: 'USD', factor: 84.45, systems: ['international', 'indian']),
    UnitItem(id: 'eur', name: 'Euro', symbol: 'EUR', factor: 91.2, systems: ['international', 'indian']),
    UnitItem(id: 'gbp', name: 'British Pound', symbol: 'GBP', factor: 107.85, systems: ['international', 'indian']),
    UnitItem(id: 'aed', name: 'UAE Dirham', symbol: 'AED', factor: 22.99, systems: ['indian', 'international']),
    UnitItem(id: 'jpy', name: 'Japanese Yen', symbol: 'JPY', factor: 0.56, systems: ['international']),
    UnitItem(id: 'sgd', name: 'Singapore Dollar', symbol: 'SGD', factor: 62.85, systems: ['indian', 'international']),
    UnitItem(id: 'aud', name: 'Australian Dollar', symbol: 'AUD', factor: 54.9, systems: ['international']),
    UnitItem(id: 'cad', name: 'Canadian Dollar', symbol: 'CAD', factor: 60.4, systems: ['international']),
    UnitItem(id: 'sar', name: 'Saudi Riyal', symbol: 'SAR', factor: 22.52, systems: ['indian', 'international']),
  ],
};

const Map<String, String> kCurrencyCodeToId = {
  'INR': 'inr',
  'USD': 'usd',
  'EUR': 'eur',
  'GBP': 'gbp',
  'AED': 'aed',
  'JPY': 'jpy',
  'SGD': 'sgd',
  'AUD': 'aud',
  'CAD': 'cad',
  'SAR': 'sar',
};

const Map<String, List<String>> kUnitAliases = {
  'meter': ['length', 'm'], 'meters': ['length', 'm'], 'metre': ['length', 'm'], 'm': ['length', 'm'],
  'km': ['length', 'km'], 'kilometer': ['length', 'km'], 'kilometers': ['length', 'km'],
  'cm': ['length', 'cm'], 'centimeter': ['length', 'cm'], 'centimeters': ['length', 'cm'],
  'mm': ['length', 'mm'], 'millimeter': ['length', 'mm'],
  'mi': ['length', 'mi'], 'mile': ['length', 'mi'], 'miles': ['length', 'mi'],
  'yd': ['length', 'yd'], 'yard': ['length', 'yd'], 'yards': ['length', 'yd'], 'gaj': ['length', 'gaj'],
  'ft': ['length', 'ft'], 'foot': ['length', 'ft'], 'feet': ['length', 'ft'],
  'in': ['length', 'in'], 'inch': ['length', 'in'], 'inches': ['length', 'in'],
  'sqm': ['area', 'sqm'], 'm2': ['area', 'sqm'], 'sqft': ['area', 'sqft'], 'sqyd': ['area', 'sqyd'],
  'acre': ['area', 'acre'], 'acres': ['area', 'acre'], 'hectare': ['area', 'hectare'],
  'hectares': ['area', 'hectare'], 'ha': ['area', 'hectare'],
  'bigha': ['area', 'bigha'], 'biswa': ['area', 'biswa'], 'katha': ['area', 'katha'],
  'guntha': ['area', 'guntha'], 'marla': ['area', 'marla'], 'kanal': ['area', 'kanal'],
  'cent': ['area', 'cent'], 'ground': ['area', 'ground'], 'ankanam': ['area', 'ankanam'], 'lecha': ['area', 'lecha'],
  'kg': ['weight', 'kg'], 'kgs': ['weight', 'kg'], 'kilogram': ['weight', 'kg'], 'kilograms': ['weight', 'kg'],
  'g': ['weight', 'g'], 'gm': ['weight', 'g'], 'gram': ['weight', 'g'], 'grams': ['weight', 'g'],
  'mg': ['weight', 'mg'], 'lb': ['weight', 'lb'], 'lbs': ['weight', 'lb'], 'pound': ['weight', 'lb'],
  'pounds': ['weight', 'lb'], 'oz': ['weight', 'oz'], 'ounce': ['weight', 'oz'],
  'tola': ['weight', 'tola'], 'ratti': ['weight', 'ratti'], 'seer': ['weight', 'seer'],
  'quintal': ['weight', 'quintal'], 'ton': ['weight', 'ton'], 'tonne': ['weight', 'ton'],
  'l': ['volume', 'l_vol'], 'liter': ['volume', 'l_vol'], 'liters': ['volume', 'l_vol'], 'litre': ['volume', 'l_vol'],
  'ml': ['volume', 'ml_vol'], 'gal': ['volume', 'gal_us'], 'gallon': ['volume', 'gal_us'],
  'cup': ['cooking', 'cup'], 'cups': ['cooking', 'cup'], 'katori': ['cooking', 'katori'],
  'tbsp': ['cooking', 'tbsp'], 'tsp': ['cooking', 'tsp'],
  'c': ['temperature', 'c'], 'celsius': ['temperature', 'c'],
  'f': ['temperature', 'f'], 'fahrenheit': ['temperature', 'f'],
  'k': ['temperature', 'k'], 'kelvin': ['temperature', 'k'],
  's': ['time', 'sec'], 'sec': ['time', 'sec'], 'second': ['time', 'sec'], 'seconds': ['time', 'sec'],
  'min': ['time', 'min'], 'mins': ['time', 'min'], 'minute': ['time', 'min'], 'minutes': ['time', 'min'],
  'hr': ['time', 'hr'], 'hrs': ['time', 'hr'], 'hour': ['time', 'hr'], 'hours': ['time', 'hr'],
  'day': ['time', 'day'], 'days': ['time', 'day'], 'wk': ['time', 'wk'], 'week': ['time', 'wk'],
  'yr': ['time', 'yr'], 'year': ['time', 'yr'],
  'lakh': ['numbering', 'lakhs'], 'lakhs': ['numbering', 'lakhs'],
  'crore': ['numbering', 'crores'], 'crores': ['numbering', 'crores'], 'cr': ['numbering', 'crores'],
  'million': ['numbering', 'millions'], 'millions': ['numbering', 'millions'],
  'billion': ['numbering', 'billions'], 'billions': ['numbering', 'billions'],
  'arab': ['numbering', 'arab'], 'kharab': ['numbering', 'kharab'],
  'kml': ['fuel', 'kml'], 'mpg': ['fuel', 'mpg_us'],
  'kmph': ['speed', 'kmph'], 'kmh': ['speed', 'kmph'], 'mph': ['speed', 'mph'], 'mps': ['speed', 'mps'],
  'mb': ['storage', 'mb'], 'gb': ['storage', 'gb'], 'tb': ['storage', 'tb'], 'kb': ['storage', 'kb'],
  'mbps': ['transfer', 'mbps'], 'gbps': ['transfer', 'gbps'],
  'inr': ['currency', 'inr'], 'rupee': ['currency', 'inr'], 'rupees': ['currency', 'inr'], 'rs': ['currency', 'inr'],
  'usd': ['currency', 'usd'], 'dollar': ['currency', 'usd'], 'dollars': ['currency', 'usd'],
  'eur': ['currency', 'eur'], 'euro': ['currency', 'eur'], 'gbp': ['currency', 'gbp'],
  'aed': ['currency', 'aed'], 'dirham': ['currency', 'aed'], 'jpy': ['currency', 'jpy'], 'yen': ['currency', 'jpy'],
  'sgd': ['currency', 'sgd'], 'aud': ['currency', 'aud'], 'cad': ['currency', 'cad'],
  'sar': ['currency', 'sar'], 'riyal': ['currency', 'sar'],
};

// ============================================================================
// 3. RECURSIVE-DESCENT MATH PARSER, CONVERTER, NL PARSER & FORMATTERS
// ============================================================================

enum MathParseStatus { empty, incomplete, invalid, valid }

class MathParseResult {
  final double value;
  final MathParseStatus status;

  const MathParseResult(this.value, this.status);
}

class _MathToken {
  final bool isNum;
  final double numVal;
  final String op;

  const _MathToken.num(this.numVal)
      : isNum = true,
        op = '';
  const _MathToken.op(this.op)
      : isNum = false,
        numVal = 0.0;
}

MathParseResult parseMathExpressionWithStatus(String? raw) {
  if (raw == null) return const MathParseResult(double.nan, MathParseStatus.empty);
  final String cleaned = raw.replaceAll(',', '').trim();
  if (cleaned.isEmpty) return const MathParseResult(double.nan, MathParseStatus.empty);
  if (RegExp(r'^[+\-*/^]+$').hasMatch(cleaned)) {
    return const MathParseResult(double.nan, MathParseStatus.incomplete);
  }
  if (!RegExp(r'^[0-9+\-*/().^\s]+$').hasMatch(cleaned)) {
    return const MathParseResult(double.nan, MathParseStatus.invalid);
  }
  if (RegExp(r'[+\-*/^.(]\s*$').hasMatch(cleaned)) {
    return const MathParseResult(double.nan, MathParseStatus.incomplete);
  }

  final List<_MathToken> tokens = [];
  int i = 0;
  while (i < cleaned.length) {
    final String ch = cleaned[i];
    if (ch.trim().isEmpty) {
      i += 1;
      continue;
    }
    if (RegExp(r'[0-9.]').hasMatch(ch)) {
      final StringBuffer sb = StringBuffer();
      int dotCount = 0;
      while (i < cleaned.length && RegExp(r'[0-9.]').hasMatch(cleaned[i])) {
        if (cleaned[i] == '.') dotCount += 1;
        sb.write(cleaned[i]);
        i += 1;
      }
      final String numStr = sb.toString();
      if (dotCount > 1 || numStr == '.') {
        return const MathParseResult(double.nan, MathParseStatus.invalid);
      }
      final double? parsedNum = double.tryParse(numStr);
      if (parsedNum == null || !parsedNum.isFinite) {
        return const MathParseResult(double.nan, MathParseStatus.invalid);
      }
      tokens.add(_MathToken.num(parsedNum));
      continue;
    }
    if ('+-*/^()'.contains(ch)) {
      tokens.add(_MathToken.op(ch));
      i += 1;
      continue;
    }
    return const MathParseResult(double.nan, MathParseStatus.invalid);
  }

  int pos = 0;
  bool hadSyntaxError = false;

  _MathToken? peek() => pos < tokens.length ? tokens[pos] : null;
  _MathToken? consume() => pos < tokens.length ? tokens[pos++] : null;

  late double Function() parseExpression;

  double parsePrimary() {
    final tok = peek();
    if (tok == null) {
      hadSyntaxError = true;
      return double.nan;
    }
    if (tok.isNum) {
      consume();
      return tok.numVal;
    }
    if (!tok.isNum && tok.op == '(') {
      consume();
      final double inner = parseExpression();
      final closeTok = peek();
      if (closeTok == null || closeTok.isNum || closeTok.op != ')') {
        hadSyntaxError = true;
        return double.nan;
      }
      consume();
      return inner;
    }
    hadSyntaxError = true;
    return double.nan;
  }

  double parseUnary() {
    final tok = peek();
    if (tok != null && !tok.isNum && (tok.op == '+' || tok.op == '-')) {
      consume();
      final double operand = parseUnary();
      return tok.op == '-' ? -operand : operand;
    }
    return parsePrimary();
  }

  double parsePower() {
    final double base = parseUnary();
    final tok = peek();
    if (tok != null && !tok.isNum && tok.op == '^') {
      consume();
      final double exp = parsePower();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double parseTerm() {
    double left = parsePower();
    while (peek() != null && !peek()!.isNum && (peek()!.op == '*' || peek()!.op == '/')) {
      final String op = consume()!.op;
      final double right = parsePower();
      if (op == '*') {
        left *= right;
      } else {
        if (right == 0) return double.nan;
        left /= right;
      }
    }
    return left;
  }

  parseExpression = () {
    double left = parseTerm();
    while (peek() != null && !peek()!.isNum && (peek()!.op == '+' || peek()!.op == '-')) {
      final String op = consume()!.op;
      final double right = parseTerm();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  };

  final double out = parseExpression();
  if (hadSyntaxError || pos != tokens.length) {
    return const MathParseResult(double.nan, MathParseStatus.incomplete);
  }
  return out.isFinite
      ? MathParseResult(out, MathParseStatus.valid)
      : const MathParseResult(double.nan, MathParseStatus.invalid);
}

double evaluateMathExpression(String? raw) => parseMathExpressionWithStatus(raw).value;

double convertValue(
  double value,
  UnitItem? fromUnit,
  UnitItem? toUnit,
  String category, {
  double densityGPerMl = 1.0,
}) {
  if (!value.isFinite || fromUnit == null || toUnit == null) return double.nan;
  if (fromUnit.id == toUnit.id) return value;

  if (category == 'temperature') {
    double c = value;
    if (fromUnit.id == 'f') {
      c = (value - 32.0) * (5.0 / 9.0);
    } else if (fromUnit.id == 'k') {
      c = value - 273.15;
    }
    if (toUnit.id == 'c') return c;
    if (toUnit.id == 'f') return c * (9.0 / 5.0) + 32.0;
    if (toUnit.id == 'k') return c + 273.15;
    return c;
  }

  if (category == 'fuel') {
    if (value <= 0) return 0.0;
    double kml = value;
    if (fromUnit.id == 'l100km') {
      kml = 100.0 / value;
    } else if (fromUnit.id == 'mpg_us') {
      kml = value * 0.425144;
    } else if (fromUnit.id == 'mpg_uk') {
      kml = value * 0.354006;
    }
    if (!kml.isFinite || kml <= 0) return 0.0;
    if (toUnit.id == 'kml') return kml;
    if (toUnit.id == 'l100km') return 100.0 / kml;
    if (toUnit.id == 'mpg_us') return kml / 0.425144;
    if (toUnit.id == 'mpg_uk') return kml / 0.354006;
    return kml;
  }

  final double fromFactor = fromUnit.factor.isFinite ? fromUnit.factor : 1.0;
  final double toFactor = (toUnit.factor.isFinite && toUnit.factor != 0) ? toUnit.factor : 1.0;

  if (category == 'cooking') {
    final double safeDensity = (densityGPerMl.isFinite && densityGPerMl > 0) ? densityGPerMl : 1.0;
    double mlVal = value * fromFactor;
    if (fromUnit.kind == 'mass') {
      mlVal = (value * fromFactor) / safeDensity;
    }
    final double out = toUnit.kind == 'mass' ? (mlVal * safeDensity) / toFactor : mlVal / toFactor;
    return out.isFinite ? out : double.nan;
  }

  final double out = (value * fromFactor) / toFactor;
  return out.isFinite ? out : double.nan;
}

String _formatCommas(String numStr, String locale) {
  final bool isNeg = numStr.startsWith('-');
  final String unsigned = isNeg ? numStr.substring(1) : numStr;
  final List<String> parts = unsigned.split('.');
  String intPart = parts[0];
  final String decPart = parts.length > 1 ? '.${parts[1]}' : '';

  if (intPart.length > 3) {
    if (locale == 'en-IN') {
      final String lastThree = intPart.substring(intPart.length - 3);
      String rest = intPart.substring(0, intPart.length - 3);
      final List<String> groups = [];
      while (rest.length > 2) {
        groups.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) groups.insert(0, rest);
      intPart = '${groups.join(',')},$lastThree';
    } else {
      intPart = intPart.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );
    }
  }
  return '${isNeg ? '-' : ''}$intPart$decPart';
}

String _toPrecisionPlain(double num, int sigDigits) {
  if (num == 0) return '0';
  final String exp = num.toStringAsExponential(math.max(0, sigDigits - 1));
  final double parsed = double.tryParse(exp) ?? num;
  String plain = parsed.toString();
  if (plain.contains('e') || plain.contains('E')) {
    return parsed.toStringAsFixed(math.min(10, sigDigits)).replaceAll(RegExp(r'\.?0+$'), '');
  }
  if (plain.contains('.')) {
    plain = plain.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  return plain;
}

String formatConvertedNumber(
  double num, {
  String precision = 'auto',
  bool scientific = false,
  String locale = 'en-IN',
}) {
  if (!num.isFinite) return AppSymbols.emDash;
  if (num == 0) return '0';

  final String safeLocale = (locale == 'en-IN' || locale == 'en-US') ? locale : 'en-IN';
  final double abs = num.abs();

  if (scientific || (precision == 'auto' && (abs >= 1e12 || (abs > 0 && abs < 1e-7)))) {
    final int? rawExp = precision == 'auto' ? 4 : int.tryParse(precision);
    final int expDec = (rawExp ?? 4).clamp(0, 8);
    final String expStr = num.toStringAsExponential(expDec);
    final List<String> parts = expStr.split('e');
    if (parts.length == 2) {
      final double? mant = double.tryParse(parts[0]);
      final int? exp = int.tryParse(parts[1]);
      if (mant != null && exp != null) {
        final String mantClean = mant.toString().replaceAll(RegExp(r'\.0$'), '');
        return '$mantClean ${AppSymbols.multiply} 10^$exp';
      }
    }
    return expStr;
  }

  if (precision == 'auto') {
    if (abs >= 1) {
      final String plain = _toPrecisionPlain(num, 10);
      final List<String> split = plain.split('.');
      if (split.length == 2 && split[1].length > 6) {
        final String trimmed = '${split[0]}.${split[1].substring(0, 6)}'
            .replaceAll(RegExp(r'0+$'), '')
            .replaceAll(RegExp(r'\.$'), '');
        return _formatCommas(trimmed, safeLocale);
      }
      return _formatCommas(plain, safeLocale);
    }
    return _toPrecisionPlain(num, 6);
  }

  final int dec = (int.tryParse(precision) ?? 2).clamp(0, 8);
  final String fixed = num.toStringAsFixed(dec);
  return _formatCommas(fixed, safeLocale);
}

String? formatIndianWords(double num) {
  if (!num.isFinite) return null;
  final double abs = num.abs();
  if (abs < 1000 || abs >= 1e13) return null;

  final int whole = abs.floor();
  final int crore = whole ~/ 10000000;
  final int lakh = (whole % 10000000) ~/ 100000;
  final int thousand = (whole % 100000) ~/ 1000;
  final int rest = whole % 1000;

  final List<String> parts = [];
  if (crore > 0) parts.add('${_formatCommas(crore.toString(), 'en-IN')} Crore');
  if (lakh > 0) parts.add('$lakh Lakh');
  if (thousand > 0) parts.add('$thousand Thousand');
  if (rest > 0 && parts.length < 3) parts.add('$rest');
  if (parts.isEmpty) return null;
  return '${num < 0 ? 'Minus ' : ''}${parts.join(' ')}';
}

String? getCompoundOutput(double value, UnitItem? fromUnit, String category) {
  if (!value.isFinite || value <= 0 || fromUnit == null) return null;
  final double factor = fromUnit.factor.isFinite ? fromUnit.factor : 1.0;

  if (category == 'length') {
    final double meters = value * factor;
    final double totalInches = meters / 0.0254;
    if (totalInches >= 12 && totalInches <= 12000) {
      final int feet = totalInches ~/ 12;
      final String inches = (totalInches % 12).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
      return '$feet ft $inches in';
    }
    if (meters >= 1 && meters <= 10000) {
      final int mW = meters.floor();
      final double cmR = double.parse(((meters - mW) * 100).toStringAsFixed(1));
      if (cmR > 0) {
        final String cmStr = cmR.toString().replaceAll(RegExp(r'\.0$'), '');
        return '$mW m $cmStr cm';
      }
    }
  }

  if (category == 'weight') {
    final double grams = value * factor;
    if (grams >= 1000 && grams <= 1000000) {
      final int kg = grams ~/ 1000;
      final double remG = double.parse((grams % 1000).toStringAsFixed(1));
      if (remG > 0) {
        final String gStr = remG.toString().replaceAll(RegExp(r'\.0$'), '');
        return '$kg kg $gStr g';
      }
    }
  }

  if (category == 'time') {
    final double sec = value * factor;
    if (sec >= 60 && sec <= 86400 * 30) {
      final int hrs = sec ~/ 3600;
      final double mins = double.parse(((sec % 3600) / 60).toStringAsFixed(1));
      if (hrs > 0 && mins > 0) {
        final String mStr = mins.toString().replaceAll(RegExp(r'\.0$'), '');
        return '$hrs hr $mStr min';
      }
    }
  }
  return null;
}

String? getRealWorldScaleCue(double value, UnitItem? fromUnit, String category) {
  if (!value.isFinite || value <= 0 || fromUnit == null) return null;
  final double factor = fromUnit.factor.isFinite ? fromUnit.factor : 1.0;

  if (category == 'area') {
    final double sqm = value * factor;
    if (sqm >= 180 && sqm <= 1500) {
      return '${AppSymbols.approx} ${(sqm / 261.29).toStringAsFixed(2)} standard tennis courts';
    }
    if (sqm > 1500 && sqm <= 35000) {
      return '${AppSymbols.approx} ${(sqm / 7140).toStringAsFixed(2)} international football fields';
    }
    if (sqm >= 10 && sqm < 180) {
      return '${AppSymbols.approx} ${(sqm / 13.5).toStringAsFixed(1)} car parking spaces';
    }
  }
  if (category == 'length') {
    final double meters = value * factor;
    if (meters >= 15 && meters <= 250) {
      return '${AppSymbols.approx} ${(meters / 72.5).toStringAsFixed(2)}${AppSymbols.multiply} height of Qutub Minar (72.5 m)';
    }
    if (meters > 250 && meters <= 5000) {
      return '${AppSymbols.approx} ${(meters / 50).toStringAsFixed(1)} Olympic swimming pool lengths';
    }
  }
  if (category == 'weight') {
    final double grams = value * factor;
    if (grams >= 5 && grams <= 500) {
      return '${AppSymbols.approx} ${(grams / 11.6638).toStringAsFixed(2)} Indian Gold Tolas';
    }
    if (grams >= 10000 && grams <= 250000) {
      return '${AppSymbols.approx} ${(grams / 50000).toStringAsFixed(2)} standard 50 kg cement bags';
    }
  }
  if (category == 'volume') {
    final double liters = value * factor;
    if (liters >= 250 && liters <= 15000) {
      return '${AppSymbols.approx} ${(liters / 1000).toStringAsFixed(2)} overhead home water tanks (1,000 L)';
    }
  }
  return null;
}

class ParsedNaturalQuery {
  final String category;
  final String fromUnitId;
  final String toUnitId;
  final String rawInput;
  final String? compMajor;
  final String? compMinor;

  const ParsedNaturalQuery({
    required this.category,
    required this.fromUnitId,
    required this.toUnitId,
    required this.rawInput,
    this.compMajor,
    this.compMinor,
  });
}

ParsedNaturalQuery? parseNaturalLanguageConversion(
  String queryStr,
  Map<String, List<UnitItem>> customUnitsByCat,
) {
  final String cleaned = queryStr
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\bsq\.?\s*(ft|feet)\b'), 'sqft')
      .replaceAll(RegExp(r'\bsq\.?\s*(yd|yard|yards|gaj)\b'), 'sqyd')
      .replaceAll(RegExp(r'\bsq\.?\s*(m|meter|meters)\b'), 'sqm')
      .replaceAll(RegExp(r'\bkm/h\b'), 'kmph')
      .replaceAll(RegExp(r'\bkm/l\b'), 'kml');

  if (cleaned.isEmpty) return null;

  final RegExpMatch? compoundMatch = RegExp(
    r'''^([0-9.]+)\s*(?:ft|foot|feet|')\s*([0-9.]+)\s*(?:in|inch|inches|")?\s*(?:to|in|into|as|=)\s*([a-z0-9²³°/]+)$''',
  ).firstMatch(cleaned);

  if (compoundMatch != null) {
    final double ftVal = double.tryParse(compoundMatch.group(1)!) ?? 0.0;
    final double inVal = double.tryParse(compoundMatch.group(2)!) ?? 0.0;
    final String targetToken = compoundMatch.group(3)!.trim();
    final List<String>? resolvedTo = kUnitAliases[targetToken];
    if (resolvedTo != null && resolvedTo[0] == 'length') {
      final double totalFt = ftVal + inVal / 12.0;
      return ParsedNaturalQuery(
        category: 'length',
        fromUnitId: 'ft',
        toUnitId: resolvedTo[1],
        rawInput: _toPrecisionPlain(totalFt, 8),
        compMajor: _toPrecisionPlain(ftVal, 8),
        compMinor: _toPrecisionPlain(inVal, 8),
      );
    }
  }

  final RegExpMatch? stdMatch = RegExp(
    r'^([0-9.+\-*/^()\s]+?)\s*([a-z²³°/]+)\s*(?:to|in|into|as|=|->|→)\s*([a-z²³°/]+)$',
  ).firstMatch(cleaned);

  if (stdMatch == null) return null;

  final String numPart = stdMatch.group(1)!.trim();
  final String fromToken = stdMatch.group(2)!.trim();
  final String toToken = stdMatch.group(3)!.trim();

  List<String>? resolveUnitToken(String token, [String? preferredCat]) {
    if (preferredCat != null && kUnitsData.containsKey(preferredCat)) {
      for (final u in kUnitsData[preferredCat]!) {
        if (u.id == token || u.symbol.toLowerCase() == token || u.name.toLowerCase() == token) {
          return [preferredCat, u.id];
        }
      }
    }
    if (kUnitAliases.containsKey(token)) return kUnitAliases[token];
    for (final entry in kUnitsData.entries) {
      final List<UnitItem> combined = [
        ...entry.value,
        ...(customUnitsByCat[entry.key] ?? const []),
      ];
      for (final u in combined) {
        if (u.id == token || u.symbol.toLowerCase() == token || u.name.toLowerCase() == token) {
          return [entry.key, u.id];
        }
      }
    }
    return null;
  }

  final List<String>? fromRes = resolveUnitToken(fromToken);
  if (fromRes == null) return null;
  final List<String>? toRes = resolveUnitToken(toToken, fromRes[0]);
  if (toRes == null || fromRes[0] != toRes[0]) return null;

  return ParsedNaturalQuery(
    category: fromRes[0],
    fromUnitId: fromRes[1],
    toUnitId: toRes[1],
    rawInput: numPart,
  );
}

String formatSyncTime(int? ts) {
  if (ts == null) return 'Offline cached';
  final DateTime d = DateTime.fromMillisecondsSinceEpoch(ts);
  final String hrs = d.hour.toString().padLeft(2, '0');
  final String mins = d.minute.toString().padLeft(2, '0');
  return '$hrs:$mins';
}

// ============================================================================
// 4. CONVERTER CONTROLLER (STATE, PERSISTENCE & LIVE/OFFLINE RATE SYNC)
// ============================================================================

class ConverterController extends ChangeNotifier {
  static const String _storageKey = 'sutradhaar_converter_themes_v2';

  SharedPreferences? _prefs;
  bool _isDisposed = false;
  Timer? _toastTimer;

  // Theme & Haptics/Sound
  String palette = 'emerald';
  bool get darkTheme => ThemeController.instance.darkMode;
  bool hapticsEnabled = true;
  bool soundEnabled = true;

  // Navigation & Context
  String system = 'international';
  String indianState = 'up';
  String category = 'length';
  String mode = 'single'; // 'single' | 'bulk'
  bool compoundMode = false;
  bool showKeypadBar = false;
  String ingredientId = 'water';
  String currencyBase = 'inr';
  String quickQuery = '';

  // Gold & Fuel Calculators
  bool showGoldCalculator = false;
  String goldKarat = '22k';
  String goldRate24kPer10g = '78500';
  String tripDistanceKm = '120';
  String fuelPricePerLiter = '96.5';

  // Swap & Values
  int swapSpinCount = 0;
  String fromUnitId = 'm';
  String toUnitId = 'km';
  String activeSide = 'from'; // 'from' | 'to'
  String rawInput = '1';
  String toRawInput = '0.001';
  String compMajor = '5';
  String compMinor = '9';
  String bulkInput = '1\n10\n25.5\n100';

  // Drawers & Formatting
  bool showFormula = false;
  bool showAllConversions = false;
  String precision = 'auto';
  bool scientificMode = false;
  String numberLocale = 'en-IN';

  // Custom Units, Live Rates & Extra Targets
  Map<String, List<UnitItem>> customUnitsByCat = {};
  Map<String, double> customCurrencyRates = {};
  Map<String, double> liveCurrencyRates = {};
  int? lastRateSync;
  String rateProviderName = '';
  bool isOnline = true;
  bool isFetchingRates = false;
  List<String> extraTargetIds = [];

  // Favorites, History & Recents
  List<String> recentUnitIds = ['m', 'km', 'ft', 'in', 'sqft', 'bigha'];
  List<FavoritePair> favorites = [
    const FavoritePair(id: 'length:m:km', category: 'length', from: 'm', to: 'km', label: 'm ${AppSymbols.arrowRight} km'),
    const FavoritePair(id: 'area:bigha:sqft', category: 'area', from: 'bigha', to: 'sqft', label: 'Bigha ${AppSymbols.arrowRight} sq ft'),
  ];
  List<HistoryEntry> history = [];

  // Toast
  String? toastMessage;

  AppThemeTokens get ui => getThemeTokens(palette, darkTheme);

  CookingIngredient get activeIngredient => kCookingIngredients.firstWhere(
        (i) => i.id == ingredientId,
        orElse: () => kCookingIngredients.first,
      );

  CategoryItem get activeCategoryObj => kCategories.firstWhere(
        (c) => c.id == category,
        orElse: () => kCategories.first,
      );

  SystemItem get activeSystemObj => kSystems.firstWhere(
        (s) => s.id == system,
        orElse: () => kSystems.first,
      );

  bool get supportsCompound => category == 'length' || category == 'weight' || category == 'time';

  String get majorTag => category == 'length' ? 'ft' : category == 'weight' ? 'kg' : 'hr';
  String get minorTag => category == 'length' ? 'in' : category == 'weight' ? 'g' : 'min';

  List<UnitItem> get allCategoryUnits {
    final List<UnitItem> baseList = kUnitsData[category] ?? kUnitsData['length']!;
    final List<UnitItem> customList = customUnitsByCat[category] ?? const [];
    final List<UnitItem> combined = [...baseList, ...customList];

    if (category == 'currency') {
      final List<UnitItem> overrides = combined.map((u) {
        final double? manualOv = customCurrencyRates[u.id];
        if (manualOv != null && manualOv.isFinite && manualOv > 0) {
          return u.copyWith(factor: manualOv, isManualRate: true);
        }
        final double? liveOv = liveCurrencyRates[u.id];
        if (liveOv != null && liveOv.isFinite && liveOv > 0) {
          return u.copyWith(factor: liveOv, isLiveRate: true);
        }
        return u;
      }).toList();

      final UnitItem? baseUnitObj = overrides.where((u) => u.id == currencyBase).firstOrNull;
      if (baseUnitObj != null && baseUnitObj.id != 'inr') {
        final double baseInInr = baseUnitObj.factor > 0 ? baseUnitObj.factor : 1.0;
        return overrides.map((u) => u.copyWith(factor: u.factor / baseInInr)).toList();
      }
      return overrides;
    }

    if (category != 'area') return combined;
    final IndianStateLand st = kIndianStates.firstWhere(
      (s) => s.id == indianState,
      orElse: () => kIndianStates.first,
    );
    final String code = st.id.toUpperCase();
    return combined.map((u) {
      switch (u.id) {
        case 'bigha':
          return u.copyWith(name: 'Bigha ($code)', factor: st.bighaSqm);
        case 'biswa':
          return u.copyWith(name: 'Biswa ($code)', factor: st.biswaSqm);
        case 'katha':
          return u.copyWith(name: 'Katha ($code)', factor: st.kathaSqm);
        case 'marla':
          return u.copyWith(name: 'Marla ($code)', factor: st.marlaSqm);
        case 'kanal':
          return u.copyWith(name: 'Kanal ($code)', factor: st.kanalSqm);
        case 'ground':
          return u.copyWith(name: 'Ground ($code)', factor: st.groundSqm);
        case 'ankanam':
          return u.copyWith(name: 'Ankanam ($code)', factor: st.ankanamSqm);
        case 'lecha':
          return u.copyWith(name: 'Lecha ($code)', factor: st.lechaSqm);
        default:
          return u;
      }
    }).toList();
  }

  UnitItem get fromUnit {
    final list = allCategoryUnits;
    return list.firstWhere((u) => u.id == fromUnitId, orElse: () => list.first);
  }

  UnitItem get toUnit {
    final list = allCategoryUnits;
    return list.firstWhere(
      (u) => u.id == toUnitId,
      orElse: () => list.length > 1 ? list[1] : list.first,
    );
  }

  double get effectiveFromVal {
    final double density = activeIngredient.densityGPerMl;
    final double safeFromFactor = fromUnit.factor != 0 ? fromUnit.factor : 1.0;

    if (compoundMode && supportsCompound) {
      final double maj = double.tryParse(compMajor) ?? 0.0;
      final double min = double.tryParse(compMinor) ?? 0.0;
      if (category == 'length') return (maj * 0.3048 + min * 0.0254) / safeFromFactor;
      if (category == 'weight') return (maj * 1000.0 + min) / safeFromFactor;
      return (maj * 3600.0 + min * 60.0) / safeFromFactor;
    }

    if (activeSide == 'to') {
      final parsed = parseMathExpressionWithStatus(toRawInput);
      return convertValue(parsed.value, toUnit, fromUnit, category, densityGPerMl: density);
    }

    return parseMathExpressionWithStatus(rawInput).value;
  }

  double get numericResult {
    final double density = activeIngredient.densityGPerMl;
    if (compoundMode && supportsCompound) {
      return convertValue(effectiveFromVal, fromUnit, toUnit, category, densityGPerMl: density);
    }
    if (activeSide == 'to') {
      return parseMathExpressionWithStatus(toRawInput).value;
    }
    final parsed = parseMathExpressionWithStatus(rawInput);
    return convertValue(parsed.value, fromUnit, toUnit, category, densityGPerMl: density);
  }

  MathParseStatus get mathStatus {
    if (compoundMode && supportsCompound) return MathParseStatus.valid;
    return activeSide == 'to'
        ? parseMathExpressionWithStatus(toRawInput).status
        : parseMathExpressionWithStatus(rawInput).status;
  }

  String get displayFromStr {
    if (compoundMode && supportsCompound) {
      return formatConvertedNumber(effectiveFromVal, precision: 'auto', scientific: false, locale: numberLocale);
    }
    if (activeSide == 'to') {
      return formatConvertedNumber(effectiveFromVal, precision: precision, scientific: scientificMode, locale: numberLocale);
    }
    return rawInput;
  }

  String get displayToStr {
    if (activeSide == 'to' && !(compoundMode && supportsCompound)) {
      return toRawInput;
    }
    return formatConvertedNumber(numericResult, precision: precision, scientific: scientificMode, locale: numberLocale);
  }

  String? get compoundBreakdown => getCompoundOutput(effectiveFromVal, fromUnit, category);
  String? get indianWordsText => numberLocale == 'en-IN' ? formatIndianWords(numericResult) : null;
  String? get realWorldScaleCue => getRealWorldScaleCue(effectiveFromVal, fromUnit, category);

  GoldPurityStats? get goldPurityStats {
    if (category != 'weight') return null;
    final double val = (effectiveFromVal.isFinite && effectiveFromVal > 0) ? effectiveFromVal : 0.0;
    final double grossGrams = val * fromUnit.factor;
    final GoldKaratItem karatObj = kGoldKarats.firstWhere(
      (k) => k.id == goldKarat,
      orElse: () => kGoldKarats[1],
    );
    final double fineGrams = grossGrams * karatObj.purity;
    final double fineTolas = fineGrams / 11.6638038;
    final double rate10g = double.tryParse(goldRate24kPer10g) ?? 0.0;
    final double estimatedInr = fineGrams * (rate10g / 10.0);
    return GoldPurityStats(
      karatObj: karatObj,
      grossGrams: grossGrams,
      fineGrams: fineGrams,
      fineTolas: fineTolas,
      estimatedInr: estimatedInr,
    );
  }

  FuelTripStats? get fuelTripStats {
    if (category != 'fuel') return null;
    final UnitItem kmlUnit = allCategoryUnits.firstWhere(
      (u) => u.id == 'kml',
      orElse: () => const UnitItem(id: 'kml', name: 'km/L', symbol: 'km/L', systems: ['indian']),
    );
    final double kmlVal = convertValue(effectiveFromVal, fromUnit, kmlUnit, 'fuel');
    final double dist = double.tryParse(tripDistanceKm) ?? 0.0;
    final double price = double.tryParse(fuelPricePerLiter) ?? 0.0;
    if (!kmlVal.isFinite || kmlVal <= 0 || dist <= 0) {
      return const FuelTripStats(kmlVal: 0, litersNeeded: 0, totalCost: 0);
    }
    final double litersNeeded = dist / kmlVal;
    return FuelTripStats(
      kmlVal: kmlVal,
      litersNeeded: litersNeeded,
      totalCost: litersNeeded * price,
    );
  }

  String? get currencyCrossRateText {
    if (category != 'currency' || fromUnit.id == toUnit.id) return null;
    final double forward = fromUnit.factor / toUnit.factor;
    final double inverse = 1.0 / forward;
    if (!forward.isFinite || !inverse.isFinite) return null;
    return '1 ${fromUnit.symbol} = ${_toPrecisionPlain(forward, 5)} ${toUnit.symbol}  ${AppSymbols.bullet}  1 ${toUnit.symbol} = ${_toPrecisionPlain(inverse, 5)} ${fromUnit.symbol}';
  }

  String get formulaText {
    if (fromUnit.id == toUnit.id) return 'Same unit ${AppSymbols.emDash} multiply by 1';
    if (category == 'temperature') {
      if (fromUnit.id == 'c' && toUnit.id == 'f') return '(${AppSymbols.degree}C ${AppSymbols.multiply} 9/5) + 32';
      if (fromUnit.id == 'f' && toUnit.id == 'c') return '(${AppSymbols.degree}F ${AppSymbols.minus} 32) ${AppSymbols.multiply} 5/9';
      if (fromUnit.id == 'c' && toUnit.id == 'k') return '${AppSymbols.degree}C + 273.15';
      if (fromUnit.id == 'k' && toUnit.id == 'c') return 'K ${AppSymbols.minus} 273.15';
      if (fromUnit.id == 'f' && toUnit.id == 'k') return '(${AppSymbols.degree}F ${AppSymbols.minus} 32) ${AppSymbols.multiply} 5/9 + 273.15';
      if (fromUnit.id == 'k' && toUnit.id == 'f') return '(K ${AppSymbols.minus} 273.15) ${AppSymbols.multiply} 9/5 + 32';
    }
    if (category == 'fuel' &&
        ((fromUnit.id == 'kml' && toUnit.id == 'l100km') ||
            (fromUnit.id == 'l100km' && toUnit.id == 'kml'))) {
      return '100 ${AppSymbols.divide} input value';
    }
    final double ratio = fromUnit.factor / toUnit.factor;
    if (ratio >= 1.0) return 'Multiply by ${_toPrecisionPlain(ratio, 8)}';
    final double inv = 1.0 / ratio;
    return 'Multiply by ${_toPrecisionPlain(ratio, 8)} (or ${AppSymbols.divide} ${_toPrecisionPlain(inv, 8)})';
  }

  List<ConvertedUnitItem> get allConversionsList {
    final double val = effectiveFromVal.isFinite ? effectiveFromVal : 0.0;
    final double density = activeIngredient.densityGPerMl;
    return allCategoryUnits.map((u) {
      final double converted = convertValue(val, fromUnit, u, category, densityGPerMl: density);
      return ConvertedUnitItem(
        unit: u,
        numeric: converted,
        formatted: formatConvertedNumber(converted, precision: precision, scientific: scientificMode, locale: numberLocale),
      );
    }).toList();
  }

  List<BulkResultRow> get bulkResults {
    final double density = activeIngredient.densityGPerMl;
    final List<String> tokens = bulkInput
        .split(RegExp(r'[\n,;]+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return tokens.map((token) {
      final double num = evaluateMathExpression(token);
      final double out = convertValue(num, fromUnit, toUnit, category, densityGPerMl: density);
      return BulkResultRow(
        rawToken: token,
        formatted: formatConvertedNumber(out, precision: precision, scientific: scientificMode, locale: numberLocale),
      );
    }).toList();
  }

  String get pairKey => '$category:${fromUnit.id}:${toUnit.id}';
  bool get isCurrentPinned => favorites.any((f) => f.id == pairKey);

  List<UnitItem> get recentUnitsInCategory => recentUnitIds
      .map((id) => allCategoryUnits.where((u) => u.id == id).firstOrNull)
      .whereType<UnitItem>()
      .take(5)
      .toList();

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final String? raw = _prefs?.getString(_storageKey);
      if (raw != null) {
        final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
        if (map['palette'] is String && kThemePalettes.any((p) => p.id == map['palette'])) {
          palette = map['palette'] as String;
        }
        final globalRaw = _prefs?.getString('sutradhaar_settings_v1');
        // Legacy key no longer used for theme; ThemeController is the single source.
        if (globalRaw != null && globalRaw.isNotEmpty) {
          // Read palette only from legacy key if present; darkTheme comes from ThemeController.
          try {
            final g = jsonDecode(globalRaw);
            if (g is Map && g['palette'] is String &&
                kThemePalettes.any((p) => p.id == g['palette'])) {
              palette = g['palette'] as String;
            }
          } catch (_) {}
        }
        await ThemeController.instance.load();
        ThemeController.instance.addListener(_onThemeChanged);
        hapticsEnabled = map['hapticsEnabled'] != false;
        soundEnabled = map['soundEnabled'] != false;
        FeedbackService.hapticsEnabled = hapticsEnabled;
        FeedbackService.soundEnabled = soundEnabled;

        if (map['system'] is String && kSystems.any((s) => s.id == map['system'])) {
          system = map['system'] as String;
        }
        if (map['indianState'] is String && kIndianStates.any((s) => s.id == map['indianState'])) {
          indianState = map['indianState'] as String;
        }
        if (map['category'] is String && kCategories.any((c) => c.id == map['category'])) {
          category = map['category'] as String;
        }
        if (map['fromUnitId'] is String) fromUnitId = map['fromUnitId'] as String;
        if (map['toUnitId'] is String) toUnitId = map['toUnitId'] as String;
        if (map['precision'] is String) precision = map['precision'] as String;
        scientificMode = map['scientificMode'] == true;
        numberLocale = map['numberLocale'] == 'en-US' ? 'en-US' : 'en-IN';
        if (map['ingredientId'] is String) ingredientId = map['ingredientId'] as String;
        if (map['currencyBase'] is String) currencyBase = map['currencyBase'] as String;
        showGoldCalculator = map['showGoldCalculator'] == true;
        if (map['goldKarat'] is String) goldKarat = map['goldKarat'] as String;
        if (map['goldRate24kPer10g'] is String) goldRate24kPer10g = map['goldRate24kPer10g'] as String;
        if (map['tripDistanceKm'] is String) tripDistanceKm = map['tripDistanceKm'] as String;
        if (map['fuelPricePerLiter'] is String) fuelPricePerLiter = map['fuelPricePerLiter'] as String;
        if (map['lastRateSync'] is int) lastRateSync = map['lastRateSync'] as int;
        if (map['rateProviderName'] is String) rateProviderName = map['rateProviderName'] as String;

        if (map['recentUnitIds'] is List) {
          recentUnitIds = (map['recentUnitIds'] as List).map((e) => e.toString()).toList();
        }
        if (map['favorites'] is List) {
          favorites = (map['favorites'] as List)
              .whereType<Map<String, dynamic>>()
              .map(FavoritePair.fromJson)
              .toList();
        }
        if (map['history'] is List) {
          history = (map['history'] as List)
              .whereType<Map<String, dynamic>>()
              .map(HistoryEntry.fromJson)
              .toList();
        }
        if (map['customUnitsByCat'] is Map) {
          final rawCustom = map['customUnitsByCat'] as Map;
          customUnitsByCat = rawCustom.map((k, v) => MapEntry(
                k.toString(),
                (v is List)
                    ? v.whereType<Map<String, dynamic>>().map(UnitItem.fromJson).toList()
                    : <UnitItem>[],
              ));
        }
        if (map['customCurrencyRates'] is Map) {
          customCurrencyRates = (map['customCurrencyRates'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          );
        }
        if (map['liveCurrencyRates'] is Map) {
          liveCurrencyRates = (map['liveCurrencyRates'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          );
        }
      }
    } catch (_) {
      // Safe fallback to defaults
    }
    _safeNotify();

    const int staleMs = 30 * 60 * 1000;
    if (lastRateSync == null || DateTime.now().millisecondsSinceEpoch - lastRateSync! > staleMs) {
      unawaited(syncLiveCurrencyRates(silent: true));
    }
  }

  void _persist() {
    if (_prefs == null) return;
    try {
      final Map<String, dynamic> payload = {
        'palette': palette,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'system': system,
        'indianState': indianState,
        'category': category,
        'fromUnitId': fromUnitId,
        'toUnitId': toUnitId,
        'precision': precision,
        'scientificMode': scientificMode,
        'numberLocale': numberLocale,
        'favorites': favorites.map((f) => f.toJson()).toList(),
        'history': history.map((h) => h.toJson()).toList(),
        'recentUnitIds': recentUnitIds,
        'customUnitsByCat': customUnitsByCat.map((k, v) => MapEntry(k, v.map((u) => u.toJson()).toList())),
        'customCurrencyRates': customCurrencyRates,
        'liveCurrencyRates': liveCurrencyRates,
        'lastRateSync': lastRateSync,
        'rateProviderName': rateProviderName,
        'ingredientId': ingredientId,
        'currencyBase': currencyBase,
        'showGoldCalculator': showGoldCalculator,
        'goldKarat': goldKarat,
        'goldRate24kPer10g': goldRate24kPer10g,
        'tripDistanceKm': tripDistanceKm,
        'fuelPricePerLiter': fuelPricePerLiter,
      };
      unawaited(_prefs!.setString(_storageKey, jsonEncode(payload)));
    } catch (_) {
      // Ignore storage error
    }
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  void triggerToast(String msg) {
    if (_isDisposed) return;
    toastMessage = msg;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!_isDisposed) {
        toastMessage = null;
        _safeNotify();
      }
    });
    _safeNotify();
  }

  Future<void> resetAllSavedData() async {
    await _prefs?.remove(_storageKey);
    palette = 'emerald';
    await ThemeController.instance.setDarkMode(false);
    system = 'international';
    category = 'length';
    fromUnitId = 'm';
    toUnitId = 'km';
    rawInput = '1';
    customUnitsByCat = {};
    customCurrencyRates = {};
    history = [];
    _safeNotify();
  }

  Future<void> syncLiveCurrencyRates({bool silent = false}) async {
    if (isFetchingRates) return;
    isFetchingRates = true;
    _safeNotify();

    Map<String, double>? parseInrRatesMap(dynamic ratesObj) {
      if (ratesObj is! Map) return null;
      final Map<String, double> mapped = {'inr': 1.0};
      int count = 0;
      kCurrencyCodeToId.forEach((code, id) {
        if (code == 'INR') return;
        final dynamic rawVal = ratesObj[code];
        final double? perInr = (rawVal is num) ? rawVal.toDouble() : double.tryParse(rawVal.toString());
        if (perInr != null && perInr.isFinite && perInr > 0) {
          mapped[id] = double.parse((1.0 / perInr).toStringAsFixed(6));
          count += 1;
        }
      });
      return count >= 3 ? mapped : null;
    }

    Future<Map<String, dynamic>?> fetchWithTimeout(String url) async {
      try {
        final res = await http.get(Uri.parse(url)).timeout(const Duration(milliseconds: 4500));
        if (res.statusCode == 200) {
          return jsonDecode(res.body) as Map<String, dynamic>;
        }
      } catch (_) {}
      return null;
    }

    try {
      Map<String, double>? parsedRates;
      String sourceLabel = '';

      final primary = await fetchWithTimeout('https://open.er-api.com/v6/latest/INR');
      parsedRates = parseInrRatesMap(primary?['rates']);
      if (parsedRates != null) {
        sourceLabel = 'ExchangeRate-API';
      } else {
        final fallback = await fetchWithTimeout('https://api.frankfurter.dev/v1/latest?base=INR');
        parsedRates = parseInrRatesMap(fallback?['rates']);
        if (parsedRates != null) sourceLabel = 'Frankfurter';
      }

      if (parsedRates != null) {
        liveCurrencyRates = parsedRates;
        lastRateSync = DateTime.now().millisecondsSinceEpoch;
        rateProviderName = sourceLabel;
        isOnline = true;
        _persist();
        if (!silent) triggerToast('Synced live rates via $sourceLabel');
      } else {
        isOnline = false;
        if (!silent) triggerToast('Using offline cached rates');
      }
    } catch (_) {
      isOnline = false;
      if (!silent) triggerToast('Using offline cached rates');
    } finally {
      isFetchingRates = false;
      _safeNotify();
    }
  }

  // Mutations
  void setPalette(String id) {
    palette = id;
    _persist();
    _safeNotify();
  }

  void toggleDarkTheme() {
    ThemeController.instance.setDarkMode(!ThemeController.instance.darkMode);
    _safeNotify();
  }

  void setHapticsEnabled(bool enabled) {
    hapticsEnabled = enabled;
    FeedbackService.hapticsEnabled = enabled;
    _persist();
    _safeNotify();
  }

  void setSoundEnabled(bool enabled) {
    soundEnabled = enabled;
    FeedbackService.soundEnabled = enabled;
    _persist();
    _safeNotify();
  }

  void setPrecision(String val) {
    precision = val;
    _persist();
    _safeNotify();
  }

  void setScientificMode(bool val) {
    scientificMode = val;
    _persist();
    _safeNotify();
  }

  void setNumberLocale(String val) {
    numberLocale = val;
    _persist();
    _safeNotify();
  }

  void resetThemeAndFormatting() {
    palette = 'emerald';
    ThemeController.instance.setDarkMode(false);
    precision = 'auto';
    scientificMode = false;
    numberLocale = 'en-IN';
    _persist();
    triggerToast('Reset to Emerald Light');
  }

  void setIndianState(String id) {
    indianState = id;
    _persist();
    _safeNotify();
  }

  void setIngredientId(String id) {
    ingredientId = id;
    _persist();
    _safeNotify();
  }

  void setCurrencyBase(String id) {
    currencyBase = id;
    _persist();
    _safeNotify();
  }

  void resetCustomCurrencyRates() {
    customCurrencyRates = {};
    _persist();
    triggerToast('Reset manual currency overrides');
  }

  void saveCurrencyRate(String unitId, String rawVal) {
    final double? val = double.tryParse(rawVal);
    if (val != null && val.isFinite && val > 0) {
      customCurrencyRates = {...customCurrencyRates, unitId: val};
      _persist();
      triggerToast('Updated custom exchange rate');
    }
  }

  void toggleGoldCalculator() {
    showGoldCalculator = !showGoldCalculator;
    _persist();
    _safeNotify();
  }

  void setGoldKarat(String id) {
    goldKarat = id;
    _persist();
    _safeNotify();
  }

  void setGoldRate24k(String val) {
    goldRate24kPer10g = val;
    _persist();
    _safeNotify();
  }

  void setTripDistanceKm(String val) {
    tripDistanceKm = val;
    _persist();
    _safeNotify();
  }

  void setFuelPricePerLiter(String val) {
    fuelPricePerLiter = val;
    _persist();
    _safeNotify();
  }

  void setMode(String newMode) {
    mode = newMode;
    _safeNotify();
  }

  void setQuickQuery(String q) {
    quickQuery = q;
    _safeNotify();
  }

  void setBulkInput(String val) {
    bulkInput = val;
    _safeNotify();
  }

  void toggleFormula() {
    showFormula = !showFormula;
    _safeNotify();
  }

  void toggleAllConversions() {
    showAllConversions = !showAllConversions;
    _safeNotify();
  }

  void toggleKeypadBar() {
    showKeypadBar = !showKeypadBar;
    _safeNotify();
  }

  void toggleCompoundMode() {
    compoundMode = !compoundMode;
    activeSide = 'from';
    _safeNotify();
  }

  void setCompMajor(String val) {
    activeSide = 'from';
    compMajor = val;
    _safeNotify();
  }

  void setCompMinor(String val) {
    activeSide = 'from';
    compMinor = val;
    _safeNotify();
  }

  void setFromInput(String val) {
    activeSide = 'from';
    rawInput = val;
    _safeNotify();
  }

  void focusFromInput() {
    if (activeSide == 'to') {
      rawInput = effectiveFromVal.isFinite ? _toPrecisionPlain(effectiveFromVal, 10) : '';
      activeSide = 'from';
      _safeNotify();
    }
  }

  void setToInput(String val) {
    activeSide = 'to';
    compoundMode = false;
    toRawInput = val;
    _safeNotify();
  }

  void focusToInput() {
    if (activeSide == 'from') {
      toRawInput = numericResult.isFinite ? _toPrecisionPlain(numericResult, 10) : '';
      activeSide = 'to';
      compoundMode = false;
      _safeNotify();
    }
  }

  void setToUnitId(String id) {
    toUnitId = id;
    _persist();
    _safeNotify();
  }

  void removeExtraTarget(String id) {
    extraTargetIds = extraTargetIds.where((e) => e != id).toList();
    _safeNotify();
  }

  void selectUnitFromModal(String target, UnitItem u) {
    if (target == 'from') {
      fromUnitId = u.id;
    } else if (target == 'extra') {
      if (!extraTargetIds.contains(u.id) && u.id != toUnit.id) {
        extraTargetIds = [...extraTargetIds, u.id].take(2).toList();
      }
    } else {
      toUnitId = u.id;
    }
    recentUnitIds = [u.id, ...recentUnitIds.where((id) => id != u.id)].take(8).toList();
    _persist();
    _safeNotify();
  }

  void handleSystemChange(String newSys) {
    system = newSys;
    activeSide = 'from';
    if (newSys == 'indian') {
      numberLocale = 'en-IN';
      scientificMode = false;
    } else if (newSys == 'scientific') {
      numberLocale = 'en-US';
      scientificMode = true;
    } else {
      numberLocale = 'en-US';
      scientificMode = false;
    }
    final validUnits = allCategoryUnits.where((u) => u.systems.contains(newSys)).toList();
    if (validUnits.length >= 2) {
      if (!validUnits.any((u) => u.id == fromUnitId)) fromUnitId = validUnits[0].id;
      if (!validUnits.any((u) => u.id == toUnitId)) toUnitId = validUnits[1].id;
    }
    _persist();
    _safeNotify();
  }

  void handleCategoryChange(String newCat) {
    category = newCat;
    activeSide = 'from';
    compoundMode = false;
    extraTargetIds = [];

    final List<UnitItem> poolAll = [...(kUnitsData[newCat] ?? const []), ...(customUnitsByCat[newCat] ?? const [])];
    final List<UnitItem> sysPool = poolAll.where((u) => u.systems.contains(system)).toList();
    final List<UnitItem> pool = sysPool.length >= 2 ? sysPool : poolAll;
    if (pool.isNotEmpty) fromUnitId = pool[0].id;
    if (pool.length > 1) {
      toUnitId = pool[1].id;
    } else if (pool.isNotEmpty) {
      toUnitId = pool[0].id;
    }
    _persist();
    _safeNotify();

    if (newCat == 'currency' &&
        (lastRateSync == null || DateTime.now().millisecondsSinceEpoch - lastRateSync! > 10 * 60 * 1000)) {
      unawaited(syncLiveCurrencyRates(silent: true));
    }
  }

  void cycleCategoryBySwipe(int delta) {
    final int idx = kCategories.indexWhere((c) => c.id == category);
    if (idx == -1) return;
    final int nextIdx = (idx + delta + kCategories.length) % kCategories.length;
    FeedbackService.trigger(FeedbackIntensity.light);
    handleCategoryChange(kCategories[nextIdx].id);
    triggerToast('Category: ${kCategories[nextIdx].name}');
  }

  void handleSwapUnits() {
    FeedbackService.trigger(FeedbackIntensity.medium);
    swapSpinCount += 1;
    final String oldFrom = fromUnit.id;
    final String oldTo = toUnit.id;
    final double prevRes = numericResult;
    fromUnitId = oldTo;
    toUnitId = oldFrom;
    activeSide = 'from';
    compoundMode = false;
    if (prevRes.isFinite) {
      rawInput = _toPrecisionPlain(prevRes, 10);
    }
    _persist();
    _safeNotify();
  }

  void applyPresetChip(String chip) {
    compoundMode = false;
    activeSide = 'from';
    final double cur = effectiveFromVal.isFinite ? effectiveFromVal : 1.0;
    if (chip == '${AppSymbols.multiply}2') {
      rawInput = _toPrecisionPlain(cur * 2.0, 10);
    } else if (chip == '+10') {
      rawInput = _toPrecisionPlain(cur + 10.0, 10);
    } else {
      rawInput = chip;
    }
    _safeNotify();
  }

  void toggleRoundWhole() {
    final String next = precision == '0' ? 'auto' : '0';
    precision = next;
    _persist();
    triggerToast(next == '0' ? 'Rounded to nearest whole number' : 'Exact decimal precision');
  }

  void handleKeypadInsert(String token) {
    compoundMode = false;
    activeSide = 'from';
    if (token == 'C') {
      rawInput = '';
    } else if (token == AppSymbols.backspace) {
      if (rawInput.isNotEmpty) rawInput = rawInput.substring(0, rawInput.length - 1);
    } else {
      final String mapped = token == AppSymbols.multiply
          ? '*'
          : token == AppSymbols.divide
              ? '/'
              : token;
      rawInput = '$rawInput$mapped';
    }
    _safeNotify();
  }

  void handleQuickParseSubmit([String? overrideQuery]) {
    final String q = overrideQuery ?? quickQuery;
    final ParsedNaturalQuery? parsed = parseNaturalLanguageConversion(q, customUnitsByCat);
    if (parsed == null) {
      FeedbackService.trigger(FeedbackIntensity.heavy);
      triggerToast('Try e.g. "5ft 10in to cm" or "250 usd in inr"');
      return;
    }
    FeedbackService.trigger(FeedbackIntensity.medium);
    category = parsed.category;
    fromUnitId = parsed.fromUnitId;
    toUnitId = parsed.toUnitId;
    activeSide = 'from';
    if (parsed.compMajor != null && parsed.compMinor != null) {
      compoundMode = true;
      compMajor = parsed.compMajor!;
      compMinor = parsed.compMinor!;
    } else {
      compoundMode = false;
      rawInput = parsed.rawInput;
    }
    if (parsed.category == 'area' &&
        const ['bigha', 'biswa', 'katha', 'marla', 'kanal', 'ground', 'ankanam', 'lecha']
            .contains(parsed.fromUnitId)) {
      system = 'indian';
      numberLocale = 'en-IN';
    }
    quickQuery = '';
    _persist();
    triggerToast('Parsed: ${q.trim()}');
  }

  void togglePinCurrentPair() {
    final String key = pairKey;
    if (isCurrentPinned) {
      favorites = favorites.where((f) => f.id != key).toList();
      _persist();
      triggerToast('Removed from pinned pairs');
    } else {
      final String lbl = '${fromUnit.symbol} ${AppSymbols.arrowRight} ${toUnit.symbol}';
      favorites = [
        FavoritePair(id: key, category: category, from: fromUnit.id, to: toUnit.id, label: lbl),
        ...favorites.take(7),
      ];
      _persist();
      triggerToast('Pinned $lbl');
    }
  }

  void applyFavorite(FavoritePair fav) {
    category = fav.category;
    fromUnitId = fav.from;
    toUnitId = fav.to;
    activeSide = 'from';
    _persist();
    _safeNotify();
  }

  void removeFavorite(String id, String label) {
    favorites = favorites.where((f) => f.id != id).toList();
    _persist();
    triggerToast('Unpinned $label');
  }

  void handleSaveToHistory() {
    if (!effectiveFromVal.isFinite) {
      FeedbackService.trigger(FeedbackIntensity.heavy);
      triggerToast('Enter a valid number first');
      return;
    }
    final String cleanFrom = formatConvertedNumber(effectiveFromVal, precision: 'auto', scientific: false, locale: numberLocale);
    final String entryKey = '$category:${fromUnit.id}:${toUnit.id}:$cleanFrom';
    final List<HistoryEntry> filtered = history.where((item) => item.key != entryKey).toList();
    history = [
      HistoryEntry(
        key: entryKey,
        fromVal: cleanFrom,
        fromSymbol: fromUnit.symbol,
        toVal: displayToStr,
        toName: toUnit.name,
        toSymbol: toUnit.symbol,
        category: category,
        fromId: fromUnit.id,
        toId: toUnit.id,
      ),
      ...filtered,
    ].take(10).toList();
    _persist();
    triggerToast('Saved to recent history');
  }

  void applyHistoryEntry(HistoryEntry h) {
    category = h.category;
    fromUnitId = h.fromId;
    toUnitId = h.toId;
    activeSide = 'from';
    rawInput = h.fromVal;
    _safeNotify();
  }

  void removeHistoryEntry(String key) {
    history = history.where((item) => item.key != key).toList();
    _persist();
    _safeNotify();
  }

  void clearHistory() {
    history = [];
    _persist();
    _safeNotify();
  }

  void saveCustomUnit({
    String? editingUnitId,
    required String name,
    required String symbol,
    required String baseUnitId,
    required double ratio,
    String? modalTarget,
  }) {
    final UnitItem baseUnit = allCategoryUnits.firstWhere(
      (u) => u.id == baseUnitId,
      orElse: () => allCategoryUnits.first,
    );
    final double computedFactor = baseUnit.factor * ratio;

    if (editingUnitId != null) {
      customUnitsByCat = {
        ...customUnitsByCat,
        category: (customUnitsByCat[category] ?? const []).map((u) {
          if (u.id == editingUnitId) {
            return u.copyWith(name: name.trim(), symbol: symbol.trim(), factor: computedFactor);
          }
          return u;
        }).toList(),
      };
      _persist();
      triggerToast('Updated ${name.trim()}');
      return;
    }

    final String newId = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final UnitItem newUnitObj = UnitItem(
      id: newId,
      name: name.trim(),
      symbol: symbol.trim(),
      factor: computedFactor,
      systems: const ['international', 'indian', 'scientific'],
      isCustom: true,
    );
    customUnitsByCat = {
      ...customUnitsByCat,
      category: [...(customUnitsByCat[category] ?? const []), newUnitObj],
    };

    if (modalTarget == 'from') {
      fromUnitId = newId;
    } else if (modalTarget == 'extra') {
      extraTargetIds = [...extraTargetIds, newId].take(2).toList();
    } else {
      toUnitId = newId;
    }
    _persist();
    triggerToast('Created ${newUnitObj.name} (${newUnitObj.symbol})');
  }

  void deleteCustomUnit(String unitId) {
    customUnitsByCat = {
      ...customUnitsByCat,
      category: (customUnitsByCat[category] ?? const []).where((u) => u.id != unitId).toList(),
    };
    final String? fallback = kUnitsData[category]?.firstOrNull?.id;
    if (fromUnitId == unitId && fallback != null) fromUnitId = fallback;
    if (toUnitId == unitId && fallback != null) toUnitId = fallback;
    extraTargetIds = extraTargetIds.where((id) => id != unitId).toList();
    _persist();
    triggerToast('Deleted custom unit');
  }

  @override
  void dispose() {
    ThemeController.instance.removeListener(_onThemeChanged);
    _isDisposed = true;
    _toastTimer?.cancel();
    super.dispose();
  }

  void _onThemeChanged() {
    _safeNotify();
  }
}
