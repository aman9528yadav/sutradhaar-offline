import 'package:flutter/material.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../../dashboard/state/sutradhaar_controller.dart' hide ToastMessage;
import '../../security/localization/app_strings.dart' as sec_l10n;
import '../../security/screens/lock_screen_view.dart';
import '../../security/screens/security_dashboard_view.dart';
import '../../security/state/security_controller.dart';
import '../../security/theme/sutradhaar_theme.dart' as sec_theme;
import '../models/settings_models.dart';
import '../services/feedback_service.dart';
import '../state/settings_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/category_subscreens.dart';
import '../widgets/settings_primitives.dart';
import '../widgets/sutradhaar_logo.dart';

class SutradhaarSettingsShell extends StatefulWidget {
  final SettingsController controller;
  final SecurityController? securityController;
  final SutradhaarController? sutradhaarController;
  final SettingsCategoryId? initialCategory;
  final VoidCallback? onBack;

  const SutradhaarSettingsShell({
    super.key,
    required this.controller,
    this.securityController,
    this.sutradhaarController,
    this.initialCategory,
    this.onBack,
  });

  @override
  State<SutradhaarSettingsShell> createState() => _SutradhaarSettingsShellState();
}

class _SutradhaarSettingsShellState extends State<SutradhaarSettingsShell> {
  final GlobalKey<NavigatorState> _subNavKey = GlobalKey<NavigatorState>();
  SettingsCategoryId? _activeSubCategory;

  SecurityController get _effectiveSecCtrl =>
      widget.securityController ?? SecurityController.instance;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _activeSubCategory = widget.initialCategory;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.initialCategory != null) {
          _openCategory(widget.initialCategory!);
        }
      });
    }
  }

  @override
  void dispose() {
    _effectiveSecCtrl.clearSectionChallengeSilently();
    super.dispose();
  }

  void _openCategory(SettingsCategoryId id) {
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    setState(() => _activeSubCategory = id);

    FeedbackService.trigger(
      kind: FeedbackKind.selection,
      hapticsEnabled: widget.controller.state.hapticFeedback,
      soundEnabled: widget.controller.state.soundEffects,
    );

    _subNavKey.currentState?.push(
      PageRouteBuilder<void>(
        settings: RouteSettings(name: 'category_${id.name}'),
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) {
          if (id == SettingsCategoryId.privacy) {
            return ListenableBuilder(
              listenable: _effectiveSecCtrl,
              builder: (ctx, _) {
                final secStrings = sec_l10n.AppStrings(
                  _effectiveSecCtrl.settings.language,
                );
                if (_effectiveSecCtrl.sectionChallenge != null) {
                  return Theme(
                    data: sec_theme.SutradhaarTheme.build(),
                    child: Scaffold(
                      backgroundColor:
                          sec_theme.SutradhaarTokens.obsidianGold.bgPrimary,
                      body: LockScreenView(
                        controller: _effectiveSecCtrl,
                        strings: secStrings,
                        autoPromptBiometrics: true,
                        onCancelSectionChallenge:
                            _effectiveSecCtrl.cancelSectionChallenge,
                      ),
                    ),
                  );
                }
                return SecurityDashboardView(
                  controller: _effectiveSecCtrl,
                  strings: secStrings,
                  onBack: _backToMainSettings,
                );
              },
            );
          }
          return _CategorySubScreenPage(
            categoryId: id,
            controller: widget.controller,
            sutradhaarController: widget.sutradhaarController,
          );
        },
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final outCurved = CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(curved),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset.zero,
                end: const Offset(-0.22, 0.0),
              ).animate(outCurved),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.7, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  void _backToMainSettings() {
    if (_effectiveSecCtrl.sectionChallenge != null) {
      _effectiveSecCtrl.cancelSectionChallenge();
    }
    if (_subNavKey.currentState?.canPop() ?? false) {
      _subNavKey.currentState?.pop();
    }
    setState(() => _activeSubCategory = null);
    FeedbackService.trigger(
      kind: FeedbackKind.light,
      hapticsEnabled: widget.controller.state.hapticFeedback,
      soundEnabled: widget.controller.state.soundEffects,
    );
  }

  void _handleBack(BuildContext context) {
    // Back gesture / system back: pop sub-screen, else leave settings, else pop route.
    if (_subNavKey.currentState?.canPop() ?? false) {
      _backToMainSettings();
      return;
    }
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    final NavigatorState nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.state;
        final t = widget.controller.tokens;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (didPop) return;
            _handleBack(context);
          },
          child: Scaffold(
            backgroundColor: t.canvasBackground,
            body: _buildMobileViewport(
              context: context,
              state: s,
              tokens: t,
              isFramed: false,
            ),
          ),
        );
      },
    );
  }
  Widget _buildMobileViewport({
    required BuildContext context,
    required SutradhaarSettingsState state,
    required SutradhaarThemeTokens tokens,
    required bool isFramed,
  }) {
    final bool isSubScreen = _activeSubCategory != null;
    // Security & Privacy: hide header + theme toggle.
    final bool hideChrome = _activeSubCategory == SettingsCategoryId.privacy;
    final CategoryMetadata? activeMeta =
        isSubScreen ? CategoryMetadata.byId(_activeSubCategory!) : null;
    final CategoryBadgeColors? activeBadge =
        isSubScreen ? tokens.categoryColors(_activeSubCategory!) : null;

    return ColoredBox(
      color: tokens.canvasBackground,
      child: SafeArea(
        top: !isFramed,
        bottom: !isFramed,
        child: Column(
          children: [
            if (isFramed) _StatusBarRow(state: state, tokens: tokens),

            // Top Navigation Header (No bottom nav bar anywhere)
            if (!hideChrome)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              decoration: BoxDecoration(
                color: tokens.canvasBackground,
                border: Border(
                  bottom: BorderSide(color: tokens.borderSubtle, width: 1),
                ),
              ),
              child: Row(
                children: [
                  if (isSubScreen)
                    GestureDetector(
                      onTap: _backToMainSettings,
                      child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.cardBackground,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: tokens.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            AppGlyph.arrowLeft,
                            size: 14,
                            color: tokens.textPrimary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isSubScreen ? 'Settings' : 'Hub',
                            style: TextStyle(
                              fontSize: 12.5 * tokens.textScaleFactor,
                              fontWeight: FontWeight.w600,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSubScreen && activeMeta != null && activeBadge != null) ...[
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: activeBadge.background,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            alignment: Alignment.center,
                            child: AppIcon(
                              activeMeta.glyph,
                              size: 13,
                              color: activeBadge.foreground,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              activeMeta.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.bodyStyle(15, weight: FontWeight.w700),
                            ),
                          ),
                        ] else ...[
                          SutradhaarLogo(
                            size: 19,
                            strokeColor: tokens.textPrimary,
                            accentColor: tokens.accent,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Settings',
                            style: tokens.bodyStyle(15.5, weight: FontWeight.w700),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!hideChrome)
                        _HeaderIconButton(
                          glyph: state.colorMode == AppColorMode.dark
                              ? AppGlyph.sun
                              : AppGlyph.moon,
                          iconColor: state.colorMode == AppColorMode.dark
                              ? const Color(0xFFFBBF24)
                              : tokens.textSecondary,
                          tokens: tokens,
                          onTap: widget.controller.toggleColorMode,
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Nested Drill-Down Navigator
            Expanded(
              child: Stack(
                children: [
                  Navigator(
                    key: _subNavKey,
                    onGenerateInitialRoutes: (_, __) => [
                      PageRouteBuilder<void>(
                        settings: const RouteSettings(name: 'main_settings'),
                        pageBuilder: (_, __, ___) => _MainCategoryListView(
                          controller: widget.controller,
                          onSelectCategory: _openCategory,
                        ),
                      ),
                    ],
                  ),

                  // Floating Toast Notification
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: IgnorePointer(
                      ignoring: widget.controller.toast == null,
                      child: AnimatedSlide(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        offset: widget.controller.toast != null
                            ? Offset.zero
                            : const Offset(0, 1.4),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: widget.controller.toast != null ? 1.0 : 0.0,
                          child: widget.controller.toast == null
                              ? const SizedBox.shrink()
                              : _FloatingToastPill(
                                  toast: widget.controller.toast!,
                                  tokens: tokens,
                                  onDismiss: widget.controller.dismissToast,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBarRow extends StatelessWidget {
  final SutradhaarSettingsState state;
  final SutradhaarThemeTokens tokens;

  const _StatusBarRow({
    required this.state,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            state.formatTime(11, 42),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          Container(
            width: 84,
            height: 20,
            decoration: BoxDecoration(
              color: tokens.isDark ? Colors.black : const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(AppGlyph.signal, size: 13, color: tokens.textPrimary),
              const SizedBox(width: 5),
              AppIcon(AppGlyph.wifi, size: 13, color: tokens.textPrimary),
              const SizedBox(width: 5),
              AppIcon(AppGlyph.battery, size: 14, color: tokens.textPrimary),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final AppGlyph glyph;
  final Color iconColor;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.glyph,
    required this.iconColor,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: tokens.cardBackground,
          shape: BoxShape.circle,
          border: Border.all(color: tokens.borderSubtle),
        ),
        alignment: Alignment.center,
        child: AppIcon(glyph, size: 15, color: iconColor),
      ),
    );
  }
}

class _MainCategoryListView extends StatelessWidget {
  final SettingsController controller;
  final ValueChanged<SettingsCategoryId> onSelectCategory;

  const _MainCategoryListView({
    required this.controller,
    required this.onSelectCategory,
  });

  String _liveSummary(SettingsCategoryId id, SutradhaarSettingsState s) {
    switch (id) {
      case SettingsCategoryId.general:
        return '${s.language} • ${s.use24HourFormat ? '24h' : '12h'} • ${s.startupScreen}';
      case SettingsCategoryId.appearance:
        final modeName = s.colorMode == AppColorMode.dark ? 'Dark' : 'Light';
        return '$modeName • ${SutradhaarThemeTokens.accentLabel(s.accentPreset)}';
      case SettingsCategoryId.notifications:
        return s.quietHoursEnabled
            ? 'Quiet ${s.formatTime(s.quietStartHour, s.quietStartMinute)}–${s.formatTime(s.quietEndHour, s.quietEndMinute)}'
            : (s.pushNotifications ? 'Alerts active' : 'Muted');
      case SettingsCategoryId.privacy:
        final secLock = SecurityController.instance.settings.appLockEnabled;
        return secLock ? 'App Lock On • Salted PIN & Biometrics' : 'App Lock Off';
      case SettingsCategoryId.storage:
        return '${controller.formatBytes(controller.totalStorageBytes)} local storage used';
      case SettingsCategoryId.appUpdate:
        final remote = SutradhaarRemoteControl.instance;
        if (remote.isCurrentBuildRecalled) {
          return 'Build recalled • Action needed';
        }
        if (remote.isUpdateAvailable) {
          return 'Update v${remote.latestVersionName} ready';
        }
        return 'v${remote.appVersionName} • Up to date';
      case SettingsCategoryId.hidden:
        return 'Hidden Vault ${s.hiddenVaultEnabled ? 'Enabled' : 'Disabled'}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SutradhaarRemoteControl.instance,
      builder: (context, _) {
        final s = controller.state;
        final t = controller.tokens;

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
      children: [
        // Hero Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings', style: t.headingStyle(26)),
                  const SizedBox(height: 4),
                  Text(
                    'Customize your Sutradhaar experience',
                    style: t.bodyStyle(
                      13.5,
                      weight: FontWeight.w400,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PressableScaleTile(
              onTap: () => controller.showToast(
                'Sutradhaar v${SutradhaarRemoteControl.instance.appVersionName} • ${s.colorMode == AppColorMode.dark ? 'Dark' : 'Light'} Mode',
              ),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.accentSoft,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: t.accent.withValues(alpha: 0.25)),
                ),
                alignment: Alignment.center,
                child: SutradhaarLogo(
                  size: 22,
                  strokeColor: t.accent,
                  accentColor: t.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 6 Category Drill-Down Cards
        ...CategoryMetadata.all.map((cat) {
          final badge = t.categoryColors(cat.id);
          return Padding(
            padding: EdgeInsets.only(bottom: t.cardGap),
            child: PressableScaleTile(
              onTap: () => onSelectCategory(cat.id),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: t.cardVerticalPadding,
                ),
                decoration: BoxDecoration(
                  color: t.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.borderSubtle, width: 1),
                  boxShadow: t.isDark
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.025),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: badge.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(cat.glyph, size: 19, color: badge.foreground),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat.title,
                            style: t.bodyStyle(14.5, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cat.subtitle,
                            style: t.bodyStyle(
                              12,
                              weight: FontWeight.w400,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 115),
                      child: Text(
                        _liveSummary(cat.id, s),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10.5 * t.textScaleFactor,
                          fontWeight: FontWeight.w600,
                          color: t.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppIcon(
                      AppGlyph.chevronRight,
                      size: 17,
                      color: t.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
        );
      },
    );
  }
}

class _CategorySubScreenPage extends StatelessWidget {
  final SettingsCategoryId categoryId;
  final SettingsController controller;
  final SutradhaarController? sutradhaarController;

  const _CategorySubScreenPage({
    required this.categoryId,
    required this.controller,
    this.sutradhaarController,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final t = controller.tokens;
        return ColoredBox(
          color: t.canvasBackground,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
            children: [
              CategoryDetailBody(
                categoryId: categoryId,
                controller: controller,
                sutradhaarController: sutradhaarController,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingToastPill extends StatelessWidget {
  final ToastMessage toast;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onDismiss;

  const _FloatingToastPill({
    required this.toast,
    required this.tokens,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final Color barBg = tokens.isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFF0F172A);

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onDismiss,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: barBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: toast.isError
                  ? tokens.danger.withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              AppIcon(
                toast.isError ? AppGlyph.alertCircle : AppGlyph.check,
                size: 16,
                color: toast.isError
                    ? const Color(0xFFF87171)
                    : const Color(0xFF34D399),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  toast.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5 * tokens.textScaleFactor,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
