import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/astrology_models.dart';
import '../models/panchang_models.dart';
import '../utils/astro_engine.dart';
import '../utils/panchang_engine.dart';

const String kAstroPrefsKey = 'sutradhaar_astro_pref_rashi_v1';
const String kAstroLangPrefsKey = 'sutradhaar_astro_pref_lang_v1';

class AstrologyController extends ChangeNotifier {
  RashiType _selectedRashi = RashiType.mesha;
  RashiType _boyRashi = RashiType.mesha;
  RashiType _girlRashi = RashiType.vrishabha;
  bool _isHindi = false; // False = English, True = Hindi
  KundaliMatchResult? _matchResult;
  PanchangDay? _panchang;

  final List<RashiDetail> _rashifalList = AstroEngine.getSeedRashifalData();
  final List<ChoghadiyaSlot> _choghadiyaSlots = AstroEngine.computeChoghadiyaSlots(DateTime.now());

  RashiType get selectedRashi => _selectedRashi;
  RashiType get boyRashi => _boyRashi;
  RashiType get girlRashi => _girlRashi;
  bool get isHindi => _isHindi;
  KundaliMatchResult? get matchResult => _matchResult;
  PanchangDay? get panchang => _panchang;

  List<RashiDetail> get rashifalList => List.unmodifiable(_rashifalList);
  List<ChoghadiyaSlot> get choghadiyaSlots => List.unmodifiable(_choghadiyaSlots);

  RashiDetail get activeRashiDetail {
    return _rashifalList.firstWhere(
      (r) => r.type == _selectedRashi,
      orElse: () => _rashifalList.first,
    );
  }

  AstrologyController() {
    _loadFromPrefs();
    calculateMatch();
    _loadPanchang();
  }

  void _loadPanchang() {
    // Default reference location: Delhi, IST (+5:30). Replace with device
    // location when location permission is wired in.
    _panchang = PanchangEngine.forDate(
      DateTime.now(),
      lat: 28.6139,
      lon: 77.2090,
      tzHours: 5.5,
    );
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(kAstroPrefsKey);
      _isHindi = prefs.getBool(kAstroLangPrefsKey) ?? false;

      if (savedName != null) {
        _selectedRashi = RashiType.values.firstWhere(
          (r) => r.name == savedName,
          orElse: () => RashiType.mesha,
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  void toggleLanguage() {
    _isHindi = !_isHindi;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool(kAstroLangPrefsKey, _isHindi);
    });
  }

  void setSelectedRashi(RashiType rashi) {
    _selectedRashi = rashi;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString(kAstroPrefsKey, rashi.name);
    });
  }

  void setBoyRashi(RashiType rashi) {
    _boyRashi = rashi;
    calculateMatch();
  }

  void setGirlRashi(RashiType rashi) {
    _girlRashi = rashi;
    calculateMatch();
  }

  void calculateMatch() {
    _matchResult = AstroEngine.calculateKundaliMatch(_boyRashi, _girlRashi);
    notifyListeners();
  }
}
