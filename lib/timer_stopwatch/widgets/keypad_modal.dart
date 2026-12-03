import 'package:flutter/material.dart';
import '../theme/sutradhaar_tokens.dart';
import 'app_icons.dart';
import 'scale_tap_button.dart';

class NumericTimerKeypadModal extends StatefulWidget {
  final SutradhaarTokens tokens;
  final ValueChanged<int> onApplySeconds;

  const NumericTimerKeypadModal({
    super.key,
    required this.tokens,
    required this.onApplySeconds,
  });

  @override
  State<NumericTimerKeypadModal> createState() =>
      _NumericTimerKeypadModalState();
}

class _NumericTimerKeypadModalState extends State<NumericTimerKeypadModal> {
  String _digits = '';

  String get _formattedPreview {
    final p = _digits.padLeft(6, '0');
    return '${p.substring(0, 2)}:${p.substring(2, 4)}:${p.substring(4, 6)}';
  }

  void _onKeyPress(String key) {
    setState(() {
      if (key == 'Clear') {
        _digits = '';
      } else if (key == 'Del') {
        if (_digits.isNotEmpty) {
          _digits = _digits.substring(0, _digits.length - 1);
        }
      } else if (_digits.length < 6) {
        _digits += key;
      }
    });
  }

  void _apply() {
    final padded = _digits.padLeft(6, '0');
    final hrs = (int.tryParse(padded.substring(0, 2)) ?? 0).clamp(0, 99);
    final mins = (int.tryParse(padded.substring(2, 4)) ?? 0).clamp(0, 59);
    final secs = (int.tryParse(padded.substring(4, 6)) ?? 0).clamp(0, 59);
    final total = (hrs * 3600 + mins * 60 + secs).clamp(5, 359999);
    widget.onApplySeconds(total);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    const keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      'Clear', '0', 'Del',
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SET DURATION (HH:MM:SS)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: t.accent,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: AppIcon(
                      AppGlyph.close,
                      size: 16,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: SutradhaarTokens.slate900,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _formattedPreview,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: keys.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.65,
              ),
              itemBuilder: (context, idx) {
                final k = keys[idx];
                return ScaleTapButton(
                  onTap: () => _onKeyPress(k),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Text(
                      k,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ScaleTapButton(
              onTap: _apply,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Apply Time',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: t.onAccent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
