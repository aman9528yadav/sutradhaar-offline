library panchang_engine;

import 'dart:math';

import '../models/panchang_models.dart';

/// Pure-Dart Vedic Panchang engine.
///
/// Computes the five limbs (panch-anga) — Vaara, Tithi, Nakshatra, Yoga,
/// Karana — plus sunrise/sunset for a given date and geographic location.
///
/// Algorithms are truncated Meeus-style solar/lunar ephemerides with the
/// Lahiri ayanamsha. Accurate enough for daily panchang display (tithi,
/// nakshatra, yoga boundaries may shift by a few minutes near edges).
class PanchangEngine {
  /// Lahiri ayanamsha (degrees) for the current era.
  static const double _ayanamshaDeg = 23.9633;

  /// Degrees per nakshatra (360 / 27).
  static const double _nakshatraSpan = 360.0 / 27.0;

  /// Compute the panchang for the local civil date at a location.
  ///
  /// [lat] and [lon] are in degrees (lon positive east). [tzHours] is the
  /// offset from UTC in hours (e.g. +5.5 for IST).
  static PanchangDay forDate(
    DateTime localDate, {
    required double lat,
    required double lon,
    required double tzHours,
  }) {
    // Panchang elements are reckoned at sunrise; use local noon as reference.
    final noon = DateTime(localDate.year, localDate.month, localDate.day, 12);
    final jdUtc = _gregorianToJdUtc(noon, tzHours);

    final sunLonTrop = _sunEclipticLongitude(jdUtc);
    final moonLonTrop = _moonEclipticLongitude(jdUtc);

    final sunLonSid = _wrap(sunLonTrop - _ayanamshaDeg);
    final moonLonSid = _wrap(moonLonTrop - _ayanamshaDeg);

    final tithi = _computeTithi(sunLonTrop, moonLonTrop);
    final nakshatra = _computeNakshatra(moonLonSid);
    final yoga = _computeYoga(sunLonSid, moonLonSid);
    final karana = _computeKarana(tithi);
    final vaara = _computeVaara(localDate);

    final (sunrise, sunset) = _sunriseSunset(localDate, lat, lon, tzHours);

    return PanchangDay(
      date: localDate,
      vaara: vaara,
      tithi: tithi,
      nakshatra: nakshatra,
      yoga: yoga,
      karana: karana,
      sunrise: sunrise,
      sunset: sunset,
      ayanamshaDegrees: _ayanamshaDeg,
    );
  }

  // -----------------------------------------------------------------------
  // Vaara (weekday) - changes at sunrise
  // -----------------------------------------------------------------------
  static VaaraInfo _computeVaara(DateTime date) {
    // DateTime.weekday: Monday=1 ... Sunday=7. Convert to Sun=1 ... Sat=7.
    final num = date.weekday % 7 + 1;
    const names = {
      1: VaaraInfo(number: 1, nameHindi: 'रविवार', nameEnglish: 'Sunday / Ravivaar'),
      2: VaaraInfo(number: 2, nameHindi: 'सोमवार', nameEnglish: 'Monday / Somvaar'),
      3: VaaraInfo(number: 3, nameHindi: 'मंगलवार', nameEnglish: 'Tuesday / Mangalvaar'),
      4: VaaraInfo(number: 4, nameHindi: 'बुधवार', nameEnglish: 'Wednesday / Budhvaar'),
      5: VaaraInfo(number: 5, nameHindi: 'गुरुवार', nameEnglish: 'Thursday / Guruvaar'),
      6: VaaraInfo(number: 6, nameHindi: 'शुक्रवार', nameEnglish: 'Friday / Shukravaar'),
      7: VaaraInfo(number: 7, nameHindi: 'शनिवार', nameEnglish: 'Saturday / Shanivaar'),
    };
    return names[num]!;
  }

  // -----------------------------------------------------------------------
  // Tithi (lunar day)
  // -----------------------------------------------------------------------
  static TithiData _computeTithi(double sunLonTrop, double moonLonTrop) {
    final diff = _wrap(moonLonTrop - sunLonTrop); // 0-360
    final span = 360.0 / 30.0; // 12 deg per tithi
    final number = (diff / span).floor() + 1; // 1-30
    final elapsedFraction = ((diff % span) / span).clamp(0.0, 1.0);

    final shukla = number <= 15;
    final paksha = shukla ? Paksha.shukla : Paksha.krishna;
    final isPurnima = number == 15;
    final isAmavasya = number == 30;

    const shuklaHindi = [
      'प्रतिपदा', 'द्वितीया', 'तृतीया', 'चतुर्थी', 'पंचमी',
      'षष्ठी', 'सप्तमी', 'अष्टमी', 'नवमी', 'दशमी',
      'एकादशी', 'द्वादशी', 'त्रयोदशी', 'चतुर्दशी', 'पूर्णिमा',
    ];
    const shuklaEng = [
      'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami',
      'Shashthi', 'Saptami', 'Ashtami', 'Navami', 'Dashami',
      'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi', 'Purnima',
    ];
    const krishnaHindi = [
      'प्रतिपदा', 'द्वितीया', 'तृतीया', 'चतुर्थी', 'पंचमी',
      'षष्ठी', 'सप्तमी', 'अष्टमी', 'नवमी', 'दशमी',
      'एकादशी', 'द्वादशी', 'त्रयोदशी', 'चतुर्दशी', 'अमावस्या',
    ];
    const krishnaEng = [
      'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami',
      'Shashthi', 'Saptami', 'Ashtami', 'Navami', 'Dashami',
      'Ekadashi', 'Dwadashi', 'Trayodashi', 'Chaturdashi', 'Amavasya',
    ];

    final idx = (number - 1).clamp(0, 14);
    final nameHindi = shukla ? shuklaHindi[idx] : krishnaHindi[idx];
    final nameEnglish = shukla ? shuklaEng[idx] : krishnaEng[idx];

    return TithiData(
      number: number,
      nameHindi: nameHindi,
      nameEnglish: nameEnglish,
      paksha: paksha,
      isPurnima: isPurnima,
      isAmavasya: isAmavasya,
      elapsedFraction: elapsedFraction,
    );
  }

  // -----------------------------------------------------------------------
  // Nakshatra (lunar mansion) + pada
  // -----------------------------------------------------------------------
  static NakshatraData _computeNakshatra(double moonLonSid) {
    final span = _nakshatraSpan;
    final number = (moonLonSid / span).floor() + 1; // 1-27
    final pada = ((moonLonSid % span) / (span / 4)).floor() + 1; // 1-4

    const hindi = [
      'अश्विनी', 'भरणी', 'कृत्तिका', 'रोहिणी', 'मृगशिरा',
      'आद्रा', 'पुनर्वसु', 'पुष्य', 'आश्लेषा', 'मघा',
      'पूर्व फाल्गुनी', 'उत्तर फाल्गुनी', 'हस्त', 'चित्रा', 'स्वाती',
      'विशाखा', 'अनुराधा', 'ज्येष्ठा', 'मूल', 'पूर्वाषाढ़ा',
      'उत्तराषाढ़ा', 'श्रवण', 'धनिष्ठा', 'शतभिषा', 'पूर्वभाद्रपदा',
      'उत्तरभाद्रपदा', 'रेवती',
    ];
    const english = [
      'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashirsha',
      'Ardra', 'Punarvasu', 'Pushya', 'Ashlesha', 'Magha',
      'Purva Phalguni', 'Uttara Phalguni', 'Hasta', 'Chitra', 'Swati',
      'Vishakha', 'Anuradha', 'Jyeshtha', 'Mula', 'Purva Ashadha',
      'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha', 'Purva Bhadrapada',
      'Uttara Bhadrapada', 'Revati',
    ];

    final idx = (number - 1).clamp(0, 26);
    return NakshatraData(
      number: number,
      nameHindi: hindi[idx],
      nameEnglish: english[idx],
      pada: pada.clamp(1, 4),
    );
  }

  // -----------------------------------------------------------------------
  // Yoga (Sun + Moon)
  // -----------------------------------------------------------------------
  static YogaData _computeYoga(double sunLonSid, double moonLonSid) {
    final span = _nakshatraSpan;
    final number = (((sunLonSid + moonLonSid) % 360.0) / span).floor() + 1; // 1-27

    const hindi = [
      'विष्कुम्भ', 'प्रीति', 'आयुष्मान', 'सौभाग्य', 'सोभन',
      'अतिगण्ड', 'सुकर्मा', 'धृति', 'शूल', 'गण्ड',
      'वृद्धि', 'ध्रुव', 'व्याघात', 'हर्षण', 'वज्र',
      'सिद्धि', 'व्यतीपात', 'वरियान', 'परिघ', 'शिव',
      'सिद्ध', 'साध्य', 'शुभ', 'शुक्ल', 'ब्रह्म',
      'इन्द्र', 'वैधृति',
    ];
    const english = [
      'Vishkumbha', 'Preeti', 'Ayushman', 'Saubhagya', 'Sobhana',
      'Atiganda', 'Sukarma', 'Dhriti', 'Shoola', 'Ganda',
      'Vriddhi', 'Dhruva', 'Vyaghata', 'Harshana', 'Vajra',
      'Siddhi', 'Vyatipata', 'Variyana', 'Parigha', 'Shiva',
      'Siddha', 'Sadhya', 'Shubha', 'Shukla', 'Brahma',
      'Indra', 'Vaidhriti',
    ];

    final idx = (number - 1).clamp(0, 26);
    return YogaData(
      number: number,
      nameHindi: hindi[idx],
      nameEnglish: english[idx],
    );
  }

  // -----------------------------------------------------------------------
  // Karana (half-tithi), one of 11 karanas
  // -----------------------------------------------------------------------
  static KaranaData _computeKarana(TithiData tithi) {
    const cycleHindi = [
      'बव', 'बलाव', 'कौलव', 'तैतिल', 'गर', 'वणिज', 'विष्ठि',
    ];
    const cycleEng = [
      'Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanij', 'Vishti (Bhadra)',
    ];

    final half = tithi.elapsedFraction < 0.5 ? 0 : 1;

    String hindi;
    String english;

    if (tithi.paksha == Paksha.shukla) {
      if (tithi.number == 1 && half == 0) {
        hindi = 'किम्स्तुग्ण';
        english = 'Kimstughna';
      } else {
        final idx = (2 * (tithi.number - 1) + half) % 7;
        hindi = cycleHindi[idx];
        english = cycleEng[idx];
      }
    } else {
      final kt = tithi.number - 15; // krishna tithi 1-15
      if (kt == 15 && half == 1) {
        hindi = 'नाग';
        english = 'Naga';
      } else if (kt == 15 && half == 0) {
        hindi = 'चतुष्पद';
        english = 'Chatushpada';
      } else if (kt == 14 && half == 1) {
        hindi = 'शकुनि';
        english = 'Shakuni';
      } else {
        final idx = (2 * (kt - 1) + half) % 7;
        hindi = cycleHindi[idx];
        english = cycleEng[idx];
      }
    }

    return KaranaData(nameHindi: hindi, nameEnglish: english);
  }

  // -----------------------------------------------------------------------
  // Sunrise / sunset
  // -----------------------------------------------------------------------
  static (DateTime sunrise, DateTime sunset) _sunriseSunset(
    DateTime localDate,
    double lat,
    double lon,
    double tzHours,
  ) {
    final noonUtc = _gregorianToJdUtc(
      DateTime(localDate.year, localDate.month, localDate.day, 12),
      tzHours,
    );
    final dec = _sunDeclination(noonUtc); // degrees

    final latRad = _rad(lat);
    final decRad = _rad(dec);
    final term = (sin(_rad(-0.833)) - sin(latRad) * sin(decRad)) /
        (cos(latRad) * cos(decRad));

    double haDeg;
    if (term >= 1.0) {
      haDeg = 0.0; // polar night - sun does not rise
    } else if (term <= -1.0) {
      haDeg = 180.0; // midnight sun
    } else {
      haDeg = _deg(acos(term.clamp(-1.0, 1.0)));
    }

    final eot = _equationOfTime(noonUtc); // minutes
    // 720 = 12:00 in minutes; 4 min per degree of longitude/hour angle
    final sunriseMin = 720.0 - 4.0 * lon - eot - 4.0 * haDeg;
    final sunsetMin = 720.0 - 4.0 * lon - eot + 4.0 * haDeg;

    final sr = _minutesToDateTime(localDate, sunriseMin);
    final ss = _minutesToDateTime(localDate, sunsetMin);
    return (sr, ss);
  }

  // -----------------------------------------------------------------------
  // Astronomical primitives
  // -----------------------------------------------------------------------

  /// Julian Date (UTC) for a DateTime interpreted as local civil time at [tzHours].
  static double _gregorianToJdUtc(DateTime local, double tzHours) {
    final instant = local.subtract(Duration(hours: tzHours.round()));
    final y = instant.year.toDouble();
    final m = instant.month.toDouble();
    final d = instant.day.toDouble() +
        instant.hour / 24.0 +
        instant.minute / 1440.0 +
        instant.second / 86400.0 +
        instant.millisecond / 86400000.0;

    double yy = y;
    double mm = m;
    if (mm <= 2) {
      yy -= 1;
      mm += 12;
    }
    final a = yy.floor();
    final b = (2 - a + (a / 4).floor()).floor();
    final jd = (365.25 * (yy + 4716)).floor() +
        (30.6001 * (mm + 1)).floor() +
        d +
        b -
      1524.5;
    return jd;
  }

  static double _sunEclipticLongitude(double jdUtc) {
    final d = jdUtc - 2451545.0; // days since J2000
    final g = _rad((357.5291 + 0.98560028 * d) % 360.0); // mean anomaly
    final q = (280.459 + 0.98564736 * d) % 360.0; // mean longitude
    final l = q + 1.915 * sin(g) + 0.020 * sin(2 * g);
    return _wrap(l);
  }

  static double _sunDeclination(double jdUtc) {
    final l = _rad(_sunEclipticLongitude(jdUtc));
    final d = jdUtc - 2451545.0;
    final eps = 23.439 - 0.0000004 * d; // obliquity deg
    return _deg(asin(sin(l) * sin(_rad(eps))));
  }

  /// Approximate Moon ecliptic longitude (Meeus truncated series), degrees.
  static double _moonEclipticLongitude(double jdUtc) {
    final d = jdUtc - 2451545.0;
    final l0 = (218.3165 + 13.13139095 * d) % 360.0;
    final m = (134.9634 + 13.06499395 * d) % 360.0;
    final mm = (357.5291 + 0.98560028 * d) % 360.0;
    final D = (297.8502 + 12.19074912 * d) % 360.0;
    final F = (93.2721 + 13.42935405 * d) % 360.0;

    var l = l0;
    l += 6.289 * sin(_rad(m));
    l += 1.274 * sin(_rad(2 * D - m));
    l += 0.658 * sin(_rad(2 * D));
    l += 0.214 * sin(_rad(2 * m));
    l -= 0.187 * sin(_rad(mm));
    l -= 0.116 * sin(_rad(D));
    l += 0.173 * sin(_rad(F - m));
    l += 0.067 * sin(_rad(2 * m + mm));
    return _wrap(l);
  }

  static double _equationOfTime(double jdUtc) {
    final d = jdUtc - 2451545.0;
    final b = _rad((360.0 / 365.0) * (d - 81.0));
    return 9.87 * sin(2 * b) - 7.53 * cos(b) - 1.5 * sin(b);
  }

  static DateTime _minutesToDateTime(DateTime base, double minutesOfDay) {
    var m = minutesOfDay;
    while (m < 0) m += 1440;
    while (m >= 1440) m -= 1440;
    final h = m.floor() ~/ 60;
    final min = m.floor() % 60;
    return DateTime(base.year, base.month, base.day, h, min);
  }

  static double _rad(double deg) => deg * pi / 180.0;
  static double _deg(double rad) => rad * 180.0 / pi;

  static double _wrap(double v) {
    var x = v % 360.0;
    while (x < 0) x += 360.0;
    return x;
  }
}
