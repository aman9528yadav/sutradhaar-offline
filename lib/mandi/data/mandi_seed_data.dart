import '../models/mandi_models.dart';
import '../utils/mandi_formatters.dart';

class StateDistrictConfig {
  final List<String> districts;
  final Map<String, List<String>> subMandis;

  const StateDistrictConfig({
    required this.districts,
    required this.subMandis,
  });
}

class CropVarietyTemplate {
  final String crop;
  final String variety;
  final String category;
  final int baseModal;
  final int delta;
  final String trend;

  const CropVarietyTemplate({
    required this.crop,
    required this.variety,
    required this.category,
    required this.baseModal,
    required this.delta,
    required this.trend,
  });
}

const String kApiBaseUrl = 'https://mandi-api.onrender.com/v1/prices';

const Map<String, StateDistrictConfig> kStateDistricts = {
  'उत्तर प्रदेश': StateDistrictConfig(
    districts: [
      'मैनपुरी',
      'कन्नौज',
      'लखनऊ',
      'कानपुर नगर',
      'आगरा',
      'इटावा',
      'फ़िरोज़ाबाद',
    ],
    subMandis: {
      'मैनपुरी': ['मैनपुरी मुख्य मंडी', 'बेवर मंडी', 'घिरोर मंडी', 'करहल मंडी'],
      'कन्नौज': ['कन्नौज मुख्य मंडी', 'छिबरामऊ मंडी'],
      'लखनऊ': ['दुबग्गा मंडी', 'आलमबाग मंडी', 'बंथरा मंडी'],
      'कानपुर नगर': ['नौबस्ता मंडी', 'चकेरी मंडी'],
      'आगरा': ['सिकंदरा मंडी', 'फ़तेहाबाद मंडी'],
      'इटावा': ['इटावा मुख्य मंडी', 'भरथना मंडी', 'जसवंतनगर मंडी'],
      'फ़िरोज़ाबाद': ['शिकोहाबाद मंडी', 'सिरसागंज मंडी', 'टूंडला मंडी'],
    },
  ),
  'मध्य प्रदेश': StateDistrictConfig(
    districts: ['इंदौर', 'भोपाल', 'उज्जैन', 'ग्वालियर'],
    subMandis: {
      'इंदौर': ['चोइथराम मंडी', 'लक्ष्मीबाई नगर मंडी'],
      'भोपाल': ['करोंद मंडी', 'नरेला मंडी'],
      'उज्जैन': ['उज्जैन मुख्य मंडी', 'बड़नगर मंडी'],
      'ग्वालियर': ['लक्ष्मीगंज मंडी', 'डबरा मंडी'],
    },
  ),
  'राजस्थान': StateDistrictConfig(
    districts: ['जयपुर', 'कोटा', 'अलवर', 'जोधपुर'],
    subMandis: {
      'जयपुर': ['मुहाना मंडी', 'चांदपोल मंडी'],
      'कोटा': ['भामाशाह मंडी', 'रामगंज मंडी'],
      'अलवर': ['अलवर मुख्य मंडी', 'खैरथल मंडी'],
      'जोधपुर': ['भगत की कोठी मंडी', 'मथानिया मंडी'],
    },
  ),
};

const Map<String, String> kCropSeasonTips = {
  'धान': 'रबी/खरीफ़ आवक: नमी 17% से कम रखें; 1692 व 2652 की बोरी साफ़ सुखाकर लाएँ।',
  'बासमती धान': 'सुगंध व दाने की लंबाई पर बेहतर दाम मिलता है; दोपहर की बोली पर नज़र रखें।',
  'गेहूँ': 'रबी फ़सल: दाना चमकदार व साफ़ होने पर उच्चतम भाव मिलता है।',
  'मक्का': 'नमी 14% से कम रखें ताकि भंडारण में फफूंदी न लगे।',
  'बाजरा': 'सूखे व साफ़ दाने पर मंडी में तेज़ उठान रहता है।',
  'सरसों': 'तेल प्रतिशत व सूखापन जांचकर तौल कराएँ।',
  'आलू': 'New Holland व चिप्सोना के लिए ग्रेडिंग व साफ़ बोरा अच्छा भाव दिलाता है।',
  'लहसुन': 'सूखी गांठ व चमकदार छिलके वाली G-282/ऊटी को बेहतर दर मिलती है।',
  'प्याज़': 'कड़क व सूखी गांठों की छंटाई करके बेचें।',
  'हरी मिर्च': 'ताज़ा व कम नमी वाली मिर्च को सुबह जल्दी मंडी में लाना लाभकारी है।',
};

const Map<String, String> kDistrictWeatherAdvisory = {
  'मैनपुरी': 'दिन में हल्की धूप व सुहावनी हवा; धान/गेहूँ सुखाने व आलू छंटाई के लिए अनुकूल।',
  'कन्नौज': 'शुष्क मौसम; आलू कोल्ड स्टोरेज व लहसुन-प्याज़ भंडारण के लिए अच्छा समय।',
  'लखनऊ': 'साफ़ आसमान; सुबह मंडी आवक समय पर पहुँचाना लाभकारी।',
  'कानपुर नगर': 'हल्की ठंडक; अनाज व तिलहन में नमी जांचकर बोली लगाएँ।',
  'आगरा': 'साफ़ मौसम; आलू व सरसों की आवक व परिवहन सुगम।',
  'इटावा': 'हल्की हवा; नमी नियंत्रित रखकर अनाज की तौल कराएँ।',
  'फ़िरोज़ाबाद': 'सुहावना मौसम; फ़सल कटाई-सुखाने व मंडी ढुलाई के लिए उपयुक्त।',
};

const Map<String, String> kDistrictMandiNo = {
  'मैनपुरी': 'मंडी #101',
  'कन्नौज': 'मंडी #102',
  'लखनऊ': 'मंडी #103',
  'कानपुर नगर': 'मंडी #104',
  'आगरा': 'मंडी #105',
  'इटावा': 'मंडी #106',
  'फ़िरोज़ाबाद': 'मंडी #107',
  'इंदौर': 'मंडी #201',
  'भोपाल': 'मंडी #202',
  'उज्जैन': 'मंडी #203',
  'ग्वालियर': 'मंडी #204',
  'जयपुर': 'मंडी #301',
  'कोटा': 'मंडी #302',
  'अलवर': 'मंडी #303',
  'जोधपुर': 'मंडी #304',
};

String getDistrictMandiNo(String districtName) =>
    kDistrictMandiNo[districtName] ?? 'मंडी #100';

const Map<String, DistrictOfficeContact> kDistrictMandiContacts = {
  'मैनपुरी': DistrictOfficeContact(
    officeLabel: 'मंडी समिति कार्यालय, मैनपुरी',
    phone: '1800-180-1551',
    note: 'किसान हेल्पलाइन: 1800-180-1551 • बेवर/घिरोर/करहल के स्थानीय आढ़तियों के नंबर नीचे जोड़ें।',
  ),
  'कन्नौज': DistrictOfficeContact(
    officeLabel: 'मंडी समिति कार्यालय, कन्नौज',
    phone: '1800-180-1551',
    note: 'किसान हेल्पलाइन: 1800-180-1551 • छिबरामऊ व कन्नौज के स्थानीय खरीदारों के नंबर नीचे जोड़ें।',
  ),
};

DistrictOfficeContact getDistrictOfficeContact(String districtName) {
  return kDistrictMandiContacts[districtName] ??
      DistrictOfficeContact(
        officeLabel: 'मंडी सहायता ($districtName)',
        phone: '1800-180-1551',
        note: 'किसान कॉल सेंटर (निःशुल्क) • अपने स्थानीय आढ़ती / खरीदार का नंबर नीचे सहेजें।',
      );
}

const List<CropVarietyTemplate> kCropVarietyTemplates = [
  CropVarietyTemplate(crop: 'धान', variety: '2652', category: 'अनाज', baseModal: 2480, delta: 35, trend: 'up'),
  CropVarietyTemplate(crop: 'धान', variety: 'मोटा धान', category: 'अनाज', baseModal: 2290, delta: 20, trend: 'up'),
  CropVarietyTemplate(crop: 'धान', variety: '1692', category: 'अनाज', baseModal: 2740, delta: 55, trend: 'up'),
  CropVarietyTemplate(crop: 'धान', variety: 'Taj', category: 'अनाज', baseModal: 2660, delta: -25, trend: 'down'),
  CropVarietyTemplate(crop: 'धान', variety: 'शाम', category: 'अनाज', baseModal: 2540, delta: 30, trend: 'up'),
  CropVarietyTemplate(crop: 'धान', variety: 'SARBATI / सरबती', category: 'अनाज', baseModal: 2590, delta: 15, trend: 'up'),

  CropVarietyTemplate(crop: 'बासमती धान', variety: '1509 / सुगंधा', category: 'अनाज', baseModal: 3420, delta: 75, trend: 'up'),
  CropVarietyTemplate(crop: 'बासमती धान', variety: 'Pusa-1121 / 1718', category: 'अनाज', baseModal: 3860, delta: 90, trend: 'up'),
  CropVarietyTemplate(crop: 'बासमती धान', variety: '1692 बासमती', category: 'अनाज', baseModal: 3580, delta: 40, trend: 'up'),

  CropVarietyTemplate(crop: 'गेहूँ', variety: 'Dara / लोकवन', category: 'अनाज', baseModal: 2420, delta: 25, trend: 'up'),
  CropVarietyTemplate(crop: 'गेहूँ', variety: 'PBW-343 / श्रीराम', category: 'अनाज', baseModal: 2510, delta: 18, trend: 'up'),
  CropVarietyTemplate(crop: 'गेहूँ', variety: 'देसी शरबती', category: 'अनाज', baseModal: 2790, delta: 45, trend: 'up'),

  CropVarietyTemplate(crop: 'मक्का', variety: 'पीला हाइब्रिड', category: 'अनाज', baseModal: 2180, delta: 32, trend: 'up'),
  CropVarietyTemplate(crop: 'मक्का', variety: 'देसी सफ़ेद', category: 'अनाज', baseModal: 2260, delta: -15, trend: 'down'),
  CropVarietyTemplate(crop: 'बाजरा', variety: 'देसी बोल्ड', category: 'अनाज', baseModal: 2340, delta: 28, trend: 'up'),
  CropVarietyTemplate(crop: 'बाजरा', variety: 'हाइब्रिड बाजरा', category: 'अनाज', baseModal: 2240, delta: 12, trend: 'up'),

  CropVarietyTemplate(crop: 'सरसों', variety: 'काली / पीली', category: 'तिलहन', baseModal: 5680, delta: 65, trend: 'up'),
  CropVarietyTemplate(crop: 'सरसों', variety: 'लाही / 42 नंबर', category: 'तिलहन', baseModal: 5520, delta: -30, trend: 'down'),

  CropVarietyTemplate(crop: 'आलू', variety: 'New Holland', category: 'सब्ज़ी', baseModal: 1460, delta: 45, trend: 'up'),
  CropVarietyTemplate(crop: 'आलू', variety: 'कुफ़री ज्योति / पुखराज', category: 'सब्ज़ी', baseModal: 1320, delta: -20, trend: 'down'),
  CropVarietyTemplate(crop: 'आलू', variety: '3797 / चिप्सोना', category: 'सब्ज़ी', baseModal: 1390, delta: 25, trend: 'up'),
  CropVarietyTemplate(crop: 'आलू', variety: 'लाल आलू / सिंदूरी', category: 'सब्ज़ी', baseModal: 1510, delta: 35, trend: 'up'),

  CropVarietyTemplate(crop: 'लहसुन', variety: 'देसी / G-282', category: 'मसाला', baseModal: 14200, delta: 350, trend: 'up'),
  CropVarietyTemplate(crop: 'लहसुन', variety: 'ऊटी / मोटा लहसुन', category: 'मसाला', baseModal: 16400, delta: -220, trend: 'down'),
  CropVarietyTemplate(crop: 'प्याज़', variety: 'नासिक / देसी लाल', category: 'सब्ज़ी', baseModal: 2650, delta: 80, trend: 'up'),
  CropVarietyTemplate(crop: 'हरी मिर्च', variety: 'G-4 / तेजा', category: 'सब्ज़ी', baseModal: 3100, delta: -90, trend: 'down'),
];

List<MandiRateRecord> buildDistrictMandiRecords([String? isoDateStr]) {
  final resolvedIso = resolveLatestAvailableIsoDate(isoDateStr);
  final displayDate = formatIsoToDisplayDate(resolvedIso);
  final dateShift = getDateSeedOffset(resolvedIso);
  final records = <MandiRateRecord>[];

  int sIdx = 0;
  for (final entry in kStateDistricts.entries) {
    final stateName = entry.key;
    final cfg = entry.value;
    for (int dIdx = 0; dIdx < cfg.districts.length; dIdx++) {
      final districtName = cfg.districts[dIdx];
      final mandis = cfg.subMandis[districtName] ?? ['$districtName मुख्य मंडी'];
      final mandiNo = getDistrictMandiNo(districtName);

      for (int mIdx = 0; mIdx < mandis.length; mIdx++) {
        final marketName = mandis[mIdx];
        for (int cIdx = 0; cIdx < kCropVarietyTemplates.length; cIdx++) {
          final tpl = kCropVarietyTemplates[cIdx];
          final offset =
              (((sIdx * 17 + dIdx * 29 + mIdx * 19 + cIdx * 7) % 13) - 6) * 20;
          final modal = (tpl.baseModal + offset + dateShift).clamp(700, 999999);
          final min = (modal * 0.94).round().clamp(500, 999999);
          final max = (modal * 1.05).round();
          final arrivalQtl =
              140 + ((sIdx * 31 + dIdx * 47 + mIdx * 23 + cIdx * 19) % 360);
          final stepDir = tpl.trend == 'up' ? 1 : -1;
          final steps = [-3, -2, -1, -2, 0, 1, stepDir];
          final weeklyTrend = List<TrendPoint>.generate(steps.length, (idx) {
            final p = (modal + steps[idx] * 25 + (idx % 2 == 0 ? 10 : -10))
                .clamp(500, 999999);
            return TrendPoint(day: 'D${idx + 1}', price: p);
          });

          final pct =
              ((tpl.delta.abs() / (modal > 0 ? modal : 1)) * 100).toStringAsFixed(1);

          records.add(
            MandiRateRecord(
              id: 'mr-$sIdx-$dIdx-$mIdx-$cIdx',
              state: stateName,
              district: districtName,
              mandiNo: mandiNo,
              market: marketName,
              commodity: tpl.crop,
              variety: tpl.variety,
              category: tpl.category,
              minPrice: min,
              maxPrice: max,
              modalPrice: modal,
              arrivalQtl: arrivalQtl,
              weeklyTrend: weeklyTrend,
              arrivalDate: displayDate,
              arrivalIsoDate: resolvedIso,
              changePct: pct,
              trend: tpl.trend,
              source: 'कैश / एगमार्कनेट',
            ),
          );
        }
      }
    }
    sIdx++;
  }
  return records;
}
