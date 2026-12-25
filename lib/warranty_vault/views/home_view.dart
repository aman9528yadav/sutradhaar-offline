import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/swipeable_warranty_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _showDataTools = false;

  Future<void> _pickImportFile() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File import is not available in this build')),
    );
  }

  Future<void> _unusedImportStub(String content, bool isCsv) async {
    try {
      if (isCsv) {
        final List<WarrantyItem> parsedRows = parseCsvToWarranties(content);
        widget.controller.dispatch(ImportWarrantiesEvent(parsedRows));
      } else {
        final dynamic decoded = jsonDecode(content);
        List<WarrantyItem> list = const <WarrantyItem>[];
        if (decoded is List) {
          list = decoded
              .whereType<Map<String, dynamic>>()
              .map(WarrantyItem.fromJson)
              .toList();
        } else if (decoded is Map<String, dynamic> && decoded['items'] is List) {
          list = (decoded['items'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map(WarrantyItem.fromJson)
              .toList();
        }
        widget.controller.dispatch(ImportWarrantiesEvent(list));
      }
    } catch (_) {
      widget.controller.dispatch(const ImportWarrantiesEvent(<WarrantyItem>[]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final VaultController c = widget.controller;
    final VaultThemeTokens t = c.tokens;
    final VaultSummaryStats stats = c.summaryStats;
    final List<EnrichedWarrantyItem> spotlight = c.spotlightItems;
    final int cadence = c.reminderCadenceDays;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF059669), Color(0xFF14B8A6)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppIconName.shieldCheck,
                        size: 20,
                        color: t.onAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'WarrantyVault',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          Text(
                            'Protected purchases • Nov 26, 2026',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: t.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  GestureDetector(
                    onTap: () => setState(() => _showDataTools = !_showDataTools),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _showDataTools ? t.accent : t.accentSoftBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          AppIcon(
                            AppIconName.slidersHorizontal,
                            size: 14,
                            color: _showDataTools ? t.onAccent : t.accentSoftText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Backup',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _showDataTools ? t.onAccent : t.accentSoftText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (false)
                    GestureDetector(
                      onTap: () => c.dispatch(const ToggleDarkModeEvent()),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        t.isDark ? AppIconName.sun : AppIconName.moon,
                        size: 16,
                        color: t.isDark ? t.amberAccent : t.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _showDataTools
                ? Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.borderAccent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Expiry Alert Cadence',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.accent,
                              ),
                            ),
                            Row(
                              children: kCadenceOptions.map((int days) {
                                final bool active = cadence == days;
                                return Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: GestureDetector(
                                    onTap: () => c.dispatch(SetCadenceEvent(days)),
                                    child: Container(
                                      constraints:
                                          const BoxConstraints(minHeight: 34),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active ? t.accent : t.surfaceSubtle,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${days}d',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? t.onAccent
                                              : t.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: t.border)),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => c.dispatch(
                                    const ExportDataEvent(asCsv: false),
                                  ),
                                  child: _backupActionBtn(
                                    icon: AppIconName.download,
                                    label: 'JSON',
                                    bg: t.accentSoftBg,
                                    fg: t.accentSoftText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => c.dispatch(
                                    const ExportDataEvent(asCsv: true),
                                  ),
                                  child: _backupActionBtn(
                                    icon: AppIconName.download,
                                    label: 'CSV',
                                    bg: t.accentSoftBg,
                                    fg: t.accentSoftText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _pickImportFile,
                                  child: _backupActionBtn(
                                    icon: AppIconName.upload,
                                    label: 'Import',
                                    bg: t.surfaceSubtle,
                                    fg: t.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Claimed items: ${stats.claimedCount}',
                              style:
                                  TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                            GestureDetector(
                              onTap: () =>
                                  c.dispatch(const ResetDemoDataEvent()),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  AppIcon(
                                    AppIconName.rotateCcw,
                                    size: 12,
                                    color: t.accentSoftText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Reset Sample Data',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: t.accentSoftText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: t.heroGradient,
              borderRadius: BorderRadius.circular(24),
              border: t.isDark
                  ? Border.all(color: t.borderAccent)
                  : null,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: t.accent.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Total Protected Value',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Alert: ${cadence}d',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  formatINR(stats.totalProtectedValue),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Active & upcoming coverage across ${stats.activeCount} items',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          c.dispatch(const ResetFiltersEvent());
                          c.dispatch(const NavigateTabEvent(VaultTab.vault));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Active Cover',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white.withValues(alpha: 0.88),
                                    ),
                                  ),
                                  const AppIcon(
                                    AppIconName.checkCircle2,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${stats.activeCount}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${stats.expiredCount} expired archived',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          c.dispatch(const SetStatusEvent('Expiring Soon'));
                          c.dispatch(const NavigateTabEvent(VaultTab.vault));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBBF24).withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Expiring <= ${cadence}d',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFFEF3C7),
                                    ),
                                  ),
                                  const AppIcon(
                                    AppIconName.alertTriangle,
                                    size: 14,
                                    color: Color(0xFFFDE68A),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${stats.expiringSoonCount}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFEF3C7),
                                ),
                              ),
                              const Text(
                                'Tap to review',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFFEF3C7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (stats.expiringSoonCount > 0) ...<Widget>[
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () {
                c.dispatch(const SetStatusEvent('Expiring Soon'));
                c.dispatch(const NavigateTabEvent(VaultTab.vault));
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.amberSoftBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.amberBorder),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        AppIconName.clock,
                        size: 16,
                        color: t.amberAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${stats.expiringSoonCount} ${stats.expiringSoonCount == 1 ? 'warranty expires' : 'warranties expire'} within $cadence days',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.amberSoftText,
                            ),
                          ),
                          Text(
                            'Swipe right on cards to mark Claimed or tap to inspect',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: t.amberSoftText.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppIcon(
                      AppIconName.chevronRight,
                      size: 16,
                      color: t.amberAccent,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Priority & Recent Items',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () {
                  c.dispatch(const ResetFiltersEvent());
                  c.dispatch(const NavigateTabEvent(VaultTab.vault));
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'View Vault',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.accent,
                        ),
                      ),
                      AppIcon(
                        AppIconName.chevronRight,
                        size: 14,
                        color: t.accent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final EnrichedWarrantyItem ew in spotlight) ...<Widget>[
            SwipeableWarrantyCard(
              enriched: ew,
              tokens: t,
              onEvent: c.dispatch,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _backupActionBtn({
    required AppIconName icon,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AppIcon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
