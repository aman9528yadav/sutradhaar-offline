import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/remote/apk_update_downloader.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../../support/tawk_support_sheet.dart';
import '../models/settings_models.dart';
import '../services/backup_service.dart';
import '../theme/sutradhaar_theme.dart';

class AppUpdateForceScreen extends StatelessWidget {
  const AppUpdateForceScreen({
    super.key,
    required this.isDark,
    this.remote,
    this.downloader,
  });

  final bool isDark;
  final SutradhaarRemoteControl? remote;
  final ApkUpdateDownloader? downloader;

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarThemeTokens.fromState(
      SutradhaarSettingsState(
        colorMode: isDark ? AppColorMode.dark : AppColorMode.light,
      ),
    );
    final effectiveRemote = remote ?? SutradhaarRemoteControl.instance;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF090D16) : const Color(0xFFF4F6FA),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF090D16) : const Color(0xFFF4F6FA),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE6EAF2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tokens.dangerSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.shieldAlert,
                        size: 19,
                        color: tokens.danger,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Required App Update',
                            style: tokens.headingStyle(17),
                          ),
                          Text(
                            'Update Sutradhaar to continue using the app',
                            style: tokens.bodyStyle(
                              12,
                              weight: FontWeight.w500,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.dangerSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: tokens.danger.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.lock, size: 12, color: tokens.danger),
                          const SizedBox(width: 4),
                          Text(
                            'LOCKED',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: tokens.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    AppUpdateContent(
                      tokens: tokens,
                      isForceLock: true,
                      remote: effectiveRemote,
                      downloader: downloader,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppUpdateContent extends StatefulWidget {
  const AppUpdateContent({
    super.key,
    required this.tokens,
    this.isForceLock = false,
    this.remote,
    this.downloader,
    this.onExportBackup,
  });

  final SutradhaarThemeTokens tokens;
  final bool isForceLock;
  final SutradhaarRemoteControl? remote;
  final ApkUpdateDownloader? downloader;
  final Future<void> Function()? onExportBackup;

  @override
  State<AppUpdateContent> createState() => _AppUpdateContentState();
}

class _AppUpdateContentState extends State<AppUpdateContent>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  bool _checkingUpdates = false;
  bool _exportingBackup = false;

  late final AnimationController _pulseCtrl;
  late final AnimationController _spinCtrl;

  SutradhaarRemoteControl get _remote =>
      widget.remote ?? SutradhaarRemoteControl.instance;

  ApkUpdateDownloader get _downloader =>
      widget.downloader ?? ApkUpdateDownloader.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _downloader.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkForUpdates() async {
    if (_checkingUpdates) return;
    setState(() => _checkingUpdates = true);
    _spinCtrl.repeat();
    final ok = await _remote.refreshFromServer();
    if (!mounted) return;
    _spinCtrl.stop();
    _spinCtrl.reset();
    setState(() => _checkingUpdates = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not reach update server. Check your internet.'),
        ),
      );
    } else if (!_remote.isUpdateAvailable && !_remote.isCurrentBuildBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sutradhaar is already up to date.')),
      );
    }
  }

  Future<void> _startUpdate() async {
    await _downloader.startDownloadAndInstall(
      url: _remote.directApkUrl,
      versionName: _remote.latestVersionName,
      versionCode: _remote.latestBuildCode,
      expectedSha256: _remote.apkSha256,
      expectedSizeMb: _remote.apkSizeMb,
    );
  }

  Future<void> _exportBackup() async {
    if (_exportingBackup) return;
    if (widget.onExportBackup != null) {
      await widget.onExportBackup!();
      return;
    }
    setState(() => _exportingBackup = true);
    try {
      final export = await BackupService.exportBackup();
      final stamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Sutradhaar Local Backup',
        fileName: 'sutradhaar_backup_$stamp.json',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: utf8.encode(export.json),
      );
      if (mounted && saved != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup saved (${export.keyCount} items).')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingBackup = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final isDark = t.isDark;
    final cardBg = isDark ? const Color(0xFF111827) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF1F2937) : const Color(0xFFE6EAF2);
    final primaryIndigo = isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5);
    final emerald = isDark ? const Color(0xFF34D399) : const Color(0xFF10B981);
    final textPrimary = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return ListenableBuilder(
      listenable: Listenable.merge([_remote, _downloader]),
      builder: (context, _) {
        final r = _remote;
        final d = _downloader;
        final isRecalled = r.isCurrentBuildRecalled;
        final isForce = widget.isForceLock || r.isForceUpdateRequired;
        final hasUpdate =
            r.isUpdateAvailable || r.isCurrentBuildBlocked || isRecalled;
        final isDownloading = d.stage == ApkDownloadStage.downloading;
        final isVerifying = d.stage == ApkDownloadStage.verifyingSha256 ||
            d.stage == ApkDownloadStage.installing;
        final isReady = d.stage == ApkDownloadStage.readyToInstall;

        final Color statusColor = isRecalled || isForce
            ? t.danger
            : (isReady
                ? emerald
                : (hasUpdate || isDownloading || isVerifying
                    ? primaryIndigo
                    : emerald));
        final String statusBadge = isRecalled
            ? 'BUILD RECALLED'
            : isForce
                ? 'REQUIRED UPDATE'
                : isDownloading
                    ? 'DOWNLOADING'
                    : isVerifying
                        ? 'VERIFYING'
                        : isReady
                            ? 'READY TO INSTALL'
                            : hasUpdate
                                ? 'UPDATE AVAILABLE'
                                : 'UP TO DATE';

        final headline = isDownloading
            ? 'Downloading v${r.latestVersionName}…'
            : isVerifying
                ? (d.stage == ApkDownloadStage.verifyingSha256
                    ? 'Verifying APK checksum…'
                    : 'Opening Android installer…')
                : isReady
                    ? 'Ready to Install'
                    : hasUpdate
                        ? 'v${r.latestVersionName} is ready to install'
                        : 'You are up to date';

        final subtitle = isRecalled
            ? (r.rollbackReason ??
                'Export a local backup first, uninstall this build, then install the safe APK.')
            : r.apkSizeMb > 0
                ? '${r.apkSizeMb.toStringAsFixed(1)} MB • Offline Khata & Vault data stays safe'
                : 'Offline Khata & Vault data stays safe during update';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Bento Card with Animated Circular Ring
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: hasUpdate || isDownloading
                      ? statusColor.withValues(alpha: 0.4)
                      : cardBorder,
                  width: 1.1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasUpdate
                                  ? LucideIcons.sparkles
                                  : LucideIcons.checkCircle2,
                              size: 12,
                              color: statusColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.shieldCheck,
                            size: 13,
                            color: primaryIndigo,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Official Release',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryIndigo,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Animated 136x136 Hero Ring
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (context, _) {
                      final pulseScale = (hasUpdate && !isDownloading && !isReady)
                          ? 1.0 + (_pulseCtrl.value * 0.04)
                          : 1.0;
                      return Transform.scale(
                        scale: pulseScale,
                        child: _HeroDownloadRing(
                          size: 136,
                          progress: isDownloading ? d.progress : (isReady ? 1.0 : 0.0),
                          isDownloading: isDownloading,
                          isReady: isReady,
                          hasUpdate: hasUpdate,
                          accentColor: statusColor,
                          emeraldColor: emerald,
                          trackColor: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFE2E8F0),
                          percentText: d.isIndeterminate
                              ? d.downloadedMbLabel
                              : '${d.percentInt}%',
                          labelText: isDownloading ? 'DOWNLOADING' : 'PAUSED',
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: textMuted,
                    ),
                  ),

                  if (isDownloading) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${d.downloadedMbLabel} / ${d.totalMbLabel}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            d.speedLabel,
                            key: ValueKey(d.speedLabel),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: primaryIndigo,
                            ),
                          ),
                        ),
                        Text(
                          d.etaLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: d.isIndeterminate ? null : d.progress,
                        minHeight: 6,
                        color: primaryIndigo,
                        backgroundColor: primaryIndigo.withValues(alpha: 0.14),
                      ),
                    ),
                  ],

                  if (isRecalled) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        foregroundColor: t.danger,
                        side: BorderSide(color: t.danger.withValues(alpha: 0.45)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _exportingBackup ? null : _exportBackup,
                      icon: const Icon(LucideIcons.archive, size: 16),
                      label: Text(
                        _exportingBackup
                            ? 'Preparing Backup…'
                            : 'Export Local Backup First',
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                  _buildPrimaryCta(
                    r: r,
                    d: d,
                    t: t,
                    hasUpdate: hasUpdate,
                    isRecalled: isRecalled,
                    primaryIndigo: primaryIndigo,
                    emerald: emerald,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 2. 2x2 Metrics Bento Grid
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'INSTALLED',
                    value: 'v${r.appVersionName} (+${r.appBuildNumber})',
                    cardBg: cardBg,
                    borderColor: cardBorder,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: isRecalled ? 'SAFE TARGET' : 'LATEST',
                    value: 'v${r.latestVersionName} (+${r.latestBuildCode})',
                    cardBg: cardBg,
                    borderColor: hasUpdate
                        ? primaryIndigo.withValues(alpha: 0.45)
                        : cardBorder,
                    textPrimary: hasUpdate ? primaryIndigo : textPrimary,
                    textMuted: textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'APK SIZE',
                    value: r.apkSizeMb > 0
                        ? '${r.apkSizeMb.toStringAsFixed(1)} MB'
                        : 'Pending',
                    cardBg: cardBg,
                    borderColor: cardBorder,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'CHANNEL',
                    value: 'Official',
                    cardBg: cardBg,
                    borderColor: cardBorder,
                    textPrimary: emerald,
                    textMuted: textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 3. Data Safety Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: emerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: emerald.withValues(alpha: 0.28)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.shieldCheck, size: 17, color: emerald),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your offline Khata & Vault data stays safe during update.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 4. 4 Bento Action Rows (each opens a rounded 28px bottom sheet)
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorder, width: 1.1),
              ),
              child: Column(
                children: [
                  _ActionTile(
                    icon: LucideIcons.sparkles,
                    title: "What's New & Release Notes",
                    subtitle: r.whatsNew.headline().isNotEmpty
                        ? r.whatsNew.headline()
                        : 'Sutradhaar v${r.latestVersionName}',
                    iconColor: primaryIndigo,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () => _showWhatsNewSheet(context, r, t, primaryIndigo),
                  ),
                  Divider(height: 1, indent: 56, color: cardBorder),
                  _ActionTile(
                    icon: LucideIcons.shieldCheck,
                    title: 'Verify Build & SHA-256',
                    subtitle: r.apkSha256.length >= 12
                        ? '${r.apkSha256.substring(0, 12)}…'
                        : 'Official signature details',
                    iconColor: emerald,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () => _showVerifySheet(context, r, t, emerald),
                  ),
                  Divider(height: 1, indent: 56, color: cardBorder),
                  _ActionTile(
                    icon: LucideIcons.slidersHorizontal,
                    title: 'Update Preferences',
                    subtitle: 'Auto-check & official release channel',
                    iconColor: const Color(0xFFF59E0B),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () => _showPreferencesSheet(context, t),
                  ),
                  Divider(height: 1, indent: 56, color: cardBorder),
                  _ActionTile(
                    icon: LucideIcons.helpCircle,
                    title: 'Help & Troubleshooting',
                    subtitle: 'Install guide & live support',
                    iconColor: const Color(0xFF0EA5E9),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () => _showHelpSheet(context, t),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 5. Footer Pill
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: cardBorder),
                ),
                child: Text(
                  'Crafted with ❤️ by Aman Yadav from Mainpuri',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textMuted,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPrimaryCta({
    required SutradhaarRemoteControl r,
    required ApkUpdateDownloader d,
    required SutradhaarThemeTokens t,
    required bool hasUpdate,
    required bool isRecalled,
    required Color primaryIndigo,
    required Color emerald,
  }) {
    if (d.stage == ApkDownloadStage.downloading) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        onPressed: d.cancel,
        icon: const Icon(LucideIcons.x, size: 17),
        label: const Text(
          'Cancel Download',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    }

    if (d.stage == ApkDownloadStage.permissionRequired) {
      return Column(
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: primaryIndigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: d.openInstallPermissionSettings,
            icon: const Icon(LucideIcons.shieldCheck, size: 17),
            label: const Text('Allow Unknown Apps Permission'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: d.installDownloadedApk,
            child: const Text('Already Allowed • Install Now'),
          ),
        ],
      );
    }

    if (d.stage == ApkDownloadStage.readyToInstall) {
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: emerald,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        onPressed: d.installDownloadedApk,
        icon: const Icon(LucideIcons.package, size: 18),
        label: const Text(
          'Install APK Now',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      );
    }

    if (d.stage == ApkDownloadStage.error) {
      return Column(
        children: [
          Text(
            d.errorMessage ?? 'Download failed.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: t.danger,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: primaryIndigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: r.hasValidDirectApkUrl ? _startUpdate : _checkForUpdates,
            icon: const Icon(LucideIcons.refreshCw, size: 17),
            label: Text(
              r.hasValidDirectApkUrl ? 'Retry Download' : 'Refresh Update Info',
            ),
          ),
        ],
      );
    }

    if (hasUpdate) {
      if (!r.hasValidDirectApkUrl) {
        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          onPressed: _checkingUpdates ? null : _checkForUpdates,
          icon: const Icon(LucideIcons.refreshCw, size: 16),
          label: Text(_checkingUpdates ? 'Checking…' : 'Check Again'),
        );
      }
      final sizeLabel =
          r.apkSizeMb > 0 ? ' (${r.apkSizeMb.toStringAsFixed(1)} MB)' : '';
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: primaryIndigo,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        onPressed: _startUpdate,
        icon: const Icon(LucideIcons.download, size: 18),
        label: Text(
          isRecalled ? 'Download Safe Build$sizeLabel' : 'Download & Install$sizeLabel',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      onPressed: _checkingUpdates ? null : _checkForUpdates,
      icon: RotationTransition(
        turns: _spinCtrl,
        child: const Icon(LucideIcons.refreshCw, size: 16),
      ),
      label: Text(
        _checkingUpdates ? 'Checking Server…' : 'Check for Updates',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  void _showWhatsNewSheet(
    BuildContext context,
    SutradhaarRemoteControl r,
    SutradhaarThemeTokens t,
    Color accent,
  ) {
    final whatsNew = r.whatsNew;
    final headline = whatsNew.headline();
    final callout = whatsNew.callout();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.isDark ? const Color(0xFF111827) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: t.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              headline.isNotEmpty
                  ? headline
                  : 'Sutradhaar v${r.latestVersionName}',
              style: t.headingStyle(17),
            ),
            if (callout.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  callout,
                  style: t.bodyStyle(12.5, weight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (whatsNew.items.isNotEmpty)
              for (final item in whatsNew.items) ...[
                _HighlightRow(item: item, tokens: t),
                const SizedBox(height: 10),
              ]
            else
              Text(
                r.changelogEn.isNotEmpty
                    ? r.changelogEn
                    : 'Stability enhancements, faster offline startup, and verified official update delivery.',
                style: t.bodyStyle(13, color: t.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  void _showVerifySheet(
    BuildContext context,
    SutradhaarRemoteControl r,
    SutradhaarThemeTokens t,
    Color emerald,
  ) {
    final uri = Uri.tryParse(r.directApkUrl.trim());
    final rawHost = (uri != null && uri.host.isNotEmpty) ? uri.host : 'Not configured';
    final hostLabel = rawHost.contains('github')
        ? 'Sutradhaar Official Network'
        : rawHost;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.isDark ? const Color(0xFF111827) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: t.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Verify Build & SHA-256', style: t.headingStyle(17)),
            const SizedBox(height: 12),
            _InfoRow(label: 'Source Network', value: hostLabel, tokens: t),
            const SizedBox(height: 8),
            Text(
              r.apkSha256.isNotEmpty ? r.apkSha256 : 'SHA-256 pending',
              style: t.bodyStyle(11.5, color: t.textSecondary),
            ),
            const SizedBox(height: 16),
            if (r.apkSha256.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: r.apkSha256));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('SHA-256 checksum copied')),
                  );
                },
                icon: const Icon(LucideIcons.copy, size: 15),
                label: const Text('Copy SHA-256'),
              ),
            if (r.hasValidDirectApkUrl) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: r.directApkUrl));
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Direct APK link copied')),
                  );
                },
                icon: const Icon(LucideIcons.arrowUpRight, size: 15),
                label: const Text('Copy APK Link'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showPreferencesSheet(BuildContext context, SutradhaarThemeTokens t) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.isDark ? const Color(0xFF111827) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: t.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Update Preferences', style: t.headingStyle(17)),
            const SizedBox(height: 12),
            Text(
              'Updates are fetched automatically from Sutradhaar Official Admin servers. Force and recalled build notifications stay enabled for safety.',
              style: t.bodyStyle(13, color: t.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpSheet(BuildContext context, SutradhaarThemeTokens t) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.isDark ? const Color(0xFF111827) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: t.borderSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Help & Troubleshooting', style: t.headingStyle(17)),
            const SizedBox(height: 10),
            Text(
              '• Ensure at least 150 MB of free storage.\n• Allow "Install unknown apps" for Sutradhaar when prompted.\n• Your offline Khata, Notes & Vault data are never cleared during normal updates.',
              style: t.bodyStyle(13, color: t.textSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                TawkSupportSheet.show(context, darkMode: t.isDark);
              },
              icon: const Icon(LucideIcons.headphones, size: 16),
              label: const Text('Contact Support'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroDownloadRing extends StatelessWidget {
  const _HeroDownloadRing({
    required this.size,
    required this.progress,
    required this.isDownloading,
    required this.isReady,
    required this.hasUpdate,
    required this.accentColor,
    required this.emeraldColor,
    required this.trackColor,
    required this.percentText,
    required this.labelText,
  });

  final double size;
  final double progress;
  final bool isDownloading;
  final bool isReady;
  final bool hasUpdate;
  final Color accentColor;
  final Color emeraldColor;
  final Color trackColor;
  final String percentText;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 220),
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
        builder: (context, val, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: isDownloading ? val : (isReady ? 1.0 : 0.0),
                  trackColor: trackColor,
                  startColor: accentColor,
                  endColor: emeraldColor,
                  showTipDot: isDownloading,
                ),
              ),
              Container(
                width: size * 0.72,
                height: size * 0.72,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: isDownloading
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            percentText,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: accentColor,
                            ),
                          ),
                          Text(
                            labelText,
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: accentColor,
                            ),
                          ),
                        ],
                      )
                    : Icon(
                        isReady || !hasUpdate
                            ? LucideIcons.checkCircle2
                            : LucideIcons.download,
                        size: 38,
                        color: accentColor,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
    required this.showTipDot,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;
  final bool showTipDot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 13) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweep = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [startColor, endColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6.5;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);

    if (showTipDot) {
      final angle = -math.pi / 2 + sweep;
      final tip = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawCircle(tip, 5.5, Paint()..color = endColor);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.showTipDot != showTipDot ||
      oldDelegate.startColor != startColor;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.cardBg,
    required this.borderColor,
    required this.textPrimary,
    required this.textMuted,
  });

  final String label;
  final String value;
  final Color cardBg;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 17, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: textMuted),
          ],
        ),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.item,
    required this.tokens,
  });

  final RemoteReleaseHighlight item;
  final SutradhaarThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color tagColor = switch (item.tag) {
      RemoteReleaseHighlightTag.newFeature => const Color(0xFF059669),
      RemoteReleaseHighlightTag.improvement => const Color(0xFF4F46E5),
      RemoteReleaseHighlightTag.bugFix => const Color(0xFFD97706),
      RemoteReleaseHighlightTag.security => const Color(0xFFDC2626),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 1),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: tagColor.withValues(alpha: tokens.isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            item.tag.label,
            style: TextStyle(
              fontSize: 10.5 * tokens.textScaleFactor,
              fontWeight: FontWeight.w800,
              color: tokens.isDark ? tagColor.withValues(alpha: 0.95) : tagColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            item.textForLanguage(preferHindi: false),
            style: tokens.bodyStyle(13, weight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.tokens,
  });

  final String label;
  final String value;
  final SutradhaarThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: tokens.bodyStyle(12, color: tokens.textSecondary),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.bodyStyle(12, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
