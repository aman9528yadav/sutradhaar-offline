import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/qr_codec.dart';
import '../core/qr_engine.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';

class QrCodeView extends StatelessWidget {
  final String payload;
  final Color fgColor;
  final Color bgColor;
  final String ecLevel;
  final ModuleShape shape;
  final CenterBadge badge;
  final String customBadgeText;
  final double sizePx;

  const QrCodeView({
    super.key,
    required this.payload,
    this.fgColor = const Color(0xFF0F172A),
    this.bgColor = const Color(0xFFFFFFFF),
    this.ecLevel = 'M',
    this.shape = ModuleShape.square,
    this.badge = CenterBadge.none,
    this.customBadgeText = 'QR',
    this.sizePx = 184,
  });

  String get _effectiveEc =>
      badge != CenterBadge.none && (ecLevel == 'L' || ecLevel == 'M')
          ? 'Q'
          : ecLevel;

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final QrMatrixResult qrResult =
        QrMatrixEngine.generate(payload, ecLevel: _effectiveEc);

    if (qrResult.error != null || qrResult.matrix == null) {
      return Container(
        width: sizePx,
        height: sizePx,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tokens.roseBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.roseBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AppIcon(AppGlyph.alertCircle, size: 24, color: tokens.roseText),
            const SizedBox(height: 6),
            Text(
              qrResult.error ?? 'QR Error',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tokens.roseText,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: sizePx,
      height: sizePx,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              size: Size.square(sizePx),
              painter: QrCodePainter(
                qrResult: qrResult,
                fgColor: fgColor,
                bgColor: bgColor,
                shape: shape,
                badge: badge,
                customBadgeText: customBadgeText,
                drawCanvasGlyph: false,
              ),
            ),
          ),
          if (badge != CenterBadge.none)
            IgnorePointer(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFC7D2FE)),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x140F172A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: _buildCenterBadgeSymbol(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterBadgeSymbol() {
    const Color glyphColor = Color(0xFF4338CA);
    switch (badge) {
      case CenterBadge.upi:
        return const Text(
          '₹',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: glyphColor,
          ),
        );
      case CenterBadge.wifi:
        return const AppIcon(AppGlyph.wifi, size: 14, color: glyphColor);
      case CenterBadge.event:
        return const AppIcon(AppGlyph.calendar, size: 14, color: glyphColor);
      case CenterBadge.geo:
        return const AppIcon(AppGlyph.mapPin, size: 14, color: glyphColor);
      case CenterBadge.chat:
        return const AppIcon(AppGlyph.messageSquare, size: 14, color: glyphColor);
      case CenterBadge.custom:
        final String clean = customBadgeText.trim().toUpperCase();
        final String label = clean.isEmpty
            ? 'QR'
            : (clean.length > 3 ? clean.substring(0, 3) : clean);
        return Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: glyphColor,
          ),
        );
      case CenterBadge.brand:
      case CenterBadge.none:
        return const AppIcon(AppGlyph.qrCode, size: 14, color: glyphColor);
    }
  }
}

class QrCodePainter extends CustomPainter {
  final QrMatrixResult qrResult;
  final Color fgColor;
  final Color bgColor;
  final ModuleShape shape;
  final CenterBadge badge;
  final String customBadgeText;
  final bool drawCanvasGlyph;

  const QrCodePainter({
    required this.qrResult,
    required this.fgColor,
    required this.bgColor,
    required this.shape,
    required this.badge,
    required this.customBadgeText,
    this.drawCanvasGlyph = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final List<List<bool>>? matrix = qrResult.matrix;
    if (matrix == null) return;

    final double dim = size.width;
    final Paint bgPaint = Paint()..color = bgColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, dim, dim), bgPaint);

    const int quietModules = 4;
    final int totalModules = qrResult.size + quietModules * 2;
    final double cellSize = dim / totalModules;
    final int centerMin = (qrResult.size * 0.38).floor();
    final int centerMax = (qrResult.size * 0.62).ceil();

    final Paint fgPaint = Paint()
      ..color = fgColor
      ..isAntiAlias = shape != ModuleShape.square;

    for (int r = 0; r < qrResult.size; r++) {
      for (int c = 0; c < qrResult.size; c++) {
        if (badge != CenterBadge.none &&
            r >= centerMin &&
            r < centerMax &&
            c >= centerMin &&
            c < centerMax) {
          continue;
        }
        if (matrix[r][c]) {
          final double x = (c + quietModules) * cellSize;
          final double y = (r + quietModules) * cellSize;
          _drawModule(canvas, fgPaint, x, y, cellSize, cellSize);
        }
      }
    }

    if (badge != CenterBadge.none) {
      final double boxSize = dim * 0.22;
      final double boxPos = (dim - boxSize) / 2;
      final double pad = math.max(2.0, dim * 0.015);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            boxPos - pad,
            boxPos - pad,
            boxSize + pad * 2,
            boxSize + pad * 2,
          ),
          const Radius.circular(10),
        ),
        bgPaint,
      );

      final RRect badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(boxPos, boxPos, boxSize, boxSize),
        const Radius.circular(8),
      );
      canvas.drawRRect(badgeRect, Paint()..color = const Color(0xFFEEF2FF));
      canvas.drawRRect(
        badgeRect,
        Paint()
          ..color = const Color(0xFFC7D2FE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      if (drawCanvasGlyph) {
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

        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: glyph,
            style: TextStyle(
              color: const Color(0xFF3730A3),
              fontWeight: FontWeight.w700,
              fontSize: math.max(9.0, boxSize * 0.36),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            (dim - tp.width) / 2,
            (dim - tp.height) / 2,
          ),
        );
      }
    }
  }

  void _drawModule(
    Canvas canvas,
    Paint paint,
    double x,
    double y,
    double w,
    double h,
  ) {
    if (shape == ModuleShape.dots) {
      final double radius = math.min(w, h) * 0.44;
      canvas.drawCircle(Offset(x + w / 2, y + h / 2), radius, paint);
      return;
    }
    if (shape == ModuleShape.rounded) {
      final double r = math.min(w, h) * 0.34;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(r),
        ),
        paint,
      );
      return;
    }
    canvas.drawRect(
      Rect.fromLTRB(
        x.floorToDouble(),
        y.floorToDouble(),
        (x + w).ceilToDouble(),
        (y + h).ceilToDouble(),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant QrCodePainter oldDelegate) {
    return oldDelegate.qrResult != qrResult ||
        oldDelegate.fgColor != fgColor ||
        oldDelegate.bgColor != bgColor ||
        oldDelegate.shape != shape ||
        oldDelegate.badge != badge ||
        oldDelegate.customBadgeText != customBadgeText ||
        oldDelegate.drawCanvasGlyph != drawCanvasGlyph;
  }
}

class QrExportService {
  const QrExportService._();

  static Future<Uint8List?> renderPngBytes({
    required String payload,
    required Color fgColor,
    required Color bgColor,
    required String ecLevel,
    required ModuleShape shape,
    required CenterBadge badge,
    required String customBadgeText,
    int exportSize = 1024,
  }) async {
    final String effectiveEc =
        badge != CenterBadge.none && (ecLevel == 'L' || ecLevel == 'M')
            ? 'Q'
            : ecLevel;
    final QrMatrixResult qrResult =
        QrMatrixEngine.generate(payload, ecLevel: effectiveEc);
    if (qrResult.matrix == null) return null;

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final QrCodePainter painter = QrCodePainter(
      qrResult: qrResult,
      fgColor: fgColor,
      bgColor: bgColor,
      shape: shape,
      badge: badge,
      customBadgeText: customBadgeText,
      drawCanvasGlyph: true,
    );
    painter.paint(canvas, Size.square(exportSize.toDouble()));
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(exportSize, exportSize);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  static Future<bool> saveBytesWithPicker({
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final String? savedPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save QR',
        fileName: filename,
        bytes: bytes,
      );
      return savedPath != null;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> exportAndShareBytes({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
    required String subject,
  }) async {
    try {
      if (kIsWeb) {
        final XFile xFile = XFile.fromData(
          bytes,
          name: filename,
          mimeType: mimeType,
        );
        await Share.shareXFiles(<XFile>[xFile], text: subject);
        return true;
      }
      final Directory tempDir = await getTemporaryDirectory();
      final File file = File('${tempDir.path}/$filename');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: mimeType, name: filename)],
        text: subject,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> exportPng({
    required String modeName,
    required String payload,
    required Color fgColor,
    required Color bgColor,
    required String ecLevel,
    required ModuleShape shape,
    required CenterBadge badge,
    required String customBadgeText,
  }) async {
    final Uint8List? png = await renderPngBytes(
      payload: payload,
      fgColor: fgColor,
      bgColor: bgColor,
      ecLevel: ecLevel,
      shape: shape,
      badge: badge,
      customBadgeText: customBadgeText,
    );
    if (png == null) return false;
    final String filename =
        'qr-suite-$modeName-${DateTime.now().millisecondsSinceEpoch}.png';
    return saveBytesWithPicker(bytes: png, filename: filename);
  }

  static Future<bool> exportSvg({
    required String modeName,
    required String payload,
    required Color fgColor,
    required Color bgColor,
    required String ecLevel,
    required ModuleShape shape,
    required CenterBadge badge,
    required String customBadgeText,
  }) async {
    final String svg = QrPayloadCodec.buildSvgString(
      payload: payload,
      fgColor: fgColor,
      bgColor: bgColor,
      ecLevel: ecLevel,
      shape: shape,
      badge: badge,
      customBadgeText: customBadgeText,
    );
    if (svg.isEmpty) return false;
    final Uint8List bytes = Uint8List.fromList(utf8.encode(svg));
    final String filename =
        'qr-suite-$modeName-${DateTime.now().millisecondsSinceEpoch}.svg';
    return saveBytesWithPicker(
      bytes: bytes,
      filename: filename,
    );
  }

  static Future<void> shareText({
    required String title,
    required String payload,
  }) async {
    final Uint8List? png = await renderPngBytes(
      payload: payload,
      fgColor: const Color(0xFF0F172A),
      bgColor: Colors.white,
      ecLevel: 'M',
      shape: ModuleShape.square,
      badge: CenterBadge.none,
      customBadgeText: '',
    );
    if (png != null) {
      await exportAndShareBytes(
        bytes: png,
        filename: 'qr-share-${DateTime.now().millisecondsSinceEpoch}.png',
        mimeType: 'image/png',
        subject: '$title\n$payload',
      );
    } else {
      await Share.share('$title\n$payload', subject: 'QR Suite — $title');
    }
  }
}
