import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/note_models.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';
import '../utils/note_evaluators.dart';
import 'app_icon.dart';
import 'tactile_motion.dart';

class VaultModals {
  const VaultModals._();

  static Future<void> showPinUnlockModal({
    required BuildContext context,
    required AppThemeTokens tokens,
    required NoteItem note,
    required String expectedPin,
    required bool Function(String noteId, String pin) onVerify,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Unlock Vault Modal',
      barrierColor: Colors.black.withValues(alpha: 0.62),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogCtx, _, __) {
        return _PinUnlockDialogContent(
          tokens: tokens,
          note: note,
          expectedPin: expectedPin,
          onVerify: onVerify,
        );
      },
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Future<void> showPinSettingsModal({
    required BuildContext context,
    required AppThemeTokens tokens,
    required String currentPin,
    required ValueChanged<String> onSavePin,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Vault PIN Settings',
      barrierColor: Colors.black.withValues(alpha: 0.62),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogCtx, _, __) {
        return _PinSettingsDialogContent(
          tokens: tokens,
          currentPin: currentPin,
          onSavePin: onSavePin,
        );
      },
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Future<void> showQuickTemplatesSheet({
    required BuildContext context,
    required AppThemeTokens tokens,
    required ValueChanged<QuickTemplate> onSelectTemplate,
  }) async {
    FeedbackService.selection();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Templates',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Start structured notes in one tap',
                            style: TextStyle(
                              fontSize: 12,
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
                const SizedBox(height: 12),
                ...SeedNotesData.quickTemplates.map((tpl) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TactileScaleButton(
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        onSelectTemplate(tpl);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tokens.surfaceElevated,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: tokens.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tpl.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    tpl.desc,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.accentSoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tpl.tag.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.accentText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> showStatsModal({
    required BuildContext context,
    required AppThemeTokens tokens,
    required DocumentStats stats,
  }) async {
    FeedbackService.selection();
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Document Statistics',
      barrierColor: Colors.black.withValues(alpha: 0.60),
      transitionDuration: const Duration(milliseconds: 190),
      pageBuilder: (dialogCtx, _, __) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 300,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: tokens.headerBg,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: tokens.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Document Statistics',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                      HeaderIconButton(
                        tooltip: 'Close',
                        onTap: () => Navigator.of(dialogCtx).pop(),
                        icon: AppIcon(
                          AppGlyph.x,
                          size: 16,
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          value: '${stats.words}',
                          label: 'Words',
                          bg: tokens.accentSoft,
                          valueColor: tokens.accentText,
                          labelColor: tokens.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.chars}',
                          label: 'Chars',
                          bg: tokens.surfaceSubtle,
                          valueColor: tokens.textPrimary,
                          labelColor: tokens.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.readMin}m',
                          label: 'Read Time',
                          bg: tokens.skySoft,
                          valueColor: tokens.skyText,
                          labelColor: tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color bg;
  final Color valueColor;
  final Color labelColor;

  const _StatTile({
    required this.value,
    required this.label,
    required this.bg,
    required this.valueColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinUnlockDialogContent extends StatefulWidget {
  final AppThemeTokens tokens;
  final NoteItem note;
  final String expectedPin;
  final bool Function(String noteId, String pin) onVerify;

  const _PinUnlockDialogContent({
    required this.tokens,
    required this.note,
    required this.expectedPin,
    required this.onVerify,
  });

  @override
  State<_PinUnlockDialogContent> createState() =>
      _PinUnlockDialogContentState();
}

class _PinUnlockDialogContentState extends State<_PinUnlockDialogContent> {
  final TextEditingController _pinController = TextEditingController();
  String _error = '';

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = widget.onVerify(widget.note.id, _pinController.text);
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _error = 'Incorrect PIN. Please try again.';
        _pinController.clear();
      });
    }
  }

  void _pressKey(String key) {
    FeedbackService.mediumImpact();
    setState(() {
      _error = '';
      if (key == 'Clear') {
        _pinController.clear();
      } else if (key == '⌫') {
        final cur = _pinController.text;
        if (cur.isNotEmpty) {
          _pinController.text = cur.substring(0, cur.length - 1);
        }
      } else if (_pinController.text.length < 4) {
        _pinController.text = '${_pinController.text}$key';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'Clear', '0', '⌫'];
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 16,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 330,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.headerBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: t.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.amberSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppGlyph.lock,
                        size: 20,
                        color: t.amberText,
                      ),
                    ),
                    HeaderIconButton(
                      tooltip: 'Close',
                      onTap: () => Navigator.of(context).pop(),
                      icon: AppIcon(
                        AppGlyph.x,
                        size: 16,
                        color: t.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Unlock Vault Note',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.note.title.isEmpty ? 'Protected Note' : widget.note.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: t.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  obscuringCharacter: '•',
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) {
                    if (_error.isNotEmpty) setState(() => _error = '');
                  },
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 12,
                    color: t.textPrimary,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••',
                    hintStyle: TextStyle(
                      letterSpacing: 12,
                      color: t.textMuted.withValues(alpha: 0.55),
                    ),
                    filled: true,
                    fillColor: t.scaffoldBg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.accent, width: 1.5),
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
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    mainAxisExtent: 40,
                  ),
                  itemBuilder: (_, idx) {
                    final key = keys[idx];
                    return TactileScaleButton(
                      pressedScale: 0.94,
                      onTap: () => _pressKey(key),
                      child: Container(
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          key,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TactileScaleButton(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TactileScaleButton(
                        onTap: _submit,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Unlock',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.onAccent,
                            ),
                          ),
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
    );
  }
}

class _PinSettingsDialogContent extends StatefulWidget {
  final AppThemeTokens tokens;
  final String currentPin;
  final ValueChanged<String> onSavePin;

  const _PinSettingsDialogContent({
    required this.tokens,
    required this.currentPin,
    required this.onSavePin,
  });

  @override
  State<_PinSettingsDialogContent> createState() =>
      _PinSettingsDialogContentState();
}

class _PinSettingsDialogContentState extends State<_PinSettingsDialogContent> {
  final TextEditingController _oldPinController = TextEditingController();
  final TextEditingController _controller = TextEditingController();
  String _error = '';

  @override
  void dispose() {
    _oldPinController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (widget.currentPin.isNotEmpty) {
      final oldCleaned = _oldPinController.text.replaceAll(RegExp(r'\D'), '');
      if (oldCleaned != widget.currentPin) {
        FeedbackService.error();
        setState(() => _error = 'Current PIN is incorrect.');
        return;
      }
    }
    final cleaned = _controller.text.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 4) {
      FeedbackService.error();
      setState(() => _error = 'Vault PIN must be exactly 4 digits.');
      return;
    }
    widget.onSavePin(cleaned);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 16,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.headerBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: t.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppGlyph.shieldCheck,
                        size: 20,
                        color: t.accentText,
                      ),
                    ),
                    HeaderIconButton(
                      tooltip: 'Close',
                      onTap: () => Navigator.of(context).pop(),
                      icon: AppIcon(
                        AppGlyph.x,
                        size: 16,
                        color: t.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Vault PIN Settings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: t.textMuted,
                    ),
                    children: [
                      TextSpan(
                        text: widget.currentPin.isEmpty
                            ? 'First-time setup: create a new 4-digit Vault PIN'
                            : 'A 4-digit Vault PIN is currently active',
                      ),
                      const TextSpan(
                        text: '. Locked notes automatically re-lock when closed.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (widget.currentPin.isNotEmpty) ...[
                  Text(
                    'CURRENT 4-DIGIT PIN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: t.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _oldPinController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) {
                      if (_error.isNotEmpty) setState(() => _error = '');
                    },
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 10,
                      color: t.textPrimary,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '••••',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        letterSpacing: 6,
                        color: t.textMuted.withValues(alpha: 0.6),
                      ),
                      filled: true,
                      fillColor: t.scaffoldBg,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: t.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: t.accent, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  'SET NEW 4-DIGIT PIN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: t.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) {
                    if (_error.isNotEmpty) setState(() => _error = '');
                  },
                  onSubmitted: (_) => _save(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 10,
                    color: t.textPrimary,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'e.g. 5678',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      letterSpacing: 2,
                      color: t.textMuted.withValues(alpha: 0.6),
                    ),
                    filled: true,
                    fillColor: t.scaffoldBg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.accent, width: 1.5),
                    ),
                  ),
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TactileScaleButton(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Close',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TactileScaleButton(
                        onTap: _save,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Save PIN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.onAccent,
                            ),
                          ),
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
    );
  }
}
