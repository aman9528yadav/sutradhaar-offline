import 'package:flutter/material.dart';
import '../models/credential.dart';
import '../services/feedback_service.dart';
import '../services/security_engine.dart';
import '../state/vault_controller.dart';
import '../theme/vault_tokens.dart';
import 'pressable_scale.dart';
import 'vault_icon.dart';

class CredentialFormSheet extends StatefulWidget {
  final VaultController controller;
  final Credential? editingEntry;
  final String? prefilledPassword;

  const CredentialFormSheet({
    super.key,
    required this.controller,
    this.editingEntry,
    this.prefilledPassword,
  });

  static Future<void> show(
    BuildContext context, {
    required VaultController controller,
    Credential? editingEntry,
    String? prefilledPassword,
  }) {
    final tokens = VaultTokens.of(context);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tokens.textPrimary.withValues(alpha: 0.45),
      transitionAnimationController: reduceMotion
          ? AnimationController(vsync: Navigator.of(context), duration: Duration.zero)
          : null,
      builder: (ctx) {
        return CredentialFormSheet(
          controller: controller,
          editingEntry: editingEntry,
          prefilledPassword: prefilledPassword,
        );
      },
    );
  }

  @override
  State<CredentialFormSheet> createState() => _CredentialFormSheetState();
}

class _CredentialFormSheetState extends State<CredentialFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _userCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _totpCtrl;
  late final TextEditingController _websiteCtrl;
  late final TextEditingController _notesCtrl;

  late String _category;
  late bool _isFavorite;
  bool _showPassword = false;
  bool _confirmDelete = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final entry = widget.editingEntry;
    final initialPassword = entry?.password ??
        (widget.prefilledPassword != null && widget.prefilledPassword!.isNotEmpty
            ? widget.prefilledPassword!
            : SecurityEngine.generateSecurePassword(
                length: 16,
                uppercase: true,
                lowercase: true,
                numbers: true,
                symbols: true,
              ));

    _titleCtrl = TextEditingController(text: entry?.title ?? '');
    _userCtrl = TextEditingController(text: entry?.username ?? '');
    _passwordCtrl = TextEditingController(text: initialPassword);
    _totpCtrl = TextEditingController(text: entry?.totpSecret ?? '');
    _websiteCtrl = TextEditingController(text: entry?.website ?? '');
    _notesCtrl = TextEditingController(text: entry?.notes ?? '');
    _category = entry?.category ?? 'Apps';
    _isFavorite = entry?.isFavorite ?? false;

    _passwordCtrl.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _passwordCtrl.removeListener(_onFieldChanged);
    _titleCtrl.dispose();
    _userCtrl.dispose();
    _passwordCtrl.dispose();
    _totpCtrl.dispose();
    _websiteCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _handleSave() {
    final String title = _titleCtrl.text.trim();
    final String user = _userCtrl.text.trim();
    final String pass = _passwordCtrl.text.trim();

    if (title.isEmpty) {
      FeedbackService.warning();
      setState(() => _formError = 'Please enter a service or account title.');
      return;
    }
    if (user.isEmpty) {
      FeedbackService.warning();
      setState(() => _formError = 'Please enter a username or email.');
      return;
    }
    if (pass.length < 4) {
      FeedbackService.warning();
      setState(() => _formError = 'Password or PIN must be at least 4 characters long.');
      return;
    }

    setState(() => _formError = null);
    widget.controller.saveCredential(
      existing: widget.editingEntry,
      title: title,
      username: user,
      password: pass,
      totpSecret: _totpCtrl.text,
      website: _websiteCtrl.text,
      category: _category,
      isFavorite: _isFavorite,
      notes: _notesCtrl.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final double viewInsetBottom = MediaQuery.of(context).viewInsets.bottom;
    final double safeBottom = MediaQuery.of(context).padding.bottom;
    final strength = SecurityEngine.evaluatePasswordStrength(_passwordCtrl.text);
    final bool isEditing = widget.editingEntry != null;
    final history = widget.editingEntry?.passwordHistory ?? const <PasswordHistoryEntry>[];

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetBottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: tokens.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: tokens.textPrimary.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + safeBottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: tokens.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Edit Credential' : 'Add New Credential',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEditing
                              ? 'Last updated ${widget.editingEntry!.updatedAt}'
                              : 'Store a login, 2FA secret, or 4-digit PIN',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PressableScale(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() => _isFavorite = !_isFavorite);
                    },
                    pressedScale: 0.92,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tokens.surfaceHover,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: VaultIcon(
                        name: 'star',
                        size: 16,
                        color: _isFavorite ? tokens.starFill : tokens.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PressableScale(
                    onTap: () => Navigator.of(context).pop(),
                    pressedScale: 0.92,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tokens.surfaceHover,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: VaultIcon(
                        name: 'x',
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: tokens.borderSubtle),
              const SizedBox(height: 12),

              if (_formError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: tokens.dangerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tokens.dangerBorder, width: 1),
                  ),
                  child: Text(
                    _formError!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.dangerText,
                    ),
                  ),
                ),
              ],

              _FieldLabel(text: 'Title / Service *', color: tokens.textSecondary),
              const SizedBox(height: 4),
              TextField(
                controller: _titleCtrl,
                textInputAction: TextInputAction.next,
                style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                decoration: _inputDecoration(tokens, hint: 'e.g., CloudDrive Pro'),
              ),
              const SizedBox(height: 12),

              _FieldLabel(text: 'Username / Email *', color: tokens.textSecondary),
              const SizedBox(height: 4),
              TextField(
                controller: _userCtrl,
                textInputAction: TextInputAction.next,
                style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                decoration: _inputDecoration(tokens, hint: 'name@example.com'),
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FieldLabel(text: 'Password / PIN *', color: tokens.textSecondary),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          FeedbackService.lightTap();
                          _passwordCtrl.text = SecurityEngine.generateSecurePassword(
                            length: 4,
                            uppercase: false,
                            lowercase: false,
                            numbers: true,
                            symbols: false,
                          );
                        },
                        child: Text(
                          '4-Digit PIN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.successText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          FeedbackService.lightTap();
                          _passwordCtrl.text = SecurityEngine.generateSecurePassword(
                            length: 16,
                            uppercase: true,
                            lowercase: true,
                            numbers: true,
                            symbols: true,
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            VaultIcon(name: 'refreshCw', size: 12, color: tokens.accent),
                            const SizedBox(width: 4),
                            Text(
                              'Generate',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: tokens.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _passwordCtrl,
                obscureText: !_showPassword,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: tokens.textPrimary,
                ),
                decoration: _inputDecoration(
                  tokens,
                  hint: 'Enter or generate password (min 4)',
                  suffixIcon: IconButton(
                    onPressed: () {
                      FeedbackService.selection();
                      setState(() => _showPassword = !_showPassword);
                    },
                    icon: VaultIcon(
                      name: _showPassword ? 'eyeOff' : 'eye',
                      size: 16,
                      color: tokens.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Strength: ${strength.label}',
                    style: TextStyle(fontSize: 10, color: tokens.textMuted),
                  ),
                  Text(
                    '${_passwordCtrl.text.length} chars',
                    style: TextStyle(fontSize: 10, color: tokens.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      VaultIcon(name: 'timer', size: 12, color: tokens.accent),
                      const SizedBox(width: 4),
                      _FieldLabel(
                        text: '2FA Authenticator Key (Optional)',
                        color: tokens.textSecondary,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      FeedbackService.lightTap();
                      _totpCtrl.text = SecurityEngine.generateSecurePassword(
                        length: 16,
                        uppercase: true,
                        lowercase: false,
                        numbers: false,
                        symbols: false,
                      );
                    },
                    child: Text(
                      'Generate Key',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tokens.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _totpCtrl,
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: tokens.textPrimary,
                ),
                decoration: _inputDecoration(tokens, hint: 'e.g., JBSWY3DPEHPK3PXP'),
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(text: 'Category', color: tokens.textSecondary),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: tokens.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: tokens.border, width: 1),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _category,
                              isExpanded: true,
                              dropdownColor: tokens.surface,
                              style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: tokens.textMuted,
                              ),
                              items: kFormCategories
                                  .map(
                                    (cat) => DropdownMenuItem<String>(
                                      value: cat,
                                      child: Text(cat),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                FeedbackService.selection();
                                setState(() => _category = value);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel(text: 'Website / App', color: tokens.textSecondary),
                        const SizedBox(height: 4),
                        TextField(
                          controller: _websiteCtrl,
                          style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                          decoration: _inputDecoration(
                            tokens,
                            hint: 'app.example.com',
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(left: 10, right: 4),
                              child: VaultIcon(
                                name: 'globe',
                                size: 14,
                                color: tokens.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  VaultIcon(name: 'fileText', size: 12, color: tokens.textMuted),
                  const SizedBox(width: 4),
                  _FieldLabel(text: 'Notes', color: tokens.textSecondary),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                style: TextStyle(fontSize: 12, color: tokens.textPrimary),
                decoration: _inputDecoration(
                  tokens,
                  hint: 'Optional recovery codes or account details...',
                ),
              ),

              if (history.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tokens.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tokens.border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VaultIcon(name: 'history', size: 14, color: tokens.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Previous Passwords (${history.length})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...history.map(
                        (item) => Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: tokens.border, width: 1),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.password,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.changedAt,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: tokens.textMuted,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => widget.controller.copyToClipboard(
                                  item.password,
                                  'previous password',
                                ),
                                child: Text(
                                  'Copy',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: PressableScale(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: tokens.surfaceHover,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: PressableScale(
                      onTap: _handleSave,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: tokens.accent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          isEditing ? 'Save Changes' : 'Save to Vault',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (isEditing) ...[
                const SizedBox(height: 12),
                Divider(height: 1, color: tokens.borderSubtle),
                const SizedBox(height: 10),
                if (!_confirmDelete)
                  PressableScale(
                    onTap: () {
                      FeedbackService.selection();
                      setState(() => _confirmDelete = true);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VaultIcon(name: 'trash2', size: 14, color: tokens.dangerText),
                          const SizedBox(width: 6),
                          Text(
                            'Delete Credential',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.dangerText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tokens.dangerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.dangerBorder, width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Remove this login?',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tokens.dangerText,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _confirmDelete = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: tokens.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: tokens.border, width: 1),
                            ),
                            child: Text(
                              'Keep',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            widget.controller.deleteCredential(widget.editingEntry!);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: tokens.dangerBar,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Confirm Delete',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: tokens.onAccent,
                              ),
                            ),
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
    );
  }

  InputDecoration _inputDecoration(
    VaultTokens tokens, {
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
      filled: true,
      fillColor: tokens.surfaceSubtle,
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIcon == null
          ? null
          : const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: tokens.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: tokens.accent, width: 1.5),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _FieldLabel({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}
