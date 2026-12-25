import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/feedback_helper.dart';
import '../core/qr_codec.dart';
import '../../core/events/sutradhaar_event_bus.dart';

class ToastMessage {
  final String message;
  final bool isError;
  final int id;

  const ToastMessage({
    required this.message,
    required this.isError,
    required this.id,
  });
}

class QrSuiteController extends ChangeNotifier {
  static const String _historyPrefsKey = 'qr_suite_history_v1';
  static const String _darkModePrefsKey = 'qr_suite_dark_mode_v1';

  bool darkMode = false;
  AppTab activeTab = AppTab.generate;
  QrMode qrMode = QrMode.upi;

  String upiVpa = '';
  String upiName = '';
  String upiAmount = '';
  String upiNote = '';
  String upiTrId = '';
  final String upiCurrency = 'INR';
  bool counterModeOpen = false;

  String wifiSsid = '';
  String wifiPassword = '';
  String wifiSecurity = 'WPA';
  bool wifiHidden = false;
  bool showWifiPass = false;

  String urlInput = '';

  String vcardName = '';
  String vcardPhone = '';
  String vcardEmail = '';
  String vcardOrg = '';

  String eventTitle = '';
  DateTime? eventStart;
  DateTime? eventEnd;
  String eventLocation = '';
  String eventDescription = '';

  String geoLat = '';
  String geoLng = '';
  String geoLabel = '';

  String chatChannel = 'whatsapp';
  String chatPhone = '';
  String chatMessage = '';

  String textInput = '';

  bool showStylePanel = false;
  Color fgColor = const Color(0xFF0F172A);
  Color bgColor = const Color(0xFFFFFFFF);
  String ecLevel = 'M';
  ModuleShape moduleShape = ModuleShape.square;
  CenterBadge centerBadge = CenterBadge.none;
  String customBadgeText = 'QR';

  ScanMode scanMode = ScanMode.camera;
  String customScanInput = '';
  DecodedQrResult? decodedResult;
  bool scanFlash = false;
  bool cameraActive = false;
  String cameraError = '';
  Uint8List? uploadedImageBytes;
  String uploadedImageName = '';
  bool decodingImage = false;

  List<QrHistoryItem> historyItems = <QrHistoryItem>[];
  String historyFilter = 'all';
  QrHistoryItem? printableItem;
  ToastMessage? toast;

  Timer? _toastTimer;
  Timer? _scanFlashTimer;

  QrSuiteController() {
    _loadPersistedState();
  }

  Future<void> _loadPersistedState() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final globalRaw = prefs.getString('sutradhaar_settings_v1');
      if (globalRaw != null && globalRaw.isNotEmpty) {
        final g = jsonDecode(globalRaw);
        if (g is Map && g['colorMode'] != null) {
          darkMode = g['colorMode'] == 'dark';
        }
      } else {
        darkMode = prefs.getBool(_darkModePrefsKey) ?? false;
      }
      final String? rawList = prefs.getString(_historyPrefsKey);
      if (rawList != null && rawList.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawList) as List<dynamic>;
        historyItems = decoded
            .whereType<Map<String, dynamic>>()
            .map(QrHistoryItem.fromJson)
            .toList();
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistHistory() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(
        historyItems.map((QrHistoryItem e) => e.toJson()).toList(),
      );
      await prefs.setString(_historyPrefsKey, encoded);
    } catch (_) {}
  }

  void toggleDarkMode() {
    FeedbackHelper.selection();
    darkMode = !darkMode;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool(_darkModePrefsKey, darkMode);
    }).catchError((_) {});
  }

  void setActiveTab(AppTab tab) {
    if (activeTab == tab) return;
    FeedbackHelper.selection();
    if (activeTab == AppTab.scan && tab != AppTab.scan) {
      cameraActive = false;
    }
    activeTab = tab;
    notifyListeners();
  }

  void setQrMode(QrMode mode) {
    if (qrMode == mode) return;
    FeedbackHelper.selection();
    qrMode = mode;
    notifyListeners();
  }

  void toggleStylePanel([bool? value]) {
    FeedbackHelper.selection();
    showStylePanel = value ?? !showStylePanel;
    notifyListeners();
  }

  void setCounterModeOpen(bool open) {
    FeedbackHelper.lightTap();
    counterModeOpen = open;
    notifyListeners();
  }

  void setPrintableItem(QrHistoryItem? item) {
    FeedbackHelper.lightTap();
    printableItem = item;
    notifyListeners();
  }

  void notify(String message, {bool isError = false}) {
    if (isError) {
      FeedbackHelper.warning();
    } else {
      FeedbackHelper.success();
    }
    _toastTimer?.cancel();
    toast = ToastMessage(
      message: message,
      isError: isError,
      id: DateTime.now().microsecondsSinceEpoch,
    );
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      toast = null;
      notifyListeners();
    });
  }

  double get contrastRatio => QrPayloadCodec.getContrastRatio(fgColor, bgColor);

  ({String payload, String autoTitle, bool hasContent}) get activePayloadInfo {
    switch (qrMode) {
      case QrMode.upi:
        final bool filled = upiVpa.trim().isNotEmpty ||
            upiName.trim().isNotEmpty ||
            upiAmount.trim().isNotEmpty ||
            upiNote.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildUpiPayload(
          vpa: upiVpa,
          name: upiName,
          amount: upiAmount,
          note: upiNote,
          trId: upiTrId,
          currency: upiCurrency,
        );
        final double? parsedAmt = double.tryParse(upiAmount.trim());
        final String amtLabel = (parsedAmt != null && parsedAmt > 0)
            ? ' • ₹${parsedAmt.toStringAsFixed(parsedAmt.truncateToDouble() == parsedAmt ? 0 : 2)}'
            : '';
        final String baseTitle = upiName.trim().isNotEmpty
            ? upiName.trim()
            : (upiVpa.trim().isNotEmpty ? upiVpa.trim() : 'UPI Payment');
        return (
          payload: p,
          autoTitle: '$baseTitle$amtLabel',
          hasContent: filled,
        );

      case QrMode.wifi:
        final bool filled = wifiSsid.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildWifiPayload(
          ssid: wifiSsid,
          password: wifiPassword,
          security: wifiSecurity,
          hidden: wifiHidden,
        );
        final String label =
            wifiSsid.trim().isNotEmpty ? wifiSsid.trim() : 'Network';
        return (
          payload: p,
          autoTitle: 'Wi-Fi: $label',
          hasContent: filled,
        );

      case QrMode.url:
        final bool filled = urlInput.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildUrlPayload(urlInput);
        final String stripped =
            p.replaceFirst(RegExp(r'^https?://', caseSensitive: false), '');
        return (
          payload: p.isEmpty ? 'https://' : p,
          autoTitle: p.isEmpty
              ? 'Web Link'
              : (stripped.length > 32 ? stripped.substring(0, 32) : stripped),
          hasContent: filled,
        );

      case QrMode.vcard:
        final bool filled = vcardName.trim().isNotEmpty ||
            vcardPhone.trim().isNotEmpty ||
            vcardEmail.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildVCardPayload(
          fullName: vcardName,
          phone: vcardPhone,
          email: vcardEmail,
          orgTitle: vcardOrg,
        );
        final String label =
            vcardName.trim().isNotEmpty ? vcardName.trim() : 'vCard';
        return (
          payload: p,
          autoTitle: 'Contact: $label',
          hasContent: filled,
        );

      case QrMode.event:
        final bool filled = eventTitle.trim().isNotEmpty || eventStart != null;
        final String p = QrPayloadCodec.buildEventPayload(
          title: eventTitle,
          startAt: eventStart,
          endAt: eventEnd,
          location: eventLocation,
          description: eventDescription,
        );
        final String label = eventTitle.trim().isNotEmpty
            ? eventTitle.trim()
            : 'Calendar Invite';
        return (
          payload: p,
          autoTitle: 'Event: $label',
          hasContent: filled,
        );

      case QrMode.geo:
        final bool filled = geoLat.trim().isNotEmpty ||
            geoLng.trim().isNotEmpty ||
            geoLabel.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildGeoPayload(
          lat: geoLat,
          lng: geoLng,
          label: geoLabel,
        );
        final String fallbackCoords =
            '${geoLat.trim().isEmpty ? '0' : geoLat.trim()}, ${geoLng.trim().isEmpty ? '0' : geoLng.trim()}';
        final String label =
            geoLabel.trim().isNotEmpty ? geoLabel.trim() : fallbackCoords;
        return (
          payload: p.isEmpty ? 'geo:0,0' : p,
          autoTitle: 'Pin: $label',
          hasContent: filled,
        );

      case QrMode.chat:
        final bool filled =
            chatPhone.trim().isNotEmpty || chatMessage.trim().isNotEmpty;
        final String p = QrPayloadCodec.buildChatPayload(
          channel: chatChannel,
          phone: chatPhone,
          message: chatMessage,
        );
        final String tag = chatChannel == 'sms' ? 'SMS' : 'WhatsApp';
        final String label =
            chatPhone.trim().isNotEmpty ? chatPhone.trim() : 'Direct Chat';
        return (
          payload: p.isEmpty ? 'https://wa.me/' : p,
          autoTitle: '$tag: $label',
          hasContent: filled,
        );

      case QrMode.text:
        final String clean = textInput.trim();
        return (
          payload: clean.isEmpty ? ' ' : clean,
          autoTitle: clean.isEmpty
              ? 'Plain Text'
              : (clean.length > 30 ? clean.substring(0, 30) : clean),
          hasContent: clean.isNotEmpty,
        );
    }
  }

  Future<void> copyToClipboard(
    String value, {
    String label = 'Copied to clipboard',
  }) async {
    if (value.trim().isEmpty) return;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      notify(label);
    } catch (_) {
      notify('Could not copy automatically', isError: true);
    }
  }

  void saveCurrentToHistory() {
    final info = activePayloadInfo;
    if (!info.hasContent) {
      notify('Enter details before saving', isError: true);
      return;
    }
    final QrHistoryItem entry = QrHistoryItem(
      id: 'qr-${DateTime.now().millisecondsSinceEpoch}',
      type: qrMode.name,
      title: info.autoTitle,
      payload: info.payload,
      fgColorValue: fgColor.toARGB32(),
      bgColorValue: bgColor.toARGB32(),
      ecLevel: ecLevel,
      shape: moduleShape,
      badge: centerBadge,
      customBadgeText: customBadgeText,
      pinned: false,
      source: 'generated',
      createdAt: 'Just now',
    );
    historyItems = <QrHistoryItem>[entry, ...historyItems];
    notifyListeners();
    _persistHistory();
    notify('Saved to QR History');
  }

  void triggerDecodedScan(String rawPayload, {String label = ''}) {
    final String trimmed = rawPayload.trim();
    if (trimmed.isEmpty) {
      notify('Enter or scan a valid QR payload', isError: true);
      return;
    }
    final DecodedQrResult parsed = QrPayloadCodec.decodePayload(trimmed);
    decodedResult = parsed;
    SutradhaarEventBus.instance.emit(
      QrCodeScannedEvent(
        rawData: trimmed,
        qrType: parsed.category,
        parsedFields: parsed.fields,
      ),
    );
    scanFlash = true;
    _scanFlashTimer?.cancel();
    _scanFlashTimer = Timer(const Duration(milliseconds: 650), () {
      scanFlash = false;
      notifyListeners();
    });

    final String rawTitle = label.isNotEmpty
        ? label
        : (parsed.fields['payeeName']?.isNotEmpty == true
            ? parsed.fields['payeeName']!
            : (parsed.fields['vpa']?.isNotEmpty == true
                ? parsed.fields['vpa']!
                : (parsed.fields['ssid']?.isNotEmpty == true
                    ? parsed.fields['ssid']!
                    : (parsed.fields['fullName']?.isNotEmpty == true
                        ? parsed.fields['fullName']!
                        : (parsed.fields['title']?.isNotEmpty == true
                            ? parsed.fields['title']!
                            : (parsed.fields['label']?.isNotEmpty == true
                                ? parsed.fields['label']!
                                : (parsed.fields['url']?.isNotEmpty == true
                                    ? parsed.fields['url']!
                                    : (parsed.fields['content']?.isNotEmpty ==
                                            true
                                        ? parsed.fields['content']!
                                        : parsed.categoryLabel))))))));

    final String clippedTitle =
        rawTitle.length > 34 ? rawTitle.substring(0, 34) : rawTitle;

    final QrHistoryItem scannedItem = QrHistoryItem(
      id: 'scan-${DateTime.now().millisecondsSinceEpoch}',
      type: parsed.category == 'chat' ? 'url' : parsed.category,
      title: clippedTitle,
      payload: trimmed,
      fgColorValue: 0xFF0F172A,
      bgColorValue: 0xFFFFFFFF,
      ecLevel: 'M',
      shape: ModuleShape.square,
      badge: CenterBadge.none,
      customBadgeText: 'QR',
      pinned: false,
      source: 'scanned',
      createdAt: 'Just now',
    );
    historyItems = <QrHistoryItem>[scannedItem, ...historyItems];
    notifyListeners();
    _persistHistory();
    notify('Decoded ${parsed.categoryLabel}');
  }

  void loadHistoryItem(QrHistoryItem item) {
    final DecodedQrResult decoded = QrPayloadCodec.decodePayload(item.payload);
    final String resolvedType =
        item.type.isNotEmpty ? item.type : decoded.category;
    qrMode = QrMode.values.firstWhere(
      (m) => m.name == resolvedType,
      orElse: () => QrMode.text,
    );
    fgColor = item.fgColor;
    bgColor = item.bgColor;
    ecLevel = item.ecLevel;
    moduleShape = item.shape;
    centerBadge = item.badge;
    if (item.customBadgeText.isNotEmpty) {
      customBadgeText = item.customBadgeText;
    }

    switch (decoded.category) {
      case 'upi':
        upiVpa = decoded.fields['vpa'] ?? '';
        upiName = decoded.fields['payeeName'] ?? '';
        upiAmount = decoded.fields['amount'] ?? '';
        upiNote = decoded.fields['note'] ?? '';
        upiTrId = decoded.fields['trId'] ?? '';
        break;
      case 'wifi':
        wifiSsid = decoded.fields['ssid'] ?? '';
        wifiPassword = decoded.fields['password'] ?? '';
        final String sec = decoded.fields['security'] ?? 'WPA';
        wifiSecurity =
            <String>['WPA', 'WEP', 'nopass'].contains(sec) ? sec : 'WPA';
        wifiHidden = decoded.fields['hidden'] == 'true';
        break;
      case 'url':
        urlInput = decoded.fields['url'] ?? '';
        break;
      case 'vcard':
        vcardName = decoded.fields['fullName'] ?? '';
        vcardPhone = decoded.fields['phone'] ?? '';
        vcardEmail = decoded.fields['email'] ?? '';
        vcardOrg = decoded.fields['org'] ?? '';
        break;
      case 'geo':
        geoLat = decoded.fields['lat'] ?? '';
        geoLng = decoded.fields['lng'] ?? '';
        geoLabel = decoded.fields['label'] ?? '';
        break;
      case 'chat':
        chatChannel = decoded.fields['channel'] == 'sms' ? 'sms' : 'whatsapp';
        chatPhone = decoded.fields['phone'] ?? '';
        chatMessage = decoded.fields['message'] ?? '';
        break;
      case 'event':
        eventTitle = decoded.fields['title'] ?? '';
        eventLocation = decoded.fields['location'] ?? '';
        eventDescription = decoded.fields['description'] ?? '';
        break;
      default:
        textInput = decoded.fields['content'] ?? item.payload;
        break;
    }

    activeTab = AppTab.generate;
    notifyListeners();
    notify('Loaded "${item.title}"');
  }

  List<QrHistoryItem> get filteredHistory {
    final List<QrHistoryItem> filtered = historyItems.where((QrHistoryItem item) {
      if (historyFilter == 'all') return true;
      if (historyFilter == 'pinned') return item.pinned;
      return item.type == historyFilter;
    }).toList();
    filtered.sort(
      (QrHistoryItem a, QrHistoryItem b) =>
          (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0),
    );
    return filtered;
  }

  void setHistoryFilter(String filter) {
    FeedbackHelper.selection();
    historyFilter = filter;
    notifyListeners();
  }

  void togglePin(String id) {
    FeedbackHelper.selection();
    historyItems = historyItems
        .map((item) => item.id == id ? item.copyWith(pinned: !item.pinned) : item)
        .toList();
    notifyListeners();
    _persistHistory();
  }

  void deleteHistoryItem(String id) {
    historyItems = historyItems.where((item) => item.id != id).toList();
    notifyListeners();
    _persistHistory();
    notify('Removed from history');
  }

  void updateField(VoidCallback mutator) {
    mutator();
    notifyListeners();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _scanFlashTimer?.cancel();
    super.dispose();
  }
}
