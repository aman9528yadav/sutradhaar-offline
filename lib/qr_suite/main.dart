import 'package:flutter/material.dart';
import 'core/qr_codec.dart';
import 'screens/generate_tab.dart';
import 'screens/history_tab.dart';
import 'screens/scan_tab.dart';
import 'state/qr_suite_controller.dart';
import 'theme/app_tokens.dart';
import 'widgets/app_icon.dart';
import 'widgets/overlays.dart';

class QrSuiteScreen extends StatefulWidget {
  final bool darkMode;
  final String? initialPayload;
  const QrSuiteScreen({super.key, this.darkMode = false, this.initialPayload});

  @override
  State<QrSuiteScreen> createState() => _QrSuiteScreenState();
}

class _QrSuiteScreenState extends State<QrSuiteScreen> {
  final QrSuiteController _controller = QrSuiteController();

  @override
  void initState() {
    super.initState();
    _controller.darkMode = widget.darkMode;
    if (widget.initialPayload != null && widget.initialPayload!.isNotEmpty) {
      _controller.updateField(() => _controller.textInput = widget.initialPayload!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final bool dark = _controller.darkMode;
        return Theme(
          data: AppThemeTokens.buildThemeData(dark),
          child: _QrSuiteShell(controller: _controller),
        );
      },
    );
  }
}

class _QrSuiteShell extends StatelessWidget {
  final QrSuiteController controller;

  const _QrSuiteShell({required this.controller});

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final bool isWide = MediaQuery.sizeOf(context).width >= 600;
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Scaffold(
      body: AnimatedContainer(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              tokens.outerBgStart,
              tokens.outerBgMid,
              tokens.outerBgEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : 0,
                vertical: isWide ? 16 : 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AnimatedContainer(
                    duration: disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: isWide ? 395 : MediaQuery.sizeOf(context).width,
                    height: isWide
                        ? (MediaQuery.sizeOf(context).height * 0.9)
                            .clamp(640.0, 810.0)
                        : MediaQuery.sizeOf(context).height - 56,
                    decoration: BoxDecoration(
                      color: tokens.scaffoldBg,
                      borderRadius: BorderRadius.circular(isWide ? 44 : 0),
                      border: isWide
                          ? Border.all(color: tokens.frameBorder, width: 7)
                          : null,
                      boxShadow: isWide
                          ? <BoxShadow>[
                              BoxShadow(
                                color: tokens.frameShadow,
                                blurRadius: 70,
                                offset: const Offset(0, 24),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(isWide ? 37 : 0),
                      child: Stack(
                        children: <Widget>[
                          Column(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.surface,
                                  border: Border(
                                    bottom: BorderSide(color: tokens.border),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: tokens.accent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: const <BoxShadow>[
                                              BoxShadow(
                                                color: Color(0x4D4F46E5),
                                                blurRadius: 6,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          alignment: Alignment.center,
                                          child: AppIcon(
                                            AppGlyph.qrCode,
                                            size: 20,
                                            color: tokens.onAccent,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'QR Suite',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                height: 1.1,
                                                color: tokens.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _subtitleForTab(
                                                controller.activeTab,
                                                controller.historyItems.length,
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: tokens.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        if (false)
                                          InkWell(
                                            borderRadius: BorderRadius.circular(12),
                                            onTap: controller.toggleDarkMode,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: tokens.surfaceMuted,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: tokens.border),
                                            ),
                                            child: AppIcon(
                                              tokens.isDark ? AppGlyph.sun : AppGlyph.moon,
                                              size: 16,
                                              color: tokens.isDark
                                                  ? const Color(0xFFFBBF24)
                                                  : tokens.accent,
                                            ),
                                          ),
                                        ),
                                        if (controller.activeTab == AppTab.generate) ...[
                                          const SizedBox(width: 8),
                                          InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () =>
                                            controller.toggleStylePanel(),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: controller.showStylePanel
                                                ? tokens.accent
                                                : tokens.surfaceSubtle,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              AppIcon(
                                                AppGlyph.sliders,
                                                size: 14,
                                                color: controller.showStylePanel
                                                    ? tokens.onAccent
                                                    : tokens.textSecondary,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Style',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      controller.showStylePanel
                                                          ? tokens.onAccent
                                                          : tokens
                                                              .textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    24,
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: disableAnimations
                                        ? Duration.zero
                                        : const Duration(milliseconds: 200),
                                    child: KeyedSubtree(
                                      key: ValueKey<AppTab>(
                                        controller.activeTab,
                                      ),
                                      child: _buildTabBody(context),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.surface,
                                  border: Border(
                                    top: BorderSide(color: tokens.border),
                                  ),
                                ),
                                child: Row(
                                  children: <({
                                    AppTab tab,
                                    String label,
                                    AppGlyph glyph,
                                    int? badgeCount,
                                  })>[
                                    (
                                      tab: AppTab.generate,
                                      label: 'Generate',
                                      glyph: AppGlyph.qrCode,
                                      badgeCount: null,
                                    ),
                                    (
                                      tab: AppTab.scan,
                                      label: 'Scan',
                                      glyph: AppGlyph.scanLine,
                                      badgeCount: null,
                                    ),
                                    (
                                      tab: AppTab.history,
                                      label: 'History',
                                      glyph: AppGlyph.history,
                                      badgeCount:
                                          controller.historyItems.length,
                                    ),
                                  ].map((item) {
                                    final bool active =
                                        controller.activeTab == item.tab;
                                    return Expanded(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () =>
                                            controller.setActiveTab(item.tab),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: active
                                                ? tokens.accentSoftBg
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: <Widget>[
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  AppIcon(
                                                    item.glyph,
                                                    size: 20,
                                                    color: active
                                                        ? tokens.accentSoftText
                                                        : tokens.textMuted,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    item.label,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: active
                                                          ? tokens
                                                              .accentSoftText
                                                          : tokens.textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (item.badgeCount != null &&
                                                  item.badgeCount! > 0)
                                                Positioned(
                                                  top: 0,
                                                  right: 22,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 5,
                                                      vertical: 1,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: tokens.accent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        999,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '${item.badgeCount}',
                                                      style: TextStyle(
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: tokens.onAccent,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                          if (controller.toast != null)
                            Positioned(
                              top: 96,
                              left: 16,
                              right: 16,
                              child: Center(
                                child: Material(
                                  elevation: 8,
                                  borderRadius: BorderRadius.circular(999),
                                  color: controller.toast!.isError
                                      ? tokens.roseSolid
                                      : (tokens.isDark
                                          ? tokens.surfaceElevated
                                          : const Color(0xFF0F172A)),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      border: tokens.isDark &&
                                              !controller.toast!.isError
                                          ? Border.all(
                                              color: tokens.borderStrong,
                                            )
                                          : null,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        AppIcon(
                                          controller.toast!.isError
                                              ? AppGlyph.alertCircle
                                              : AppGlyph.checkCircle2,
                                          size: 14,
                                          color: controller.toast!.isError
                                              ? Colors.white
                                              : tokens.emeraldSolid,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          controller.toast!.message,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (controller.counterModeOpen)
                            Positioned.fill(
                              child: CounterModeOverlay(
                                controller: controller,
                              ),
                            ),
                          if (controller.printableItem != null)
                            Positioned.fill(
                              child: PrintableStandModal(
                                controller: controller,
                                item: controller.printableItem!,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _subtitleForTab(AppTab tab, int historyCount) {
    switch (tab) {
      case AppTab.generate:
        return 'Multi-Format Generator';
      case AppTab.scan:
        return 'Scanner & Decoder';
      case AppTab.history:
        return '$historyCount Saved Codes';
    }
  }

  Widget _buildTabBody(BuildContext context) {
    switch (controller.activeTab) {
      case AppTab.generate:
        return GenerateTab(controller: controller);
      case AppTab.scan:
        return ScanTab(controller: controller);
      case AppTab.history:
        return HistoryTab(controller: controller);
    }
  }
}
