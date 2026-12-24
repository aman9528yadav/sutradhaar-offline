import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../settings/widgets/app_update_screen.dart';
import '../../support/tawk_support_sheet.dart';
import 'sutradhaar_remote_control.dart';

class RemoteMaintenanceRootGate extends StatelessWidget {
  const RemoteMaintenanceRootGate({
    super.key,
    required this.isDark,
    required this.child,
    this.overlayNavigatorKey,
  });

  final bool isDark;
  final Widget child;
  final GlobalKey<NavigatorState>? overlayNavigatorKey;

  @override
  Widget build(BuildContext context) {
    final remote = SutradhaarRemoteControl.instance;
    return ListenableBuilder(
      listenable: remote,
      builder: (context, _) {
        Widget? blocker;
        String blockKey = '';
        if (remote.isUserSuspended) {
          blockKey = 'suspended';
          blocker = _SuspendedAccountScreen(
            isDark: isDark,
            banType: remote.banType,
            reason: remote.banReason,
            banUntil: remote.banUntil,
          );
        } else if (remote.isForceUpdateRequired) {
          blockKey = 'force_update';
          blocker = AppUpdateForceScreen(
            isDark: isDark,
            remote: remote,
          );
        } else if (remote.isGlobalMaintenanceActive()) {
          blockKey = 'global_maint';
          blocker = SutradhaarMaintenanceScreen(
            isDark: isDark,
            allowBack: false,
          );
        }

        final isBlocked = blocker != null;
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              excluding: isBlocked,
              child: Visibility(
                visible: !isBlocked,
                maintainState: true,
                maintainAnimation: false,
                maintainSize: false,
                child: child,
              ),
            ),
            if (isBlocked)
              Positioned.fill(
                child: ScaffoldMessenger(
                  child: HeroControllerScope.none(
                    child: Navigator(
                      key: overlayNavigatorKey,
                      pages: [
                        MaterialPage<void>(
                          key: ValueKey<String>(blockKey),
                          child: blocker,
                        ),
                      ],
                      onDidRemovePage: (_) {},
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class MaintenanceStatusBanner extends StatelessWidget {
  const MaintenanceStatusBanner({
    super.key,
    required this.isDark,
  });

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final remote = SutradhaarRemoteControl.instance;
    return ListenableBuilder(
      listenable: remote,
      builder: (context, _) {
        final preWarnMin = remote.preWarningMinutesRemaining();
        final isDegraded = remote.isDegradedMaintenanceActive();
        final isPartial = remote.isMaintenanceActiveNow() &&
            remote.maintenance.scope == RemoteMaintenanceScope.partial;

        if (preWarnMin == null && !isDegraded && !isPartial) {
          return const SizedBox.shrink();
        }

        final String title;
        final String subtitle;
        final Color accent;
        if (preWarnMin != null) {
          title = 'Scheduled Maintenance in $preWarnMin min';
          subtitle = 'Please save your notes & Khata entries.';
          accent = const Color(0xFFF59E0B);
        } else if (isPartial) {
          title = 'Partial Maintenance Active';
          subtitle =
              'Offline tools work normally. Some cloud tools are temporarily paused.';
          accent = const Color(0xFFF59E0B);
        } else {
          title = 'Cloud Sync Paused (Degraded Mode)';
          subtitle = 'All local & offline tools remain available.';
          accent = const Color(0xFFF59E0B);
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.16 : 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.triangleAlert, size: 18, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SutradhaarMaintenanceScreen extends StatefulWidget {
  const SutradhaarMaintenanceScreen({
    super.key,
    required this.isDark,
    this.allowBack = false,
    this.blockedToolName,
    this.blockedToolId,
  });

  final bool isDark;
  final bool allowBack;
  final String? blockedToolName;
  final String? blockedToolId;

  @override
  State<SutradhaarMaintenanceScreen> createState() =>
      _SutradhaarMaintenanceScreenState();
}

class _SutradhaarMaintenanceScreenState
    extends State<SutradhaarMaintenanceScreen> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  DateTime? _trackedEndAt;
  bool _checkingServer = false;
  bool _autoCheckedZero = false;
  bool _wasBlockedOnOpen = false;
  bool _autoPopped = false;

  @override
  void initState() {
    super.initState();
    final remote = SutradhaarRemoteControl.instance;
    if (widget.allowBack && widget.blockedToolId != null) {
      _wasBlockedOnOpen = remote.isGlobalMaintenanceActive() ||
          remote.isToolBlockedByMaintenance(widget.blockedToolId!);
    }
    remote.addListener(_onRemoteChanged);
    _syncRemaining();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncRemaining();
    });
  }

  void _onRemoteChanged() {
    if (!mounted) return;
    _syncRemaining();
    if (widget.allowBack &&
        widget.blockedToolId != null &&
        _wasBlockedOnOpen &&
        !_autoPopped) {
      final remote = SutradhaarRemoteControl.instance;
      final stillBlocked = remote.isGlobalMaintenanceActive() ||
          remote.isToolBlockedByMaintenance(widget.blockedToolId!);
      if (!stillBlocked) {
        _autoPopped = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final label = widget.blockedToolName ?? 'Tool';
          final messenger = ScaffoldMessenger.maybeOf(context);
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
          messenger?.showSnackBar(
            SnackBar(content: Text('$label is back online!')),
          );
        });
        WidgetsBinding.instance.ensureVisualUpdate();
        return;
      }
    }
    setState(() {});
  }

  DateTime? _effectiveEndAt() {
    return SutradhaarRemoteControl.instance
        .effectiveMaintenanceWindow(toolId: widget.blockedToolId)
        .endAt;
  }

  void _syncRemaining() {
    final endAt = _effectiveEndAt();
    if (endAt != _trackedEndAt) {
      _trackedEndAt = endAt;
      _autoCheckedZero = false;
    }
    if (endAt == null) {
      if (_remaining != Duration.zero && mounted) {
        setState(() => _remaining = Duration.zero);
      }
      return;
    }
    final diff = endAt.difference(DateTime.now());
    final next = diff.isNegative ? Duration.zero : diff;
    if (mounted) {
      setState(() => _remaining = next);
    }
    if (next == Duration.zero && !_autoCheckedZero) {
      _autoCheckedZero = true;
      final behavior =
          SutradhaarRemoteControl.instance.maintenance.timerZeroBehavior;
      if (behavior == RemoteTimerZeroBehavior.autoCheckUnlock) {
        _retryConnection(silent: true);
      }
    }
  }

  Future<void> _retryConnection({bool silent = false}) async {
    if (_checkingServer) return;
    setState(() => _checkingServer = true);
    await SutradhaarRemoteControl.instance.refreshFromServer();
    if (!mounted) return;
    setState(() => _checkingServer = false);

    final remote = SutradhaarRemoteControl.instance;
    final stillBlocked = widget.blockedToolId != null
        ? (remote.isGlobalMaintenanceActive() ||
            remote.isToolBlockedByMaintenance(widget.blockedToolId!))
        : remote.isMaintenanceActiveNow();

    if (!stillBlocked && widget.allowBack && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    if (!silent && stillBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maintenance is still in progress. Please check shortly.'),
        ),
      );
    }
  }

  Future<void> _openQaBypassDialog() async {
    final pinCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QA / Emergency Bypass'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Enter QA Bypass PIN',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              SutradhaarRemoteControl.instance.verifyQaBypassPin(pinCtrl.text),
            ),
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    pinCtrl.dispose();
    if (mounted && ok == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid QA Bypass PIN')),
      );
    }
  }

  @override
  void dispose() {
    SutradhaarRemoteControl.instance.removeListener(_onRemoteChanged);
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remote = SutradhaarRemoteControl.instance;
    final cfg = remote.maintenance;
    final dark = widget.isDark;

    final Color accent;
    switch (cfg.accentTheme) {
      case RemoteAccentTheme.emerald:
        accent = const Color(0xFF10B981);
      case RemoteAccentTheme.amber:
        accent = const Color(0xFFF59E0B);
      case RemoteAccentTheme.crimson:
        accent = const Color(0xFFEF4444);
    }

    final bg = dark ? const Color(0xFF061611) : const Color(0xFFF3FBF7);
    final cardBg = dark ? const Color(0xFF0C221A) : Colors.white;
    final textPrimary = dark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary =
        dark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    final IconData illustrationIcon;
    switch (cfg.illustrationKey) {
      case 'mandala_pulse':
        illustrationIcon = LucideIcons.sparkles;
      case 'cloud_sync':
        illustrationIcon = LucideIcons.cloudCog;
      case 'security_shield':
        illustrationIcon = LucideIcons.shieldAlert;
      case 'server_upgrade':
        illustrationIcon = LucideIcons.serverCog;
      default:
        illustrationIcon = LucideIcons.wrench;
    }

    final window = remote.effectiveMaintenanceWindow(
      toolId: widget.blockedToolId,
    );
    final effectiveStart = window.startAt;
    final effectiveEnd = window.endAt;
    final hitZero = effectiveEnd != null && _remaining == Duration.zero;
    final scheduleFmt = DateFormat('dd MMM, hh:mm a');

    return PopScope(
      canPop: widget.allowBack,
      child: Scaffold(
        backgroundColor: bg,
        appBar: widget.allowBack
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: textPrimary,
                title: Text(widget.blockedToolName ?? 'Module Maintenance'),
              )
            : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: accent.withValues(alpha: dark ? 0.35 : 0.25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: dark ? 0.4 : 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onLongPress: _openQaBypassDialog,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.14),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(illustrationIcon, size: 34, color: accent),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (widget.blockedToolName != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.blockedToolName} Temporarily Paused',
                            style: TextStyle(
                              color: accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        cfg.headingEn,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cfg.subtitleEn,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: accent,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        cfg.bodyEn,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                      if (cfg.statusChecklist.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: dark ? 0.1 : 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final item in cfg.statusChecklist.take(6))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      color: textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (cfg.showTimer) ...[
                        const SizedBox(height: 18),
                        if (effectiveEnd == null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.clock, size: 14, color: accent),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    'Updating live • No fixed ETA',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (hitZero &&
                            cfg.timerZeroBehavior ==
                                RemoteTimerZeroBehavior.showFinalizingSpinner)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Finalizing maintenance...',
                                style: TextStyle(
                                  color: textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        else if (!(hitZero &&
                            cfg.timerZeroBehavior ==
                                RemoteTimerZeroBehavior.hideTimerGeneric))
                          _CountdownPanel(
                            remaining: _remaining,
                            label: cfg.timerLabelEn,
                            style: cfg.timerStyle,
                            accent: accent,
                            isDark: dark,
                          ),
                      ],
                      if (cfg.showEndTime) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: dark ? 0.12 : 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.calendarClock,
                                    size: 14,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'SCHEDULED WINDOW',
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                effectiveStart != null && effectiveEnd != null
                                    ? '${scheduleFmt.format(effectiveStart.toLocal())}  →  ${scheduleFmt.format(effectiveEnd.toLocal())}'
                                    : effectiveEnd != null
                                        ? 'Expected back: ${scheduleFmt.format(effectiveEnd.toLocal())}'
                                        : effectiveStart != null
                                            ? 'Started: ${scheduleFmt.format(effectiveStart.toLocal())} • Open-ended'
                                            : 'Immediate maintenance • Restoring shortly',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (effectiveStart != null && effectiveEnd != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Expected back: ${scheduleFmt.format(effectiveEnd.toLocal())}',
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              if (window.reason != null &&
                                  window.reason!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  window.reason!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (cfg.showProgress) ...[
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Upgrade Progress',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${cfg.progressPercent.clamp(0, 100)}%',
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: cfg.progressPercent.clamp(0, 100) / 100.0,
                            minHeight: 7,
                            color: accent,
                            backgroundColor: accent.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (cfg.buttons.retry)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed:
                                _checkingServer ? null : () => _retryConnection(),
                            icon: _checkingServer
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(LucideIcons.refreshCw, size: 17),
                            label: Text(
                              _checkingServer
                                  ? 'Checking Server...'
                                  : 'Retry Connection',
                            ),
                          ),
                        ),
                      if (cfg.buttons.support ||
                          cfg.buttons.notifyMe ||
                          cfg.buttons.statusPage) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            if (cfg.buttons.support)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    TawkSupportSheet.show(context, darkMode: dark),
                                icon: const Icon(LucideIcons.headphones, size: 15),
                                label: const Text('Contact Support'),
                              ),
                            if (cfg.buttons.notifyMe)
                              OutlinedButton.icon(
                                onPressed: () {
                                  remote.toggleNotifyMe();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        remote.notifyMeSubscribed
                                            ? 'We will alert you when Sutradhaar is back online.'
                                            : 'Back-online alert disabled.',
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  remote.notifyMeSubscribed
                                      ? LucideIcons.bellRing
                                      : LucideIcons.bell,
                                  size: 15,
                                ),
                                label: Text(
                                  remote.notifyMeSubscribed
                                      ? 'Alert Set'
                                      : 'Notify Me',
                                ),
                              ),
                            if (cfg.buttons.statusPage)
                              OutlinedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: cfg.buttons.statusUrl),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Status URL copied: ${cfg.buttons.statusUrl}',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(LucideIcons.activity, size: 15),
                                label: const Text('Status Page'),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownPanel extends StatelessWidget {
  const _CountdownPanel({
    required this.remaining,
    required this.label,
    required this.style,
    required this.accent,
    required this.isDark,
  });

  final Duration remaining;
  final String label;
  final RemoteTimerStyle style;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final hours = remaining.inHours.toString().padLeft(2, '0');
    final mins = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    if (style == RemoteTimerStyle.compactPill) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: accent.withValues(alpha: 0.4)),
        ),
        child: Text(
          '$label: $hours:$mins:$secs',
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
          ),
        ),
      );
    }

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _timeTile(hours, 'HRS'),
            const SizedBox(width: 8),
            _timeTile(mins, 'MIN'),
            const SizedBox(width: 8),
            _timeTile(secs, 'SEC'),
          ],
        ),
      ],
    );
  }

  Widget _timeTile(String val, String unit) {
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            val,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class OptionalUpdateBanner extends StatelessWidget {
  const OptionalUpdateBanner({
    super.key,
    required this.isDark,
    required this.onTapDownload,
    this.remote,
  });

  final bool isDark;
  final VoidCallback onTapDownload;
  final SutradhaarRemoteControl? remote;

  @override
  Widget build(BuildContext context) {
    final r = remote ?? SutradhaarRemoteControl.instance;
    return ListenableBuilder(
      listenable: r,
      builder: (context, _) {
        if (!r.isOptionalUpdateBannerVisible) {
          return const SizedBox.shrink();
        }
        const accent = Color(0xFF059669);
        final headline = r.whatsNew.headline();
        final sizeText =
            r.apkSizeMb > 0 ? '${r.apkSizeMb.toStringAsFixed(1)} MB' : 'Direct APK';
        final subtitle = headline.isNotEmpty
            ? '$headline • $sizeText'
            : 'Build ${r.latestBuildCode} ready • $sizeText';

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.40)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.packageCheck,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Update v${r.latestVersionName} Available',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onTapDownload,
                child: const Text(
                  'Download',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss update banner',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
                icon: Icon(
                  LucideIcons.x,
                  size: 15,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
                onPressed: r.dismissOptionalUpdateBanner,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SuspendedAccountScreen extends StatelessWidget {
  const _SuspendedAccountScreen({
    required this.isDark,
    required this.banType,
    this.reason,
    this.banUntil,
  });

  final bool isDark;
  final String banType;
  final String? reason;
  final DateTime? banUntil;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1A0B0E) : const Color(0xFFFFF5F6);
    final isPermanent = banType == 'permanent';
    final untilText = !isPermanent && banUntil != null
        ? 'Suspended until ${DateFormat('MMM d, yyyy').format(banUntil!)}'
        : (isPermanent ? 'Permanent Suspension' : 'Temporary Suspension');

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48).withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.ban,
                    size: 34,
                    color: Color(0xFFE11D48),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Account Suspended',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  untilText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE11D48),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  reason?.trim().isNotEmpty == true
                      ? reason!.trim()
                      : 'Your Sutradhaar account was suspended by Admin due to a policy violation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    height: 1.45,
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 22),
                OutlinedButton.icon(
                  onPressed: () =>
                      TawkSupportSheet.show(context, darkMode: isDark),
                  icon: const Icon(LucideIcons.headphones, size: 17),
                  label: const Text('Contact Support'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RemoteAnnouncementBanner extends StatelessWidget {
  const RemoteAnnouncementBanner({
    super.key,
    required this.isDark,
    this.onTapBanner,
  });

  final bool isDark;
  final VoidCallback? onTapBanner;

  @override
  Widget build(BuildContext context) {
    final remote = SutradhaarRemoteControl.instance;
    return ListenableBuilder(
      listenable: remote,
      builder: (context, _) {
        final banner = remote.primaryBannerAnnouncement;
        if (banner == null) return const SizedBox.shrink();

        const accent = Color(0xFF4F46E5);
        return Container(
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 4),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.18 : 0.09),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: InkWell(
            onTap: onTapBanner,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.megaphone,
                      size: 15,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        if (banner.message.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            banner.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.35,
                              color: isDark
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dismiss announcement',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    icon: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                    onPressed: () => remote.dismissAnnouncement(banner.id),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ToolAccessBadgedIcon extends StatelessWidget {
  const ToolAccessBadgedIcon({
    super.key,
    required this.toolId,
    required this.child,
  });

  final String toolId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final remote = SutradhaarRemoteControl.instance;
    return ListenableBuilder(
      listenable: remote,
      builder: (context, _) {
        final decision = remote.evaluateToolAccess(toolId);
        if (decision.status == ToolAccessStatus.allowed) {
          return child;
        }
        final Color badgeColor;
        final IconData badgeIcon;
        switch (decision.status) {
          case ToolAccessStatus.maintenanceBlocked:
            badgeColor = const Color(0xFFF59E0B);
            badgeIcon = LucideIcons.wrench;
          case ToolAccessStatus.disabledByAdmin:
            badgeColor = const Color(0xFFEF4444);
            badgeIcon = LucideIcons.ban;
          case ToolAccessStatus.tierUpgradeRequired:
            badgeColor = const Color(0xFFD97706);
            badgeIcon = LucideIcons.crown;
          case ToolAccessStatus.loginRequired:
            badgeColor = const Color(0xFF6366F1);
            badgeIcon = LucideIcons.lock;
          case ToolAccessStatus.allowed:
            return child;
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Icon(badgeIcon, size: 10, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
