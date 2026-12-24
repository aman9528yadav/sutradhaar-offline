import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:convert';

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
        backgroundColor: tokens.canvasBackground,
        body: SafeArea(
          child: Column(
            children: [
              // Locked Top Header (no back button, impossible to dismiss)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                decoration: BoxDecoration(
                  color: tokens.canvasBackground,
                  border: Border(
                    bottom: BorderSide(color: tokens.borderSubtle, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tokens.dangerSoft,
                        borderRadius: BorderRadius.circular(11),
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
    this.preferHindi = false,
    this.remote,
    this.downloader,
    this.onExportBackup,
  });

  final SutradhaarThemeTokens tokens;
  final bool isForceLock;
  final bool preferHindi;
  final SutradhaarRemoteControl? remote;
  final ApkUpdateDownloader? downloader;
  final Future<void> Function()? onExportBackup;

  @override
  State<AppUpdateContent> createState() => _AppUpdateContentState();
}

class _AppUpdateContentState extends State<AppUpdateContent>
    with WidgetsBindingObserver {
  late bool _preferHindi;
  bool _checkingUpdates = false;
  bool _exportingBackup = false;

  SutradhaarRemoteControl get _remote =>
      widget.remote ?? SutradhaarRemoteControl.instance;

  ApkUpdateDownloader get _downloader =>
      widget.downloader ?? ApkUpdateDownloader.instance;

  @override
  void initState() {
    super.initState();
    _preferHindi = widget.preferHindi;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(covariant AppUpdateContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preferHindi != widget.preferHindi) {
      _preferHindi = widget.preferHindi;
    }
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
    super.dispose();
  }

  Future<void> _checkForUpdates() async {
    if (_checkingUpdates) return;
    setState(() => _checkingUpdates = true);
    final ok = await _remote.refreshFromServer();
    if (!mounted) return;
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

  bool _hasHindiContent(RemoteWhatsNew whatsNew) {
    if (whatsNew.headlineHi.trim().isNotEmpty ||
        whatsNew.calloutHi.trim().isNotEmpty) {
      return true;
    }
    return whatsNew.items.any((item) => item.textHi.trim().isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return ListenableBuilder(
      listenable: Listenable.merge([_remote, _downloader]),
      builder: (context, _) {
        final r = _remote;
        final d = _downloader;
        final isRecalled = r.isCurrentBuildRecalled;
        final isForce = widget.isForceLock || r.isForceUpdateRequired;
        final hasUpdate =
            r.isUpdateAvailable || r.isCurrentBuildBlocked || isRecalled;

        final Color statusColor;
        final Color statusBg;
        final String statusBadge;
        if (isRecalled) {
          statusColor = t.danger;
          statusBg = t.dangerSoft;
          statusBadge = 'BUILD RECALLED';
        } else if (isForce) {
          statusColor = t.danger;
          statusBg = t.dangerSoft;
          statusBadge = 'REQUIRED UPDATE';
        } else if (hasUpdate) {
          statusColor = t.accent;
          statusBg = t.accentSoft;
          statusBadge = 'UPDATE AVAILABLE';
        } else {
          statusColor = t.success;
          statusBg = t.successSoft;
          statusBadge = 'UP TO DATE';
        }

        final whatsNew = r.whatsNew;
        final showHindiToggle = _hasHindiContent(whatsNew);
        final effectiveHeadline = whatsNew.headline(preferHindi: _preferHindi);
        final effectiveCallout = whatsNew.callout(preferHindi: _preferHindi);
        final uri = Uri.tryParse(r.directApkUrl.trim());
        final rawHost =
            (uri != null && uri.host.isNotEmpty) ? uri.host : 'Not configured';
        final hostLabel = rawHost.contains('github')
            ? 'Sutradhaar Official Network'
            : rawHost;
        final shortSha = r.apkSha256.length >= 12
            ? '${r.apkSha256.substring(0, 12)}…'
            : (r.apkSha256.isEmpty ? 'Pending' : r.apkSha256);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Version Comparison & Telemetry Hero Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasUpdate
                      ? statusColor.withValues(alpha: 0.4)
                      : t.borderSubtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          statusBadge,
                          style: TextStyle(
                            fontSize: 11 * t.textScaleFactor,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: statusColor,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.shieldCheck,
                            size: 13,
                            color: t.accent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Official Release',
                            style: t.bodyStyle(
                              11.5,
                              weight: FontWeight.w600,
                              color: t.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _VersionPill(
                        label: 'Installed',
                        value:
                            'v${r.appVersionName} (+${r.appBuildNumber})',
                        tokens: t,
                      ),
                      _VersionPill(
                        label: isRecalled ? 'Safe Target' : 'Latest Release',
                        value:
                            'v${r.latestVersionName} (+${r.latestBuildCode})',
                        accentColor: hasUpdate ? statusColor : t.success,
                        tokens: t,
                      ),
                      if (r.apkSizeMb > 0)
                        _VersionPill(
                          label: 'APK Size',
                          value: '${r.apkSizeMb.toStringAsFixed(1)} MB',
                          tokens: t,
                        ),
                    ],
                  ),
                  if (isRecalled) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: t.dangerSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: t.danger.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.triangleAlert,
                                size: 16,
                                color: t.danger,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'This build was rolled back by Admin',
                                  style: t.bodyStyle(
                                    13,
                                    weight: FontWeight.w700,
                                    color: t.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            r.rollbackReason ??
                                'Android does not allow downgrading directly from build ${r.appBuildNumber} to ${r.latestBuildCode}. Export a local backup first, uninstall this version, then install the safe APK.',
                            style: t.bodyStyle(
                              12,
                              weight: FontWeight.w500,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              foregroundColor: t.danger,
                              side: BorderSide(
                                color: t.danger.withValues(alpha: 0.45),
                              ),
                            ),
                            onPressed: _exportingBackup ? null : _exportBackup,
                            icon: const Icon(LucideIcons.archive, size: 16),
                            label: Text(
                              _exportingBackup
                                  ? 'Preparing Backup...'
                                  : 'Export Local Backup First',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  _buildProgressAndActions(
                    context: context,
                    r: r,
                    d: d,
                    t: t,
                    hasUpdate: hasUpdate,
                    isRecalled: isRecalled,
                    reducedMotion: reducedMotion,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 2. Custom What's New Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.sparkles, size: 17, color: t.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "What's New",
                          style: t.headingStyle(15.5),
                        ),
                      ),
                      if (showHindiToggle)
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('EN'),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('हिन्दी'),
                            ),
                          ],
                          selected: {_preferHindi},
                          onSelectionChanged: (sel) {
                            setState(() => _preferHindi = sel.first);
                          },
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    effectiveHeadline.isNotEmpty
                        ? effectiveHeadline
                        : 'Sutradhaar v${r.latestVersionName}',
                    style: t.bodyStyle(14.5, weight: FontWeight.w700),
                  ),
                  if (effectiveCallout.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: t.accent.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(LucideIcons.info, size: 15, color: t.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              effectiveCallout,
                              style: t.bodyStyle(
                                12.5,
                                weight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (whatsNew.items.isNotEmpty)
                    Column(
                      children: [
                        for (final item in whatsNew.items) ...[
                          _HighlightRow(
                            item: item,
                            preferHindi: _preferHindi,
                            tokens: t,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    )
                  else
                    Text(
                      r.changelogEn.isNotEmpty
                          ? r.changelogEn
                          : 'Stability enhancements, faster offline startup, and verified official update delivery.',
                      style: t.bodyStyle(
                        13,
                        weight: FontWeight.w400,
                        color: t.textSecondary,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 3. Security & Source Integrity Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        size: 16,
                        color: t.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Verified Direct Distribution',
                          style: t.bodyStyle(13.5, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: 'Download Host',
                    value: hostLabel,
                    tokens: t,
                  ),
                  const SizedBox(height: 5),
                  _InfoRow(
                    label: 'APK SHA-256',
                    value: shortSha,
                    tokens: t,
                  ),
                  if (r.hasValidDirectApkUrl) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: r.directApkUrl),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Direct Update Link copied'),
                                ),
                              );
                            },
                            icon: const Icon(LucideIcons.copy, size: 15),
                            label: const Text('Copy APK Link'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: () => TawkSupportSheet.show(
                              context,
                              darkMode: t.isDark,
                            ),
                            icon: const Icon(LucideIcons.headphones, size: 15),
                            label: const Text('Help'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 4. Author Glass Card Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: t.cardBackground.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: t.accent.withValues(alpha: 0.3),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: t.accent.withValues(alpha: 0.08),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.heart,
                    size: 15,
                    color: const Color(0xFFEF4444),
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: t.bodyStyle(12, weight: FontWeight.w600),
                      children: [
                        const TextSpan(text: 'Crafted with '),
                        TextSpan(
                          text: '❤️',
                          style: TextStyle(fontSize: 12 * t.textScaleFactor),
                        ),
                        const TextSpan(text: ' by '),
                        TextSpan(
                          text: 'Aman Yadav',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: t.accent,
                          ),
                        ),
                        const TextSpan(text: ' from '),
                        TextSpan(
                          text: 'Mainpuri',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProgressAndActions({
    required BuildContext context,
    required SutradhaarRemoteControl r,
    required ApkUpdateDownloader d,
    required SutradhaarThemeTokens t,
    required bool hasUpdate,
    required bool isRecalled,
    required bool reducedMotion,
  }) {
    if (d.stage == ApkDownloadStage.downloading) {
      return Semantics(
        liveRegion: true,
        label: 'Downloading update ${d.percentInt} percent, ${d.downloadedMbLabel} of ${d.totalMbLabel}',
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.cardElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.accent.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Downloading Official Update…',
                      style: t.bodyStyle(13, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    d.isIndeterminate ? d.downloadedMbLabel : '${d.percentInt}%',
                    style: TextStyle(
                      fontSize: 18 * t.textScaleFactor,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: t.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: TweenAnimationBuilder<double>(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  tween: Tween<double>(begin: 0, end: d.progress),
                  builder: (context, val, _) => LinearProgressIndicator(
                    value: d.isIndeterminate ? null : val,
                    minHeight: 10,
                    color: t.accent,
                    backgroundColor: t.accent.withValues(alpha: 0.16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    '${d.downloadedMbLabel} / ${d.totalMbLabel}',
                    style: t.bodyStyle(
                      12,
                      weight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                  Text(
                    '${d.speedLabel} • ${d.etaLabel}',
                    style: t.bodyStyle(
                      12,
                      weight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: d.cancel,
                icon: const Icon(LucideIcons.x, size: 16),
                label: const Text('Cancel Download'),
              ),
            ],
          ),
        ),
      );
    }

    if (d.stage == ApkDownloadStage.verifyingSha256 ||
        d.stage == ApkDownloadStage.installing) {
      final isVerify = d.stage == ApkDownloadStage.verifyingSha256;
      return Semantics(
        liveRegion: true,
        label: isVerify
            ? 'Verifying APK SHA-256 signature'
            : 'Launching Android package installer',
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.cardElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: t.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isVerify
                          ? 'Verifying APK SHA-256 checksum…'
                          : 'Opening Android package installer…',
                      style: t.bodyStyle(13, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  color: t.accent,
                  backgroundColor: t.accent.withValues(alpha: 0.16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (d.stage == ApkDownloadStage.permissionRequired) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7).withValues(alpha: t.isDark ? 0.16 : 1.0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Permission Needed to Install APK',
              style: t.bodyStyle(13.5, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'APK download finished and passed SHA-256 verification. Allow Sutradhaar to install apps from this source, then return here.',
              style: t.bodyStyle(
                12,
                weight: FontWeight.w500,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: t.accent,
                foregroundColor: t.onAccent,
              ),
              onPressed: d.openInstallPermissionSettings,
              icon: const Icon(LucideIcons.shieldCheck, size: 17),
              label: const Text('Allow Unknown Apps Permission'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: d.installDownloadedApk,
              child: const Text('Already Allowed • Install Now'),
            ),
          ],
        ),
      );
    }

    if (d.stage == ApkDownloadStage.readyToInstall) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: t.successSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 16, color: t.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'APK downloaded & verified (${d.totalMbLabel})',
                    style: t.bodyStyle(
                      12.5,
                      weight: FontWeight.w700,
                      color: t.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: t.success,
              foregroundColor: Colors.white,
            ),
            onPressed: d.installDownloadedApk,
            icon: const Icon(LucideIcons.packageCheck, size: 18),
            label: const Text(
              'Install APK Now',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    }

    if (d.stage == ApkDownloadStage.error) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.dangerSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.danger.withValues(alpha: 0.35)),
            ),
            child: Text(
              d.errorMessage ?? 'Download failed.',
              style: t.bodyStyle(
                12.5,
                weight: FontWeight.w600,
                color: t.danger,
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: t.accent,
              foregroundColor: t.onAccent,
            ),
            onPressed: r.hasValidDirectApkUrl ? _startUpdate : _checkForUpdates,
            icon: const Icon(LucideIcons.rotateCcw, size: 17),
            label: Text(
              r.hasValidDirectApkUrl ? 'Retry Download' : 'Refresh Update Info',
            ),
          ),
        ],
      );
    }

    // Idle state
    if (hasUpdate) {
      if (!r.hasValidDirectApkUrl) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.cardElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Text(
                'Waiting for Admin to publish a valid GitHub Releases .apk URL for v${r.latestVersionName}.',
                style: t.bodyStyle(12.5, color: t.textSecondary),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _checkingUpdates ? null : _checkForUpdates,
              icon: const Icon(LucideIcons.refreshCw, size: 16),
              label: Text(_checkingUpdates ? 'Checking…' : 'Check Again'),
            ),
          ],
        );
      }

      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          backgroundColor: t.accent,
          foregroundColor: t.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _startUpdate,
        icon: const Icon(LucideIcons.download, size: 18),
        label: Text(
          isRecalled ? 'Download Safe Build APK' : 'Update Now',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      );
    }

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: _checkingUpdates ? null : _checkForUpdates,
      icon: _checkingUpdates
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: t.accent,
              ),
            )
          : const Icon(LucideIcons.refreshCw, size: 16),
      label: Text(_checkingUpdates ? 'Checking Server…' : 'Check for Updates'),
    );
  }
}

class _VersionPill extends StatelessWidget {
  const _VersionPill({
    required this.label,
    required this.value,
    required this.tokens,
    this.accentColor,
  });

  final String label;
  final String value;
  final SutradhaarThemeTokens tokens;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.cardElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor?.withValues(alpha: 0.35) ?? tokens.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10 * tokens.textScaleFactor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: tokens.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13 * tokens.textScaleFactor,
              fontWeight: FontWeight.w800,
              color: accentColor ?? tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.item,
    required this.preferHindi,
    required this.tokens,
  });

  final RemoteReleaseHighlight item;
  final bool preferHindi;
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
            item.textForLanguage(preferHindi: preferHindi),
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
