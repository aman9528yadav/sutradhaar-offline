import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'qr_engine.dart';

enum AppTab { generate, scan, history }

enum QrMode { upi, wifi, url, vcard, event, geo, chat, text }

enum ScanMode { camera, image, paste }

enum ModuleShape { square, rounded, dots }

enum CenterBadge { none, brand, upi, wifi, event, geo, chat, custom }

class ColorSwatchPreset {
  final String name;
  final Color fg;
  final Color bg;

  const ColorSwatchPreset({
    required this.name,
    required this.fg,
    required this.bg,
  });
}

const List<int> kUpiAmountChips = <int>[50, 100, 250, 500, 1000];

const List<ColorSwatchPreset> kColorSwatches = <ColorSwatchPreset>[
  ColorSwatchPreset(
    name: 'Midnight',
    fg: Color(0xFF0F172A),
    bg: Color(0xFFFFFFFF),
  ),
  ColorSwatchPreset(
    name: 'Indigo',
    fg: Color(0xFF312E81),
    bg: Color(0xFFEEF2FF),
  ),
  ColorSwatchPreset(
    name: 'Emerald',
    fg: Color(0xFF064E3B),
    bg: Color(0xFFECFDF5),
  ),
  ColorSwatchPreset(
    name: 'Crimson',
    fg: Color(0xFF7F1D1D),
    bg: Color(0xFFFFF1F2),
  ),
];

class DecodedQrResult {
  final String category;
  final String categoryLabel;
  final String raw;
  final Map<String, String> fields;

  const DecodedQrResult({
    required this.category,
    required this.categoryLabel,
    required this.raw,
    required this.fields,
  });
}

class QrHistoryItem {
  final String id;
  final String type;
  final String title;
  final String payload;
  final int fgColorValue;
  final int bgColorValue;
  final String ecLevel;
  final ModuleShape shape;
  final CenterBadge badge;
  final String customBadgeText;
  final bool pinned;
  final String source;
  final String createdAt;

  const QrHistoryItem({
    required this.id,
    required this.type,
    required this.title,
    required this.payload,
    required this.fgColorValue,
    required this.bgColorValue,
    required this.ecLevel,
    required this.shape,
    required this.badge,
    required this.customBadgeText,
    required this.pinned,
    required this.source,
    required this.createdAt,
  });

  Color get fgColor => Color(fgColorValue);
  Color get bgColor => Color(bgColorValue);

  QrHistoryItem copyWith({
    bool? pinned,
    String? title,
    String? payload,
  }) {
    return QrHistoryItem(
      id: id,
      type: type,
      title: title ?? this.title,
      payload: payload ?? this.payload,
      fgColorValue: fgColorValue,
      bgColorValue: bgColorValue,
      ecLevel: ecLevel,
      shape: shape,
      badge: badge,
      customBadgeText: customBadgeText,
      pinned: pinned ?? this.pinned,
      source: source,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type,
        'title': title,
        'payload': payload,
        'fgColorValue': fgColorValue,
        'bgColorValue': bgColorValue,
        'ecLevel': ecLevel,
        'shape': shape.name,
        'badge': badge.name,
        'customBadgeText': customBadgeText,
        'pinned': pinned,
        'source': source,
        'createdAt': createdAt,
      };

  factory QrHistoryItem.fromJson(Map<String, dynamic> json) {
    return QrHistoryItem(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'text').toString(),
      title: (json['title'] ?? 'QR Code').toString(),
      payload: (json['payload'] ?? '').toString(),
      fgColorValue: (json['fgColorValue'] as int?) ?? 0xFF0F172A,
      bgColorValue: (json['bgColorValue'] as int?) ?? 0xFFFFFFFF,
      ecLevel: (json['ecLevel'] ?? 'M').toString(),
      shape: ModuleShape.values.firstWhere(
        (e) => e.name == json['shape'],
        orElse: () => ModuleShape.square,
      ),
      badge: CenterBadge.values.firstWhere(
        (e) => e.name == json['badge'],
        orElse: () => CenterBadge.none,
      ),
      customBadgeText: (json['customBadgeText'] ?? 'QR').toString(),
      pinned: json['pinned'] == true,
      source: (json['source'] ?? 'generated').toString(),
      createdAt: (json['createdAt'] ?? 'Saved').toString(),
    );
  }
}

class QrPayloadCodec {
  const QrPayloadCodec._();

  static String escapeWifiField(String val) {
    return val.replaceAllMapped(
      RegExp(r'([\;,:])'),
      (Match m) => '\${m.group(1)}',
    );
  }

  static String escapeIcsField(String val) {
    return val
        .replaceAll(r'\', r'\\')
        .replaceAll(RegExp(r'\r?\n'), r'\n')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,');
  }

  static String formatDateTimeToIcs(DateTime? dt) {
    if (dt == null) return '';
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${pad(dt.month)}${pad(dt.day)}'
        'T${pad(dt.hour)}${pad(dt.minute)}${pad(dt.second)}';
  }

  static String formatDateTimeDisplay(DateTime? dt) {
    if (dt == null) return '';
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${pad(dt.month)}-${pad(dt.day)} ${pad(dt.hour)}:${pad(dt.minute)}';
  }

  static String cleanPhoneDigits(String phone) {
    return phone.replaceAll(RegExp(r'[^\d]'), '');
  }

  static String colorToHex(Color color) {
    final int r = (color.r * 255.0).round() & 0xFF;
    final int g = (color.g * 255.0).round() & 0xFF;
    final int b = (color.b * 255.0).round() & 0xFF;
    return '#${r.toRadixString(16).padLeft(2, '0')}'
        '${g.toRadixString(16).padLeft(2, '0')}'
        '${b.toRadixString(16).padLeft(2, '0')}';
  }

  static double _relativeLuminance(Color c) {
    double toLinear(double channel) {
      return channel <= 0.03928
          ? channel / 12.92
          : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * toLinear(c.r) +
        0.7152 * toLinear(c.g) +
        0.0722 * toLinear(c.b);
  }

  static double getContrastRatio(Color fg, Color bg) {
    final double l1 = _relativeLuminance(fg);
    final double l2 = _relativeLuminance(bg);
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static String buildUpiPayload({
    required String vpa,
    required String name,
    required String amount,
    required String note,
    required String trId,
    String currency = 'INR',
  }) {
    final Map<String, String> params = <String, String>{};
    if (vpa.trim().isNotEmpty) params['pa'] = vpa.trim();
    if (name.trim().isNotEmpty) params['pn'] = name.trim();
    final double? parsedAmt = double.tryParse(amount.trim());
    if (parsedAmt != null && parsedAmt > 0) {
      params['am'] =
          parsedAmt.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
    }
    if (note.trim().isNotEmpty) params['tn'] = note.trim();
    if (trId.trim().isNotEmpty) params['tr'] = trId.trim();
    params['cu'] = currency.isEmpty ? 'INR' : currency;

    final String query = params.entries
        .map((e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    return 'upi://pay?$query';
  }

  static String buildWifiPayload({
    required String ssid,
    required String password,
    required String security,
    required bool hidden,
  }) {
    final String sec = security.isEmpty ? 'WPA' : security;
    final String encSsid = escapeWifiField(ssid.trim());
    final String encPass = sec == 'nopass' ? '' : escapeWifiField(password);
    final String hiddenFlag = hidden ? 'true' : 'false';
    return 'WIFI:T:$sec;S:$encSsid;P:$encPass;H:$hiddenFlag;;';
  }

  static String buildUrlPayload(String rawUrl) {
    final String trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  static String buildVCardPayload({
    required String fullName,
    required String phone,
    required String email,
    required String orgTitle,
  }) {
    final String cleanName = fullName.trim();
    final List<String> lines = <String>[
      'BEGIN:VCARD',
      'VERSION:3.0',
      'FN:$cleanName',
      'N:$cleanName;;;;',
    ];
    if (orgTitle.trim().isNotEmpty) lines.add('ORG:${orgTitle.trim()}');
    if (phone.trim().isNotEmpty) lines.add('TEL;TYPE=CELL:${phone.trim()}');
    if (email.trim().isNotEmpty) {
      lines.add('EMAIL;TYPE=INTERNET:${email.trim()}');
    }
    lines.add('END:VCARD');
    return lines.join('\n');
  }

  static String buildEventPayload({
    required String title,
    required DateTime? startAt,
    required DateTime? endAt,
    required String location,
    required String description,
  }) {
    final String dtStart = formatDateTimeToIcs(startAt);
    final String dtEnd = formatDateTimeToIcs(endAt ?? startAt);
    final List<String> lines = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//QR Suite Mobile//EN',
      'BEGIN:VEVENT',
    ];
    if (dtStart.isNotEmpty) lines.add('DTSTART:$dtStart');
    if (dtEnd.isNotEmpty) lines.add('DTEND:$dtEnd');
    lines.add('SUMMARY:${escapeIcsField(title.trim())}');
    if (location.trim().isNotEmpty) {
      lines.add('LOCATION:${escapeIcsField(location.trim())}');
    }
    if (description.trim().isNotEmpty) {
      lines.add('DESCRIPTION:${escapeIcsField(description.trim())}');
    }
    lines.addAll(<String>['END:VEVENT', 'END:VCALENDAR']);
    return lines.join('\n');
  }

  static String buildGeoPayload({
    required String lat,
    required String lng,
    required String label,
  }) {
    final String cleanLat = lat.trim();
    final String cleanLng = lng.trim();
    if (cleanLat.isEmpty && cleanLng.isEmpty) return '';
    final String q = label.trim();
    final String latPart = cleanLat.isEmpty ? '0' : cleanLat;
    final String lngPart = cleanLng.isEmpty ? '0' : cleanLng;
    if (q.isNotEmpty) {
      return 'geo:$latPart,$lngPart?q=${Uri.encodeComponent(q)}';
    }
    return 'geo:$latPart,$lngPart';
  }

  static String buildChatPayload({
    required String channel,
    required String phone,
    required String message,
  }) {
    final String digits = cleanPhoneDigits(phone);
    final String text = message.trim();
    if (digits.isEmpty && text.isEmpty) return '';
    if (channel == 'sms') {
      final String encoded =
          text.isNotEmpty ? '?body=${Uri.encodeComponent(text)}' : '';
      return 'sms:$digits$encoded';
    }
    final String query =
        text.isNotEmpty ? '?text=${Uri.encodeComponent(text)}' : '';
    return 'https://wa.me/$digits$query';
  }

  static DecodedQrResult decodePayload(String rawText) {
    final String text = rawText.trim();

    if (RegExp(r'^upi://pay', caseSensitive: false).hasMatch(text)) {
      final Uri? uri = Uri.tryParse(text);
      if (uri != null) {
        final Map<String, String> qp = uri.queryParameters;
        return DecodedQrResult(
          category: 'upi',
          categoryLabel: 'UPI Payment',
          raw: text,
          fields: <String, String>{
            'vpa': qp['pa'] ?? '',
            'payeeName': qp['pn'] ?? '',
            'amount': qp['am'] ?? '',
            'note': qp['tn'] ?? '',
            'trId': qp['tr'] ?? '',
            'currency': qp['cu'] ?? 'INR',
          },
        );
      }
    }

    if (RegExp(r'^WIFI:', caseSensitive: false).hasMatch(text)) {
      String getWifiTag(String tag) {
        final RegExpMatch? match = RegExp(
          '$tag:((?:\\.|[^;])*);',
          caseSensitive: false,
        ).firstMatch(text);
        if (match == null) return '';
        return (match.group(1) ?? '').replaceAllMapped(
          RegExp(r'\([\;,:])'),
          (Match m) => m.group(1) ?? '',
        );
      }

      final String hiddenRaw = getWifiTag('H').toLowerCase();
      return DecodedQrResult(
        category: 'wifi',
        categoryLabel: 'Wi-Fi Network',
        raw: text,
        fields: <String, String>{
          'security': getWifiTag('T').isEmpty ? 'WPA' : getWifiTag('T'),
          'ssid': getWifiTag('S'),
          'password': getWifiTag('P'),
          'hidden': (hiddenRaw == 'true' || hiddenRaw == '1') ? 'true' : 'false',
        },
      );
    }

    if (RegExp(r'BEGIN:VCARD', caseSensitive: false).hasMatch(text)) {
      String matchLine(String pattern) {
        final RegExpMatch? m =
            RegExp(pattern, caseSensitive: false, multiLine: true)
                .firstMatch(text);
        return (m?.group(1) ?? '').trim();
      }

      return DecodedQrResult(
        category: 'vcard',
        categoryLabel: 'Contact vCard',
        raw: text,
        fields: <String, String>{
          'fullName': matchLine(r'^FN:(.*)$'),
          'org': matchLine(r'^ORG:(.*)$'),
          'phone': matchLine(r'^TEL[^:]*:(.*)$'),
          'email': matchLine(r'^EMAIL[^:]*:(.*)$'),
        },
      );
    }

    if (RegExp(
      r'^https?://(wa\.me|api\.whatsapp\.com)',
      caseSensitive: false,
    ).hasMatch(text)) {
      final Uri? uri = Uri.tryParse(text);
      if (uri != null) {
        final String phone = uri.path.replaceFirst(RegExp(r'^/+'), '');
        final String message = uri.queryParameters['text'] ?? '';
        return DecodedQrResult(
          category: 'chat',
          categoryLabel: 'WhatsApp Chat',
          raw: text,
          fields: <String, String>{
            'channel': 'whatsapp',
            'phone': phone,
            'message': message,
            'url': text,
          },
        );
      }
    }

    if (RegExp(r'^sms:', caseSensitive: false).hasMatch(text)) {
      final String afterScheme =
          text.replaceFirst(RegExp(r'^sms:', caseSensitive: false), '');
      final List<String> parts = afterScheme.split('?');
      final String phonePart = parts.isNotEmpty ? parts[0].trim() : '';
      final Map<String, String> qp =
          parts.length > 1 ? Uri.splitQueryString(parts[1]) : <String, String>{};
      return DecodedQrResult(
        category: 'chat',
        categoryLabel: 'SMS Message',
        raw: text,
        fields: <String, String>{
          'channel': 'sms',
          'phone': phonePart,
          'message': qp['body'] ?? '',
        },
      );
    }

    if (RegExp(r'BEGIN:VEVENT', caseSensitive: false).hasMatch(text)) {
      String unescapeIcs(String s) => s
          .replaceAll(RegExp(r'\\n', caseSensitive: false), '\n')
          .replaceAllMapped(RegExp(r'\([\;,])'), (m) => m.group(1) ?? '')
          .trim();

      String matchLine(String pattern) {
        final RegExpMatch? m =
            RegExp(pattern, caseSensitive: false, multiLine: true)
                .firstMatch(text);
        return (m?.group(1) ?? '').trim();
      }

      return DecodedQrResult(
        category: 'event',
        categoryLabel: 'Calendar Event',
        raw: text,
        fields: <String, String>{
          'title': unescapeIcs(matchLine(r'^SUMMARY:(.*)$')),
          'startRaw': matchLine(r'^DTSTART[^:]*:(.*)$'),
          'endRaw': matchLine(r'^DTEND[^:]*:(.*)$'),
          'location': unescapeIcs(matchLine(r'^LOCATION:(.*)$')),
          'description': unescapeIcs(matchLine(r'^DESCRIPTION:(.*)$')),
        },
      );
    }

    if (RegExp(r'^geo:', caseSensitive: false).hasMatch(text)) {
      final String withoutScheme =
          text.replaceFirst(RegExp(r'^geo:', caseSensitive: false), '');
      final List<String> parts = withoutScheme.split('?');
      final List<String> coords = (parts.isNotEmpty ? parts[0] : '').split(',');
      final Map<String, String> qp =
          parts.length > 1 ? Uri.splitQueryString(parts[1]) : <String, String>{};
      return DecodedQrResult(
        category: 'geo',
        categoryLabel: 'Geo Location',
        raw: text,
        fields: <String, String>{
          'lat': coords.isNotEmpty ? coords[0].trim() : '',
          'lng': coords.length > 1 ? coords[1].trim() : '',
          'label': qp['q'] ?? '',
        },
      );
    }

    if (RegExp(r'^https?://\S+', caseSensitive: false).hasMatch(text)) {
      return DecodedQrResult(
        category: 'url',
        categoryLabel: 'Website Link',
        raw: text,
        fields: <String, String>{'url': text},
      );
    }

    return DecodedQrResult(
      category: 'text',
      categoryLabel: 'Text / Note',
      raw: text,
      fields: <String, String>{'content': text},
    );
  }

  static String buildSvgString({
    required String payload,
    required Color fgColor,
    required Color bgColor,
    required String ecLevel,
    ModuleShape shape = ModuleShape.square,
    CenterBadge badge = CenterBadge.none,
    String customBadgeText = 'QR',
  }) {
    final String effectiveEc =
        badge != CenterBadge.none && (ecLevel == 'L' || ecLevel == 'M')
            ? 'Q'
            : ecLevel;
    final QrMatrixResult res =
        QrMatrixEngine.generate(payload, ecLevel: effectiveEc);
    final List<List<bool>>? matrix = res.matrix;
    if (matrix == null) return '';

    final int size = res.size;
    const int quiet = 4;
    final int total = size + quiet * 2;
    final int centerMin = (size * 0.38).floor();
    final int centerMax = (size * 0.62).ceil();
    final String fgHex = colorToHex(fgColor);
    final String bgHex = colorToHex(bgColor);

    final StringBuffer modulesBuffer = StringBuffer();
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (badge != CenterBadge.none &&
            r >= centerMin &&
            r < centerMax &&
            c >= centerMin &&
            c < centerMax) {
          continue;
        }
        if (matrix[r][c]) {
          final int x = c + quiet;
          final int y = r + quiet;
          if (shape == ModuleShape.dots) {
            modulesBuffer.writeln(
              '<circle cx="${(x + 0.5).toStringAsFixed(2)}" '
              'cy="${(y + 0.5).toStringAsFixed(2)}" r="0.44" fill="$fgHex"/>',
            );
          } else if (shape == ModuleShape.rounded) {
            modulesBuffer.writeln(
              '<rect x="${x.toStringAsFixed(2)}" y="${y.toStringAsFixed(2)}" '
              'width="1.02" height="1.02" rx="0.32" fill="$fgHex"/>',
            );
          } else {
            modulesBuffer.writeln(
              '<rect x="$x" y="$y" width="1.03" height="1.03" fill="$fgHex"/>',
            );
          }
        }
      }
    }

    String badgeMarkup = '';
    if (badge != CenterBadge.none) {
      final double bSize = total * 0.22;
      final double bPos = (total - bSize) / 2;
      String glyph = 'QR';
      if (badge == CenterBadge.upi) {
        glyph = '₹';
      } else if (badge == CenterBadge.wifi) {
        glyph = 'WiFi';
      } else if (badge == CenterBadge.event) {
        glyph = 'CAL';
      } else if (badge == CenterBadge.geo) {
        glyph = 'PIN';
      } else if (badge == CenterBadge.chat) {
        glyph = 'MSG';
      } else if (badge == CenterBadge.custom) {
        final String clean = customBadgeText.trim().toUpperCase();
        glyph = clean.isEmpty
            ? 'QR'
            : (clean.length > 3 ? clean.substring(0, 3) : clean);
      }
      badgeMarkup = '''
  <rect x="${bPos.toStringAsFixed(2)}" y="${bPos.toStringAsFixed(2)}" width="${bSize.toStringAsFixed(2)}" height="${bSize.toStringAsFixed(2)}" rx="2.2" fill="#eef2ff" stroke="#c7d2fe" stroke-width="0.4"/>
  <text x="${(total / 2).toStringAsFixed(2)}" y="${(total / 2 + bSize * 0.13).toStringAsFixed(2)}" text-anchor="middle" font-family="sans-serif" font-weight="700" font-size="${(bSize * 0.36).toStringAsFixed(2)}" fill="#3730a3">$glyph</text>''';
    }

    return '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $total $total" width="512" height="512">
  <rect width="$total" height="$total" fill="$bgHex"/>
  ${modulesBuffer.toString()}
$badgeMarkup
</svg>''';
  }
}
