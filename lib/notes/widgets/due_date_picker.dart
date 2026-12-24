import 'package:flutter/material.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'tactile_motion.dart';

class DueDatePickerSheet {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Due Today';
    if (diff == 1) return 'Due Tomorrow';
    return 'Due ${_months[date.month - 1]} ${date.day}';
  }

  static Future<String?> pickDueLabel({
    required BuildContext context,
    required AppThemeTokens tokens,
    required String currentLabel,
  }) async {
    FeedbackService.selection();
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: tokens.headerBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: tokens.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: tokens.skySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppGlyph.calendar,
                        size: 18,
                        color: tokens.skyText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Due Date & Countdown',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                          Text(
                            'Select a quick preset or pick a calendar date',
                            style: TextStyle(
                              fontSize: 11,
                              color: tokens.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    HeaderIconButton(
                      tooltip: 'Close',
                      onTap: () => Navigator.of(sheetCtx).pop(),
                      icon: AppIcon(
                        AppGlyph.x,
                        size: 16,
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PresetChip(
                      label: 'Due Tomorrow',
                      tokens: tokens,
                      selected: currentLabel == 'Due Tomorrow',
                      onTap: () {
                        FeedbackService.mediumImpact();
                        Navigator.of(sheetCtx).pop('Due Tomorrow');
                      },
                    ),
                    _PresetChip(
                      label: 'Exam in 6d',
                      tokens: tokens,
                      selected: currentLabel == 'Exam in 6d',
                      onTap: () {
                        FeedbackService.mediumImpact();
                        Navigator.of(sheetCtx).pop('Exam in 6d');
                      },
                    ),
                    _PresetChip(
                      label: 'Due Next Week',
                      tokens: tokens,
                      selected: currentLabel == 'Due Next Week',
                      onTap: () {
                        FeedbackService.mediumImpact();
                        Navigator.of(sheetCtx).pop('Due Next Week');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TactileScaleButton(
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: sheetCtx,
                      initialDate: now.add(const Duration(days: 1)),
                      firstDate: now.subtract(const Duration(days: 365)),
                      lastDate: now.add(const Duration(days: 3650)),
                      builder: (ctx, child) {
                        return Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: tokens.isDark
                                ? ColorScheme.dark(
                                    primary: tokens.accent,
                                    onPrimary: tokens.onAccent,
                                    surface: tokens.surfaceElevated,
                                    onSurface: tokens.textPrimary,
                                  )
                                : ColorScheme.light(
                                    primary: tokens.accent,
                                    onPrimary: tokens.onAccent,
                                    surface: tokens.surfaceElevated,
                                    onSurface: tokens.textPrimary,
                                  ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null && sheetCtx.mounted) {
                      FeedbackService.mediumImpact();
                      Navigator.of(sheetCtx).pop(formatDueDate(picked));
                    }
                  },
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: tokens.accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(
                          AppGlyph.calendar,
                          size: 16,
                          color: tokens.onAccent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Pick Custom Calendar Date',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tokens.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (currentLabel.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TactileScaleButton(
                    onTap: () {
                      FeedbackService.selection();
                      Navigator.of(sheetCtx).pop('');
                    },
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: tokens.dangerSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Clear Due Badge',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final AppThemeTokens tokens;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TactileScaleButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? tokens.accent : tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? tokens.accent : tokens.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? tokens.onAccent : tokens.textPrimary,
          ),
        ),
      ),
    );
  }
}
