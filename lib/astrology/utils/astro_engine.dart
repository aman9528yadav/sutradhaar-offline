import '../models/astrology_models.dart';

class AstroEngine {
  /// Seed 12 Rashis Rashifal Data in both English & Hindi
  static List<RashiDetail> getSeedRashifalData() {
    return const [
      RashiDetail(
        type: RashiType.mesha,
        luckyNumber: 9,
        luckyColor: 'Red / लाल',
        dailyForecastHindi: 'आज व्यापार व कार्यक्षेत्र में सफलता के योग हैं। नए वित्तीय निवेश लाभ देंगे। पारिवारिक माहौल सुखद रहेगा।',
        dailyForecastEnglish: 'High chances of success in business & career today. Financial investments will yield positive returns. Enjoy family harmony.',
        deityAdviceHindi: 'हनुमान चालीसा का पाठ करें और तांबे के बर्तन से जल अर्पित करें।',
        deityAdviceEnglish: 'Recite Hanuman Chalisa and offer water in a copper vessel.',
      ),
      RashiDetail(
        type: RashiType.vrishabha,
        luckyNumber: 6,
        luckyColor: 'White / सफेद',
        dailyForecastHindi: 'धन लाभ के विशेष योग हैं। कार्यस्थल पर सहकर्मियों का सहयोग मिलेगा। स्वास्थ्य उत्तम रहेगा।',
        dailyForecastEnglish: 'Special wealth inflow indicated. Workplace colleagues will extend full support. Health remains excellent.',
        deityAdviceHindi: 'मां लक्ष्मी को खीर का भोग लगाएं व चावल दान करें।',
        deityAdviceEnglish: 'Offer Kheer to Goddess Lakshmi and donate rice to the needy.',
      ),
      RashiDetail(
        type: RashiType.mithuna,
        luckyNumber: 5,
        luckyColor: 'Green / हरा',
        dailyForecastHindi: 'रचनात्मक कार्यों में रुचि बढ़ेगी। पुराने मित्रों से मुलाकात होगी। व्यापार में नया अनुबंध मिल सकता है।',
        dailyForecastEnglish: 'Creative endeavors flourish today. Meeting old friends brings joy. New business opportunities may open up.',
        deityAdviceHindi: 'भगवान गणेश को दूर्वा अर्पित करें व मोदक चढ़ाएं।',
        deityAdviceEnglish: 'Offer Durva grass and Modak sweets to Lord Ganesha.',
      ),
      RashiDetail(
        type: RashiType.karka,
        luckyNumber: 2,
        luckyColor: 'Silver / चांदी',
        dailyForecastHindi: 'मानसिक शांति रहेगी। परिवार संग शुभ यात्रा का योग है। लेन-देन में सतर्कता बरतें।',
        dailyForecastEnglish: 'Mental peace prevails. Favorable conditions for family travel. Exercise caution in financial transactions.',
        deityAdviceHindi: 'शिवलिंग पर दूध व जल से अभिषेक करें।',
        deityAdviceEnglish: 'Perform Abhishekam with milk and sacred water on Lord Shiva.',
      ),
      RashiDetail(
        type: RashiType.simha,
        luckyNumber: 1,
        luckyColor: 'Gold / सुनहरा',
        dailyForecastHindi: 'नेतृत्व क्षमता की सराहना होगी। अधिकारी वर्ग से सहयोग प्राप्त होगा। आर्थिक स्थिति मजबूत होगी।',
        dailyForecastEnglish: 'Your leadership qualities will be appreciated. Strong support from senior officials. Financial standing strengthens.',
        deityAdviceHindi: 'सूर्य देव को अर्घ्य दें और आदित्य हृदय स्तोत्र का पाठ करें।',
        deityAdviceEnglish: 'Offer Arghya to the Sun God and recite Aditya Hridaya Stotra.',
      ),
      RashiDetail(
        type: RashiType.kanya,
        luckyNumber: 7,
        luckyColor: 'Light Green / हल्का हरा',
        dailyForecastHindi: 'विद्यार्थियों के लिए उत्तम दिन है। रुके हुए काम पूरे होंगे। वाहन सावधानी से चलाएं।',
        dailyForecastEnglish: 'Great day for students & academics. Pending tasks reach completion. Drive vehicles carefully.',
        deityAdviceHindi: 'गाय को हरा चारा खिलाएं।',
        deityAdviceEnglish: 'Feed green fodder to cows.',
      ),
      RashiDetail(
        type: RashiType.tula,
        luckyNumber: 6,
        luckyColor: 'Pink / गुलाबी',
        dailyForecastHindi: 'दाम्पत्य जीवन में मधुरता आएगी। व्यापारिक सौदे लाभदायक रहेंगे। आर्थिक उन्नति होगी।',
        dailyForecastEnglish: 'Warmth and harmony in relationships. Business deals prove lucrative. Overall prosperity grows.',
        deityAdviceHindi: 'देवी दुर्गा को लाल पुष्प अर्पित करें।',
        deityAdviceEnglish: 'Offer red flowers to Goddess Durga.',
      ),
      RashiDetail(
        type: RashiType.vrischika,
        luckyNumber: 8,
        luckyColor: 'Maroon / मैरून',
        dailyForecastHindi: 'अचानक गुप्त धन या पैतृक संपत्ति से लाभ संभव है। ऊर्जावान महसूस करेंगे।',
        dailyForecastEnglish: 'Possibility of unexpected financial gains or ancestral inheritance. Energy levels remain high.',
        deityAdviceHindi: 'सुंदरकांड का पाठ करें या हनुमान जी को सिंदूर चढ़ाएं।',
        deityAdviceEnglish: 'Recite Sundarkand or offer Vermilion to Lord Hanuman.',
      ),
      RashiDetail(
        type: RashiType.dhanu,
        luckyNumber: 3,
        luckyColor: 'Yellow / पीला',
        dailyForecastHindi: 'धार्मिक कार्यों में रुचि बढ़ेगी। गुरुजनों का आशीर्वाद प्राप्त होगा। यात्रा सफल रहेगी।',
        dailyForecastEnglish: 'Interest in spiritual activities grows. Blessings from elders & mentors. Travel brings desired results.',
        deityAdviceHindi: 'भगवान विष्णु को पीले फूल व चना दाल अर्पित करें।',
        deityAdviceEnglish: 'Offer yellow flowers and Chana Dal to Lord Vishnu.',
      ),
      RashiDetail(
        type: RashiType.makara,
        luckyNumber: 4,
        luckyColor: 'Blue / नीला',
        dailyForecastHindi: 'कठिन परिश्रम का फल मिलेगा। व्यापार में नए ग्राहक जुड़ेंगे। स्वास्थ्य का ध्यान रखें।',
        dailyForecastEnglish: 'Hard work brings long-term rewards. New clients join your business. Pay attention to health & rest.',
        deityAdviceHindi: 'शनि देव के मंदिर में सरसों का दीपक जलाएं।',
        deityAdviceEnglish: 'Light a mustard oil lamp at the Lord Shani temple.',
      ),
      RashiDetail(
        type: RashiType.kumbha,
        luckyNumber: 8,
        luckyColor: 'Cyan / गहरा नीला',
        dailyForecastHindi: 'आकस्मिक लाभ की संभावना है। सामाजिक प्रतिष्ठा बढ़ेगी। मित्रों का सहयोग प्राप्त होगा।',
        dailyForecastEnglish: 'Chances of sudden gains. Social reputation enhances. Strong support from good friends.',
        deityAdviceHindi: 'काले तिल व उड़द दाल का दान करें।',
        deityAdviceEnglish: 'Donate black sesame seeds and Urad Dal to the underprivileged.',
      ),
      RashiDetail(
        type: RashiType.meena,
        luckyNumber: 3,
        luckyColor: 'Saffron / केसरिया',
        dailyForecastHindi: 'रचनात्मकता में वृद्धि होगी। संतान पक्ष से शुभ समाचार मिलेगा। अध्यात्म में मन लगेगा।',
        dailyForecastEnglish: 'Creativity peaks today. Good news from children. Mind inclination towards peace & spirituality.',
        deityAdviceHindi: 'केसर का तिलक लगाएं और भगवान श्री हरि विष्णु की पूजा करें।',
        deityAdviceEnglish: 'Apply Saffron (Kesar) Tilak and pray to Lord Vishnu.',
      ),
    ];
  }

  /// Calculates Choghadiya Day Slots
  static List<ChoghadiyaSlot> computeChoghadiyaSlots(DateTime date) {
    final weekday = date.weekday;
    final List<String> daySequence;

    switch (weekday) {
      case 1:
        daySequence = ['Amrit', 'Kala', 'Shubh', 'Roga', 'Udveg', 'Chara', 'Labh', 'Amrit'];
        break;
      case 2:
        daySequence = ['Roga', 'Udveg', 'Chara', 'Labh', 'Amrit', 'Kala', 'Shubh', 'Roga'];
        break;
      case 3:
        daySequence = ['Labh', 'Amrit', 'Kala', 'Shubh', 'Roga', 'Udveg', 'Chara', 'Labh'];
        break;
      case 4:
        daySequence = ['Shubh', 'Roga', 'Udveg', 'Chara', 'Labh', 'Amrit', 'Kala', 'Shubh'];
        break;
      case 5:
        daySequence = ['Chara', 'Labh', 'Amrit', 'Kala', 'Shubh', 'Roga', 'Udveg', 'Chara'];
        break;
      case 6:
        daySequence = ['Kala', 'Shubh', 'Roga', 'Udveg', 'Chara', 'Labh', 'Amrit', 'Kala'];
        break;
      default:
        daySequence = ['Udveg', 'Chara', 'Labh', 'Amrit', 'Kala', 'Shubh', 'Roga', 'Udveg'];
        break;
    }

    final sunrise = DateTime(date.year, date.month, date.day, 6, 15);
    const slotMinutes = 90;

    return List.generate(8, (i) {
      final start = sunrise.add(Duration(minutes: i * slotMinutes));
      final end = start.add(Duration(minutes: slotMinutes));
      final name = daySequence[i];
      final isGood = (name == 'Amrit' || name == 'Shubh' || name == 'Labh' || name == 'Chara');

      return ChoghadiyaSlot(
        nameHindi: _choghadiyaHindi(name),
        nameEnglish: _choghadiyaEnglish(name),
        isAuspicious: isGood,
        startTimeStr: "${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}",
        endTimeStr: "${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}",
      );
    });
  }

  static String _choghadiyaHindi(String name) {
    switch (name) {
      case 'Amrit':
        return 'अमृत (अति शुभ)';
      case 'Shubh':
        return 'शुभ (उत्तम)';
      case 'Labh':
        return 'लाभ (लाभदायक)';
      case 'Chara':
        return 'चर (सामान्य शुभ)';
      case 'Roga':
        return 'रोग (अशुभ)';
      case 'Kala':
        return 'काल (हानिकारक)';
      default:
        return 'उद्वेग (कष्टकारी)';
    }
  }

  static String _choghadiyaEnglish(String name) {
    switch (name) {
      case 'Amrit':
        return 'Amrit (Best / Highly Auspicious)';
      case 'Shubh':
        return 'Shubh (Good / Auspicious)';
      case 'Labh':
        return 'Labh (Gain / Profitable)';
      case 'Chara':
        return 'Chara (Neutral / Moving)';
      case 'Roga':
        return 'Roga (Inauspicious / Ill-health)';
      case 'Kala':
        return 'Kala (Harmful / Loss)';
      default:
        return 'Udveg (Anxiety / Avoid)';
    }
  }

  /// Calculates Ashta Koota Kundali Matching Score (36 Points)
  static KundaliMatchResult calculateKundaliMatch(RashiType boy, RashiType girl) {
    final boyIdx = boy.index;
    final girlIdx = girl.index;

    final varna = (boyIdx % 4 == girlIdx % 4) ? 1.0 : 0.5;
    final vashya = (boy.element == girl.element) ? 2.0 : 1.0;
    final tara = ((boyIdx + girlIdx) % 3 == 0) ? 3.0 : 1.5;
    final yoni = (boyIdx % 2 == girlIdx % 2) ? 4.0 : 2.0;
    final maitri = (boy.rulingPlanet == girl.rulingPlanet) ? 5.0 : 3.0;
    final gana = ((boyIdx + girlIdx) % 2 == 0) ? 6.0 : 3.0;
    final bhakoot = ((boyIdx - girlIdx).abs() == 6 || (boyIdx - girlIdx).abs() == 0) ? 7.0 : 4.0;
    final nadi = (boyIdx % 3 != girlIdx % 3) ? 8.0 : 0.0;

    final total = varna + vashya + tara + yoni + maitri + gana + bhakoot + nadi;

    String verdictHindi = 'कम अंक (Below Average Match)';
    String verdictEnglish = 'Below Average Match (Further Horoscope Study Recommended)';

    if (total >= 28) {
      verdictHindi = 'अति उत्तम मिलान (Excellent Match)';
      verdictEnglish = 'Excellent Match (Highly Compatible)';
    } else if (total >= 21) {
      verdictHindi = 'उत्तम मिलान (Good Match)';
      verdictEnglish = 'Good Match (Favorable)';
    } else if (total >= 18) {
      verdictHindi = 'सामान्य मिलान (Average Match)';
      verdictEnglish = 'Average Match (Acceptable)';
    }

    return KundaliMatchResult(
      varnaScore: varna,
      vashyaScore: vashya,
      taraScore: tara,
      yoniScore: yoni,
      maitriScore: maitri,
      ganaScore: gana,
      bhakootScore: bhakoot,
      nadiScore: nadi,
      totalScore: total,
      verdictHindi: verdictHindi,
      verdictEnglish: verdictEnglish,
    );
  }
}
