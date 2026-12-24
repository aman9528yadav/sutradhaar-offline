
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../engine/date_calc_engine.dart';
import '../models/date_calc_models.dart';
import '../utils/date_calc_utils.dart';

// --- Lucide Icon with CustomPaint Fallback ---
class AppIcon extends StatelessWidget {
  final AppIconName name;
  final double size;
  final Color color;

  const AppIcon({
    super.key,
    required this.name,
    required this.color,
    this.size = 16,
  });

  IconData? _lucideData() {
    try {
      switch (name) {
        case AppIconName.calendar:
          return LucideIcons.calendar;
        case AppIconName.plusMinus:
          return LucideIcons.circlePlus;
        case AppIconName.diff:
          return LucideIcons.arrowLeftRight;
        case AppIconName.plan:
          return LucideIcons.squareCheck;
        case AppIconName.plus:
          return LucideIcons.plus;
        case AppIconName.minus:
          return LucideIcons.minus;
        case AppIconName.copy:
          return LucideIcons.copy;
        case AppIconName.reset:
          return LucideIcons.rotateCcw;
        case AppIconName.swap:
          return LucideIcons.repeat;
        case AppIconName.briefcase:
          return LucideIcons.briefcase;
        case AppIconName.history:
          return LucideIcons.history;
        case AppIconName.chain:
          return LucideIcons.link2;
        case AppIconName.bookmark:
          return LucideIcons.bookmark;
        case AppIconName.cake:
          return LucideIcons.cake;
        case AppIconName.trash:
          return LucideIcons.trash2;
        case AppIconName.check:
          return LucideIcons.check;
        case AppIconName.download:
          return LucideIcons.download;
        case AppIconName.close:
          return LucideIcons.x;
        case AppIconName.arrowLeft:
          return LucideIcons.arrowLeft;
        case AppIconName.sparkles:
          return LucideIcons.sparkles;
        case AppIconName.share:
          return LucideIcons.share2;
        case AppIconName.chevronLeft:
          return LucideIcons.chevronLeft;
        case AppIconName.chevronRight:
          return LucideIcons.chevronRight;
        case AppIconName.eye:
          return LucideIcons.eye;
        case AppIconName.users:
          return LucideIcons.users;
        case AppIconName.sliders:
          return LucideIcons.slidersHorizontal;
        case AppIconName.moreHorizontal:
          return LucideIcons.ellipsis;
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconData = _lucideData();
    if (iconData != null) {
      return Icon(
        iconData,
        size: size,
        color: color,
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FallbackGlyphPainter(name: name, color: color),
      ),
    );
  }
}

class _FallbackGlyphPainter extends CustomPainter {
  final AppIconName name;
  final Color color;

  const _FallbackGlyphPainter({required this.name, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = (size.width * 0.1).clamp(1.4, 2.4)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (name) {
      case AppIconName.plus:
        canvas.drawLine(Offset(w * 0.5, h * 0.2), Offset(w * 0.5, h * 0.8), paint);
        canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.8, h * 0.5), paint);
        break;
      case AppIconName.minus:
        canvas.drawLine(Offset(w * 0.2, h * 0.5), Offset(w * 0.8, h * 0.5), paint);
        break;
      case AppIconName.check:
        final path = Path()
          ..moveTo(w * 0.2, h * 0.52)
          ..lineTo(w * 0.42, h * 0.74)
          ..lineTo(w * 0.82, h * 0.28);
        canvas.drawPath(path, paint);
        break;
      case AppIconName.close:
        canvas.drawLine(Offset(w * 0.25, h * 0.25), Offset(w * 0.75, h * 0.75), paint);
        canvas.drawLine(Offset(w * 0.75, h * 0.25), Offset(w * 0.25, h * 0.75), paint);
        break;
      case AppIconName.arrowLeft:
      case AppIconName.chevronLeft:
        final path = Path()
          ..moveTo(w * 0.62, h * 0.22)
          ..lineTo(w * 0.34, h * 0.5)
          ..lineTo(w * 0.62, h * 0.78);
        canvas.drawPath(path, paint);
        if (name == AppIconName.arrowLeft) {
          canvas.drawLine(Offset(w * 0.34, h * 0.5), Offset(w * 0.82, h * 0.5), paint);
        }
        break;
      case AppIconName.chevronRight:
        final path = Path()
          ..moveTo(w * 0.38, h * 0.22)
          ..lineTo(w * 0.66, h * 0.5)
          ..lineTo(w * 0.38, h * 0.78);
        canvas.drawPath(path, paint);
        break;
      case AppIconName.moreHorizontal:
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(w * 0.22, h * 0.5), w * 0.07, dotPaint);
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.07, dotPaint);
        canvas.drawCircle(Offset(w * 0.78, h * 0.5), w * 0.07, dotPaint);
        break;
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.68),
            Radius.circular(w * 0.14),
          ),
          paint,
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.12, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackGlyphPainter oldDelegate) {
    return oldDelegate.name != name || oldDelegate.color != color;
  }
}

// --- Themed Calendar Picker Dialog ---
class PrecisionCalendarDialog extends StatefulWidget {
  final String label;
  final String initialIso;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const PrecisionCalendarDialog({
    super.key,
    required this.label,
    required this.initialIso,
    required this.dateFormat,
    required this.tokens,
  });

  static Future<String?> show({
    required BuildContext context,
    required String label,
    required String initialIso,
    required DateDisplayFormat dateFormat,
    required DateCalcColorTokens tokens,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => PrecisionCalendarDialog(
        label: label,
        initialIso: initialIso,
        dateFormat: dateFormat,
        tokens: tokens,
      ),
    );
  }

  @override
  State<PrecisionCalendarDialog> createState() => _PrecisionCalendarDialogState();
}

class _PrecisionCalendarDialogState extends State<PrecisionCalendarDialog> {
  late DateTime _selectedDate;
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.initialIso));
    _viewYear = _selectedDate.year;
    _viewMonth = _selectedDate.month;
  }

  void _shiftMonth(int delta) {
    FeedbackService.selection();
    final target = DateTime(_viewYear, _viewMonth + delta, 1);
    setState(() {
      _viewYear = target.year;
      _viewMonth = target.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final firstWeekdayMonBased = DateTime(_viewYear, _viewMonth, 1).weekday;
    final leadingBlanks = firstWeekdayMonBased % 7;
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;

    final cells = <DateTime?>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_viewYear, _viewMonth, d));
    }

    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: t.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label.toUpperCase(),
                      style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateCalcEngine.formatDateByPref(DateCalcEngine.toIsoDate(_selectedDate), widget.dateFormat)} · ${DateCalcEngine.weekdayShort(_selectedDate)}',
                      style: TextStyle(fontSize: 14, color: t.textPrimary),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    FeedbackService.selection();
                    Navigator.of(context).pop(null);
                  },
                  icon: AppIcon(name: AppIconName.close, size: 18, color: t.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => _shiftMonth(-1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: AppIcon(name: AppIconName.chevronLeft, size: 16, color: t.textSecondary),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    FeedbackService.selection();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(1900, 1, 1),
                      lastDate: DateTime(2100, 12, 31),
                      builder: (ctx, child) {
                        return Theme(
                          data: DateCalcTheme.buildMaterialTheme(
                            t,
                            t.outerBg.computeLuminance() < 0.2 ? AppearanceMode.dark : AppearanceMode.light,
                          ),
                          child: child ?? const SizedBox.shrink(),
                        );
                      },
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        _selectedDate = DateCalcEngine.dateOnly(picked);
                        _viewYear = _selectedDate.year;
                        _viewMonth = _selectedDate.month;
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      '${DateCalcEngine.monthsFull[_viewMonth - 1]} $_viewYear',
                      style: TextStyle(fontSize: 13, color: t.textPrimary),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _shiftMonth(1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: t.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: AppIcon(name: AppIconName.chevronRight, size: 16, color: t.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((d) {
                return Expanded(
                  child: Center(
                    child: Text(d, style: TextStyle(fontSize: 10, color: t.textMuted)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cells.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, idx) {
                final cell = cells[idx];
                if (cell == null) return const SizedBox.shrink();
                final isSelected = cell.year == _selectedDate.year &&
                    cell.month == _selectedDate.month &&
                    cell.day == _selectedDate.day;
                final isTodayRef = DateCalcEngine.toIsoDate(cell) == DateCalcEngine.todayIso;

                return InkWell(
                  onTap: () {
                    FeedbackService.selection();
                    setState(() {
                      _selectedDate = cell;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? t.accent
                          : isTodayRef
                              ? t.accentSoft
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isTodayRef && !isSelected ? Border.all(color: t.accent) : null,
                    ),
                    child: Center(
                      child: Text(
                        '${cell.day}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? t.surface
                              : isTodayRef
                                  ? t.accentText
                                  : t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FeedbackService.selection();
                      final ref = DateCalcEngine.parseIsoDate(DateCalcEngine.todayIso);
                      setState(() {
                        _selectedDate = ref;
                        _viewYear = ref.year;
                        _viewMonth = ref.month;
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: t.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: t.border),
                      ),
                      child: Center(
                        child: Text(
                          'Today (${DateTime.now().day.toString().padLeft(2, '0')} ${DateCalcEngine.monthsShort[DateTime.now().month - 1]})',
                          style: TextStyle(fontSize: 11, color: t.accentText),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FeedbackService.actionConfirm();
                      Navigator.of(context).pop(DateCalcEngine.toIsoDate(_selectedDate));
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('Apply Date', style: TextStyle(fontSize: 12, color: t.surface)),
                      ),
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

// --- Precision Inputs & Mini Calendar Preview ---
class PrecisionDateField extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChange;
  final VoidCallback? onToday;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const PrecisionDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChange,
    this.onToday,
    required this.dateFormat,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final dateObj = DateCalcEngine.parseIsoDate(value);
    final weekdayShort = DateCalcEngine.weekdayShort(dateObj).toUpperCase();
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: t.textMuted, letterSpacing: 0.7),
              ),
            ),
            const SizedBox(width: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MicroStepperChip(
                  label: '-1d',
                  bgColor: t.surfaceAlt,
                  textColor: t.textSecondary,
                  disableAnim: disableAnim,
                  onTap: () {
                    FeedbackService.tapLight();
                    onChange(DateCalcEngine.shiftIsoDateByDays(value, -1));
                  },
                ),
                if (onToday != null) ...[
                  const SizedBox(width: 6),
                  _MicroStepperChip(
                    label: 'TODAY',
                    bgColor: t.accentSoft,
                    textColor: t.accentText,
                    disableAnim: disableAnim,
                    onTap: () {
                      FeedbackService.selection();
                      onToday!.call();
                    },
                  ),
                ],
                const SizedBox(width: 6),
                _MicroStepperChip(
                  label: '+1d',
                  bgColor: t.surfaceAlt,
                  textColor: t.textSecondary,
                  disableAnim: disableAnim,
                  onTap: () {
                    FeedbackService.tapLight();
                    onChange(DateCalcEngine.shiftIsoDateByDays(value, 1));
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            FeedbackService.selection();
            final picked = await PrecisionCalendarDialog.show(
              context: context,
              label: label,
              initialIso: value,
              dateFormat: dateFormat,
              tokens: t,
            );
            if (picked != null && picked.isNotEmpty) {
              onChange(picked);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: disableAnim ? Duration.zero : const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AppIcon(name: AppIconName.calendar, size: 16, color: t.accent),
                    const SizedBox(width: 10),
                    Text(
                      DateCalcEngine.formatDateByPref(value, dateFormat),
                      style: TextStyle(fontSize: 15, color: t.textPrimary, letterSpacing: -0.2),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: t.borderSoft),
                  ),
                  child: Text(
                    weekdayShort,
                    style: TextStyle(fontSize: 10, color: t.textSecondary),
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

class _MicroStepperChip extends StatefulWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final bool disableAnim;
  final VoidCallback onTap;

  const _MicroStepperChip({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.disableAnim,
    required this.onTap,
  });

  @override
  State<_MicroStepperChip> createState() => _MicroStepperChipState();
}

class _MicroStepperChipState extends State<_MicroStepperChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: widget.disableAnim ? 1.0 : (_pressed ? 0.95 : 1.0),
        duration: widget.disableAnim ? Duration.zero : const Duration(milliseconds: 100),
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: widget.bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(fontSize: 11, color: widget.textColor),
            ),
          ),
        ),
      ),
    );
  }
}

class PrecisionDialBox extends StatefulWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChange;
  final DateCalcColorTokens tokens;

  const PrecisionDialBox({
    super.key,
    required this.label,
    required this.value,
    required this.onChange,
    required this.tokens,
  });

  @override
  State<PrecisionDialBox> createState() => _PrecisionDialBoxState();
}

class _PrecisionDialBoxState extends State<PrecisionDialBox> {
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: '${widget.value}');
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant PrecisionDialBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.value != widget.value) {
      _textController.text = '${widget.value}';
    }
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _textController.text = '${widget.value}';
      _textController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _textController.text.length,
      );
    } else {
      _textController.text = '${widget.value}';
    }
    setState(() {});
  }

  void _handleTextChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final num = digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0).clamp(0, 9999);
    widget.onChange(num);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        final next = (widget.value + 1).clamp(0, 9999);
        widget.onChange(next);
        _textController.text = '$next';
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        final next = (widget.value - 1).clamp(0, 9999);
        widget.onChange(next);
        _textController.text = '$next';
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isActive = widget.value > 0;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Text(
          widget.label.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: t.textMuted, letterSpacing: 0.9),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: disableAnim ? Duration.zero : const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? t.accentSoft : t.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? t.accent : t.border),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => widget.onChange((widget.value + 1).clamp(0, 9999)),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Center(
                    child: AppIcon(name: AppIconName.plus, size: 14, color: t.textSecondary),
                  ),
                ),
              ),
              Focus(
                onKeyEvent: _handleKeyEvent,
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: _handleTextChanged,
                  style: TextStyle(
                    fontSize: 17,
                    color: isActive ? t.accentText : t.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Opacity(
                opacity: widget.value == 0 ? 0.25 : 1.0,
                child: InkWell(
                  onTap: widget.value == 0
                      ? null
                      : () => widget.onChange((widget.value - 1).clamp(0, 9999)),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 34),
                    child: Center(
                      child: AppIcon(name: AppIconName.minus, size: 14, color: t.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MiniCalendarPreview extends StatefulWidget {
  final String startIso;
  final String endIso;
  final WeekendRule weekendRule;
  final Set<String> activeHolidaySet;
  final bool excludeNonWorking;
  final DateDisplayFormat dateFormat;
  final DateCalcColorTokens tokens;

  const MiniCalendarPreview({
    super.key,
    required this.startIso,
    required this.endIso,
    required this.weekendRule,
    required this.activeHolidaySet,
    required this.excludeNonWorking,
    required this.dateFormat,
    required this.tokens,
  });

  @override
  State<MiniCalendarPreview> createState() => _MiniCalendarPreviewState();
}

class _MiniCalendarPreviewState extends State<MiniCalendarPreview> {
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    final endObj = DateCalcEngine.parseIsoDate(widget.endIso);
    _viewYear = endObj.year;
    _viewMonth = endObj.month;
  }

  @override
  void didUpdateWidget(covariant MiniCalendarPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endIso != widget.endIso) {
      final endObj = DateCalcEngine.parseIsoDate(widget.endIso);
      _viewYear = endObj.year;
      _viewMonth = endObj.month;
    }
  }

  void _shiftViewMonth(int delta) {
    FeedbackService.selection();
    final d = DateTime(_viewYear, _viewMonth + delta, 1);
    setState(() {
      _viewYear = d.year;
      _viewMonth = d.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final startObj = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.startIso));
    final endObj = DateCalcEngine.dateOnly(DateCalcEngine.parseIsoDate(widget.endIso));

    final minDate = endObj.isBefore(startObj) ? endObj : startObj;
    final maxDate = endObj.isBefore(startObj) ? startObj : endObj;

    final firstWeekdayMonBased = DateTime(_viewYear, _viewMonth, 1).weekday;
    final leadingBlanks = firstWeekdayMonBased % 7;
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;

    final cells = <DateTime?>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_viewYear, _viewMonth, d));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(color: t.resultBorder, height: 1),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.borderSoft),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'START: ${DateCalcEngine.formatDateByPref(widget.startIso, widget.dateFormat)}',
                      style: TextStyle(fontSize: 10, color: t.textSecondary),
                    ),
                    Text(
                      'TARGET: ${DateCalcEngine.formatDateByPref(widget.endIso, widget.dateFormat)}',
                      style: TextStyle(fontSize: 10, color: t.accentText),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: t.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.accent.withOpacity(0.82),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.textPrimary, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Start', style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Target', style: TextStyle(fontSize: 10, color: t.textMuted)),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 4),
                        Text('Off', style: TextStyle(fontSize: 10, color: t.textMuted)),
                      ],
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() {
                              _viewYear = startObj.year;
                              _viewMonth = startObj.month;
                            });
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.surfaceAlt,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('Start Mo', style: TextStyle(fontSize: 10, color: t.textSecondary)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () {
                            FeedbackService.selection();
                            setState(() {
                              _viewYear = endObj.year;
                              _viewMonth = endObj.month;
                            });
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: t.accentSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('Result Mo', style: TextStyle(fontSize: 10, color: t.accentText)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.borderSoft),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => _shiftViewMonth(-1),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: t.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                        child: Center(
                          child: AppIcon(name: AppIconName.chevronLeft, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                    Text(
                      '${DateCalcEngine.monthsFull[_viewMonth - 1].toUpperCase()} $_viewYear',
                      style: TextStyle(fontSize: 11, color: t.textPrimary, letterSpacing: 0.4),
                    ),
                    InkWell(
                      onTap: () => _shiftViewMonth(1),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: t.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                        child: Center(
                          child: AppIcon(name: AppIconName.chevronRight, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((d) {
                    return Expanded(
                      child: Center(
                        child: Text(d, style: TextStyle(fontSize: 9, color: t.textMuted)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 4),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, idx) {
                    final cell = cells[idx];
                    if (cell == null) return const SizedBox.shrink();
                    final iso = DateCalcEngine.toIsoDate(cell);
                    final isStart = iso == widget.startIso;
                    final isEnd = iso == widget.endIso;
                    final isInSpan = cell.isAfter(minDate) && cell.isBefore(maxDate);
                    final isOff = DateCalcEngine.isNonWorkingDay(cell, widget.weekendRule, widget.activeHolidaySet);

                    Color bg = Colors.transparent;
                    Color fg = t.textPrimary;

                    if (isEnd) {
                      bg = t.accent;
                      fg = t.surface;
                    } else if (isStart) {
                      bg = t.textPrimary;
                      fg = t.surface;
                    } else if (isInSpan && isOff && widget.excludeNonWorking) {
                      bg = t.accentSoft;
                      fg = t.accentText;
                    } else if (isInSpan) {
                      bg = t.accentSoft;
                      fg = t.accentText;
                    } else if (isOff) {
                      bg = t.surfaceAlt;
                      fg = t.textMuted;
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text('${cell.day}', style: TextStyle(fontSize: 11, color: fg)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
