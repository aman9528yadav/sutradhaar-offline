enum RashiType {
  mesha('मेष', 'Aries / Mesha', '♈', 'Fire', 'Mars / मंगल'),
  vrishabha('वृषभ', 'Taurus / Vrishabha', '♉', 'Earth', 'Venus / शुक्र'),
  mithuna('मिथुन', 'Gemini / Mithuna', '♊', 'Air', 'Mercury / बुध'),
  karka('कर्क', 'Cancer / Karka', '♋', 'Water', 'Moon / चन्द्र'),
  simha('सिंह', 'Leo / Simha', '♌', 'Fire', 'Sun / सूर्य'),
  kanya('कन्या', 'Virgo / Kanya', '♍', 'Earth', 'Mercury / बुध'),
  tula('तुला', 'Libra / Tula', '♎', 'Air', 'Venus / शुक्र'),
  vrischika('वृश्चिक', 'Scorpio / Vrischika', '♏', 'Water', 'Mars / मंगल'),
  dhanu('धनु', 'Sagittarius / Dhanu', '♐', 'Fire', 'Jupiter / गुरु'),
  makara('मकर', 'Capricorn / Makara', '♑', 'Earth', 'Saturn / शनि'),
  kumbha('कुंभ', 'Aquarius / Kumbha', '♒', 'Air', 'Saturn / शनि'),
  meena('मीन', 'Pisces / Meena', '♓', 'Water', 'Jupiter / गुरु');

  const RashiType(this.nameHindi, this.nameEnglish, this.symbol, this.element, this.rulingPlanet);
  final String nameHindi;
  final String nameEnglish;
  final String symbol;
  final String element;
  final String rulingPlanet;
}

class RashiDetail {
  final RashiType type;
  final int luckyNumber;
  final String luckyColor;
  final String dailyForecastHindi;
  final String dailyForecastEnglish;
  final String deityAdviceHindi;
  final String deityAdviceEnglish;

  const RashiDetail({
    required this.type,
    required this.luckyNumber,
    required this.luckyColor,
    required this.dailyForecastHindi,
    required this.dailyForecastEnglish,
    required this.deityAdviceHindi,
    required this.deityAdviceEnglish,
  });
}

class ChoghadiyaSlot {
  final String nameHindi;
  final String nameEnglish;
  final bool isAuspicious;
  final String startTimeStr;
  final String endTimeStr;

  const ChoghadiyaSlot({
    required this.nameHindi,
    required this.nameEnglish,
    required this.isAuspicious,
    required this.startTimeStr,
    required this.endTimeStr,
  });
}

class KundaliMatchResult {
  final double varnaScore; // Max 1
  final double vashyaScore; // Max 2
  final double taraScore; // Max 3
  final double yoniScore; // Max 4
  final double maitriScore; // Max 5
  final double ganaScore; // Max 6
  final double bhakootScore; // Max 7
  final double nadiScore; // Max 8
  final double totalScore; // Max 36
  final String verdictHindi;
  final String verdictEnglish;

  const KundaliMatchResult({
    required this.varnaScore,
    required this.vashyaScore,
    required this.taraScore,
    required this.yoniScore,
    required this.maitriScore,
    required this.ganaScore,
    required this.bhakootScore,
    required this.nadiScore,
    required this.totalScore,
    required this.verdictHindi,
    required this.verdictEnglish,
  });
}
