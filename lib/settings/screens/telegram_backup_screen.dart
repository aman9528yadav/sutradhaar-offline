import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/backup_catalog.dart';
import '../state/backup_controller.dart';

class TelegramBackupScreen extends StatefulWidget {
  const TelegramBackupScreen({super.key});

  @override
  State<TelegramBackupScreen> createState() => _TelegramBackupScreenState();
}

class _TelegramBackupScreenState extends State<TelegramBackupScreen> {
  final BackupController _controller = BackupController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _askPassword({
    required String title,
    required String subtitle,
    required String actionLabel,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF111827) : Colors.white;
    final bg = isDark ? const Color(0xFF090D16) : const Color(0xFFF6F7FB);
    final border = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final textPrimary = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final textMuted = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    const accent = Color(0xFF10B981);

    final ctrl = TextEditingController();
    bool obscure = true;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: border),
          ),
          title: Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: textMuted)),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                obscureText: obscure,
                autofocus: true,
                style: TextStyle(fontSize: 14, color: textPrimary),
                onSubmitted: (v) => Navigator.of(ctx).pop(v),
                decoration: InputDecoration(
                  hintText: 'Encryption password',
                  hintStyle: TextStyle(fontSize: 13, color: textMuted),
                  prefixIcon: Icon(Icons.lock_outline_rounded, size: 19, color: textMuted),
                  suffixIcon: IconButton(
                    onPressed: () => setDialogState(() => obscure = !obscure),
                    icon: Icon(
                      obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 19,
                      color: textMuted,
                    ),
                  ),
                  filled: true,
                  fillColor: bg,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: accent, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(ctrl.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    // Wait for dialog exit animation before disposing the TextEditingController.
    Future<void>.delayed(const Duration(milliseconds: 400), ctrl.dispose);
    return result;
  }

  Future<({String password, bool merge})?> _askRestoreOptions({
    required String title,
    required String subtitle,
    required bool needsPassword,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF111827) : Colors.white;
    final bg = isDark ? const Color(0xFF090D16) : const Color(0xFFF6F7FB);
    final border = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final textPrimary = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final textMuted = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    const accent = Color(0xFF10B981);

    final ctrl = TextEditingController();
    bool obscure = true;
    bool merge = false;

    final result = await showDialog<({String password, bool merge})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: border),
          ),
          title: Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: textMuted)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Overwrite all', style: TextStyle(fontSize: 12)),
                      selected: !merge,
                      onSelected: (_) => setDialogState(() => merge = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Merge / Add', style: TextStyle(fontSize: 12)),
                      selected: merge,
                      onSelected: (_) => setDialogState(() => merge = true),
                    ),
                  ),
                ],
              ),
              if (needsPassword) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  obscureText: obscure,
                  style: TextStyle(fontSize: 14, color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Encryption password',
                    hintStyle: TextStyle(fontSize: 13, color: textMuted),
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 19, color: textMuted),
                    suffixIcon: IconButton(
                      onPressed: () => setDialogState(() => obscure = !obscure),
                      icon: Icon(
                        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 19,
                        color: textMuted,
                      ),
                    ),
                    filled: true,
                    fillColor: bg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: accent, width: 1.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop((password: ctrl.text, merge: merge)),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Restore', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), ctrl.dispose);
    return result;
  }

  Future<void> _handleBackup() async {
    String pwd = BackupController.defaultAccountPassword(_controller.currentUserId);
    if (_controller.customPasswordEnabled) {
      final entered = await _askPassword(
        title: 'Encrypt & Back Up',
        subtitle: 'Enter your custom password to encrypt this backup.',
        actionLabel: 'Back up',
      );
      if (entered == null || entered.isEmpty) return;
      pwd = entered;
    }
    await _controller.backupNow(
      botToken: _controller.botToken,
      channelId: _controller.channelId,
      password: pwd,
    );
  }

  Future<void> _handleRestoreEntry(BackupCatalogEntry entry) async {
    final opts = await _askRestoreOptions(
      title: 'Restore Backup',
      subtitle: entry.hasCustomPassword
          ? 'This backup is password-protected. Choose restore mode and enter your password.'
          : 'Choose whether to replace all local data or merge with existing data.',
      needsPassword: entry.hasCustomPassword,
    );
    if (opts == null) return;
    final ok = await _controller.restoreFromTelegram(
      entry: entry,
      password: opts.password,
      merge: opts.merge,
    );
    // Fallback for older backups created before hasCustomPassword was saved.
    if (!ok &&
        !entry.hasCustomPassword &&
        (_controller.statusMessage?.toLowerCase().contains('password') ?? false) &&
        mounted) {
      final retryPwd = await _askPassword(
        title: 'Password Required',
        subtitle: 'This older backup needs its encryption password.',
        actionLabel: 'Restore',
      );
      if (retryPwd == null || retryPwd.isEmpty) return;
      await _controller.restoreFromTelegram(
        entry: entry,
        password: retryPwd,
        merge: opts.merge,
      );
    }
  }

  Future<void> _handleImportFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;
    final opts = await _askRestoreOptions(
      title: 'Import Backup File',
      subtitle: 'Choose whether to overwrite all local data or merge with existing data.',
      needsPassword: true,
    );
    if (opts == null) return;
    final bytes = await File(path).readAsBytes();
    await _controller.restoreFromBytes(
      bytes: bytes,
      password: opts.password,
      merge: opts.merge,
    );
  }

  Future<void> _handleToggleCustomPassword(bool enabled) async {
    if (!enabled) {
      await _controller.setCustomPasswordEnabled(false);
      return;
    }
    final pwd = await _askPassword(
      title: 'Password Protection',
      subtitle: 'Set a custom password/PIN for extra security on backups & restores.',
      actionLabel: 'Enable',
    );
    if (pwd == null || pwd.isEmpty) return;
    await _controller.setCustomPasswordEnabled(true, password: pwd);
  }

  Future<void> _handleToggleAutoBackup(bool enabled) async {
    if (!enabled) {
      await _controller.setAutoBackup(false, password: '');
      return;
    }
    if (!_controller.customPasswordEnabled) {
      await _controller.setAutoBackup(
        true,
        password: BackupController.defaultAccountPassword(_controller.currentUserId),
      );
      return;
    }
    final pwd = await _askPassword(
      title: 'Enable Auto Backup',
      subtitle: 'Enter your encryption password for 24h & sign-out auto backups.',
      actionLabel: 'Enable',
    );
    if (pwd == null || pwd.isEmpty) return;
    await _controller.setAutoBackup(true, password: pwd);
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year} • $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF090D16) : const Color(0xFFF6F7FB);
    final surface = isDark ? const Color(0xFF111827) : Colors.white;
    final border = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final textPrimary = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final textMuted = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    const accent = Color(0xFF10B981);

    final busy = _controller.busy;
    final status = _controller.statusMessage;
    final isErr = _controller.statusIsError;
    final signedIn = _controller.currentUserId.isNotEmpty;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: textPrimary,
        title: const Text(
          'Cloud Backup',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh backups',
            onPressed: busy ? null : _controller.refreshCatalog,
            icon: const Icon(Icons.refresh_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (_controller.transferProgress != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _controller.transferLabel.isNotEmpty
                              ? _controller.transferLabel
                              : 'Transferring...',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${((_controller.transferProgress ?? 0) * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _controller.transferProgress,
                      minHeight: 8,
                      color: accent,
                      backgroundColor: accent.withValues(alpha: 0.16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _controller.cancelTransfer,
                      icon: const Icon(Icons.pause_circle_outline_rounded, size: 17),
                      label: const Text('Pause & Save Checkpoint'),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_controller.hasBackupCheckpoint) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.restore_rounded, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Interrupted Backup Found',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Saved checkpoint at part ${_controller.checkpointDoneParts} of ${_controller.checkpointTotalParts}',
                          style: TextStyle(fontSize: 11.5, color: textMuted),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () async {
                            String pwd = BackupController.defaultAccountPassword(
                                _controller.currentUserId);
                            if (_controller.customPasswordEnabled) {
                              final entered = await _askPassword(
                                title: 'Resume Backup',
                                subtitle: 'Enter your encryption password to resume.',
                                actionLabel: 'Resume',
                              );
                              if (entered == null || entered.isEmpty) return;
                              pwd = entered;
                            }
                            await _controller.backupNow(
                              botToken: _controller.botToken,
                              channelId: _controller.channelId,
                              password: pwd,
                              resumeFromCheckpoint: true,
                            );
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Resume'),
                  ),
                ],
              ),
            ),
          ],
          // Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF064E3B), Color(0xFF0F172A)]
                    : const [Color(0xFFECFDF5), Color(0xFFFFFFFF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.35 : 0.28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.cloud_done_rounded,
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'End-to-End Encrypted',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Sutradhaar database securely stores encrypted data',
                            style: TextStyle(fontSize: 12, color: textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      icon: signedIn ? Icons.verified_user_rounded : Icons.person_off_rounded,
                      label: signedIn
                          ? 'ID: ${_controller.currentUserId}'
                          : 'Not signed in',
                      color: signedIn ? accent : const Color(0xFFF59E0B),
                      isDark: isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Actions & Toggles Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: accent,
                  value: _controller.includeFiles,
                  onChanged: busy ? null : (val) => _controller.setIncludeFiles(val),
                  title: Text(
                    'Include photos, PDFs & hidden files',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                  ),
                  subtitle: Text(
                    'Max 5 MB/file, 12 MB total (prevents crashes)',
                    style: TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: accent,
                  value: _controller.customPasswordEnabled,
                  onChanged: busy ? null : _handleToggleCustomPassword,
                  title: Text(
                    'Password Protection (More Secure)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                  ),
                  subtitle: Text(
                    _controller.customPasswordEnabled
                        ? 'Custom password required for backup & restore'
                        : 'OFF by default — instant account-encrypted backup',
                    style: TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: accent,
                  value: _controller.autoBackupEnabled,
                  onChanged: busy ? null : _handleToggleAutoBackup,
                  title: Text(
                    'Auto Backup (every 24h & sign-out)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                  ),
                  subtitle: Text(
                    'Encrypts & backs up automatically using saved password',
                    style: TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ),
                const SizedBox(height: 12),
                if (_controller.transferProgress != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.45)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _controller.transferLabel.isNotEmpty
                                    ? _controller.transferLabel
                                    : 'Transferring...',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${((_controller.transferProgress ?? 0) * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _controller.transferProgress,
                            minHeight: 7,
                            color: accent,
                            backgroundColor: accent.withValues(alpha: 0.16),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _controller.cancelTransfer,
                            icon: const Icon(Icons.pause_circle_outline_rounded, size: 16),
                            label: const Text('Pause & Save Checkpoint'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: busy ? null : _handleBackup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: busy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.cloud_upload_rounded, size: 18),
                        label: Text(
                          busy ? 'Working…' : 'Back up now',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: busy ? null : _handleImportFile,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textPrimary,
                          side: BorderSide(color: border),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.file_open_rounded, size: 17),
                        label: const Text(
                          'Import',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
                if (status != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: (isErr ? const Color(0xFFEF4444) : accent)
                          .withValues(alpha: isDark ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isErr ? const Color(0xFFEF4444) : accent)
                            .withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isErr ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                          size: 17,
                          color: isErr ? const Color(0xFFEF4444) : accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isErr ? const Color(0xFFEF4444) : accent,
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

          const SizedBox(height: 20),

          // Backups List Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'YOUR BACKUPS (${_controller.catalog.length}/2)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: textMuted,
                  ),
                ),
                TextButton.icon(
                  onPressed: busy ? null : _controller.refreshCatalog,
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text('Refresh', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          if (_controller.catalog.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 32, color: textMuted),
                  const SizedBox(height: 10),
                  Text(
                    'No backups yet',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create your first encrypted backup above to restore on any device.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: textMuted),
                  ),
                ],
              ),
            )
          else
            ..._controller.catalog.map(
              (entry) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        entry.hasCustomPassword
                            ? Icons.lock_rounded
                            : Icons.inventory_2_rounded,
                        color: accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatDate(entry.date),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${(entry.size / 1024).toStringAsFixed(1)} KB • ${entry.deviceId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: busy ? null : () => _handleRestoreEntry(entry),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF1F2937) : const Color(0xFFF3F4F6),
                        foregroundColor: accent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Restore',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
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
}

class _PillChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _PillChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
