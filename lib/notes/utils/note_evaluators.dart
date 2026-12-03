class LineEvaluationResult {
  final String text;
  final int evaluatedCount;

  const LineEvaluationResult({
    required this.text,
    required this.evaluatedCount,
  });
}

class CurrencyPulseResult {
  final int count;
  final double total;

  const CurrencyPulseResult({
    required this.count,
    required this.total,
  });
}

class DocumentStats {
  final int words;
  final int chars;
  final int readMin;

  const DocumentStats({
    required this.words,
    required this.chars,
    required this.readMin,
  });
}

class NoteEvaluators {
  const NoteEvaluators._();

  static final RegExp _unitRegex = RegExp(
    r'^(-?\d+(?:\.\d+)?)\s*(km|miles|mi|kg|lbs|lb|c|f|cm|in|m|ft)\s+(?:in|to)\s+(km|miles|mi|kg|lbs|lb|c|f|cm|in|m|ft)$',
    caseSensitive: false,
  );

  static final RegExp _currencyRegex = RegExp(
    r'(?:₹|Rs\.?|INR)\s*(\d+(?:,\d+)*(?:\.\d+)?)',
    caseSensitive: false,
  );

  static final RegExp _backlinkRegex = RegExp(r'\[\[([^\]]+)\]\]');

  static LineEvaluationResult evaluateLinesWithEquals(String text) {
    int evaluatedCount = 0;
    final lines = text.split('\n');
    final updatedLines = lines.map((line) {
      final trimmed = line.trim();
      if (!trimmed.endsWith('=')) return line;

      final expr = trimmed.substring(0, trimmed.length - 1).trim();
      if (expr.isEmpty) return line;

      final unitMatch = _unitRegex.firstMatch(expr);
      if (unitMatch != null) {
        final val = double.tryParse(unitMatch.group(1) ?? '');
        if (val != null) {
          String norm(String u) {
            final l = u.toLowerCase();
            if (l == 'mi') return 'miles';
            if (l == 'lb') return 'lbs';
            return l;
          }

          final f = norm(unitMatch.group(2) ?? '');
          final t = norm(unitMatch.group(3) ?? '');
          String? res;

          if (f == 'km' && t == 'miles') {
            res = '${(val * 0.621371).toStringAsFixed(2)} miles';
          } else if (f == 'miles' && t == 'km') {
            res = '${(val * 1.60934).toStringAsFixed(2)} km';
          } else if (f == 'kg' && t == 'lbs') {
            res = '${(val * 2.20462).toStringAsFixed(2)} lbs';
          } else if (f == 'lbs' && t == 'kg') {
            res = '${(val * 0.453592).toStringAsFixed(2)} kg';
          } else if (f == 'c' && t == 'f') {
            res = '${((val * 9) / 5 + 32).toStringAsFixed(1)} °F';
          } else if (f == 'f' && t == 'c') {
            res = '${(((val - 32) * 5) / 9).toStringAsFixed(1)} °C';
          } else if (f == 'cm' && t == 'in') {
            res = '${(val * 0.393701).toStringAsFixed(2)} in';
          } else if (f == 'in' && t == 'cm') {
            res = '${(val * 2.54).toStringAsFixed(2)} cm';
          } else if (f == 'm' && t == 'ft') {
            res = '${(val * 3.28084).toStringAsFixed(2)} ft';
          } else if (f == 'ft' && t == 'm') {
            res = '${(val * 0.3048).toStringAsFixed(2)} m';
          }

          if (res != null) {
            evaluatedCount += 1;
            return '${line.replaceAll(RegExp(r'\s*$'), '')} $res';
          }
        }
      }

      final sanitized = expr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('₹', '');
      if (RegExp(r'^[0-9+\-*/().%\s]+$').hasMatch(sanitized) &&
          RegExp(r'[0-9]').hasMatch(sanitized)) {
        final withPct = sanitized.replaceAllMapped(
          RegExp(r'(\d+(?:\.\d+)?)%'),
          (m) => '(${m.group(1)}/100)',
        );
        final evaluated = _SafeMathParser.evaluate(withPct);
        if (evaluated != null && evaluated.isFinite) {
          final formatted = evaluated == evaluated.roundToDouble()
              ? evaluated.toInt().toString()
              : double.parse(evaluated.toStringAsFixed(4)).toString();
          evaluatedCount += 1;
          return '${line.replaceAll(RegExp(r'\s*$'), '')} $formatted';
        }
      }
      return line;
    }).toList();

    return LineEvaluationResult(
      text: updatedLines.join('\n'),
      evaluatedCount: evaluatedCount,
    );
  }

  static CurrencyPulseResult extractCurrencyAmounts(String title, String body) {
    final combined = '$title\n$body';
    final amounts = <double>[];
    for (final match in _currencyRegex.allMatches(combined)) {
      final raw = (match.group(1) ?? '').replaceAll(',', '');
      final parsed = double.tryParse(raw);
      if (parsed != null && parsed > 0) {
        amounts.add(parsed);
      }
    }
    final total = amounts.fold<double>(0.0, (sum, item) => sum + item);
    return CurrencyPulseResult(count: amounts.length, total: total);
  }

  static List<String> extractBacklinks(String body) {
    final seen = <String>{};
    final ordered = <String>[];
    for (final match in _backlinkRegex.allMatches(body)) {
      final title = (match.group(1) ?? '').trim();
      if (title.isNotEmpty && seen.add(title)) {
        ordered.add(title);
      }
    }
    return ordered;
  }

  static DocumentStats computeStats({
    required String title,
    required String body,
    required List<String> checklistTexts,
  }) {
    final fullText = '$title $body ${checklistTexts.join(' ')}'.trim();
    final words = fullText.isEmpty
        ? 0
        : fullText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final chars = fullText.length;
    final readMin = (words / 200).ceil().clamp(1, 9999);
    return DocumentStats(words: words, chars: chars, readMin: readMin);
  }

  static String formatIndianNumber(double value) {
    if (value == value.roundToDouble()) {
      final s = value.toInt().toString();
      if (s.length <= 3) return s;
      final last3 = s.substring(s.length - 3);
      var rest = s.substring(0, s.length - 3);
      final groups = <String>[];
      while (rest.length > 2) {
        groups.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) groups.insert(0, rest);
      return '${groups.join(',')},$last3';
    }
    return value.toStringAsFixed(2);
  }
}

class _SafeMathParser {
  final String _input;
  int _pos = 0;

  _SafeMathParser(this._input);

  static double? evaluate(String expression) {
    try {
      final parser = _SafeMathParser(expression.replaceAll(RegExp(r'\s+'), ''));
      final value = parser._parseExpression();
      if (parser._pos != parser._input.length) return null;
      return value;
    } catch (_) {
      return null;
    }
  }

  double _parseExpression() {
    var left = _parseTerm();
    while (_pos < _input.length) {
      final op = _input[_pos];
      if (op == '+' || op == '-') {
        _pos++;
        final right = _parseTerm();
        left = op == '+' ? left + right : left - right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parseTerm() {
    var left = _parseUnary();
    while (_pos < _input.length) {
      final op = _input[_pos];
      if (op == '*' || op == '/') {
        _pos++;
        final right = _parseUnary();
        if (op == '/') {
          if (right == 0) throw const FormatException('Division by zero');
          left = left / right;
        } else {
          left = left * right;
        }
      } else {
        break;
      }
    }
    return left;
  }

  double _parseUnary() {
    if (_pos < _input.length && _input[_pos] == '+') {
      _pos++;
      return _parseUnary();
    }
    if (_pos < _input.length && _input[_pos] == '-') {
      _pos++;
      return -_parseUnary();
    }
    return _parsePrimary();
  }

  double _parsePrimary() {
    if (_pos < _input.length && _input[_pos] == '(') {
      _pos++;
      final val = _parseExpression();
      if (_pos >= _input.length || _input[_pos] != ')') {
        throw const FormatException('Mismatched parenthesis');
      }
      _pos++;
      return val;
    }
    final start = _pos;
    while (_pos < _input.length &&
        (RegExp(r'[0-9.]').hasMatch(_input[_pos]))) {
      _pos++;
    }
    if (start == _pos) {
      throw const FormatException('Expected number');
    }
    final numStr = _input.substring(start, _pos);
    final parsed = double.tryParse(numStr);
    if (parsed == null) throw const FormatException('Invalid number');
    return parsed;
  }
}
