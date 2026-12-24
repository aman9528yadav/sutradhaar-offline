import 'dart:math' as math;
import '../models/calculator_models.dart';
import '../utils/calculator_utils.dart';

class ExpressionEvaluator {
  static double computeFactorial(double n) {
    if (n != n.roundToDouble() || n < 0) return double.nan;
    final intVal = n.round();
    if (intVal > 170) return double.infinity;
    double res = 1.0;
    for (int i = 2; i <= intVal; i++) {
      res *= i;
    }
    return res;
  }

  static String resolvePercentTokens(String rawExpr, String precision) {
    var expr = rawExpr;
    var prevExpr = '';
    var guard = 0;
    final pctPattern = RegExp(r'([+\-×÷*/−]\s*)?(\d+(?:\.\d+)?)%');

    while (expr != prevExpr && guard < 20) {
      prevExpr = expr;
      guard++;
      final match = pctPattern.firstMatch(expr);
      if (match == null) break;

      final fullMatch = match.group(0)!;
      final opPart = match.group(1);
      final numStr = match.group(2)!;
      final offset = match.start;
      final pctNum = double.tryParse(numStr);
      if (pctNum == null || !pctNum.isFinite) {
        break;
      }

      String replacement;
      if (opPart == null) {
        replacement = '($pctNum / 100)';
      } else {
        final cleanOp = opPart.trim();
        final beforeOp = expr.substring(0, offset).trim();
        if (cleanOp == '+' || cleanOp == '-' || cleanOp == '−') {
          final baseVal = evaluateStandardExpression(
            beforeOp,
            skipPercent: true,
            precision: precision,
          );
          final baseNum = double.tryParse(baseVal);
          if (baseVal != 'Error' && baseNum != null && baseNum.isFinite) {
            final delta = (baseNum.abs() * pctNum) / 100.0;
            replacement = '${cleanOp == '+' ? '+' : '-'} $delta';
          } else {
            final mappedOp = cleanOp == '−' ? '-' : cleanOp;
            replacement = '$mappedOp ($pctNum / 100)';
          }
        } else {
          final mappedOp = cleanOp == '−' ? '-' : cleanOp;
          replacement = '$mappedOp ($pctNum / 100)';
        }
      }

      expr = expr.replaceRange(match.start, match.end, replacement);
      if (expr == prevExpr && fullMatch.isNotEmpty) {
        break;
      }
    }

    return expr;
  }

  static String evaluateStandardExpression(
    String expr, {
    bool skipPercent = false,
    String precision = 'auto',
  }) {
    if (expr.trim().isEmpty) return '0';
    final prepared = skipPercent ? expr : resolvePercentTokens(expr, precision);

    var sanitized = prepared
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('^', '**');

    sanitized = sanitized.replaceAllMapped(
      RegExp(r'(\d|\))\s*\('),
      (m) => '${m.group(1)}*(',
    );
    sanitized = sanitized.replaceAllMapped(
      RegExp(r'\)\s*(\d)'),
      (m) => ')*${m.group(1)}',
    );

    sanitized = sanitized.replaceAll(RegExp(r'[+\-*/.]+$'), '');

    final openCount = '('.allMatches(sanitized).length;
    final closeCount = ')'.allMatches(sanitized).length;
    if (openCount > closeCount) {
      sanitized = '$sanitized${')' * (openCount - closeCount)}';
    }

    if (sanitized.trim().isEmpty) return '0';
    if (!RegExp(r'^[0-9+\-*/().eE\s]+$').hasMatch(sanitized)) {
      return 'Error';
    }

    try {
      final tokens = _tokenize(sanitized);
      if (tokens == null || tokens.isEmpty) return 'Error';
      final parser = _Parser(tokens);
      final value = parser.parseExpression();
      if (!parser.isAtEnd || !value.isFinite) return 'Error';
      return NumberFormatter.formatNumberRaw(value, precision);
    } catch (_) {
      return 'Error';
    }
  }

  static List<_Token>? _tokenize(String input) {
    final tokens = <_Token>[];
    var i = 0;
    while (i < input.length) {
      final ch = input[i];
      if (ch.trim().isEmpty) {
        i++;
        continue;
      }
      if (RegExp(r'[0-9.]').hasMatch(ch)) {
        final start = i;
        var hasDot = ch == '.';
        i++;
        while (i < input.length) {
          final c = input[i];
          if (c == '.') {
            if (hasDot) return null;
            hasDot = true;
            i++;
          } else if (RegExp(r'[0-9]').hasMatch(c)) {
            i++;
          } else if ((c == 'e' || c == 'E') &&
              i + 1 < input.length &&
              (RegExp(r'[0-9]').hasMatch(input[i + 1]) ||
                  ((input[i + 1] == '+' || input[i + 1] == '-') &&
                      i + 2 < input.length &&
                      RegExp(r'[0-9]').hasMatch(input[i + 2])))) {
            i++;
            if (input[i] == '+' || input[i] == '-') i++;
            while (i < input.length && RegExp(r'[0-9]').hasMatch(input[i])) {
              i++;
            }
          } else {
            break;
          }
        }
        final numText = input.substring(start, i);
        final parsed = double.tryParse(numText);
        if (parsed == null) return null;
        tokens.add(_Token(_TokenType.number, parsed, numText));
        continue;
      }
      if (ch == '+' || ch == '-') {
        tokens.add(_Token(_TokenType.plusMinus, 0, ch));
        i++;
        continue;
      }
      if (ch == '*' && i + 1 < input.length && input[i + 1] == '*') {
        tokens.add(_Token(_TokenType.pow, 0, '**'));
        i += 2;
        continue;
      }
      if (ch == '*') {
        tokens.add(_Token(_TokenType.mul, 0, '*'));
        i++;
        continue;
      }
      if (ch == '/') {
        tokens.add(_Token(_TokenType.div, 0, '/'));
        i++;
        continue;
      }
      if (ch == '(') {
        tokens.add(_Token(_TokenType.lparen, 0, '('));
        i++;
        continue;
      }
      if (ch == ')') {
        tokens.add(_Token(_TokenType.rparen, 0, ')'));
        i++;
        continue;
      }
      return null;
    }
    return tokens;
  }
}

enum _TokenType { number, plusMinus, mul, div, pow, lparen, rparen }

class _Token {
  final _TokenType type;
  final double value;
  final String lexeme;

  const _Token(this.type, this.value, this.lexeme);
}

class _Parser {
  final List<_Token> tokens;
  int pos = 0;

  _Parser(this.tokens);

  bool get isAtEnd => pos >= tokens.length;

  _Token? get _current => pos < tokens.length ? tokens[pos] : null;

  _Token _consume() => tokens[pos++];

  double parseExpression() => _parseAddSub();

  double _parseAddSub() {
    var left = _parseMulDiv();
    while (!isAtEnd) {
      final tok = _current!;
      if (tok.type == _TokenType.plusMinus && (tok.lexeme == '+' || tok.lexeme == '-')) {
        _consume();
        final right = _parseMulDiv();
        left = tok.lexeme == '+' ? left + right : left - right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parseMulDiv() {
    var left = _parsePower();
    while (!isAtEnd) {
      final tok = _current!;
      if (tok.type == _TokenType.mul || tok.type == _TokenType.div) {
        _consume();
        final right = _parsePower();
        if (tok.type == _TokenType.mul) {
          left = left * right;
        } else {
          if (right == 0.0) return double.nan;
          left = left / right;
        }
      } else {
        break;
      }
    }
    return left;
  }

  double _parsePower() {
    final base = _parseUnary();
    if (!isAtEnd && _current!.type == _TokenType.pow) {
      _consume();
      final exp = _parsePower();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    if (!isAtEnd && _current!.type == _TokenType.plusMinus) {
      final op = _consume().lexeme;
      final val = _parseUnary();
      return op == '-' ? -val : val;
    }
    return _parsePrimary();
  }

  double _parsePrimary() {
    if (isAtEnd) throw const FormatException('Unexpected end of expression');
    final tok = _consume();
    if (tok.type == _TokenType.number) {
      return tok.value;
    }
    if (tok.type == _TokenType.lparen) {
      final val = _parseAddSub();
      if (!isAtEnd && _current!.type == _TokenType.rparen) {
        _consume();
      }
      return val;
    }
    throw FormatException('Unexpected token ${tok.lexeme}');
  }
}

class BalanceCalculator {
  static List<BudgetTransaction> recomputeRunningBalances(List<BudgetTransaction> txList) {
    if (txList.isEmpty) return const [];
    final chronological = txList.reversed.toList();
    double running = 0.0;
    final updatedChronological = chronological.map((tx) {
      final delta = tx.type == TransactionType.income ? tx.amount : -tx.amount;
      running = ((running + delta) * 100.0).round() / 100.0;
      return tx.copyWith(balanceAfter: running);
    }).toList();
    return updatedChronological.reversed.toList();
  }

  static double availableBalance(List<BudgetTransaction> txList) {
    if (txList.isEmpty) return 0.0;
    final latest = txList.first.balanceAfter;
    return latest.isFinite ? latest : 0.0;
  }

  static double projectedBalanceAfter({
    required double currentBalance,
    required double amountInput,
    required TransactionType txType,
  }) {
    final validAmount = (amountInput.isFinite && amountInput > 0) ? amountInput : 0.0;
    final delta = txType == TransactionType.income ? validAmount : -validAmount;
    return ((currentBalance + delta) * 100.0).round() / 100.0;
  }
}
