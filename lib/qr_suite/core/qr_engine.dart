import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

class QrVersionSpec {
  final int total;
  final int ecPerBlock;
  final int b1;
  final int d1;
  final int b2;
  final int d2;
  final int maxBytes;

  const QrVersionSpec({
    required this.total,
    required this.ecPerBlock,
    required this.b1,
    required this.d1,
    required this.b2,
    required this.d2,
    required this.maxBytes,
  });
}

class QrMatrixResult {
  final List<List<bool>>? matrix;
  final int size;
  final int version;
  final int mask;
  final String? error;

  const QrMatrixResult({
    required this.matrix,
    required this.size,
    required this.version,
    required this.mask,
    required this.error,
  });
}

class QrMatrixEngine {
  static final Uint8List _gfExp = Uint8List(512);
  static final Uint8List _gfLog = Uint8List(256);
  static bool _tablesInitialized = false;

  static void _ensureTables() {
    if (_tablesInitialized) return;
    int x = 1;
    for (int i = 0; i < 255; i++) {
      _gfExp[i] = x;
      _gfLog[x] = i;
      x <<= 1;
      if ((x & 0x100) != 0) {
        x ^= 0x11d;
      }
    }
    for (int i = 255; i < 512; i++) {
      _gfExp[i] = _gfExp[i - 255];
    }
    _tablesInitialized = true;
  }

  static int _gfMul(int a, int b) {
    if (a == 0 || b == 0) return 0;
    return _gfExp[_gfLog[a] + _gfLog[b]];
  }

  static List<int> _rsGeneratorPoly(int ecLen) {
    List<int> poly = <int>[1];
    for (int i = 0; i < ecLen; i++) {
      final List<int> next = List<int>.filled(poly.length + 1, 0);
      final int factor = _gfExp[i];
      for (int j = 0; j < poly.length; j++) {
        next[j] ^= poly[j];
        next[j + 1] ^= _gfMul(poly[j], factor);
      }
      poly = next;
    }
    return poly;
  }

  static Uint8List _rsEncodeBlock(List<int> dataBytes, int ecLen) {
    final List<int> gen = _rsGeneratorPoly(ecLen);
    final Uint8List msg = Uint8List(dataBytes.length + ecLen);
    for (int i = 0; i < dataBytes.length; i++) {
      msg[i] = dataBytes[i];
    }
    for (int i = 0; i < dataBytes.length; i++) {
      final int coef = msg[i];
      if (coef != 0) {
        for (int j = 1; j < gen.length; j++) {
          msg[i + j] ^= _gfMul(coef, gen[j]);
        }
      }
    }
    return Uint8List.sublistView(msg, dataBytes.length);
  }

  static const Map<int, List<QrVersionSpec>> _qrSpecs = <int, List<QrVersionSpec>>{
    1: <QrVersionSpec>[
      QrVersionSpec(total: 26, ecPerBlock: 7, b1: 1, d1: 19, b2: 0, d2: 0, maxBytes: 17),
      QrVersionSpec(total: 26, ecPerBlock: 10, b1: 1, d1: 16, b2: 0, d2: 0, maxBytes: 14),
      QrVersionSpec(total: 26, ecPerBlock: 13, b1: 1, d1: 13, b2: 0, d2: 0, maxBytes: 11),
      QrVersionSpec(total: 26, ecPerBlock: 17, b1: 1, d1: 9, b2: 0, d2: 0, maxBytes: 7),
    ],
    2: <QrVersionSpec>[
      QrVersionSpec(total: 44, ecPerBlock: 10, b1: 1, d1: 34, b2: 0, d2: 0, maxBytes: 32),
      QrVersionSpec(total: 44, ecPerBlock: 16, b1: 1, d1: 28, b2: 0, d2: 0, maxBytes: 26),
      QrVersionSpec(total: 44, ecPerBlock: 22, b1: 1, d1: 22, b2: 0, d2: 0, maxBytes: 20),
      QrVersionSpec(total: 44, ecPerBlock: 28, b1: 1, d1: 16, b2: 0, d2: 0, maxBytes: 14),
    ],
    3: <QrVersionSpec>[
      QrVersionSpec(total: 70, ecPerBlock: 15, b1: 1, d1: 55, b2: 0, d2: 0, maxBytes: 53),
      QrVersionSpec(total: 70, ecPerBlock: 26, b1: 1, d1: 44, b2: 0, d2: 0, maxBytes: 42),
      QrVersionSpec(total: 70, ecPerBlock: 18, b1: 2, d1: 17, b2: 0, d2: 0, maxBytes: 32),
      QrVersionSpec(total: 70, ecPerBlock: 22, b1: 2, d1: 13, b2: 0, d2: 0, maxBytes: 24),
    ],
    4: <QrVersionSpec>[
      QrVersionSpec(total: 100, ecPerBlock: 20, b1: 1, d1: 80, b2: 0, d2: 0, maxBytes: 78),
      QrVersionSpec(total: 100, ecPerBlock: 18, b1: 2, d1: 32, b2: 0, d2: 0, maxBytes: 62),
      QrVersionSpec(total: 100, ecPerBlock: 26, b1: 2, d1: 24, b2: 0, d2: 0, maxBytes: 46),
      QrVersionSpec(total: 100, ecPerBlock: 16, b1: 4, d1: 9, b2: 0, d2: 0, maxBytes: 34),
    ],
    5: <QrVersionSpec>[
      QrVersionSpec(total: 134, ecPerBlock: 26, b1: 1, d1: 108, b2: 0, d2: 0, maxBytes: 106),
      QrVersionSpec(total: 134, ecPerBlock: 16, b1: 2, d1: 43, b2: 1, d2: 44, maxBytes: 84),
      QrVersionSpec(total: 134, ecPerBlock: 18, b1: 2, d1: 15, b2: 2, d2: 16, maxBytes: 60),
      QrVersionSpec(total: 134, ecPerBlock: 22, b1: 2, d1: 11, b2: 2, d2: 12, maxBytes: 44),
    ],
    6: <QrVersionSpec>[
      QrVersionSpec(total: 172, ecPerBlock: 18, b1: 2, d1: 68, b2: 0, d2: 0, maxBytes: 134),
      QrVersionSpec(total: 172, ecPerBlock: 24, b1: 4, d1: 27, b2: 0, d2: 0, maxBytes: 106),
      QrVersionSpec(total: 172, ecPerBlock: 16, b1: 4, d1: 19, b2: 1, d2: 20, maxBytes: 76),
      QrVersionSpec(total: 172, ecPerBlock: 28, b1: 4, d1: 15, b2: 1, d2: 16, maxBytes: 58),
    ],
    7: <QrVersionSpec>[
      QrVersionSpec(total: 196, ecPerBlock: 20, b1: 2, d1: 78, b2: 0, d2: 0, maxBytes: 154),
      QrVersionSpec(total: 196, ecPerBlock: 18, b1: 4, d1: 31, b2: 1, d2: 32, maxBytes: 122),
      QrVersionSpec(total: 196, ecPerBlock: 18, b1: 6, d1: 14, b2: 2, d2: 15, maxBytes: 88),
      QrVersionSpec(total: 196, ecPerBlock: 26, b1: 4, d1: 13, b2: 1, d2: 14, maxBytes: 64),
    ],
    8: <QrVersionSpec>[
      QrVersionSpec(total: 242, ecPerBlock: 24, b1: 2, d1: 97, b2: 0, d2: 0, maxBytes: 192),
      QrVersionSpec(total: 242, ecPerBlock: 22, b1: 2, d1: 38, b2: 2, d2: 39, maxBytes: 152),
      QrVersionSpec(total: 242, ecPerBlock: 22, b1: 4, d1: 18, b2: 4, d2: 19, maxBytes: 110),
      QrVersionSpec(total: 242, ecPerBlock: 26, b1: 4, d1: 14, b2: 2, d2: 15, maxBytes: 86),
    ],
    9: <QrVersionSpec>[
      QrVersionSpec(total: 292, ecPerBlock: 30, b1: 2, d1: 116, b2: 0, d2: 0, maxBytes: 230),
      QrVersionSpec(total: 292, ecPerBlock: 22, b1: 3, d1: 36, b2: 2, d2: 37, maxBytes: 180),
      QrVersionSpec(total: 292, ecPerBlock: 20, b1: 4, d1: 16, b2: 4, d2: 17, maxBytes: 132),
      QrVersionSpec(total: 292, ecPerBlock: 24, b1: 4, d1: 12, b2: 4, d2: 13, maxBytes: 108),
    ],
    10: <QrVersionSpec>[
      QrVersionSpec(total: 346, ecPerBlock: 18, b1: 2, d1: 68, b2: 2, d2: 69, maxBytes: 271),
      QrVersionSpec(total: 346, ecPerBlock: 26, b1: 4, d1: 43, b2: 1, d2: 44, maxBytes: 213),
      QrVersionSpec(total: 346, ecPerBlock: 24, b1: 6, d1: 19, b2: 2, d2: 20, maxBytes: 151),
      QrVersionSpec(total: 346, ecPerBlock: 28, b1: 6, d1: 15, b2: 2, d2: 16, maxBytes: 121),
    ],
  };

  static const Map<int, List<int>> _alignmentCenters = <int, List<int>>{
    1: <int>[],
    2: <int>[6, 18],
    3: <int>[6, 22],
    4: <int>[6, 26],
    5: <int>[6, 30],
    6: <int>[6, 34],
    7: <int>[6, 22, 38],
    8: <int>[6, 24, 42],
    9: <int>[6, 26, 46],
    10: <int>[6, 28, 50],
  };

  static const Map<String, int> _ecLevelMap = <String, int>{
    'L': 0,
    'M': 1,
    'Q': 2,
    'H': 3,
  };

  static const List<List<int>> _formatInfoBits = <List<int>>[
    <int>[0x77c4, 0x72f3, 0x7daa, 0x789d, 0x662f, 0x6318, 0x6c41, 0x6976],
    <int>[0x5412, 0x5125, 0x5e7c, 0x5b4b, 0x45f9, 0x40ce, 0x4f97, 0x4aa0],
    <int>[0x355f, 0x3068, 0x3f31, 0x3a06, 0x24b4, 0x2183, 0x2eda, 0x2bed],
    <int>[0x1689, 0x13be, 0x1ce7, 0x19d0, 0x0762, 0x0255, 0x0d0c, 0x083b],
  ];

  static const Map<int, int> _versionInfoBits = <int, int>{
    7: 0x07c94,
    8: 0x085bc,
    9: 0x09a99,
    10: 0x0a4d3,
  };

  static ({int version, int ecIdx, List<int> codewords}) _buildCodewords(
    String text,
    String ecLevel,
  ) {
    _ensureTables();
    final Uint8List bytes = Uint8List.fromList(
      utf8.encode(text.isEmpty ? ' ' : text),
    );
    final int ecIdx = _ecLevelMap[ecLevel] ?? 1;

    int chosenVersion = 10;
    for (int v = 1; v <= 10; v++) {
      if (bytes.length <= _qrSpecs[v]![ecIdx].maxBytes) {
        chosenVersion = v;
        break;
      }
    }

    final QrVersionSpec spec = _qrSpecs[chosenVersion]![ecIdx];
    final int totalDataCodewords = spec.b1 * spec.d1 + spec.b2 * spec.d2;

    final List<int> bits = <int>[];
    void pushBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(4, 4);
    final int countBitsLen = chosenVersion < 10 ? 8 : 16;
    pushBits(bytes.length, countBitsLen);

    for (int i = 0; i < bytes.length; i++) {
      pushBits(bytes[i], 8);
    }

    final int maxDataBits = totalDataCodewords * 8;
    final int termLen = math.min(4, math.max(0, maxDataBits - bits.length));
    pushBits(0, termLen);

    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final List<int> dataCodewords = <int>[];
    for (int i = 0; i < bits.length; i += 8) {
      int byte = 0;
      for (int b = 0; b < 8; b++) {
        byte = (byte << 1) | bits[i + b];
      }
      dataCodewords.add(byte);
    }

    const List<int> padBytes = <int>[0xec, 0x11];
    int padIdx = 0;
    while (dataCodewords.length < totalDataCodewords) {
      dataCodewords.add(padBytes[padIdx % 2]);
      padIdx++;
    }

    final List<List<int>> dataBlocks = <List<int>>[];
    final List<List<int>> ecBlocks = <List<int>>[];
    int offset = 0;

    for (int b = 0; b < spec.b1; b++) {
      final List<int> chunk = dataCodewords.sublist(offset, offset + spec.d1);
      offset += spec.d1;
      dataBlocks.add(chunk);
      ecBlocks.add(_rsEncodeBlock(chunk, spec.ecPerBlock).toList());
    }
    for (int b = 0; b < spec.b2; b++) {
      final List<int> chunk = dataCodewords.sublist(offset, offset + spec.d2);
      offset += spec.d2;
      dataBlocks.add(chunk);
      ecBlocks.add(_rsEncodeBlock(chunk, spec.ecPerBlock).toList());
    }

    final List<int> interleaved = <int>[];
    final int maxDataLen = math.max(spec.d1, spec.d2);
    for (int i = 0; i < maxDataLen; i++) {
      for (int blk = 0; blk < dataBlocks.length; blk++) {
        if (i < dataBlocks[blk].length) {
          interleaved.add(dataBlocks[blk][i]);
        }
      }
    }

    for (int i = 0; i < spec.ecPerBlock; i++) {
      for (int blk = 0; blk < ecBlocks.length; blk++) {
        interleaved.add(ecBlocks[blk][i]);
      }
    }

    return (
      version: chosenVersion,
      ecIdx: ecIdx,
      codewords: interleaved,
    );
  }

  static void _placeFinderPattern(
    List<List<bool>> matrix,
    List<List<bool>> reserved,
    int r,
    int c,
    int size,
  ) {
    for (int dr = -1; dr <= 7; dr++) {
      for (int dc = -1; dc <= 7; dc++) {
        final int rr = r + dr;
        final int cc = c + dc;
        if (rr < 0 || rr >= size || cc < 0 || cc >= size) continue;
        bool dark = false;
        if (dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6) {
          if (dr == 0 || dr == 6 || dc == 0 || dc == 6) {
            dark = true;
          } else if (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4) {
            dark = true;
          }
        }
        matrix[rr][cc] = dark;
        reserved[rr][cc] = true;
      }
    }
  }

  static void _placeAlignmentPattern(
    List<List<bool>> matrix,
    List<List<bool>> reserved,
    int centerR,
    int centerC,
  ) {
    for (int dr = -2; dr <= 2; dr++) {
      for (int dc = -2; dc <= 2; dc++) {
        final int rr = centerR + dr;
        final int cc = centerC + dc;
        final int dist = math.max(dr.abs(), dc.abs());
        matrix[rr][cc] = dist == 2 || dist == 0;
        reserved[rr][cc] = true;
      }
    }
  }

  static void _reserveFormatAndVersionAreas(
    List<List<bool>> reserved,
    int size,
    int version,
  ) {
    for (int i = 0; i <= 8; i++) {
      if (i < size) {
        reserved[8][i] = true;
        reserved[i][8] = true;
      }
    }
    for (int i = 0; i < 8; i++) {
      reserved[8][size - 1 - i] = true;
    }
    for (int i = 0; i < 7; i++) {
      reserved[size - 1 - i][8] = true;
    }

    if (version >= 7) {
      for (int i = 0; i < 6; i++) {
        for (int j = 0; j < 3; j++) {
          reserved[i][size - 11 + j] = true;
          reserved[size - 11 + j][i] = true;
        }
      }
    }
  }

  static bool _applyMaskBit(int mask, int r, int c) {
    switch (mask) {
      case 0:
        return (r + c) % 2 == 0;
      case 1:
        return r % 2 == 0;
      case 2:
        return c % 3 == 0;
      case 3:
        return (r + c) % 3 == 0;
      case 4:
        return ((r ~/ 2) + (c ~/ 3)) % 2 == 0;
      case 5:
        return ((r * c) % 2) + ((r * c) % 3) == 0;
      case 6:
        return (((r * c) % 2) + ((r * c) % 3)) % 2 == 0;
      case 7:
        return (((r + c) % 2) + ((r * c) % 3)) % 2 == 0;
      default:
        return false;
    }
  }

  static void _writeFormatInfo(
    List<List<bool>> matrix,
    int size,
    int ecIdx,
    int mask,
  ) {
    final int info = _formatInfoBits[ecIdx][mask];
    final List<bool> bits = <bool>[];
    for (int i = 14; i >= 0; i--) {
      bits.add(((info >> i) & 1) == 1);
    }

    for (int i = 0; i <= 5; i++) {
      matrix[8][i] = bits[i];
    }
    matrix[8][7] = bits[6];
    matrix[8][8] = bits[7];
    matrix[7][8] = bits[8];
    for (int i = 9; i <= 14; i++) {
      matrix[14 - i][8] = bits[i];
    }

    for (int i = 0; i <= 6; i++) {
      matrix[size - 1 - i][8] = bits[i];
    }
    for (int i = 7; i <= 14; i++) {
      matrix[8][size - 15 + i] = bits[i];
    }
  }

  static void _writeVersionInfo(
    List<List<bool>> matrix,
    int size,
    int version,
  ) {
    if (version < 7) return;
    final int info = _versionInfoBits[version] ?? 0;
    for (int i = 0; i < 18; i++) {
      final bool bit = ((info >> i) & 1) == 1;
      final int r = i ~/ 3;
      final int c = size - 11 + (i % 3);
      matrix[r][c] = bit;
      matrix[c][r] = bit;
    }
  }

  static int _scoreMatrix(List<List<bool>> matrix, int size) {
    int penalty = 0;
    for (int r = 0; r < size; r++) {
      int run = 1;
      for (int c = 1; c < size; c++) {
        if (matrix[r][c] == matrix[r][c - 1]) {
          run++;
        } else {
          if (run >= 5) penalty += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) penalty += 3 + (run - 5);
    }

    for (int c = 0; c < size; c++) {
      int run = 1;
      for (int r = 1; r < size; r++) {
        if (matrix[r][c] == matrix[r - 1][c]) {
          run++;
        } else {
          if (run >= 5) penalty += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) penalty += 3 + (run - 5);
    }

    for (int r = 0; r < size - 1; r++) {
      for (int c = 0; c < size - 1; c++) {
        final bool v = matrix[r][c];
        if (v == matrix[r][c + 1] &&
            v == matrix[r + 1][c] &&
            v == matrix[r + 1][c + 1]) {
          penalty += 3;
        }
      }
    }
    return penalty;
  }

  static QrMatrixResult generate(String payload, {String ecLevel = 'M'}) {
    try {
      final built = _buildCodewords(payload.isEmpty ? ' ' : payload, ecLevel);
      final int version = built.version;
      final int ecIdx = built.ecIdx;
      final List<int> codewords = built.codewords;
      final int size = version * 4 + 17;

      final List<List<bool>> baseMatrix = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      );
      final List<List<bool>> reserved = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      );

      _placeFinderPattern(baseMatrix, reserved, 0, 0, size);
      _placeFinderPattern(baseMatrix, reserved, 0, size - 7, size);
      _placeFinderPattern(baseMatrix, reserved, size - 7, 0, size);

      final List<int> centers = _alignmentCenters[version] ?? <int>[];
      for (int i = 0; i < centers.length; i++) {
        for (int j = 0; j < centers.length; j++) {
          final int r = centers[i];
          final int c = centers[j];
          final bool onTopLeft = r <= 8 && c <= 8;
          final bool onTopRight = r <= 8 && c >= size - 9;
          final bool onBottomLeft = r >= size - 9 && c <= 8;
          if (!onTopLeft && !onTopRight && !onBottomLeft) {
            _placeAlignmentPattern(baseMatrix, reserved, r, c);
          }
        }
      }

      for (int i = 8; i < size - 8; i++) {
        final bool dark = i % 2 == 0;
        if (!reserved[6][i]) {
          baseMatrix[6][i] = dark;
          reserved[6][i] = true;
        }
        if (!reserved[i][6]) {
          baseMatrix[i][6] = dark;
          reserved[i][6] = true;
        }
      }

      final int darkRow = 4 * version + 9;
      baseMatrix[darkRow][8] = true;
      reserved[darkRow][8] = true;

      _reserveFormatAndVersionAreas(reserved, size, version);

      final List<bool> dataBits = <bool>[];
      for (final int cw in codewords) {
        for (int b = 7; b >= 0; b--) {
          dataBits.add(((cw >> b) & 1) == 1);
        }
      }

      int bitIndex = 0;
      bool upward = true;
      for (int col = size - 1; col >= 1; col -= 2) {
        if (col == 6) col = 5;
        for (int step = 0; step < size; step++) {
          final int row = upward ? size - 1 - step : step;
          for (int dCol = 0; dCol <= 1; dCol++) {
            final int c = col - dCol;
            if (!reserved[row][c]) {
              baseMatrix[row][c] =
                  bitIndex < dataBits.length ? dataBits[bitIndex] : false;
              bitIndex++;
            }
          }
        }
        upward = !upward;
      }

      int bestMask = 0;
      int bestScore = 1 << 30;
      List<List<bool>>? bestMatrix;

      for (int mask = 0; mask < 8; mask++) {
        final List<List<bool>> candidate = baseMatrix
            .map((List<bool> row) => List<bool>.from(row))
            .toList();
        for (int r = 0; r < size; r++) {
          for (int c = 0; c < size; c++) {
            if (!reserved[r][c] && _applyMaskBit(mask, r, c)) {
              candidate[r][c] = !candidate[r][c];
            }
          }
        }
        _writeFormatInfo(candidate, size, ecIdx, mask);
        _writeVersionInfo(candidate, size, version);

        final int score = _scoreMatrix(candidate, size);
        if (score < bestScore) {
          bestScore = score;
          bestMask = mask;
          bestMatrix = candidate;
        }
      }

      return QrMatrixResult(
        matrix: bestMatrix,
        size: size,
        version: version,
        mask: bestMask,
        error: null,
      );
    } catch (err) {
      return QrMatrixResult(
        matrix: null,
        size: 0,
        version: 1,
        mask: 0,
        error: err.toString(),
      );
    }
  }
}
