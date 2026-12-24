import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../hidden_vault/hidden_vault_screen.dart';
import 'models/calculator_models.dart';
import 'services/calculator_storage_service.dart';
import 'state/calculator_controller.dart';
import 'utils/calculator_utils.dart';
import 'widgets/calculator_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  final bool darkMode;
  final String? initialExpression;

  const CalculatorScreen({
    super.key,
    this.darkMode = false,
    this.initialExpression,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final LocalStorageService _storage = LocalStorageService();
  CalculatorController? _controller;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    await _storage.init();
    if (!mounted) return;
    final ctrl = CalculatorController(_storage);
    ctrl.onOpenHiddenVault = () async {
      await Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: HiddenVaultScreen.routeName),
          builder: (_) => HiddenVaultScreen(darkMode: widget.darkMode),
        ),
      );
      ctrl.refreshHiddenVaultSetting();
    };
    if (widget.initialExpression != null && widget.initialExpression!.isNotEmpty) {
      ctrl.insertHistoryResult(widget.initialExpression!);
    }
    setState(() {
      _controller = ctrl;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    if (ctrl == null) {
      final p = ThemePalettes.resolve('emerald', widget.darkMode);
      return Scaffold(
        backgroundColor: p.outerBg,
        body: Center(
          child: CircularProgressIndicator(color: p.swatch),
        ),
      );
    }

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final palette = ThemePalettes.resolve(
          ctrl.accentId,
          ctrl.isDarkTheme,
        );
        return CalculatorHomeScreen(
          controller: ctrl,
          palette: palette,
        );
      },
    );
  }
}

class CalculatorHomeScreen extends StatefulWidget {
  final CalculatorController controller;
  final AccentPaletteSpec palette;

  const CalculatorHomeScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  @override
  State<CalculatorHomeScreen> createState() => _CalculatorHomeScreenState();
}

class _CalculatorHomeScreenState extends State<CalculatorHomeScreen> {
  bool _openingCustomize = false;
  bool _openingHistory = false;
  bool _openingBudget = false;

  @override
  void didUpdateWidget(covariant CalculatorHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSheets();
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncSheets);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSheets);
    super.dispose();
  }

  void _syncSheets() {
    if (!mounted) return;
    final c = widget.controller;

    if (c.customizeOpen && !_openingCustomize) {
      _openingCustomize = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => CustomizeSheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingCustomize = false;
          if (c.customizeOpen) c.setCustomizeOpen(false);
        });
      });
    }

    if (c.historyOpen && !_openingHistory) {
      _openingHistory = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => HistorySheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingHistory = false;
          if (c.historyOpen) c.setHistoryOpen(false);
        });
      });
    }

    if (c.budgetModalOpen && !_openingBudget) {
      _openingBudget = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AnimatedBuilder(
            animation: c,
            builder: (_, __) => AddBudgetSheet(
              controller: c,
              palette: ThemePalettes.resolve(c.accentId, c.isDarkTheme),
            ),
          ),
        ).whenComplete(() {
          _openingBudget = false;
          if (c.budgetModalOpen) c.closeBudgetModal();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideFrame = screenWidth >= 600;

    return Scaffold(
      backgroundColor: p.outerBg,
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 448),
            margin: EdgeInsets.symmetric(
              vertical: isWideFrame ? 8 : 0,
              horizontal: isWideFrame ? 12 : 0,
            ),
            padding: const EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 12),
            decoration: BoxDecoration(
              color: p.frameBg,
              borderRadius: isWideFrame ? BorderRadius.circular(24) : BorderRadius.zero,
              border: isWideFrame
                  ? Border.all(color: p.frameBorder, width: 1)
                  : null,
              boxShadow: isWideFrame
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TopHeaderBar(controller: c, palette: p),
                if (c.statusBanner.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.accentSoftBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.accentSoftBorder, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            c.statusBanner,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: p.accentSoftFg,
                            ),
                          ),
                        ),
                        if (c.undoPayload != null) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: c.handleUndoAction,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.primaryBtnBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Undo',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: p.primaryBtnFg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
                      color: p.pillBg,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.setHistoryOpen(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.pillBorder, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.history, size: 14, color: p.accentText),
                              const SizedBox(width: 6),
                              Text(
                                'History',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${c.historyItems.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.accentText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: p.primaryBtnBg,
                      borderRadius: BorderRadius.circular(12),
                      elevation: 1,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => c.openBudgetWithAmount(c.activeNumericAmount),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.plus, size: 14, color: p.primaryBtnFg),
                              const SizedBox(width: 4),
                              Text(
                                'Add to Budget',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.primaryBtnFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: DisplaySection(controller: c, palette: p),
                ),
                ModeSelectorBar(controller: c, palette: p),
                const SizedBox(height: 8),
                if (c.mode == CalcMode.standard) ...[
                  StandardToolsSection(controller: c, palette: p),
                  const SizedBox(height: 6),
                ],
                if (c.mode == CalcMode.scientific)
                  ScientificKeypad(controller: c, palette: p),
                if (c.mode == CalcMode.programmer)
                  ProgrammerKeypad(controller: c, palette: p),
                MainKeypadGrid(controller: c, palette: p),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
