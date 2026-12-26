import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/remote/sutradhaar_remote_control.dart';
import '../../core/theme/theme_controller.dart';
import '../../dashboard/models/dashboard_models.dart';
import '../../dashboard/state/sutradhaar_controller.dart';
import '../models/settings_models.dart';
import '../../security/security_controller.dart';
import '../../security/screens/security_dashboard_view.dart';
import '../../security/services/local_biometric_service.dart';
import '../../security/localization/app_strings.dart' as sec_l10n;
import '../services/feedback_service.dart';
import '../screens/telegram_backup_screen.dart';
import '../state/settings_controller.dart';
import '../theme/sutradhaar_theme.dart';
import 'app_icon.dart';
import 'settings_primitives.dart';
import '../../notifications/app_notification_hub.dart';
import '../../notifications/notification_settings_screen.dart';
import '../../notifications/services/panchang_notifier.dart';
import 'app_update_screen.dart';

class CategoryMetadata {
  final SettingsCategoryId id;
  final String title;
  final String subtitle;
  final AppGlyph glyph;

  const CategoryMetadata({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.glyph,
  });

  static const List<CategoryMetadata> all = [
    CategoryMetadata(
      id: SettingsCategoryId.general,
      title: 'General',
      subtitle: 'Language, region & startup behavior',
      glyph: AppGlyph.sliders,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.appearance,
      title: 'Appearance & Theme',
      subtitle: 'Light & dark mode, surfaces & accents',
      glyph: AppGlyph.palette,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.notifications,
      title: 'Notifications & Alerts',
      subtitle: 'Push alerts, digests & quiet hours',
      glyph: AppGlyph.bell,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.privacy,
      title: 'Privacy & Security',
      subtitle: 'Master PIN, biometrics & per-app lock',
      glyph: AppGlyph.shield,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.storage,
      title: 'Storage, Data & Support',
      subtitle: 'Cache, backup, export & reset',
      glyph: AppGlyph.hardDrive,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.appUpdate,
      title: 'App Update',
      subtitle: 'GitHub APK updates, changelog & verification',
      glyph: AppGlyph.systemUpdate,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.hidden,
      title: 'Hidden & Secret',
      subtitle: 'Calculator secret PIN vault, encrypted media & trash',
      glyph: AppGlyph.lock,
    ),
  ];

  static CategoryMetadata byId(SettingsCategoryId id) {
    return all.firstWhere((c) => c.id == id);
  }
}

class CategoryDetailBody extends StatelessWidget {
  final SettingsCategoryId categoryId;
  final SettingsController controller;
  final SutradhaarController? sutradhaarController;

  const CategoryDetailBody({
    super.key,
    required this.categoryId,
    required this.controller,
    this.sutradhaarController,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = controller.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        switch (categoryId) {
          SettingsCategoryId.general => _GeneralSection(controller: controller),
          SettingsCategoryId.appearance => _AppearanceSection(
              controller: controller,
              sutradhaarController: sutradhaarController,
            ),
          SettingsCategoryId.notifications =>
            _NotificationsSection(controller: controller),
          SettingsCategoryId.privacy => _PrivacySection(controller: controller),
          SettingsCategoryId.storage => _StorageSection(controller: controller),
          SettingsCategoryId.appUpdate => AppUpdateContent(
              tokens: tokens,
              onExportBackup: controller.backupNow,
            ),
          SettingsCategoryId.hidden => _HiddenSection(controller: controller),
        },
      ],
    );
  }
}

class _GeneralSection extends StatelessWidget {
  final SettingsController controller;

  const _GeneralSection({required this.controller});

  static const List<String> _regions = [
    'India (IST)',
    'United States (PST)',
    'United Kingdom (GMT)',
    'Japan (JST)',
  ];

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Workspace & Interaction',
          tokens: t,
          children: [
            Builder(
              builder: (context) {
                final availableTools = kAllSutradhaarTools
                    .where((tool) => !tool.isComingSoon)
                    .toList();
                final validIds = <String>{
                  'dashboard',
                  ...availableTools.map((tool) => tool.id),
                };
                final selectedId = validIds.contains(s.startupScreen)
                    ? s.startupScreen
                    : 'dashboard';
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: t.rowVerticalPadding,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: t.pillBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          AppGlyph.compass,
                          size: 17,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Default Startup Screen',
                              style: t.bodyStyle(14, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Open this app by default on launch',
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: t.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedId,
                            dropdownColor: t.cardBackground,
                            iconEnabledColor: t.accent,
                            isDense: true,
                            style: TextStyle(
                              fontSize: 12.5 * t.textScaleFactor,
                              fontWeight: FontWeight.w600,
                              color: t.accent,
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: 'dashboard',
                                child: Text('Dashboard'),
                              ),
                              for (final tool in availableTools)
                                DropdownMenuItem<String>(
                                  value: tool.id,
                                  child: Text(tool.name),
                                ),
                            ],
                            onChanged: (val) {
                              if (val == null) return;
                              final label = val == 'dashboard'
                                  ? 'Dashboard'
                                  : availableTools
                                      .firstWhere((e) => e.id == val)
                                      .name;
                              controller.updateState(
                                s.copyWith(startupScreen: val),
                                toastText: 'Startup screen set to $label',
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            SettingToggleRow(
              glyph: AppGlyph.save,
              title: 'Auto-Save Drafts',
              subtitle: 'Continuously save notes & prompts locally',
              value: s.autoSaveDrafts,
              onChanged: (val) => controller.updateState(
                s.copyWith(autoSaveDrafts: val),
                toastText: val ? 'Auto-save enabled' : 'Auto-save paused',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.vibrate,
              title: 'Haptic Feedback',
              subtitle: 'Subtle tactile clicks on switches & actions',
              value: s.hapticFeedback,
              onChanged: (val) => controller.updateState(
                s.copyWith(hapticFeedback: val),
                toastText: val ? 'Haptic feedback enabled' : 'Haptic feedback muted',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.volume,
              title: 'Sound Effects',
              subtitle: 'Soft system clicks on UI interactions',
              value: s.soundEffects,
              onChanged: (val) => controller.updateState(
                s.copyWith(soundEffects: val),
                toastText: val ? 'Sound effects enabled' : 'Sound effects muted',
              ),
              tokens: t,
            ),
            ValueListenableBuilder<Box>(
              valueListenable:
                  Hive.box('settings_box').listenable(keys: ['skip_splash_screen']),
              builder: (context, box, _) {
                final skipSplash =
                    box.get('skip_splash_screen', defaultValue: false) == true;
                return SettingToggleRow(
                  glyph: AppGlyph.sliders,
                  title: "Don't Show Splash Screen",
                  subtitle: 'Open dashboard directly on app launch',
                  value: skipSplash,
                  onChanged: (val) {
                    box.put('skip_splash_screen', val);
                    controller.showToast(
                      val ? 'Splash screen disabled' : 'Splash screen enabled',
                    );
                  },
                  tokens: t,
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  void _showRegionPicker(BuildContext context) {
    final t = controller.tokens;
    final s = controller.state;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Select Region & Timezone', style: t.headingStyle(16)),
                const SizedBox(height: 10),
                ..._regions.map((region) {
                  final bool active = region == s.region;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      region,
                      style: t.bodyStyle(
                        14,
                        weight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? t.accent : t.textPrimary,
                      ),
                    ),
                    trailing: active
                        ? AppIcon(AppGlyph.check, size: 18, color: t.accent)
                        : null,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      controller.updateState(
                        s.copyWith(region: region),
                        toastText: 'Region updated to $region',
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  final SettingsController controller;
  final SutradhaarController? sutradhaarController;

  const _AppearanceSection({
    required this.controller,
    this.sutradhaarController,
  });

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;
    final bool isDark =
        sutradhaarController?.isDark ?? (s.colorMode == AppColorMode.dark);

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'App Theme',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: isDark ? AppGlyph.moon : AppGlyph.sun,
              title: isDark ? 'Dark Mode' : 'Light Mode',
              subtitle: isDark ? 'Dark theme active across app' : 'Light theme active across app',
              value: isDark,
              tokens: t,
              onChanged: (val) {
                controller.updateState(
                  s.copyWith(
                    colorMode: val ? AppColorMode.dark : AppColorMode.light,
                  ),
                  toastText: val ? 'Dark mode enabled' : 'Light mode enabled',
                );
                final dash = sutradhaarController;
                if (dash != null && dash.isDark != val) {
                  dash.toggleTheme();
                } else if (ThemeController.instance.isDark != val) {
                  ThemeController.instance.setDarkMode(val);
                }
              },
            ),
          ],
        ),
        if (sutradhaarController != null) ...[
          const SizedBox(height: 16),

          // Dashboard Header & Layout Customization
          ListenableBuilder(
            listenable: sutradhaarController!,
            builder: (context, _) {
              final c = sutradhaarController!;
              final widgets = c.widgetConfig;

              return SettingsSectionCard(
                sectionLabel: 'Dashboard Customization',
                tokens: t,
                children: [
                  SettingToggleRow(
                    glyph: AppGlyph.layoutGrid,
                    title: 'Compact Dashboard Density',
                    subtitle: 'Tighter layout spacing for dashboard widgets',
                    value: c.isCompactDensity,
                    onChanged: (_) => c.toggleCompactDensity(),
                    tokens: t,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Dashboard Widgets & Order',
                              style: t.bodyStyle(14, weight: FontWeight.w600),
                            ),
                            GestureDetector(
                              onTap: c.resetDashboardLayout,
                              child: Text(
                                'Reset Order',
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 11.5 * t.textScaleFactor,
                                  fontWeight: FontWeight.w700,
                                  color: t.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Show, hide, or reorder widgets on the home dashboard',
                          style: t.bodyStyle(12,
                              weight: FontWeight.w400, color: t.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < widgets.length; i++) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: t.pillBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: widgets[i].visible
                                    ? t.borderSubtle
                                    : t.borderSubtle.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => c.toggleWidgetVisibility(widgets[i].id),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: widgets[i].visible
                                          ? t.accent.withValues(alpha: 0.14)
                                          : t.cardBackground,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: AppIcon(
                                      widgets[i].visible
                                          ? AppGlyph.eye
                                          : AppGlyph.eyeOff,
                                      size: 16,
                                      color: widgets[i].visible
                                          ? t.accent
                                          : t.textMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    widgets[i].label,
                                    style: TextStyle(
                                      fontSize: 13 * t.textScaleFactor,
                                      fontWeight: widgets[i].visible
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: widgets[i].visible
                                          ? t.textPrimary
                                          : t.textMuted,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: i > 0
                                          ? () => c.moveWidgetOrder(i, -1)
                                          : null,
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.arrow_upward_rounded,
                                          size: 16,
                                          color: i > 0
                                              ? t.textSecondary
                                              : t.textMuted.withValues(alpha: 0.3),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: i < widgets.length - 1
                                          ? () => c.moveWidgetOrder(i, 1)
                                          : null,
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.arrow_downward_rounded,
                                          size: 16,
                                          color: i < widgets.length - 1
                                              ? t.textSecondary
                                              : t.textMuted.withValues(alpha: 0.3),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _ColorModeCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final AppGlyph glyph;
  final bool selected;
  final Color previewBg;
  final Color previewCard;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onTap;

  const _ColorModeCard({
    required this.label,
    required this.subtitle,
    required this.glyph,
    required this.selected,
    required this.previewBg,
    required this.previewCard,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? tokens.accentSoft : tokens.pillBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? tokens.accent : tokens.borderSubtle,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: previewBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: tokens.borderStrong),
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(
                    glyph,
                    size: 15,
                    color: previewBg.computeLuminance() > 0.5
                        ? const Color(0xFF0F172A)
                        : Colors.white,
                  ),
                ),
                if (selected)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: tokens.accent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(AppGlyph.check, size: 12, color: tokens.onAccent),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: tokens.bodyStyle(
                13.5,
                weight: FontWeight.w700,
                color: selected ? tokens.accent : tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: tokens.bodyStyle(
                11,
                weight: FontWeight.w400,
                color: tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurfacePresetChip extends StatelessWidget {
  final String label;
  final Color swatchBg;
  final Color swatchCard;
  final bool selected;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onTap;

  const _SurfacePresetChip({
    required this.label,
    required this.swatchBg,
    required this.swatchCard,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? tokens.accentSoft : tokens.pillBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? tokens.accent : tokens.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: swatchBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: tokens.borderStrong),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: swatchCard,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11 * tokens.textScaleFactor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? tokens.accent : tokens.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsSection extends StatefulWidget {
  final SettingsController controller;

  const _NotificationsSection({required this.controller});

  @override
  State<_NotificationsSection> createState() => _NotificationsSectionState();
}

class _NotificationsSectionState extends State<_NotificationsSection> {
  final Map<String, bool> _toggles = {};
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadToggles();
  }

  Future<void> _loadToggles() async {
    const keys = [
      AppNotificationHub.toggleCalendar,
      AppNotificationHub.toggleKhata,
      AppNotificationHub.toggleWarranty,
      AppNotificationHub.toggleFinance,
      AppNotificationHub.toggleHabit,
      AppNotificationHub.toggleNotes,
    ];
    for (final k in keys) {
      _toggles[k] = await AppNotificationHub.instance.isToggleEnabled(k);
    }
    if (mounted) setState(() => _isLoaded = true);
  }

  Future<void> _updateToggle(String key, bool val) async {
    await AppNotificationHub.instance.setToggleEnabled(key, val);
    setState(() => _toggles[key] = val);
    if (key == AppNotificationHub.toggleCalendar && val) {
      await PanchangNotifier.scheduleDailyPanchangNotification();
    }
  }

  Future<void> _fireTestNotification() async {
    await AppNotificationHub.instance.scheduleExact(
      id: 999002,
      title: 'Settings Notification Test',
      body: 'Real notification channel test fired successfully!',
      scheduledTime: DateTime.now().add(const Duration(seconds: 2)),
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Calendar & Panchang',
      payload: 'test_notification',
    );
    if (mounted) {
      widget.controller.showToast(
        'Test notification scheduled (arriving in 2s)...',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.controller.tokens;

    if (!_isLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Real Alert Channels',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: AppGlyph.sun,
              title: 'Daily Morning Panchang',
              subtitle: '8:00 AM daily Tithi, Sunrise & Rahu Kaal alerts',
              value: _toggles[AppNotificationHub.toggleCalendar] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleCalendar, val),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.bookOpen,
              title: 'Apna Khata Payment Dues',
              subtitle: 'Alerts 1 day before & on customer due dates',
              value: _toggles[AppNotificationHub.toggleKhata] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleKhata, val),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.shield,
              title: 'Warranty Expirations',
              subtitle: 'Reminders 30, 7, and 1 day prior to warranty expiry',
              value: _toggles[AppNotificationHub.toggleWarranty] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleWarranty, val),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.barChart,
              title: 'ArthaFlow Budget Warnings',
              subtitle: 'Warnings when monthly spending crosses 80% limit',
              value: _toggles[AppNotificationHub.toggleFinance] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleFinance, val),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.bell,
              title: 'Habit Streak Alarms',
              subtitle: 'Daily exact-time reminders for active habits',
              value: _toggles[AppNotificationHub.toggleHabit] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleHabit, val),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.clock,
              title: 'Notes Due Reminders',
              subtitle: 'Alerts for pinned notes with target due dates',
              value: _toggles[AppNotificationHub.toggleNotes] ?? true,
              onChanged: (val) => _updateToggle(AppNotificationHub.toggleNotes, val),
              tokens: t,
            ),
          ],
        ),
      ],
    );
  }
}

class _TimePillButton extends StatelessWidget {
  final String label;
  final String value;
  final bool enabled;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onTap;

  const _TimePillButton({
    required this.label,
    required this.value,
    required this.enabled,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: tokens.pillBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: tokens.bodyStyle(12,
                  weight: FontWeight.w500, color: tokens.textSecondary),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13 * tokens.textScaleFactor,
                fontWeight: FontWeight.w700,
                color: tokens.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySection extends StatefulWidget {
  final SettingsController controller;

  const _PrivacySection({required this.controller});

  @override
  State<_PrivacySection> createState() => _PrivacySectionState();
}

class _PrivacySectionState extends State<_PrivacySection> {
  final SecurityController _sec = SecurityController.instance;

  @override
  Widget build(BuildContext context) {
    final SutradhaarThemeTokens t = widget.controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Account Protection',
          tokens: t,
          children: [
            ListenableBuilder(
              listenable: _sec,
              builder: (context, _) {
                final s = _sec.settings;
                return Column(
                  children: [
                    SwitchListTile(
                      title: const Text('App Lock'),
                      subtitle: Text(
                        s.pinIsSet ? 'Salted PIN & biometrics ready' : 'Set a 4-digit PIN to enable',
                      ),
                      value: s.appLockEnabled,
                      onChanged: (v) {
                        if (!s.pinIsSet || !v) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ListenableBuilder(
                                listenable: _sec,
                                builder: (ctx, _) => SecurityDashboardView(
                                  controller: _sec,
                                  strings: sec_l10n.AppStrings(_sec.settings.language),
                                  onBack: () => Navigator.of(ctx).pop(),
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        _sec.setMasterLock(true);
                      },
                    ),
                    ListTile(
                      title: const Text('App lock settings'),
                      subtitle: const Text('PIN, biometric, per-app lock'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ListenableBuilder(
                            listenable: _sec,
                            builder: (ctx, _) => SecurityDashboardView(
                              controller: _sec,
                              strings: sec_l10n.AppStrings(_sec.settings.language),
                              onBack: () => Navigator.of(ctx).pop(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Text(
                'App lock protects your 4-digit PIN using a salted SHA-256 hash in secure storage and supports real device biometrics (Touch ID / Face ID) via local_auth. Per-app lock for Calculator, Vault, Habit, etc. is inside app lock settings.',
                style: t.bodyStyle(11.5, weight: FontWeight.w400, color: t.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}


class _StorageSection extends StatefulWidget {
  final SettingsController controller;

  const _StorageSection({required this.controller});

  @override
  State<_StorageSection> createState() => _StorageSectionState();
}

class _StorageSectionState extends State<_StorageSection> {
  @override
  void initState() {
    super.initState();
    widget.controller.calculateRealStorage();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;

    return ListenableBuilder(
      listenable: Listenable.merge([c, SutradhaarRemoteControl.instance]),
      builder: (context, _) {
        final remote = SutradhaarRemoteControl.instance;
        if (!remote.isUserLoggedIn) {
          return Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: t.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.borderSubtle, width: 1.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: t.accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(AppGlyph.lock, size: 22, color: t.accent),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Sign in required',
                  textAlign: TextAlign.center,
                  style: t.bodyStyle(16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Log in to access Storage & Data Backup (Local export and Cloud Backup both require an account).',
                  textAlign: TextAlign.center,
                  style: t.bodyStyle(12.5, color: t.textSecondary),
                ),
              ],
            ),
          );
        }
        final isPaidPlan = remote.userTier != 'starter';
        final totalBytes = c.totalStorageBytes;
        final safeTotal = totalBytes > 0 ? totalBytes.toDouble() : 1.0;
        final docsFlex = ((c.docsStorageBytes / safeTotal) * 100).round().clamp(1, 100);
        final cacheFlex = ((c.cacheStorageBytes / safeTotal) * 100).round().clamp(1, 100);
        final appFlex = ((c.appDataStorageBytes / safeTotal) * 100).round().clamp(1, 100);

        final totalFormatted = c.formatBytes(totalBytes);
        final docsFormatted = c.formatBytes(c.docsStorageBytes);
        final cacheFormatted = c.formatBytes(c.cacheStorageBytes);
        final appDataFormatted = c.formatBytes(c.appDataStorageBytes);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Storage Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: t.cardBackground,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: t.borderSubtle, width: 1.1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ON-DEVICE STORAGE',
                        style: TextStyle(
                          fontSize: 10.5 * t.textScaleFactor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: t.textMuted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: t.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Offline â€¢ Local',
                          style: TextStyle(
                            fontSize: 10.5 * t.textScaleFactor,
                            fontWeight: FontWeight.w700,
                            color: t.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        totalFormatted,
                        style: TextStyle(
                          fontSize: 28 * t.textScaleFactor,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          'used',
                          style: t.bodyStyle(13, weight: FontWeight.w500, color: t.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 10,
                      child: Row(
                        children: [
                          Expanded(
                            flex: docsFlex,
                            child: Container(color: t.accent),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: cacheFlex,
                            child: Container(color: const Color(0xFFF59E0B)),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: appFlex,
                            child: Container(color: t.success),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      _LegendDot(color: t.accent, label: 'Docs & Media: $docsFormatted', tokens: t),
                      _LegendDot(color: const Color(0xFFF59E0B), label: 'Cache: $cacheFormatted', tokens: t),
                      _LegendDot(color: t.success, label: 'Vault & Data: $appDataFormatted', tokens: t),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: c.calculateRealStorage,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(42),
                            side: BorderSide(color: t.borderSubtle),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(Icons.refresh_rounded, size: 16, color: t.accent),
                          label: Text(
                            'Refresh',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: t.textPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: c.clearCache,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(42),
                            backgroundColor: const Color(0xFFF59E0B),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: AppIcon(AppGlyph.trash, size: 15, color: Colors.white),
                          label: const Text(
                            'Clear Cache',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: t.borderSubtle),
                  SettingToggleRow(
                    glyph: AppGlyph.hardDrive,
                    title: 'Auto Cache Cleanup (50 MB)',
                    subtitle: 'Auto-clears temporary cache above 50 MB',
                    value: c.state.autoClearCache50MB,
                    tokens: t,
                    onChanged: (val) => c.updateState(
                      c.state.copyWith(autoClearCache50MB: val),
                      toastText: val
                          ? 'Auto cache maintenance enabled (50 MB limit)'
                          : 'Auto cache maintenance disabled',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Unified Cloud Backup & File Manager Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: t.cardBackground,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: t.borderSubtle, width: 1.1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: t.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(AppGlyph.shield, size: 19, color: t.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cloud Backup & Sync',
                              style: t.bodyStyle(15, weight: FontWeight.w800),
                            ),
                            Text(
                              'Encrypted backup, import & local file export',
                              style: t.bodyStyle(11.5, color: t.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () {
                      if (!isPaidPlan) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cloud Backup is a Pro / Parivaar / Founder feature. Starter includes Save to Local.',
                            ),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TelegramBackupScreen(),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: isPaidPlan ? t.accent : t.pillBackground,
                      foregroundColor: isPaidPlan ? Colors.white : t.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      isPaidPlan ? Icons.cloud_done_rounded : Icons.lock_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isPaidPlan
                          ? 'Open Cloud Backup (Max 4 Latest)'
                          : 'Cloud Backup (Pro Plan Only)',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showBackupPasswordDialog(context, c),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            side: BorderSide(color: t.borderSubtle),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: AppIcon(AppGlyph.save, size: 15, color: t.accent),
                          label: Text(
                            'Save to Local',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.textPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _handleRestoreTap(context, c),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            side: BorderSide(color: t.danger.withValues(alpha: 0.35)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: AppIcon(AppGlyph.rotateCcw, size: 15, color: t.danger),
                          label: Text(
                            'Import / Restore',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.danger),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showBackupPasswordDialog(BuildContext context, SettingsController controller) {
    final passwordCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        final t = controller.tokens;
        return AlertDialog(
          backgroundColor: t.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Backup Encryption (Optional)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter an optional password to encrypt your backup file with AES encryption. Leave empty for standard backup.',
                style: TextStyle(fontSize: 12, color: t.textSecondary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                style: TextStyle(fontSize: 13, color: t.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Encryption Password (Optional)',
                  hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: TextStyle(color: t.textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                controller.backupNow(password: passwordCtrl.text.trim());
              },
              style: ElevatedButton.styleFrom(backgroundColor: t.accent),
              child: const Text('Export Backup', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _handleRestoreTap(BuildContext context, SettingsController controller) async {
    final rawJson = await controller.pickBackupFileContent();
    if (rawJson == null) return;

    try {
      final restored = await controller.processRestore(rawJson);
      if (restored) return;
    } on FormatException catch (e) {
      if (e.message == 'ENCRYPTED_BACKUP_PASSWORD_REQUIRED') {
        if (!context.mounted) return;
        final passwordCtrl = TextEditingController();
        showDialog(
          context: context,
          builder: (ctx) {
            final t = controller.tokens;
            return AlertDialog(
              backgroundColor: t.cardBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: Text(
                'Encrypted Backup File',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.textPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This backup is password encrypted. Enter the password to decrypt and restore your data.',
                    style: TextStyle(fontSize: 12, color: t.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    style: TextStyle(fontSize: 13, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Backup Password',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Cancel', style: TextStyle(color: t.textMuted)),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    controller.processRestore(rawJson, password: passwordCtrl.text.trim());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: t.accent),
                  child: const Text('Decrypt & Restore', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      }
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final SutradhaarThemeTokens tokens;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: tokens.bodyStyle(11,
                weight: FontWeight.w500, color: tokens.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  final AppGlyph glyph;
  final String title;
  final String subtitle;
  final bool isDanger;
  final SutradhaarThemeTokens tokens;
  final VoidCallback onTap;

  const _ActionRow({
    required this.glyph,
    required this.title,
    required this.subtitle,
    this.isDanger = false,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 15,
          vertical: tokens.rowVerticalPadding,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isDanger ? tokens.dangerSoft : tokens.pillBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                glyph,
                size: 17,
                color: isDanger ? tokens.danger : tokens.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tokens.bodyStyle(
                      14,
                      weight: FontWeight.w600,
                      color: isDanger ? tokens.danger : tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: tokens.bodyStyle(
                      12,
                      weight: FontWeight.w400,
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppIcon(
              AppGlyph.chevronRight,
              size: 17,
              color: isDanger ? tokens.danger : tokens.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _HiddenSection extends StatelessWidget {
  final SettingsController controller;

  const _HiddenSection({required this.controller});

  static const _storage = FlutterSecureStorage();
  static const _vaultPinKey = 'sutradhaar_hidden_vault_pin_v1';

  Future<String?> _readVaultPin() async {
    try {
      final v = await _storage.read(key: _vaultPinKey);
      return (v != null && v.isNotEmpty) ? v : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeVaultPin(String pin) async {
    await _storage.write(key: _vaultPinKey, value: pin);
  }

  Future<void> _handleForgotPin(BuildContext context) async {
    final result = await LocalBiometricAuthService().authenticate(
      localizedReason: 'Verify with biometric or screen lock to reset Hidden Vault PIN',
      biometricOnly: false,
    );
    if (!context.mounted) return;
    if (!result.isSuccess) {
      controller.showToast(
        'Verification cancelled or failed',
        isError: true,
      );
      return;
    }
    await _showSetOrResetPinDialog(
      context,
      title: 'Reset Hidden Vault PIN',
      subtitle: 'Identity verified. Set a new 4â€“6 digit PIN for your Hidden Vault.',
    );
  }

  Future<String?> _showSetOrResetPinDialog(
    BuildContext context, {
    required String title,
    required String subtitle,
    bool enableAfterSet = false,
  }) async {
    final t = controller.tokens;
    final newPinCtrl = TextEditingController();
    final confirmPinCtrl = TextEditingController();
    String? errorText;

    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: t.isDark ? 0.65 : 0.45),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.borderSubtle, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(AppGlyph.lock, size: 18, color: t.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: t.bodyStyle(15, weight: FontWeight.w800)),
                          Text(
                            subtitle,
                            style: t.bodyStyle(11.5, color: t.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(fontSize: 14, color: t.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'New Vault PIN (4â€“6 digits)',
                    counterText: '',
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(fontSize: 14, color: t.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Confirm New PIN',
                    counterText: '',
                    isDense: true,
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    final pin = newPinCtrl.text.trim();
                    final confirm = confirmPinCtrl.text.trim();
                    if (pin.length < 4 || pin.length > 6) {
                      setState(() => errorText = 'PIN must be 4â€“6 digits');
                      return;
                    }
                    if (pin != confirm) {
                      setState(() => errorText = 'PINs do not match');
                      return;
                    }
                    await _writeVaultPin(pin);
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop(pin);
                    if (enableAfterSet) {
                      controller.updateState(
                        controller.state.copyWith(hiddenVaultEnabled: true),
                        toastText: 'Hidden Vault PIN set & Vault enabled!',
                        feedback: FeedbackKind.success,
                      );
                    } else {
                      controller.showToast('Hidden Vault PIN updated');
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: t.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Vault PIN',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Cancel', style: TextStyle(color: t.textMuted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _promptPinAndToggle(BuildContext context, bool nextValue) async {
    final savedPin = await _readVaultPin();
    if (!context.mounted) return;

    if (savedPin == null) {
      if (nextValue) {
        await _showSetOrResetPinDialog(
          context,
          title: 'Set Hidden Vault PIN',
          subtitle: 'Create a separate PIN for your Hidden Vault.',
          enableAfterSet: true,
        );
      } else {
        controller.updateState(
          controller.state.copyWith(hiddenVaultEnabled: false),
          toastText: 'Hidden Vault Disabled',
          feedback: FeedbackKind.success,
        );
      }
      return;
    }

    final t = controller.tokens;
    final pinCtrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: t.isDark ? 0.65 : 0.45),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.borderSubtle, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(AppGlyph.lock, size: 18, color: t.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nextValue
                                ? 'Enable Hidden Vault'
                                : 'Disable Hidden Vault',
                            style: t.bodyStyle(15, weight: FontWeight.w800),
                          ),
                          Text(
                            'Enter your Hidden Vault PIN',
                            style: t.bodyStyle(12, color: t.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(fontSize: 14, color: t.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Hidden Vault PIN',
                    counterText: '',
                    isDense: true,
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _handleForgotPin(context);
                    },
                    icon: Icon(Icons.fingerprint_rounded, size: 16, color: t.accent),
                    label: Text(
                      'Forgot PIN? Biometric / Screen Lock',
                      style: TextStyle(fontSize: 11.5, color: t.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    final pin = pinCtrl.text.trim();
                    if (pin != savedPin) {
                      setState(() => errorText = 'Incorrect Hidden Vault PIN');
                      return;
                    }
                    Navigator.of(ctx).pop();
                    controller.updateState(
                      controller.state.copyWith(
                        hiddenVaultEnabled: nextValue,
                        hiddenVaultStealthMode:
                            nextValue ? controller.state.hiddenVaultStealthMode : false,
                      ),
                      toastText: nextValue
                          ? 'Hidden Vault Enabled! Enter [PIN] == in Calculator'
                          : 'Hidden Vault Disabled',
                      feedback: FeedbackKind.success,
                    );
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: t.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Cancel', style: TextStyle(color: t.textMuted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _promptChangePin(BuildContext context) async {
    final savedPin = await _readVaultPin();
    if (!context.mounted) return;
    if (savedPin == null) {
      await _showSetOrResetPinDialog(
        context,
        title: 'Set Hidden Vault PIN',
        subtitle: 'No Vault PIN is set yet. Create a 4â€“6 digit PIN.',
      );
      return;
    }

    final t = controller.tokens;
    final oldPinCtrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: t.isDark ? 0.65 : 0.45),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: t.borderSubtle, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Confirm Old Vault PIN',
                  style: t.bodyStyle(15.5, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter your current Hidden Vault PIN to change it.',
                  style: t.bodyStyle(12, color: t.textSecondary),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: oldPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(fontSize: 14, color: t.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Current Vault PIN',
                    counterText: '',
                    isDense: true,
                    errorText: errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _handleForgotPin(context);
                    },
                    icon: Icon(Icons.fingerprint_rounded, size: 16, color: t.accent),
                    label: Text(
                      'Forgot PIN? Biometric / Screen Lock',
                      style: TextStyle(fontSize: 11.5, color: t.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    if (oldPinCtrl.text.trim() != savedPin) {
                      setState(() => errorText = 'Incorrect current PIN');
                      return;
                    }
                    Navigator.of(ctx).pop();
                    _showSetOrResetPinDialog(
                      context,
                      title: 'Set New Vault PIN',
                      subtitle: 'Choose a new 4â€“6 digit PIN for your Hidden Vault.',
                    );
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: t.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Cancel', style: TextStyle(color: t.textMuted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Secret Calculator Vault',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Secret Access Trick:\nOnce enabled, open the Calculator, enter your separate Hidden Vault PIN followed by "==" (double equals), and the Hidden Vault will open instantly.',
                    style: t.bodyStyle(12,
                        weight: FontWeight.w500, color: t.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  SettingToggleRow(
                    glyph: AppGlyph.lock,
                    title: 'Enable Hidden Vault',
                    subtitle: 'Protected by separate Hidden Vault PIN',
                    value: s.hiddenVaultEnabled,
                    tokens: t,
                    onChanged: (val) => _promptPinAndToggle(context, val),
                  ),
                  SettingToggleRow(
                    glyph: AppGlyph.compass,
                    title: 'Stealth Mode',
                    subtitle: 'Open Calculator decoy on launch (enter PIN = to reveal header, shake/flip to re-lock)',
                    value: s.hiddenVaultStealthMode,
                    tokens: t,
                    onChanged: (val) async {
                      if (val && !s.hiddenVaultEnabled) {
                        controller.showToast(
                          'Enable Hidden Vault first',
                          isError: true,
                        );
                        return;
                      }
                      final savedPin = await _readVaultPin();
                      if (!context.mounted) return;
                      if (val && savedPin == null) {
                        controller.showToast(
                          'Set a Hidden Vault PIN first',
                          isError: true,
                        );
                        return;
                      }
                      controller.updateState(
                        s.copyWith(hiddenVaultStealthMode: val),
                        toastText: val
                            ? 'Stealth Mode ON â€” enter [PIN] = in Calculator to unlock'
                            : 'Stealth Mode OFF',
                        feedback: FeedbackKind.success,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _promptChangePin(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        side: BorderSide(color: t.borderSubtle),
                        foregroundColor: t.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: AppIcon(AppGlyph.lock, size: 16, color: t.accent),
                      label: const Text(
                        'Change / Reset Vault PIN',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
