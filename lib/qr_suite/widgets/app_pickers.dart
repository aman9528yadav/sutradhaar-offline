import 'package:flutter/material.dart';
import '../core/feedback_helper.dart';
import '../core/qr_codec.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';

class AppPickers {
  const AppPickers._();

  static Future<DateTime?> pickDateTime(
    BuildContext context, {
    DateTime? initial,
  }) async {
    final AppThemeTokens tokens = context.tokens;
    final DateTime now = DateTime.now();
    final DateTime seed = initial ?? now;

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: seed,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (BuildContext ctx, Widget? child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme(
              brightness: tokens.isDark ? Brightness.dark : Brightness.light,
              primary: tokens.accent,
              onPrimary: tokens.onAccent,
              secondary: tokens.accent,
              onSecondary: tokens.onAccent,
              error: tokens.roseSolid,
              onError: Colors.white,
              surface: tokens.surface,
              onSurface: tokens.textPrimary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (pickedDate == null || !context.mounted) return null;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(seed),
      builder: (BuildContext ctx, Widget? child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme(
              brightness: tokens.isDark ? Brightness.dark : Brightness.light,
              primary: tokens.accent,
              onPrimary: tokens.onAccent,
              secondary: tokens.accent,
              onSecondary: tokens.onAccent,
              error: tokens.roseSolid,
              onError: Colors.white,
              surface: tokens.surface,
              onSurface: tokens.textPrimary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (pickedTime == null) {
      return DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        seed.hour,
        seed.minute,
      );
    }

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  static Future<Color?> pickColor(
    BuildContext context, {
    required String title,
    required Color initialColor,
  }) async {
    return showDialog<Color>(
      context: context,
      builder: (BuildContext ctx) => _ColorPickerDialog(
        title: title,
        initialColor: initialColor,
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  final String title;
  final Color initialColor;

  const _ColorPickerDialog({
    required this.title,
    required this.initialColor,
  });

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  static const List<Color> _palette = <Color>[
    Color(0xFF0F172A),
    Color(0xFFFFFFFF),
    Color(0xFF312E81),
    Color(0xFFEEF2FF),
    Color(0xFF064E3B),
    Color(0xFFECFDF5),
    Color(0xFF7F1D1D),
    Color(0xFFFFF1F2),
    Color(0xFF1E3A8A),
    Color(0xFF4F46E5),
    Color(0xFF0D9488),
    Color(0xFF16A34A),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFF9333EA),
    Color(0xFF000000),
  ];

  late HSVColor _hsv;
  late TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
    _hexController = TextEditingController(
      text: QrPayloadCodec.colorToHex(widget.initialColor).toUpperCase(),
    );
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _applyColor(Color c) {
    FeedbackHelper.selection();
    setState(() {
      _hsv = HSVColor.fromColor(c);
      _hexController.text = QrPayloadCodec.colorToHex(c).toUpperCase();
    });
  }

  void _onHexChanged(String raw) {
    final String cleaned = raw.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final int? parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) {
        setState(() {
          _hsv = HSVColor.fromColor(Color(0xFF000000 | parsed));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final Color current = _hsv.toColor();

    return AlertDialog(
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: tokens.border),
      ),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              widget.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: current,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tokens.borderStrong),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _palette.map((Color c) {
                final bool isSelected = c.toARGB32() == current.toARGB32();
                return GestureDetector(
                  onTap: () => _applyColor(c),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? tokens.accent : tokens.borderStrong,
                        width: isSelected ? 2.5 : 1.2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'Hue',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary,
              ),
            ),
            Slider(
              value: _hsv.hue,
              min: 0,
              max: 360,
              activeColor: tokens.accent,
              onChanged: (double v) => _applyColor(_hsv.withHue(v).toColor()),
            ),
            Text(
              'Saturation',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary,
              ),
            ),
            Slider(
              value: _hsv.saturation,
              min: 0,
              max: 1,
              activeColor: tokens.accent,
              onChanged: (double v) =>
                  _applyColor(_hsv.withSaturation(v).toColor()),
            ),
            Text(
              'Brightness',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary,
              ),
            ),
            Slider(
              value: _hsv.value,
              min: 0,
              max: 1,
              activeColor: tokens.accent,
              onChanged: (double v) => _applyColor(_hsv.withValue(v).toColor()),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _hexController,
              onChanged: _onHexChanged,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: 'Hex Code',
                labelStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
                filled: true,
                fillColor: tokens.surfaceSubtle,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(
              color: tokens.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: tokens.accent,
            foregroundColor: tokens.onAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            FeedbackHelper.selection();
            Navigator.of(context).pop(current);
          },
          child: const Text(
            'Apply',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class DateTimeFieldTile extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  const DateTimeFieldTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final String display = QrPayloadCodec.formatDateTimeDisplay(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            FeedbackHelper.lightTap();
            final DateTime? picked = await AppPickers.pickDateTime(
              context,
              initial: value,
            );
            if (picked != null) {
              onChanged(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.border),
            ),
            child: Row(
              children: <Widget>[
                AppIcon(
                  AppGlyph.calendar,
                  size: 14,
                  color: tokens.accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    display.isEmpty ? 'Select date & time' : display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          display.isEmpty ? FontWeight.w500 : FontWeight.w600,
                      color:
                          display.isEmpty ? tokens.textMuted : tokens.textPrimary,
                    ),
                  ),
                ),
                if (value != null)
                  GestureDetector(
                    onTap: () {
                      FeedbackHelper.selection();
                      onChanged(null);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: AppIcon(
                        AppGlyph.x,
                        size: 13,
                        color: tokens.textMuted,
                      ),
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
