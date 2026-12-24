import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'calendar_theme.dart';

// ============================================================================
// 3. Panchang Calculator & 2020–2050 Indian Festivals Data Models
// ============================================================================
class CityOption {
  final String id;
  final String label;
  final String hi;
  final int offsetMins;

  const CityOption({
    required this.id,
    required this.label,
    required this.hi,
    required this.offsetMins,
  });
}

const List<CityOption> kCities = [
  CityOption(id: 'delhi', label: 'Delhi', hi: 'दिल्ली', offsetMins: 0),
  CityOption(id: 'mumbai', label: 'Mumbai', hi: 'मुंबई', offsetMins: 22),
  CityOption(id: 'lucknow', label: 'Lucknow', hi: 'लखनऊ', offsetMins: -15),
  CityOption(id: 'bengaluru', label: 'Bengaluru', hi: 'बेंगलुरु', offsetMins: 14),
  CityOption(id: 'chennai', label: 'Chennai', hi: 'चेन्नई', offsetMins: 5),
  CityOption(id: 'kolkata', label: 'Kolkata', hi: 'कोलकाता', offsetMins: -35),
  CityOption(
    id: 'custom',
    label: 'Custom Coordinates',
    hi: 'कस्टम निर्देशांक',
    offsetMins: 0,
  ),
];

const List<String> kTithis30 = [
  'शुक्ल प्रतिपदा', 'शुक्ल द्वितीया', 'शुक्ल तृतीया', 'शुक्ल चतुर्थी', 'शुक्ल पंचमी',
  'शुक्ल षष्ठी', 'शुक्ल सप्तमी', 'शुक्ल अष्टमी', 'शुक्ल नवमी', 'शुक्ल दशमी',
  'शुक्ल एकादशी', 'शुक्ल द्वादशी', 'शुक्ल त्रयोदशी', 'शुक्ल चतुर्दशी', 'पूर्णिमा',
  'कृष्ण प्रतिपदा', 'कृष्ण द्वितीया', 'कृष्ण तृतीया', 'कृष्ण चतुर्थी', 'कृष्ण पंचमी',
  'कृष्ण षष्ठी', 'कृष्ण सप्तमी', 'कृष्ण अष्टमी', 'कृष्ण नवमी', 'कृष्ण दशमी',
  'कृष्ण एकादशी', 'कृष्ण द्वादशी', 'कृष्ण त्रयोदशी', 'कृष्ण चतुर्दशी', 'अमावस्या',
];

const List<String> kNakshatras27 = [
  'अश्विनी', 'भरणी', 'कृत्तिका', 'रोहिणी', 'मृगशिरा', 'आर्द्रा', 'पुनर्वसु',
  'पुष्य', 'आश्लेषा', 'मघा', 'पूर्वा फाल्गुनी', 'उत्तरा फाल्गुनी', 'हस्त', 'चित्रा',
  'स्वाति', 'विशाखा', 'अनुराधा', 'ज्येष्ठा', 'मूल', 'पूर्वाषाढ़ा', 'उत्तराषाढ़ा',
  'श्रवण', 'धनिष्ठा', 'शतभिषा', 'पूर्वाभाद्रपद', 'उत्तराभाद्रपद', 'रेवती',
];

const List<String> kYogas27 = [
  'विष्कुंभ', 'प्रीति', 'आयुष्मान्', 'सौभाग्य', 'शोभन', 'अतिगंड', 'सुकर्मा',
  'धृति', 'शूल', 'गंड', 'वृद्धि', 'ध्रुव', 'व्याघात', 'हर्षण', 'वज्र',
  'सिद्धि', 'व्यतीपात', 'वरीयान', 'परिघ', 'शिव', 'सिद्ध', 'साध्य', 'शुभ',
  'शुक्ल', 'ब्रह्म', 'इंद्र', 'वैधृति',
];

const List<String> kKaranas11 = [
  'बव', 'बालव', 'कौलव', 'तैतिल', 'गर', 'वणिज', 'विष्टि (भद्रा)',
  'शकुनि', 'चतुष्पद', 'नाग', 'किंस्तुघ्न',
];

const List<String> kLunarMonths12 = [
  'चैत्र', 'वैशाख', 'ज्येष्ठ', 'आषाढ़', 'श्रावण', 'भाद्रपद',
  'आश्विन', 'कार्तिक', 'मार्गशीर्ष', 'पौष', 'माघ', 'फाल्गुन',
];

const Map<int, int> kRahuKaalSlot = {0: 8, 1: 2, 2: 7, 3: 5, 4: 6, 5: 4, 6: 3};
const Map<int, int> kGulikaKaalSlot = {0: 7, 1: 6, 2: 5, 3: 4, 4: 3, 5: 2, 6: 1};
const Map<int, int> kYamagandaSlot = {0: 5, 1: 4, 2: 3, 3: 2, 4: 1, 5: 7, 6: 6};

class ChoghadiyaDef {
  final String hi;
  final String en;
  final String tone;
  const ChoghadiyaDef(this.hi, this.en, this.tone);
}

const List<ChoghadiyaDef> kChoghadiyaCycle = [
  ChoghadiyaDef('उद्वेग', 'Udveg', 'ashubh'),
  ChoghadiyaDef('चर', 'Char', 'shubh'),
  ChoghadiyaDef('लाभ', 'Labh', 'shubh'),
  ChoghadiyaDef('अमृत', 'Amrit', 'shubh'),
  ChoghadiyaDef('काल', 'Kaal', 'ashubh'),
  ChoghadiyaDef('शुभ', 'Shubh', 'shubh'),
  ChoghadiyaDef('रोग', 'Rog', 'ashubh'),
];

/// Day Choghadiya starting slot index by Day of Week (Sun=0 to Sat=6)
const List<int> kDayChoghadiyaStart = [0, 3, 6, 2, 5, 1, 4];

class ChoghadiyaSlot {
  final String hiName;
  final String enName;
  final String tone;
  final String window;

  const ChoghadiyaSlot({
    required this.hiName,
    required this.enName,
    required this.tone,
    required this.window,
  });
}

class PanchangData {
  final String cityLabel;
  final String tithi;
  final String paksha;
  final String nakshatra;
  final String yoga;
  final String karana;
  final String lunarMonth;
  final int vikramSamvat;
  final String sunrise;
  final String sunset;
  final String rahuKaal;
  final String gulikaKaal;
  final String yamaganda;
  final bool isVrat;
  final String vratLabel;
  final List<ChoghadiyaSlot> choghadiyaSlots;
  final String abhijitMuhurat;

  const PanchangData({
    required this.cityLabel,
    required this.tithi,
    required this.paksha,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.lunarMonth,
    required this.vikramSamvat,
    required this.sunrise,
    required this.sunset,
    required this.rahuKaal,
    required this.gulikaKaal,
    required this.yamaganda,
    required this.isVrat,
    required this.vratLabel,
    required this.choghadiyaSlots,
    required this.abhijitMuhurat,
  });
}

PanchangData computePanchang(
  DateTime dateObj, {
  String cityId = 'delhi',
  String customLat = '28.6139',
  String customLng = '77.2090',
}) {
  try {
    final city = kCities.firstWhere(
      (c) => c.id == cityId,
      orElse: () => kCities.first,
    );

    int offsetMins = city.offsetMins;
    String cityLabel = '${city.hi} (${city.label})';

    if (city.id == 'custom') {
      final latNum = double.tryParse(customLat);
      final lngNum = double.tryParse(customLng);
      final validLat =
          (latNum != null && latNum >= -90 && latNum <= 90) ? latNum : 28.6139;
      final validLng =
          (lngNum != null && lngNum >= -180 && lngNum <= 180) ? lngNum : 77.209;
      offsetMins = ((82.5 - validLng) * 4).round();
      cityLabel =
          '${city.hi} (${validLat.toStringAsFixed(2)}${AppSymbols.degree}N, ${validLng.toStringAsFixed(2)}${AppSymbols.degree}E)';
    }

    final utcMidnight = DateTime.utc(dateObj.year, dateObj.month, dateObj.day);
    final refNewMoonUtc = DateTime.utc(2020, 1, 24, 21, 42, 0);
    const synodicMonth = 29.530588853;
    final rawDaysSinceRef =
        utcMidnight.difference(refNewMoonUtc).inMilliseconds / 86400000.0;

    // First-order Keplerian Equation of Center orbital correction for Moon & Earth
    final meanAnomalySun = ((rawDaysSinceRef % 365.2422) / 365.2422) * 2 * math.pi;
    final meanAnomalyMoon = ((rawDaysSinceRef % 27.55455) / 27.55455) * 2 * math.pi;
    final eqCenterCorrection = (-0.21 * math.sin(meanAnomalySun) + 0.65 * math.sin(meanAnomalyMoon));
    final daysSinceRef = rawDaysSinceRef + eqCenterCorrection;

    final lunarPos =
        ((daysSinceRef % synodicMonth) + synodicMonth) % synodicMonth;
    final tithiIndex =
        math.min(29, ((lunarPos / synodicMonth) * 30).floor());
    final tithi = kTithis30[tithiIndex];
    final paksha = tithiIndex < 14
        ? 'शुक्ल पक्ष'
        : tithiIndex == 14
            ? 'शुक्ल पक्ष (पूर्णिमा)'
            : tithiIndex < 29
                ? 'कृष्ण पक्ष'
                : 'कृष्ण पक्ष (अमावस्या)';

    const siderealMonth = 27.3216615;
    final nakshatraPos =
        ((daysSinceRef % siderealMonth) + siderealMonth) % siderealMonth;
    final nakshatraIndex =
        math.min(26, ((nakshatraPos / siderealMonth) * 27).floor());
    final nakshatra = kNakshatras27[nakshatraIndex];

    final yogaRaw =
        (((daysSinceRef * (1 / 27.32 + 1 / 365.2422)) % 1.0) + 1.0) % 1.0;
    final yogaIndex = math.min(26, (yogaRaw * 27).floor());
    final yoga = kYogas27[yogaIndex];
    final karana = kKaranas11[tithiIndex % kKaranas11.length];

    // Determine Hindu Lunar Month relative to Spring Equinox (~March 22 = Chaitra start)
    final chaitraAnchor = DateTime.utc(
      dateObj.month >= 3 && dateObj.day >= 22 ? dateObj.year : dateObj.year - 1,
      3,
      22,
    );
    final daysFromChaitra = utcMidnight.difference(chaitraAnchor).inDays;
    var monthIdx = (daysFromChaitra / synodicMonth).floor();
    if (tithiIndex >= 15) {
      monthIdx += 1; // Purnimanta month shift for Krishna Paksha
    }
    monthIdx = ((monthIdx % 12) + 12) % 12;
    final lunarMonth = kLunarMonths12[monthIdx];

    final jan1Utc = DateTime.utc(dateObj.year, 1, 1);
    final dayOfYear = utcMidnight.difference(jan1Utc).inDays;
    final seasonalShift =
        math.sin(((dayOfYear - 80) / 365.25) * math.pi * 2);
    final sunriseMins = (6 * 60 + 25 - seasonalShift * 28 + offsetMins).round();
    final sunsetMins = (18 * 60 + 2 + seasonalShift * 28 + offsetMins).round();

    String fmtMins(double totalM) {
      final wrapped = ((totalM.round() % 1440) + 1440) % 1440;
      final h24 = wrapped ~/ 60;
      final m = wrapped % 60;
      final period = h24 >= 12 ? 'अपराह्न' : 'प्रातः';
      final hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
      return '$period $hour12:${m.toString().padLeft(2, '0')}';
    }

    final eighth = (sunsetMins - sunriseMins) / 8.0;
    final dow = jsWeekday(dateObj);

    final rkSlot = kRahuKaalSlot[dow] ?? 2;
    final rkStart = sunriseMins + (rkSlot - 1) * eighth;
    final rkEnd = rkStart + eighth;

    final gkSlot = kGulikaKaalSlot[dow] ?? 6;
    final gkStart = sunriseMins + (gkSlot - 1) * eighth;
    final gkEnd = gkStart + eighth;

    final ygSlot = kYamagandaSlot[dow] ?? 4;
    final ygStart = sunriseMins + (ygSlot - 1) * eighth;
    final ygEnd = ygStart + eighth;

    final noon = ((sunriseMins + sunsetMins) / 2).round();
    final vikramSamvat = dateObj.year + (dateObj.month >= 4 ? 57 : 56);

    final isVrat = tithiIndex == 10 ||
        tithiIndex == 25 ||
        tithiIndex == 14 ||
        tithiIndex == 29 ||
        tithiIndex == 7 ||
        tithiIndex == 22;

    final vratLabel = (tithiIndex == 10 || tithiIndex == 25)
        ? 'एकादशी व्रत'
        : tithiIndex == 14
            ? 'पूर्णिमा व्रत'
            : tithiIndex == 29
                ? 'अमावस्या व्रत'
                : (tithiIndex == 7 || tithiIndex == 22)
                    ? 'अष्टमी व्रत'
                    : '';

    final daySpan = math.max(240, sunsetMins - sunriseMins);
    final choghadiyaStep = daySpan / 8.0;
    final startCycleIdx = kDayChoghadiyaStart[dow % 7];
    final choghadiyaSlots = List<ChoghadiyaSlot>.generate(8, (idx) {
      final slotDef =
          kChoghadiyaCycle[(startCycleIdx + idx) % kChoghadiyaCycle.length];
      final sStart = sunriseMins + idx * choghadiyaStep;
      final sEnd = sStart + choghadiyaStep;
      return ChoghadiyaSlot(
        hiName: slotDef.hi,
        enName: slotDef.en,
        tone: slotDef.tone,
        window: '${fmtMins(sStart)} ${AppSymbols.enDash} ${fmtMins(sEnd)}',
      );
    });

    return PanchangData(
      cityLabel: cityLabel,
      tithi: tithi,
      paksha: paksha,
      nakshatra: nakshatra,
      yoga: yoga,
      karana: karana,
      lunarMonth: lunarMonth,
      vikramSamvat: vikramSamvat,
      sunrise: fmtMins(sunriseMins.toDouble()),
      sunset: fmtMins(sunsetMins.toDouble()),
      rahuKaal: '${fmtMins(rkStart)} ${AppSymbols.enDash} ${fmtMins(rkEnd)}',
      gulikaKaal: '${fmtMins(gkStart)} ${AppSymbols.enDash} ${fmtMins(gkEnd)}',
      yamaganda: '${fmtMins(ygStart)} ${AppSymbols.enDash} ${fmtMins(ygEnd)}',
      isVrat: isVrat,
      vratLabel: vratLabel,
      choghadiyaSlots: choghadiyaSlots,
      abhijitMuhurat:
          '${fmtMins((noon - 24).toDouble())} ${AppSymbols.enDash} ${fmtMins((noon + 24).toDouble())}',
    );
  } catch (_) {
    return const PanchangData(
      cityLabel: 'दिल्ली (Delhi)',
      tithi: 'शुक्ल प्रतिपदा',
      paksha: 'शुक्ल पक्ष',
      nakshatra: 'अश्विनी',
      yoga: 'विष्कुंभ',
      karana: 'बव',
      lunarMonth: 'चैत्र',
      vikramSamvat: 2083,
      sunrise: 'प्रातः 6:30',
      sunset: 'अपराह्न 5:45',
      rahuKaal: 'प्रातः 8:00 \u2013 प्रातः 9:30',
      gulikaKaal: 'अपराह्न 1:30 \u2013 अपराह्न 3:00',
      yamaganda: 'प्रातः 10:30 \u2013 अपराह्न 12:00',
      isVrat: false,
      vratLabel: '',
      choghadiyaSlots: [],
      abhijitMuhurat: 'प्रातः 11:45 \u2013 अपराह्न 12:33',
    );
  }
}

class CalendarEvent {
  final String id;
  final String title;
  final String date;
  final String startTime;
  final String endTime;
  final String category;
  final String colorId;
  final String location;
  final String holidayType;
  final String notes;
  final bool completed;
  final String recurrence;
  final List<int> repeatWeekdays;
  final String reminder;
  final String alertMode; // 'notification' | 'alarm'

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.category,
    required this.colorId,
    this.location = '',
    this.holidayType = '',
    this.notes = '',
    this.completed = false,
    this.recurrence = 'none',
    this.repeatWeekdays = const [],
    this.reminder = '15m',
    this.alertMode = 'notification',
  });

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? date,
    String? startTime,
    String? endTime,
    String? category,
    String? colorId,
    String? location,
    String? holidayType,
    String? notes,
    bool? completed,
    String? recurrence,
    List<int>? repeatWeekdays,
    String? reminder,
    String? alertMode,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      colorId: colorId ?? this.colorId,
      location: location ?? this.location,
      holidayType: holidayType ?? this.holidayType,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
      recurrence: recurrence ?? this.recurrence,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      reminder: reminder ?? this.reminder,
      alertMode: alertMode ?? this.alertMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'category': category,
        'colorId': colorId,
        'location': location,
        'holidayType': holidayType,
        'notes': notes,
        'completed': completed,
        'recurrence': recurrence,
        'repeatWeekdays': repeatWeekdays,
        'reminder': reminder,
        'alertMode': alertMode,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> map) {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    return CalendarEvent(
      id: map['id']?.toString() ?? 'evt-${DateTime.now().millisecondsSinceEpoch}',
      title: map['title']?.toString() ?? 'Scheduled Event',
      date: map['date']?.toString() ?? todayStr,
      startTime: map['startTime']?.toString() ?? '09:00',
      endTime: map['endTime']?.toString() ?? '10:00',
      category: map['category']?.toString() ?? 'Work',
      colorId: map['colorId']?.toString() ?? 'indigo',
      location: map['location']?.toString() ?? '',
      holidayType: map['holidayType']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      completed: map['completed'] == true,
      recurrence: map['recurrence']?.toString() ?? 'none',
      repeatWeekdays: (map['repeatWeekdays'] is List)
          ? (map['repeatWeekdays'] as List)
              .map((e) => int.tryParse(e.toString()) ?? -1)
              .where((e) => e >= 0 && e <= 6)
              .toList()
          : const [],
      reminder: map['reminder']?.toString() ?? '15m',
      alertMode: map['alertMode']?.toString() ?? 'notification',
    );
  }
}

class _FixedFestivalDef {
  final String mmdd;
  final String title;
  final String icon;
  final String colorId;
  final String region;
  final String holidayType;
  final String observance;

  const _FixedFestivalDef({
    required this.mmdd,
    required this.title,
    required this.icon,
    required this.colorId,
    required this.region,
    required this.holidayType,
    required this.observance,
  });
}

class _MovableFestivalDef {
  final String id;
  final String title;
  final String anchor;
  final double cycleDays;
  final String icon;
  final String colorId;
  final String region;
  final String holidayType;
  final String observance;

  const _MovableFestivalDef({
    required this.id,
    required this.title,
    required this.anchor,
    required this.cycleDays,
    required this.icon,
    required this.colorId,
    required this.region,
    required this.holidayType,
    required this.observance,
  });
}

const List<_FixedFestivalDef> _kFixedFestivals = [
  _FixedFestivalDef(
    mmdd: '01-14',
    title: 'Makar Sankranti / Pongal',
    icon: '\u{1FA81}',
    colorId: 'amber',
    region: 'Pan-India & Tamil Nadu',
    holidayType: 'Harvest & Solar Muhurat',
    observance: 'Sun Transit into Makara & Pongal Harvest',
  ),
  _FixedFestivalDef(
    mmdd: '01-26',
    title: 'Republic Day',
    icon: '\u{1F1EE}\u{1F1F3}',
    colorId: 'indigo',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Republic Day of India',
  ),
  _FixedFestivalDef(
    mmdd: '08-15',
    title: 'Independence Day',
    icon: '\u{1F1EE}\u{1F1F3}',
    colorId: 'indigo',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Independence Day of India',
  ),
  _FixedFestivalDef(
    mmdd: '10-02',
    title: 'Gandhi Jayanti',
    icon: '\u{1F54A}\uFE0F',
    colorId: 'emerald',
    region: 'National India',
    holidayType: 'Gazetted National Holiday',
    observance: 'Birth Anniversary of Mahatma Gandhi',
  ),
  _FixedFestivalDef(
    mmdd: '12-25',
    title: 'Christmas',
    icon: '\u{1F384}',
    colorId: 'rose',
    region: 'National / Cultural',
    holidayType: 'Gazetted Holiday',
    observance: 'Christmas Celebration',
  ),
];

const List<_MovableFestivalDef> _kMovableFestivals = [
  _MovableFestivalDef(
    id: 'vasant-panchami',
    title: 'Vasant Panchami',
    anchor: '2026-01-23',
    cycleDays: 354.367,
    icon: '\u{1F33C}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Saraswati Puja & Spring',
    observance: 'Magha Shukla Panchami \u00B7 Shubh Muhurat',
  ),
  _MovableFestivalDef(
    id: 'mahashivratri',
    title: 'Maha Shivaratri',
    anchor: '2026-02-15',
    cycleDays: 354.367,
    icon: '\u{1F531}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Vrat & Night Vigil',
    observance: 'Phalguna Krishna Chaturdashi',
  ),
  _MovableFestivalDef(
    id: 'holi',
    title: 'Holi',
    anchor: '2026-03-04',
    cycleDays: 354.367,
    icon: '\u{1F3A8}',
    colorId: 'rose',
    region: 'Pan-India',
    holidayType: 'Major Cultural Holiday',
    observance: 'Phalguna Purnima Festival of Colors',
  ),
  _MovableFestivalDef(
    id: 'ugadi-gudi-padwa',
    title: 'Ugadi / Gudi Padwa',
    anchor: '2026-03-19',
    cycleDays: 354.367,
    icon: '\u{1F33F}',
    colorId: 'emerald',
    region: 'Maharashtra, Karnataka, Andhra & Telangana',
    holidayType: 'Regional New Year',
    observance: 'Chaitra Shukla Pratipada New Year',
  ),
  _MovableFestivalDef(
    id: 'ram-navami',
    title: 'Ram Navami',
    anchor: '2026-03-26',
    cycleDays: 354.367,
    icon: '\u{1F3F9}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Religious Observance',
    observance: 'Chaitra Shukla Navami',
  ),
  _MovableFestivalDef(
    id: 'mahavir-jayanti',
    title: 'Mahavir Jayanti',
    anchor: '2026-03-31',
    cycleDays: 354.367,
    icon: '\u{1F54A}\uFE0F',
    colorId: 'emerald',
    region: 'Pan-India / Jain',
    holidayType: 'Gazetted / Jain Observance',
    observance: 'Chaitra Trayodashi',
  ),
  _MovableFestivalDef(
    id: 'hanuman-jayanti',
    title: 'Hanuman Jayanti',
    anchor: '2026-04-02',
    cycleDays: 354.367,
    icon: '\u{1F412}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Religious & Vrat Observance',
    observance: 'Chaitra Purnima',
  ),
  _MovableFestivalDef(
    id: 'akshay-tritiya',
    title: 'Akshay Tritiya',
    anchor: '2026-04-20',
    cycleDays: 354.367,
    icon: '\u{1FA99}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Auspicious Muhurat Day',
    observance: 'Vaishakha Shukla Tritiya',
  ),
  _MovableFestivalDef(
    id: 'guru-purnima',
    title: 'Guru Purnima',
    anchor: '2026-07-29',
    cycleDays: 354.367,
    icon: '\u{1F64F}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Cultural & Spiritual',
    observance: 'Ashadha Purnima',
  ),
  _MovableFestivalDef(
    id: 'raksha-bandhan',
    title: 'Raksha Bandhan',
    anchor: '2026-08-28',
    cycleDays: 354.367,
    icon: '\u{1F9F5}',
    colorId: 'rose',
    region: 'Pan-India',
    holidayType: 'Cultural Festival',
    observance: 'Shravana Purnima',
  ),
  _MovableFestivalDef(
    id: 'janmashtami',
    title: 'Janmashtami',
    anchor: '2026-09-04',
    cycleDays: 354.367,
    icon: '\u{1FA88}',
    colorId: 'indigo',
    region: 'Pan-India',
    holidayType: 'Vrat & Cultural Observance',
    observance: 'Bhadrapada Krishna Ashtami',
  ),
  _MovableFestivalDef(
    id: 'ganesh-chaturthi',
    title: 'Ganesh Chaturthi',
    anchor: '2026-09-14',
    cycleDays: 354.367,
    icon: '\u{1F418}',
    colorId: 'amber',
    region: 'Maharashtra & Pan-India',
    holidayType: 'Major Cultural Festival',
    observance: 'Bhadrapada Shukla Chaturthi',
  ),
  _MovableFestivalDef(
    id: 'onam',
    title: 'Onam',
    anchor: '2026-08-26',
    cycleDays: 354.367,
    icon: '\u{1F338}',
    colorId: 'amber',
    region: 'Kerala',
    holidayType: 'State Harvest Festival',
    observance: 'Chingam Harvest Festival',
  ),
  _MovableFestivalDef(
    id: 'navratri',
    title: 'Navratri',
    anchor: '2026-10-11',
    cycleDays: 354.367,
    icon: '\u{1FA94}',
    colorId: 'rose',
    region: 'Pan-India & West Bengal',
    holidayType: 'Vrat & Cultural Festival',
    observance: 'Ashwin Shukla Pratipada',
  ),
  _MovableFestivalDef(
    id: 'dussehra',
    title: 'Dussehra',
    anchor: '2026-10-20',
    cycleDays: 354.367,
    icon: '\u{1F3F9}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Gazetted / Cultural Holiday',
    observance: 'Ashwin Shukla Dashami',
  ),
  _MovableFestivalDef(
    id: 'karwa-chauth',
    title: 'Karwa Chauth',
    anchor: '2026-10-29',
    cycleDays: 354.367,
    icon: '\u{1F315}',
    colorId: 'rose',
    region: 'North & West India',
    holidayType: 'Vrat Observance',
    observance: 'Kartika Krishna Chaturthi',
  ),
  _MovableFestivalDef(
    id: 'dhanteras',
    title: 'Dhanteras',
    anchor: '2026-11-06',
    cycleDays: 354.367,
    icon: '\u{1FA99}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Muhurat & Trade Observance',
    observance: 'Kartika Krishna Trayodashi',
  ),
  _MovableFestivalDef(
    id: 'diwali',
    title: 'Diwali',
    anchor: '2026-11-08',
    cycleDays: 354.367,
    icon: '\u{1FA94}',
    colorId: 'amber',
    region: 'Pan-India',
    holidayType: 'Major National & Cultural Holiday',
    observance: 'Kartika Amavasya Festival of Lights',
  ),
  _MovableFestivalDef(
    id: 'bhai-dooj',
    title: 'Bhai Dooj',
    anchor: '2026-11-10',
    cycleDays: 354.367,
    icon: '\u{1F389}',
    colorId: 'violet',
    region: 'Pan-India',
    holidayType: 'Cultural Festival',
    observance: 'Kartika Shukla Dvitiya',
  ),
  _MovableFestivalDef(
    id: 'chhath-puja',
    title: 'Chhath Puja',
    anchor: '2026-11-15',
    cycleDays: 354.367,
    icon: '\u{1F305}',
    colorId: 'amber',
    region: 'Bihar, Jharkhand & Eastern UP',
    holidayType: 'Surya Vrat Observance',
    observance: 'Kartika Shukla Shashthi',
  ),
  _MovableFestivalDef(
    id: 'guru-nanak-jayanti',
    title: 'Guru Nanak Jayanti',
    anchor: '2026-11-24',
    cycleDays: 354.367,
    icon: '\u{1F64F}',
    colorId: 'cyan',
    region: 'Pan-India / Sikh',
    holidayType: 'Gazetted Observance',
    observance: 'Kartika Purnima',
  ),
];

List<CalendarEvent> generateIndianFestivals2020To2050() {
  final List<CalendarEvent> items = [];
  for (int year = 2020; year <= 2050; year++) {
    for (final f in _kFixedFestivals) {
      items.add(
        CalendarEvent(
          id: 'fest-${f.mmdd}-$year',
          title: '${f.icon} ${f.title}',
          date: '$year-${f.mmdd}',
          startTime: '08:00',
          endTime: '09:00',
          category: 'Festival',
          colorId: f.colorId,
          location: f.region,
          holidayType: f.holidayType,
          notes: '${f.observance} ($year)',
          completed: false,
        ),
      );
    }
  }

  final minDate = DateTime(2020, 1, 1, 12, 0, 0);
  final maxDate = DateTime(2050, 12, 31, 12, 0, 0);

  for (final fest in _kMovableFestivals) {
    final anchor = parseDateKey(fest.anchor);
    for (int k = -8; k <= 26; k++) {
      final candidate = addDaysSafe(anchor, (k * fest.cycleDays).round());
      if (!candidate.isBefore(minDate) && !candidate.isAfter(maxDate)) {
        final key = toDateKey(candidate);
        items.add(
          CalendarEvent(
            id: 'fest-${fest.id}-$key',
            title: '${fest.icon} ${fest.title}',
            date: key,
            startTime: '08:30',
            endTime: '09:30',
            category: 'Festival',
            colorId: fest.colorId,
            location: fest.region,
            holidayType: fest.holidayType,
            notes: '${fest.observance} (${candidate.year})',
            completed: false,
          ),
        );
      }
    }
  }

  return items;
}

class CategoryMeta {
  final String label;
  final IconData icon;
  final Color badgeDarkBg;
  final Color badgeDarkText;
  final Color badgeDarkBorder;
  final Color badgeLightBg;
  final Color badgeLightText;
  final Color badgeLightBorder;
  final Color dot;

  const CategoryMeta({
    required this.label,
    required this.icon,
    required this.badgeDarkBg,
    required this.badgeDarkText,
    required this.badgeDarkBorder,
    required this.badgeLightBg,
    required this.badgeLightText,
    required this.badgeLightBorder,
    required this.dot,
  });
}

final Map<String, CategoryMeta> kCategories = {
  'Festival': CategoryMeta(
    label: 'Festival',
    icon: LucideIcons.sparkles,
    badgeDarkBg: AppColors.amber500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.amber300,
    badgeDarkBorder: AppColors.amber500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.amber50,
    badgeLightText: AppColors.amber800,
    badgeLightBorder: AppColors.amber200,
    dot: AppColors.amber400,
  ),
  'Work': CategoryMeta(
    label: 'Work',
    icon: LucideIcons.briefcase,
    badgeDarkBg: AppColors.indigo500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.indigo300,
    badgeDarkBorder: AppColors.indigo500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.indigo50,
    badgeLightText: AppColors.indigo700,
    badgeLightBorder: AppColors.indigo200,
    dot: AppColors.indigo500,
  ),
  'Personal': CategoryMeta(
    label: 'Personal',
    icon: LucideIcons.user,
    badgeDarkBg: AppColors.rose500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.rose300,
    badgeDarkBorder: AppColors.rose500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.rose50,
    badgeLightText: AppColors.rose700,
    badgeLightBorder: AppColors.rose200,
    dot: AppColors.rose500,
  ),
  'Health': CategoryMeta(
    label: 'Health',
    icon: LucideIcons.heartPulse,
    badgeDarkBg: AppColors.emerald500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.emerald300,
    badgeDarkBorder: AppColors.emerald500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.emerald50,
    badgeLightText: AppColors.emerald700,
    badgeLightBorder: AppColors.emerald200,
    dot: AppColors.emerald500,
  ),
  'Focus': CategoryMeta(
    label: 'Focus',
    icon: LucideIcons.target,
    badgeDarkBg: AppColors.violet500.withValues(alpha: 0.15),
    badgeDarkText: AppColors.violet300,
    badgeDarkBorder: AppColors.violet500.withValues(alpha: 0.30),
    badgeLightBg: AppColors.violet50,
    badgeLightText: AppColors.violet700,
    badgeLightBorder: AppColors.violet200,
    dot: AppColors.violet500,
  ),
};

class QuickTemplate {
  final String label;
  final String title;
  final String start;
  final String end;
  final String category;
  final String colorId;

  const QuickTemplate({
    required this.label,
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    required this.colorId,
  });
}

const List<QuickTemplate> kQuickTemplates = [
  QuickTemplate(
    label: 'Focus Block',
    title: 'Deep Focus Block',
    start: '09:00',
    end: '10:30',
    category: 'Focus',
    colorId: 'violet',
  ),
  QuickTemplate(
    label: 'Meeting',
    title: 'Team Sync',
    start: '11:00',
    end: '11:45',
    category: 'Work',
    colorId: 'indigo',
  ),
  QuickTemplate(
    label: 'Workout',
    title: 'Morning Workout',
    start: '07:00',
    end: '08:00',
    category: 'Health',
    colorId: 'emerald',
  ),
  QuickTemplate(
    label: 'Reminder',
    title: 'Personal Reminder',
    start: '17:00',
    end: '17:30',
    category: 'Personal',
    colorId: 'rose',
  ),
];

class WeekdayItem {
  final int dow;
  final String short;
  final String full;
  const WeekdayItem(this.dow, this.short, this.full);
}

const List<WeekdayItem> kWeekdayItems = [
  WeekdayItem(0, 'Sun', 'Sunday'),
  WeekdayItem(1, 'Mon', 'Monday'),
  WeekdayItem(2, 'Tue', 'Tuesday'),
  WeekdayItem(3, 'Wed', 'Wednesday'),
  WeekdayItem(4, 'Thu', 'Thursday'),
  WeekdayItem(5, 'Fri', 'Friday'),
  WeekdayItem(6, 'Sat', 'Saturday'),
];

String formatSelectedWeekdaysSummary(List<int> selectedDays) {
  final sorted = selectedDays
      .where((n) => n >= 0 && n <= 6)
      .toSet()
      .toList()
    ..sort();
  if (sorted.isEmpty) return 'No days checked';
  if (sorted.length == 7) return 'Every day (Sun${AppSymbols.enDash}Sat)';
  if (sorted.length == 5 &&
      sorted[0] == 1 &&
      sorted[1] == 2 &&
      sorted[2] == 3 &&
      sorted[3] == 4 &&
      sorted[4] == 5) {
    return 'Weekdays (Mon${AppSymbols.enDash}Fri)';
  }
  if (sorted.length == 2 && sorted[0] == 0 && sorted[1] == 6) {
    return 'Weekends (Sun, Sat)';
  }
  return sorted
      .map((dow) => kWeekdayItems.firstWhere((item) => item.dow == dow).short)
      .join(', ');
}

class RecurrenceOptionMeta {
  final String id;
  final String label;
  final String detail;
  const RecurrenceOptionMeta({
    required this.id,
    required this.label,
    required this.detail,
  });
}

List<RecurrenceOptionMeta> buildRecurrenceOptionsForDate(
  String dateKey,
  List<int> selectedWeekdays,
) {
  final d = parseDateKey(dateKey);
  final weekdayName = DateFormat('EEEE').format(d);
  final shortMonth = DateFormat('MMM').format(d);
  final dayNum = d.day;
  final ordinal = '$dayNum${getOrdinalSuffix(dayNum)}';
  final customDaysSummary = formatSelectedWeekdaysSummary(selectedWeekdays);

  return [
    RecurrenceOptionMeta(
      id: 'none',
      label: 'One-time',
      detail: 'Single event on $weekdayName, $shortMonth $dayNum',
    ),
    RecurrenceOptionMeta(
      id: 'daily',
      label: 'Daily',
      detail: 'Every day starting $shortMonth $dayNum',
    ),
    RecurrenceOptionMeta(
      id: 'weekdays',
      label: 'Weekdays (Mon${AppSymbols.enDash}Fri)',
      detail: 'Every Monday through Friday (skips Sat & Sun)',
    ),
    RecurrenceOptionMeta(
      id: 'weekly',
      label: 'Weekly ($customDaysSummary)',
      detail: 'Repeats weekly on checked days: $customDaysSummary',
    ),
    RecurrenceOptionMeta(
      id: 'monthly',
      label: 'Monthly on the $ordinal',
      detail: 'Every month on the $ordinal day',
    ),
    RecurrenceOptionMeta(
      id: 'yearly',
      label: 'Yearly on $shortMonth $dayNum',
      detail: 'Every year on $shortMonth $dayNum',
    ),
  ];
}

class ReminderOption {
  final String id;
  final String label;
  const ReminderOption(this.id, this.label);
}

const List<ReminderOption> kReminderOptions = [
  ReminderOption('0m', 'On time'),
  ReminderOption('1m', '1 min before'),
  ReminderOption('5m', '5 min before'),
  ReminderOption('10m', '10 min before'),
  ReminderOption('15m', '15 min before'),
  ReminderOption('1h', '1 hour before'),
  ReminderOption('1d', '1 day before'),
  ReminderOption('none', 'No alert'),
];

class ColorTagOption {
  final String id;
  final String label;
  final Color bar;
  const ColorTagOption(this.id, this.label, this.bar);
}

const List<ColorTagOption> kColorTags = [
  ColorTagOption('indigo', 'Indigo', AppColors.indigo500),
  ColorTagOption('emerald', 'Emerald', AppColors.emerald500),
  ColorTagOption('rose', 'Rose', AppColors.rose500),
  ColorTagOption('amber', 'Amber', AppColors.amber500),
  ColorTagOption('violet', 'Violet', AppColors.violet500),
  ColorTagOption('cyan', 'Cyan', AppColors.cyan500),
];

ColorTagOption getColorTag(String colorId) =>
    kColorTags.firstWhere((t) => t.id == colorId, orElse: () => kColorTags.first);
