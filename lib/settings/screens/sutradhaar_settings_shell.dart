import 'package:flutter/material.dart';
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
  final VoidCallback? onBack;

  const SutradhaarSettingsShell({
    super.key,
    required this.controller,
    this.onBack,
  });

  @override
  State<SutradhaarSettingsShell> createState() => _SutradhaarSettingsShellState();
}

class _SutradhaarSettingsShellState extends State<SutradhaarSettingsShell> {
  final GlobalKey<NavigatorState> _subNavKey = GlobalKey<NavigatorState>();
  SettingsCategoryId? _activeSubCategory;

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
        pageBuilder: (_, __, ___) => _CategorySubScreenPage(
          categoryId: id,
          controller: widget.controller,
        ),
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.state;
        final t = widget.controller.tokens;

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool canShowFramed = constraints.maxWidth >= 480 && s.usePhoneFrame;
            final bool showViewportToggle = constraints.maxWidth >= 480;

            final Widget mobileBody = _buildMobileViewport(
              context: context,
              state: s,
              tokens: t,
              isFramed: canShowFramed,
            );

            return Scaffold(
              backgroundColor: canShowFramed ? t.outerBackdrop : t.canvasBackground,
              body: Stack(
                children: [
                  if (canShowFramed)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 402,
                            maxHeight: 844,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: t.canvasBackground,
                              borderRadius: BorderRadius.circular(38),
                              border: Border.all(
                                color: t.isDark
                                    ? const Color(0xFF28344D)
                                    : const Color(0xFFD5DCE4),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: t.isDark ? 0.55 : 0.12,
                                  ),
                                  blurRadius: 36,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(36),
                              child: mobileBody,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    mobileBody,

                  if (showViewportToggle)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: GestureDetector(
                        onTap: widget.controller.togglePhoneFrame,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: t.cardBackground,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: t.borderSubtle),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                s.usePhoneFrame
                                    ? AppGlyph.maximize
                                    : AppGlyph.smartphone,
                                size: 14,
                                color: t.accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                s.usePhoneFrame ? 'Full Mobile' : 'Phone Frame',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: t.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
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
                  GestureDetector(
                    onTap: isSubScreen
                        ? _backToMainSettings
                        : () => widget.controller.showToast(
                              'Returning to Sutradhaar ${state.startupScreen}',
                            ),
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
                      if (!isSubScreen) ...[
                        const SizedBox(width: 6),
                        _HeaderIconButton(
                          glyph: state.isFavorite
                              ? AppGlyph.starFilled
                              : AppGlyph.star,
                          iconColor: state.isFavorite
                              ? const Color(0xFFF59E0B)
                              : tokens.textSecondary,
                          tokens: tokens,
                          onTap: widget.controller.toggleFavorite,
                        ),
                      ],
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
      case SettingsCategoryId.account:
        return '${s.fullName} • ${s.workspace}';
      case SettingsCategoryId.notifications:
        return s.quietHoursEnabled
            ? 'Quiet ${s.formatTime(s.quietStartHour, s.quietStartMinute)}–${s.formatTime(s.quietEndHour, s.quietEndMinute)}'
            : (s.pushNotifications ? 'Alerts active' : 'Muted');
      case SettingsCategoryId.privacy:
        return s.twoFactorEnabled ? '2FA On • ${s.activeSessions.length} devices' : '${s.activeSessions.length} devices';
      case SettingsCategoryId.ai:
        return '${s.aiEngine} • ${s.responseStyle}';
      case SettingsCategoryId.storage:
        return '${s.usedStorageGb.toStringAsFixed(2)} / ${s.totalStorageGb.toStringAsFixed(1)} GB used';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 14, 16, 84),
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
                'Sutradhaar v2.4.0 • ${s.colorMode == AppColorMode.dark ? 'Dark' : 'Light'} Mode',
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

        // 7 Category Drill-Down Cards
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
  }
}

class _CategorySubScreenPage extends StatelessWidget {
  final SettingsCategoryId categoryId;
  final SettingsController controller;

  const _CategorySubScreenPage({
    required this.categoryId,
    required this.controller,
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
