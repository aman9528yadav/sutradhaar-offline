library panchang_models;

/// Paksha (lunar fortnight) of the tithi.
enum Paksha { shukla, krishna }

/// Vaara (weekday) of the panchang. Vara changes at sunrise, not midnight.
class VaaraInfo {
  final int number; // 1 = Sunday ... 7 = Saturday
  final String nameHindi;
  final String nameEnglish;

  const VaaraInfo({
    required this.number,
    required this.nameHindi,
    required this.nameEnglish,
  });
}

/// Tithi (lunar day), 1-30, split across Shukla (waxing) and Krishna (waning).
class TithiData {
  final int number; // 1-30
  final String nameHindi;
  final String nameEnglish;
  final Paksha paksha;
  final bool isPurnima;
  final bool isAmavasya;
  /// Fraction elapsed within the current tithi (0.0 = start, 1.0 = end).
  final double elapsedFraction;

  const TithiData({
    required this.number,
    required this.nameHindi,
    required this.nameEnglish,
    required this.paksha,
    required this.isPurnima,
    required this.isAmavasya,
    required this.elapsedFraction,
  });
}

/// Nakshatra (lunar mansion), 1-27, with pada (quarter) 1-4.
class NakshatraData {
  final int number; // 1-27
  final String nameHindi;
  final String nameEnglish;
  final int pada; // 1-4

  const NakshatraData({
    required this.number,
    required this.nameHindi,
    required this.nameEnglish,
    required this.pada,
  });
}

/// Yoga (solar+lunar), 1-27.
class YogaData {
  final int number; // 1-27
  final String nameHindi;
  final String nameEnglish;

  const YogaData({
    required this.number,
    required this.nameHindi,
    required this.nameEnglish,
  });
}

/// Karana (half-tithi), one of the 11 karanas.
class KaranaData {
  final String nameHindi;
  final String nameEnglish;

  const KaranaData({
    required this.nameHindi,
    required this.nameEnglish,
  });
}

/// A complete Vedic Panchang for a given date and location.
class PanchangDay {
  final DateTime date;
  final VaaraInfo vaara;
  final TithiData tithi;
  final NakshatraData nakshatra;
  final YogaData yoga;
  final KaranaData karana;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime? moonrise;
  final DateTime? moonset;
  /// Lahiri ayanamsha applied (degrees) to convert tropical to sidereal.
  final double ayanamshaDegrees;

  const PanchangDay({
    required this.date,
    required this.vaara,
    required this.tithi,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.sunrise,
    required this.sunset,
    this.moonrise,
    this.moonset,
    required this.ayanamshaDegrees,
  });
}
