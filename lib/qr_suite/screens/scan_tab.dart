import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../core/feedback_helper.dart';
import '../core/qr_codec.dart';
import '../state/qr_suite_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_icon.dart';
import '../widgets/pressable_scale.dart';

class ScanTab extends StatefulWidget {
  final QrSuiteController controller;

  const ScanTab({super.key, required this.controller});

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: <BarcodeFormat>[BarcodeFormat.qrCode],
  );
  final ImagePicker _imagePicker = ImagePicker();
  bool _handlingLiveBarcode = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _startCamera() async {
    FeedbackHelper.lightTap();
    widget.controller.updateField(() {
      widget.controller.cameraError = '';
      widget.controller.cameraActive = true;
    });
    _handlingLiveBarcode = false;
    try {
      await _scannerController.start();
    } catch (_) {
      widget.controller.updateField(() {
        widget.controller.cameraActive = false;
        widget.controller.cameraError =
            'Camera access blocked or unavailable. Try From Image or Payload.';
      });
    }
  }

  Future<void> _stopCamera() async {
    FeedbackHelper.lightTap();
    try {
      await _scannerController.stop();
    } catch (_) {}
    widget.controller.updateField(() {
      widget.controller.cameraActive = false;
    });
  }

  Future<void> _pickAndDecodeImage() async {
    FeedbackHelper.lightTap();
    try {
      final XFile? picked =
          await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      widget.controller.updateField(() {
        widget.controller.cameraError = '';
        widget.controller.uploadedImageBytes = bytes;
        widget.controller.uploadedImageName = picked.name;
        widget.controller.decodingImage = true;
      });

      final BarcodeCapture? capture =
          await _scannerController.analyzeImage(picked.path);

      String? foundValue;
      if (capture != null) {
        for (final Barcode b in capture.barcodes) {
          final String? raw = b.rawValue;
          if (raw != null && raw.trim().isNotEmpty) {
            foundValue = raw.trim();
            break;
          }
        }
      }

      widget.controller.updateField(() {
        widget.controller.decodingImage = false;
      });

      if (foundValue != null) {
        widget.controller.triggerDecodedScan(foundValue, label: picked.name);
      } else {
        widget.controller.updateField(() {
          widget.controller.cameraError =
              'No QR code detected in "${picked.name}". Try a clearer image or paste Payload.';
        });
      }
    } catch (_) {
      widget.controller.updateField(() {
        widget.controller.decodingImage = false;
        widget.controller.cameraError =
            'Unable to decode QR from image. Paste the QR string in Payload.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final QrSuiteController c = widget.controller;
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: <({ScanMode id, String label})>[
              (id: ScanMode.camera, label: 'Camera'),
              (id: ScanMode.image, label: 'From Image'),
              (id: ScanMode.paste, label: 'Payload'),
            ].map((m) {
              final bool active = c.scanMode == m.id;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    FeedbackHelper.selection();
                    if (m.id != ScanMode.camera && c.cameraActive) {
                      await _stopCamera();
                    }
                    c.updateField(() {
                      c.cameraError = '';
                      c.scanMode = m.id;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? (tokens.isDark ? tokens.accent : tokens.surface)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: active
                            ? (tokens.isDark
                                ? tokens.onAccent
                                : tokens.accentSoftText)
                            : tokens.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        if (c.scanMode == ScanMode.camera) _buildCameraCard(context, c),
        if (c.scanMode == ScanMode.image) _buildImageCard(context, c),
        if (c.scanMode == ScanMode.paste) _buildPayloadCard(context, c),
        if (c.decodedResult != null) ...<Widget>[
          const SizedBox(height: 14),
          AnimatedContainer(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: c.scanFlash ? tokens.emeraldSolid : tokens.border,
                width: c.scanFlash ? 1.8 : 1.0,
              ),
            ),
            child: _buildDecodedResult(context, c, c.decodedResult!),
          ),
        ],
      ],
    );
  }

  Widget _buildCameraCard(BuildContext context, QrSuiteController c) {
    final AppThemeTokens tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 208,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: const Color(0xFF020617),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    if (c.cameraActive)
                      MobileScanner(
                        controller: _scannerController,
                        errorBuilder: (context, error, child) => const Center(
                          child: CircularProgressIndicator(color: Colors.white54),
                        ),
                        onDetect: (BarcodeCapture capture) {
                          if (_handlingLiveBarcode) return;
                          for (final Barcode barcode in capture.barcodes) {
                            final String? raw = barcode.rawValue;
                            if (raw != null && raw.trim().isNotEmpty) {
                              _handlingLiveBarcode = true;
                              _stopCamera().whenComplete(() {
                                c.triggerDecodedScan(
                                  raw.trim(),
                                  label: 'Camera QR',
                                );
                              });
                              break;
                            }
                          }
                        },
                      ),
                    if (c.scanFlash)
                      Container(
                        color: const Color(0x3310B981),
                      ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 144,
                          height: 144,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xE6818CF8),
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0F172A),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            c.cameraActive
                                ? 'Align QR code inside frame'
                                : 'Camera standby',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (c.cameraError.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0x26F59E0B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x4DFBBF24)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const AppIcon(
                    AppGlyph.alertCircle,
                    size: 16,
                    color: Color(0xFFFCD34D),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.cameraError,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFFEF3C7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          PressableScale(
            onTap: c.cameraActive ? _stopCamera : _startCamera,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: c.cameraActive ? tokens.roseSolid : tokens.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AppIcon(
                    c.cameraActive ? AppGlyph.cameraOff : AppGlyph.camera,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    c.cameraActive ? 'Stop Camera' : 'Start Camera',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, QrSuiteController c) {
    final AppThemeTokens tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: <Widget>[
          if (c.uploadedImageBytes != null) ...<Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                c.uploadedImageBytes!,
                height: 148,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              c.decodingImage
                  ? 'Scanning "${c.uploadedImageName}"...'
                  : 'Selected: ${c.uploadedImageName}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.decodingImage ? tokens.accent : tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
          ] else ...<Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: tokens.accentSoftBg,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                AppGlyph.image,
                size: 24,
                color: tokens.accentSoftText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Decode QR From Photo',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Select a QR screenshot or image file from your device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: tokens.textMuted),
            ),
            const SizedBox(height: 12),
          ],
          if (c.cameraError.isNotEmpty) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: tokens.amberBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.amberBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppIcon(
                    AppGlyph.alertCircle,
                    size: 16,
                    color: tokens.amberText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.cameraError,
                      style: TextStyle(fontSize: 12, color: tokens.amberText),
                    ),
                  ),
                ],
              ),
            ),
          ],
          PressableScale(
            onTap: c.decodingImage ? null : _pickAndDecodeImage,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: tokens.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AppIcon(
                    AppGlyph.upload,
                    size: 16,
                    color: tokens.onAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    c.decodingImage ? 'Decoding...' : 'Choose QR Image',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.onAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayloadCard(BuildContext context, QrSuiteController c) {
    final AppThemeTokens tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppIcon(AppGlyph.upload, size: 14, color: tokens.accent),
              const SizedBox(width: 6),
              Text(
                'RAW PAYLOAD DECODER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: tokens.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: c.customScanInput,
            maxLines: 3,
            onChanged: (String v) => c.updateField(() => c.customScanInput = v),
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: tokens.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Paste QR payload string here...',
              hintStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
              filled: true,
              fillColor: tokens.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: tokens.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: tokens.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          PressableScale(
            onTap: () => c.triggerDecodedScan(c.customScanInput),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Decode Payload',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tokens.onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecodedResult(
    BuildContext context,
    QrSuiteController c,
    DecodedQrResult res,
  ) {
    final AppThemeTokens tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.accentSoftBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AppIcon(
                    AppGlyph.scanLine,
                    size: 14,
                    color: tokens.accentSoftText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    res.categoryLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.accentSoftText,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () =>
                  c.copyToClipboard(res.raw, label: 'Raw payload copied'),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AppIcon(
                      AppGlyph.copy,
                      size: 14,
                      color: tokens.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Raw',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tokens.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tokens.border),
          ),
          child: _buildCategoryBody(context, c, res),
        ),
      ],
    );
  }

  Widget _buildCategoryBody(
    BuildContext context,
    QrSuiteController c,
    DecodedQrResult res,
  ) {
    final AppThemeTokens tokens = context.tokens;
    final Map<String, String> f = res.fields;

    switch (res.category) {
      case 'upi':
        return Column(
          children: <Widget>[
            _kvRow(
              context,
              'Payee',
              f['payeeName']?.isNotEmpty == true ? f['payeeName']! : '—',
            ),
            const SizedBox(height: 6),
            _kvRow(
              context,
              'UPI ID',
              f['vpa']?.isNotEmpty == true ? f['vpa']! : '—',
              valueColor: tokens.accent,
              monospace: true,
            ),
            if (f['amount']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 6),
              _kvRow(
                context,
                'Amount',
                '₹${f['amount']} ${f['currency'] ?? ''}',
                valueColor: tokens.emeraldSolid,
              ),
            ],
            if (f['note']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 6),
              _kvRow(context, 'Note', f['note']!),
            ],
            if (f['vpa']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 10),
              PressableScale(
                onTap: () => c.copyToClipboard(
                  f['vpa']!,
                  label: 'Copied ${f['vpa']}',
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: tokens.emeraldSolid,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AppIcon(AppGlyph.copy, size: 14, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Copy UPI ID',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );

      case 'wifi':
        return Column(
          children: <Widget>[
            _kvRow(
              context,
              'Network (SSID)',
              f['ssid']?.isNotEmpty == true ? f['ssid']! : '—',
            ),
            const SizedBox(height: 6),
            _kvRow(context, 'Security', f['security'] ?? 'WPA'),
            const SizedBox(height: 6),
            _kvRow(
              context,
              'Password',
              f['password']?.isNotEmpty == true ? f['password']! : '(None)',
              monospace: true,
            ),
            if (f['password']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 10),
              PressableScale(
                onTap: () => c.copyToClipboard(
                  f['password']!,
                  label: 'Wi-Fi password copied',
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: tokens.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AppIcon(
                        AppGlyph.copy,
                        size: 14,
                        color: tokens.onAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Copy Wi-Fi Password',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );

      case 'url':
        final String link = f['url'] ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SelectableText(
              link,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: PressableScale(
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: link));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied link: $link')),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: tokens.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          AppIcon(
                            AppGlyph.externalLink,
                            size: 14,
                            color: tokens.onAccent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Open Link',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.onAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PressableScale(
                    onTap: () => c.copyToClipboard(link, label: 'Link copied'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          AppIcon(
                            AppGlyph.copy,
                            size: 14,
                            color: tokens.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Copy Link',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case 'vcard':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              f['fullName']?.isNotEmpty == true ? f['fullName']! : 'Contact',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            if (f['org']?.isNotEmpty == true)
              Text(
                f['org']!,
                style: TextStyle(fontSize: 12, color: tokens.textMuted),
              ),
            if (f['phone']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    f['phone']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      color: tokens.textPrimary,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => c.copyToClipboard(
                      f['phone']!,
                      label: 'Phone number copied',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(
                        'Copy Phone',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tokens.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (f['email']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      f['email']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => c.copyToClipboard(
                      f['email']!,
                      label: 'Email copied',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: tokens.border),
                      ),
                      child: Text(
                        'Copy Email',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tokens.accentSoftText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );

      case 'event':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              f['title']?.isNotEmpty == true ? f['title']! : 'Event',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            if ((f['startRaw'] ?? '').isNotEmpty ||
                (f['endRaw'] ?? '').isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '${f['startRaw'] ?? ''}'
                '${(f['endRaw'] ?? '').isNotEmpty ? ' → ${f['endRaw']}' : ''}',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: tokens.textMuted,
                ),
              ),
            ],
            if (f['location']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'Venue: ${f['location']}',
                style: TextStyle(fontSize: 12, color: tokens.textSecondary),
              ),
            ],
            const SizedBox(height: 10),
            PressableScale(
              onTap: () =>
                  c.copyToClipboard(res.raw, label: 'Calendar invite copied'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AppIcon(AppGlyph.copy, size: 14, color: tokens.onAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Copy ICS Event',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case 'geo':
        final String coords = '${f['lat'] ?? ''}, ${f['lng'] ?? ''}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              f['label']?.isNotEmpty == true ? f['label']! : 'Coordinates',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Lat: ${f['lat'] ?? ''}, Lng: ${f['lng'] ?? ''}',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            PressableScale(
              onTap: () =>
                  c.copyToClipboard(coords, label: 'Coordinates copied'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AppIcon(AppGlyph.copy, size: 14, color: tokens.onAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Copy Coordinates',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case 'chat':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _kvRow(
              context,
              'Channel',
              (f['channel'] ?? 'whatsapp').toUpperCase(),
              valueColor: tokens.accent,
            ),
            if (f['phone']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 6),
              _kvRow(context, 'Recipient', f['phone']!, monospace: true),
            ],
            if (f['message']?.isNotEmpty == true) ...<Widget>[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: tokens.border),
                ),
                child: Text(
                  f['message']!,
                  style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                ),
              ),
            ],
            const SizedBox(height: 10),
            PressableScale(
              onTap: () => c.copyToClipboard(
                f['message']?.isNotEmpty == true ? f['message']! : res.raw,
                label: 'Chat details copied',
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.emeraldSolid,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AppIcon(AppGlyph.copy, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Copy Chat Text',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      default:
        final String content = f['content'] ?? res.raw;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SelectableText(
              content,
              style: TextStyle(fontSize: 12, color: tokens.textPrimary),
            ),
            const SizedBox(height: 10),
            PressableScale(
              onTap: () => c.copyToClipboard(content, label: 'Text copied'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AppIcon(AppGlyph.copy, size: 14, color: tokens.onAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Copy Text',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _kvRow(
    BuildContext context,
    String keyLabel,
    String val, {
    Color? valueColor,
    bool monospace = false,
  }) {
    final AppThemeTokens tokens = context.tokens;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          keyLabel,
          style: TextStyle(fontSize: 12, color: tokens.textMuted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            val,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontFamily: monospace ? 'monospace' : null,
              fontWeight: FontWeight.w700,
              color: valueColor ?? tokens.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
