import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/membership_models.dart';
import '../services/feedback_service.dart';
import '../state/membership_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/mandala_and_motion.dart';
import '../widgets/sutradhaar_icon.dart';

class CodeRedemptionSheet extends StatefulWidget {
  const CodeRedemptionSheet({
    super.key,
    required this.controller,
    required this.tokens,
    this.initialCode = '',
  });

  final MembershipController controller;
  final SutradhaarTokens tokens;
  final String initialCode;

  @override
  State<CodeRedemptionSheet> createState() => _CodeRedemptionSheetState();
}

class _CodeRedemptionSheetState extends State<CodeRedemptionSheet>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _codeCtrl;
  late final AnimationController _shakeCtrl;
  bool _isVerifying = false;
  CodeRedemptionOutcome? _outcome;
  Timer? _verifyTimer;

  static const List<String> _validSamples = [
    'SUTRA-PRO-2026',
    'PARIVAAR-VIP-08',
    'FOUNDER-108-GOLD',
  ];

  static const List<String> _errorSamples = [
    'SUTRA-EXP-2024',
    'USED-9988-KEY',
    'STARTER-ONLY-01',
  ];

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.initialCode.toUpperCase());
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.initialCode.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _submitCode();
      });
    }
  }

  @override
  void dispose() {
    _verifyTimer?.cancel();
    _codeCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    await FeedbackService.light();
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim().toUpperCase() ?? '';
      if (text.isNotEmpty && mounted) {
        _codeCtrl.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        setState(() => _outcome = null);
      }
    } catch (_) {}
  }

  Future<void> _openQrScanner() async {
    await FeedbackService.selection();
    if (!mounted) return;
    final scanned = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QrScannerModal(tokens: widget.tokens, controller: widget.controller),
    );
    if (scanned != null && scanned.isNotEmpty && mounted) {
      _codeCtrl.text = scanned.toUpperCase();
      setState(() => _outcome = null);
      _submitCode();
    }
  }

  void _submitCode() {
    if (_isVerifying) return;
    FeedbackService.medium();
    setState(() {
      _isVerifying = true;
      _outcome = null;
    });

    _verifyTimer?.cancel();
    _verifyTimer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      final result = widget.controller.redeemActivationCode(_codeCtrl.text);
      setState(() {
        _isVerifying = false;
        _outcome = result;
      });
      if (result.success) {
        FeedbackService.success();
      } else {
        FeedbackService.error();
        _shakeCtrl.forward(from: 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final s = widget.controller.strings;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: t.borderSubtle),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: t.goldSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SutradhaarIcon(SutradhaarGlyph.ticket, size: 20, color: t.gold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.codeCardTitle,
                            style: TextStyle(
                              color: t.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            s.codeCardSub,
                            style: TextStyle(color: t.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: SutradhaarIcon(SutradhaarGlyph.close, size: 20, color: t.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ShakeWidget(
                  controller: _shakeCtrl,
                  child: TextField(
                    controller: _codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      fontSize: 15,
                    ),
                    onChanged: (val) {
                      final upper = val.toUpperCase();
                      if (upper != val) {
                        _codeCtrl.value = TextEditingValue(
                          text: upper,
                          selection: TextSelection.collapsed(offset: upper.length),
                        );
                      }
                      if (_outcome != null) setState(() => _outcome = null);
                    },
                    onSubmitted: (_) => _submitCode(),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: t.surfaceInput,
                      hintText: s.codePlaceholder,
                      hintStyle: TextStyle(color: t.textMuted, letterSpacing: 1.2),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SutradhaarIcon(SutradhaarGlyph.shieldCheck, size: 18, color: t.gold),
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            onPressed: _pasteFromClipboard,
                            icon: SutradhaarIcon(SutradhaarGlyph.paste, size: 15, color: t.gold),
                            label: Text(
                              s.pasteBtn,
                              style: TextStyle(color: t.gold, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          IconButton(
                            tooltip: s.scanQrBtn,
                            onPressed: _openQrScanner,
                            icon: SutradhaarIcon(SutradhaarGlyph.qrCode, size: 20, color: t.saffron),
                          ),
                        ],
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: t.gold, width: 1.6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.isHi ? 'डेमो वैध पास (एक टैप):' : 'One-tap valid demo passes:',
                  style: TextStyle(color: t.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _validSamples.map((code) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        FeedbackService.selection();
                        _codeCtrl.text = code;
                        setState(() => _outcome = null);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: t.emeraldBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: t.emerald.withOpacity(0.45)),
                        ),
                        child: Text(
                          code,
                          style: TextStyle(
                            color: t.emerald,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Text(
                  s.isHi ? 'त्रुटि स्थिति जांचें:' : 'Test edge-case error codes:',
                  style: TextStyle(color: t.textMuted, fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _errorSamples.map((code) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        FeedbackService.selection();
                        _codeCtrl.text = code;
                        setState(() => _outcome = null);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: t.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Text(
                          code,
                          style: TextStyle(color: t.textSecondary, fontSize: 11),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: t.saffronGoldGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _submitCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _isVerifying
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.2, color: t.onAccent),
                            )
                          : Text(
                              s.redeemBtn,
                              style: TextStyle(
                                color: t.onAccent,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
                if (_outcome != null) ...[
                  const SizedBox(height: 16),
                  if (_outcome!.success)
                    ActivationCertificateCard(
                      outcome: _outcome!,
                      tokens: t,
                      isHi: s.isHi,
                      onDone: () => Navigator.of(context).pop(),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: t.crimsonBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.crimson.withOpacity(0.5)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SutradhaarIcon(SutradhaarGlyph.errorCircle, size: 20, color: t.crimson),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.isHi ? _outcome!.titleHi : _outcome!.titleEn,
                                  style: TextStyle(
                                    color: t.crimson,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  s.isHi ? _outcome!.messageHi : _outcome!.messageEn,
                                  style: TextStyle(color: t.textSecondary, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActivationCertificateCard extends StatelessWidget {
  const ActivationCertificateCard({
    super.key,
    required this.outcome,
    required this.tokens,
    required this.isHi,
    required this.onDone,
  });

  final CodeRedemptionOutcome outcome;
  final SutradhaarTokens tokens;
  final bool isHi;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CustomPaint(
        painter: MandalaWatermarkPainter(color: t.gold.withOpacity(0.18)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: t.founderCardGradient,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.gold, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SutradhaarIcon(SutradhaarGlyph.award, size: 22, color: t.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isHi
                          ? 'स्वागतम् — सदस्यता सक्रिय'
                          : 'SWAGATAM • ACTIVATION CERTIFICATE',
                      style: TextStyle(
                        color: t.gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isHi ? outcome.titleHi : outcome.titleEn,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isHi ? outcome.messageHi : outcome.messageEn,
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: t.bgPrimary.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'KEY: ${outcome.code}',
                      style: TextStyle(
                        color: t.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      outcome.certificateNo ?? '',
                      style: TextStyle(color: t.textMuted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.gold,
                    foregroundColor: t.onAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isHi ? 'मेरी सदस्यता देखें' : 'View Active Membership',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QrScannerModal extends StatefulWidget {
  const QrScannerModal({
    super.key,
    required this.tokens,
    required this.controller,
  });

  final SutradhaarTokens tokens;
  final MembershipController controller;

  @override
  State<QrScannerModal> createState() => _QrScannerModalState();
}

class _QrScannerModalState extends State<QrScannerModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laserCtrl;
  Timer? _autoScanTimer;
  String? _detectedCode;

  @override
  void initState() {
    super.initState();
    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _autoScanTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      FeedbackService.success();
      setState(() => _detectedCode = 'SUTRA-PRO-2026');
      Timer(const Duration(milliseconds: 550), () {
        if (mounted) Navigator.of(context).pop(_detectedCode);
      });
    });
  }

  @override
  void dispose() {
    _autoScanTimer?.cancel();
    _laserCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isHi = widget.controller.strings.isHi;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: t.surfaceCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.borderSubtle),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SutradhaarIcon(SutradhaarGlyph.scan, size: 20, color: t.saffron),
                    const SizedBox(width: 8),
                    Text(
                      isHi ? 'वाउचर QR स्कैनर' : 'Voucher QR Scanner',
                      style: TextStyle(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: SutradhaarIcon(SutradhaarGlyph.close, size: 20, color: t.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 210,
              width: double.infinity,
              decoration: BoxDecoration(
                color: t.bgPrimary,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _detectedCode != null ? t.emerald : t.gold.withOpacity(0.6),
                  width: 1.5,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SutradhaarIcon(
                    SutradhaarGlyph.qrCode,
                    size: 96,
                    color: _detectedCode != null
                        ? t.emerald.withOpacity(0.85)
                        : t.textMuted.withOpacity(0.45),
                  ),
                  if (_detectedCode == null)
                    AnimatedBuilder(
                      animation: _laserCtrl,
                      builder: (context, _) {
                        final yOffset = (_laserCtrl.value - 0.5) * 150;
                        return Transform.translate(
                          offset: Offset(0, yOffset),
                          child: Container(
                            height: 2.5,
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            decoration: BoxDecoration(
                              color: t.saffron,
                              boxShadow: [
                                BoxShadow(
                                  color: t.saffron.withOpacity(0.8),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _detectedCode != null
                  ? (isHi ? 'कोड मिला: $_detectedCode' : 'Detected: $_detectedCode')
                  : (isHi ? 'पास का QR कोड फ्रेम में लाएं...' : 'Align voucher or pass QR inside frame...'),
              style: TextStyle(
                color: _detectedCode != null ? t.emerald : t.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop('PARIVAAR-VIP-08'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: t.borderSubtle),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Simulate Parivaar QR',
                      style: TextStyle(color: t.textPrimary, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop('FOUNDER-108-GOLD'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: t.gold.withOpacity(0.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Simulate Founder QR',
                      style: TextStyle(color: t.gold, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
