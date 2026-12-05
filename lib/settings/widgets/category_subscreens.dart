import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/settings_models.dart';
import '../services/feedback_service.dart';
import '../state/settings_controller.dart';
import '../theme/sutradhaar_theme.dart';
import 'app_icon.dart';
import 'settings_primitives.dart';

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
      id: SettingsCategoryId.account,
      title: 'Account & Profile',
      subtitle: 'Personal info, workspace & password',
      glyph: AppGlyph.user,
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
      subtitle: '2FA, sessions & data visibility',
      glyph: AppGlyph.shield,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.ai,
      title: 'Sutradhaar AI & Workspace',
      subtitle: 'Model routing, tone & grounding',
      glyph: AppGlyph.cpu,
    ),
    CategoryMetadata(
      id: SettingsCategoryId.storage,
      title: 'Storage, Data & Support',
      subtitle: 'Cache, backup, export & reset',
      glyph: AppGlyph.hardDrive,
    ),
  ];

  static CategoryMetadata byId(SettingsCategoryId id) {
    return all.firstWhere((c) => c.id == id);
  }
}

class CategoryDetailBody extends StatelessWidget {
  final SettingsCategoryId categoryId;
  final SettingsController controller;

  const CategoryDetailBody({
    super.key,
    required this.categoryId,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = controller.tokens;
    final meta = CategoryMetadata.byId(categoryId);
    final badge = tokens.categoryColors(categoryId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Sub-Screen Hero Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: badge.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: AppIcon(meta.glyph, size: 23, color: badge.foreground),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.title, style: tokens.headingStyle(18)),
                    const SizedBox(height: 3),
                    Text(
                      meta.subtitle,
                      style: tokens.bodyStyle(
                        12.5,
                        weight: FontWeight.w400,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        switch (categoryId) {
          SettingsCategoryId.general => _GeneralSection(controller: controller),
          SettingsCategoryId.appearance => _AppearanceSection(controller: controller),
          SettingsCategoryId.account => _AccountSection(controller: controller),
          SettingsCategoryId.notifications =>
            _NotificationsSection(controller: controller),
          SettingsCategoryId.privacy => _PrivacySection(controller: controller),
          SettingsCategoryId.ai => _AiSection(controller: controller),
          SettingsCategoryId.storage => _StorageSection(controller: controller),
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
          sectionLabel: 'Localization & Time',
          tokens: t,
          children: [
            SettingSegmentedRow(
              glyph: AppGlyph.globe,
              title: 'App Language',
              subtitle: 'Interface & AI default language (${s.language})',
              options: const ['English', 'हिन्दी', 'मराठी', 'தமிழ்'],
              selected: s.language,
              onSelected: (val) => controller.updateState(
                s.copyWith(language: val),
                toastText: 'Language switched to $val',
              ),
              tokens: t,
            ),
            InkWell(
              onTap: () => _showRegionPicker(context),
              child: Padding(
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
                      child: AppIcon(AppGlyph.clock, size: 17, color: t.textSecondary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Region & Timezone',
                              style: t.bodyStyle(14, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('Formats dates & schedules',
                              style: t.bodyStyle(12,
                                  weight: FontWeight.w400, color: t.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s.region,
                        style: TextStyle(
                          fontSize: 12 * t.textScaleFactor,
                          fontWeight: FontWeight.w600,
                          color: t.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SettingToggleRow(
              glyph: AppGlyph.clock,
              title: '24-Hour Time Format',
              subtitle: s.use24HourFormat ? 'Example: 22:00' : 'Example: 10:00 PM',
              value: s.use24HourFormat,
              onChanged: (val) => controller.updateState(
                s.copyWith(use24HourFormat: val),
                toastText: val ? '24-hour clock enabled' : '12-hour AM/PM clock enabled',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          sectionLabel: 'Workspace & Interaction',
          tokens: t,
          children: [
            SettingSegmentedRow(
              glyph: AppGlyph.compass,
              title: 'Default Startup Screen',
              subtitle: 'Screen shown when launching Sutradhaar',
              options: const ['Hub', 'Workspace', 'Last Open'],
              selected: s.startupScreen,
              onSelected: (val) => controller.updateState(
                s.copyWith(startupScreen: val),
                toastText: 'Startup screen set to $val',
              ),
              tokens: t,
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

  const _AppearanceSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;
    final bool isDark = s.colorMode == AppColorMode.dark;

    return Column(
      children: [
        // Color Mode Selector (Light vs Dark)
        SettingsSectionCard(
          sectionLabel: 'Color Mode',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: _ColorModeCard(
                      label: 'Light Mode',
                      subtitle: 'Crisp daylight UI',
                      glyph: AppGlyph.sun,
                      selected: !isDark,
                      previewBg: const Color(0xFFF8F9FA),
                      previewCard: Colors.white,
                      tokens: t,
                      onTap: () => controller.updateState(
                        s.copyWith(colorMode: AppColorMode.light),
                        toastText: 'Switched to Light Mode',
                        feedback: FeedbackKind.light,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ColorModeCard(
                      label: 'Dark Mode',
                      subtitle: 'Low-glare night UI',
                      glyph: AppGlyph.moon,
                      selected: isDark,
                      previewBg: const Color(0xFF0B0F19),
                      previewCard: const Color(0xFF131A29),
                      tokens: t,
                      onTap: () => controller.updateState(
                        s.copyWith(colorMode: AppColorMode.dark),
                        toastText: 'Switched to Dark Mode',
                        feedback: FeedbackKind.light,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Contextual Light or Dark Surface Presets
        SettingsSectionCard(
          sectionLabel: isDark ? 'Dark Surface Preset' : 'Light Surface Preset',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: isDark
                  ? Row(
                      children: [
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Midnight',
                            swatchBg: const Color(0xFF0B0F19),
                            swatchCard: const Color(0xFF131A29),
                            selected: s.darkPreset == DarkSurfacePreset.midnightSlate,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(darkPreset: DarkSurfacePreset.midnightSlate),
                              toastText: 'Surface: Midnight Slate',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Pure OLED',
                            swatchBg: const Color(0xFF000000),
                            swatchCard: const Color(0xFF0D1015),
                            selected: s.darkPreset == DarkSurfacePreset.pureOled,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(darkPreset: DarkSurfacePreset.pureOled),
                              toastText: 'Surface: Pure OLED Black',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Deep Indigo',
                            swatchBg: const Color(0xFF0D0F21),
                            swatchCard: const Color(0xFF161936),
                            selected: s.darkPreset == DarkSurfacePreset.deepIndigo,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(darkPreset: DarkSurfacePreset.deepIndigo),
                              toastText: 'Surface: Deep Indigo',
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Crisp Light',
                            swatchBg: const Color(0xFFF8F9FA),
                            swatchCard: const Color(0xFFFFFFFF),
                            selected: s.lightPreset == LightSurfacePreset.crispLight,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(lightPreset: LightSurfacePreset.crispLight),
                              toastText: 'Surface: Crisp Light',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Warm Paper',
                            swatchBg: const Color(0xFFFAF7F2),
                            swatchCard: const Color(0xFFFFFDF9),
                            selected: s.lightPreset == LightSurfacePreset.warmPaper,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(lightPreset: LightSurfacePreset.warmPaper),
                              toastText: 'Surface: Warm Paper',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SurfacePresetChip(
                            label: 'Pure White',
                            swatchBg: const Color(0xFFFFFFFF),
                            swatchCard: const Color(0xFFF1F5F9),
                            selected: s.lightPreset == LightSurfacePreset.pureWhite,
                            tokens: t,
                            onTap: () => controller.updateState(
                              s.copyWith(lightPreset: LightSurfacePreset.pureWhite),
                              toastText: 'Surface: Pure White',
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Brand Accent Color & Typography
        SettingsSectionCard(
          sectionLabel: 'Brand Accent & Density',
          tokens: t,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: t.rowVerticalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: t.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(AppGlyph.palette, size: 17, color: t.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Brand Accent',
                                style: t.bodyStyle(14, weight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(
                              'Active: ${SutradhaarThemeTokens.accentLabel(s.accentPreset)}',
                              style: t.bodyStyle(12,
                                  weight: FontWeight.w400, color: t.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: AccentPreset.values.map((preset) {
                      final Color swatchColor =
                          SutradhaarThemeTokens.resolveAccentColor(preset, isDark);
                      final bool active = s.accentPreset == preset;
                      return GestureDetector(
                        onTap: () => controller.updateState(
                          s.copyWith(accentPreset: preset),
                          toastText:
                              'Accent changed to ${SutradhaarThemeTokens.accentLabel(preset)}',
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: active
                                ? swatchColor.withValues(alpha: 0.14)
                                : t.pillBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: active ? swatchColor : t.borderSubtle,
                              width: active ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: swatchColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: active
                                    ? const AppIcon(
                                        AppGlyph.check,
                                        size: 11,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                SutradhaarThemeTokens.accentLabel(preset),
                                style: TextStyle(
                                  fontSize: 11.5 * t.textScaleFactor,
                                  fontWeight:
                                      active ? FontWeight.w700 : FontWeight.w500,
                                  color: active ? swatchColor : t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            SettingSegmentedRow(
              glyph: AppGlyph.type,
              title: 'Text Size',
              subtitle: 'Scales headings & body labels',
              options: const ['Small', 'Default', 'Large'],
              selected: switch (s.textScale) {
                TextScalePreset.small => 'Small',
                TextScalePreset.standard => 'Default',
                TextScalePreset.large => 'Large',
              },
              onSelected: (val) {
                final preset = switch (val) {
                  'Small' => TextScalePreset.small,
                  'Large' => TextScalePreset.large,
                  _ => TextScalePreset.standard,
                };
                controller.updateState(
                  s.copyWith(textScale: preset),
                  toastText: 'Text size set to $val',
                );
              },
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.layoutGrid,
              title: 'Compact Card Spacing',
              subtitle: 'Tighter vertical margins to show more items',
              value: s.compactSpacing,
              onChanged: (val) => controller.updateState(
                s.copyWith(compactSpacing: val),
                toastText:
                    val ? 'Compact density enabled' : 'Comfortable density restored',
              ),
              tokens: t,
            ),
          ],
        ),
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

class _AccountSection extends StatefulWidget {
  final SettingsController controller;

  const _AccountSection({required this.controller});

  @override
  State<_AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<_AccountSection> {
  bool _editingProfile = false;
  bool _editingPassword = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _roleCtrl;

  final TextEditingController _currentPassCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.state;
    _nameCtrl = TextEditingController(text: s.fullName);
    _emailCtrl = TextEditingController(text: s.email);
    _roleCtrl = TextEditingController(text: s.role);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _roleCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final role = _roleCtrl.text.trim();
    if (name.isEmpty || !email.contains('@')) {
      widget.controller.showToast(
        'Enter a valid name and email address',
        isError: true,
      );
      return;
    }
    widget.controller.updateState(
      widget.controller.state.copyWith(
        fullName: name,
        email: email,
        role: role.isEmpty ? 'Member' : role,
      ),
      toastText: 'Profile details updated',
      feedback: FeedbackKind.success,
    );
    setState(() => _editingProfile = false);
  }

  void _updatePassword() {
    final curr = _currentPassCtrl.text;
    final next = _newPassCtrl.text;
    if (curr.isEmpty) {
      setState(() => _passwordError = 'Enter your current password');
      return;
    }
    if (next.length < 8) {
      setState(() => _passwordError = 'New password must be at least 8 characters');
      return;
    }
    setState(() {
      _passwordError = null;
      _editingPassword = false;
      _currentPassCtrl.clear();
      _newPassCtrl.clear();
    });
    widget.controller.showToast(
      'Password updated successfully',
      feedback: FeedbackKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.state;
    final t = widget.controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Profile Identity',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: t.accent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          s.initials,
                          style: TextStyle(
                            color: t.onAccent,
                            fontWeight: FontWeight.w700,
                            fontSize: 16 * t.textScaleFactor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.fullName,
                                style: t.bodyStyle(15, weight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(s.email,
                                style: t.bodyStyle(12,
                                    weight: FontWeight.w400, color: t.textSecondary)),
                            const SizedBox(height: 2),
                            Text(s.role,
                                style: TextStyle(
                                  fontSize: 11.5 * t.textScaleFactor,
                                  fontWeight: FontWeight.w600,
                                  color: t.accent,
                                )),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _editingProfile = !_editingProfile;
                            if (_editingProfile) {
                              _nameCtrl.text = s.fullName;
                              _emailCtrl.text = s.email;
                              _roleCtrl.text = s.role;
                            }
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: t.pillBackground,
                          foregroundColor: t.textPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _editingProfile ? 'Close' : 'Edit',
                          style: TextStyle(
                            fontSize: 12 * t.textScaleFactor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeInOutCubic,
                    child: _editingProfile
                        ? Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Column(
                              children: [
                                _themedInput(
                                    controller: _nameCtrl,
                                    label: 'Full Name',
                                    tokens: t),
                                const SizedBox(height: 10),
                                _themedInput(
                                    controller: _emailCtrl,
                                    label: 'Email Address',
                                    tokens: t),
                                const SizedBox(height: 10),
                                _themedInput(
                                    controller: _roleCtrl,
                                    label: 'Role / Title',
                                    tokens: t),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => setState(
                                            () => _editingProfile = false),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: t.textSecondary,
                                          side: BorderSide(color: t.borderStrong),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                        ),
                                        child: const Text('Cancel'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: _saveProfile,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: t.accent,
                                          foregroundColor: t.onAccent,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                        ),
                                        child: const Text('Save Profile'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            SettingSegmentedRow(
              glyph: AppGlyph.building,
              title: 'Active Workspace',
              subtitle: 'Switch organization context',
              options: const ['Sutradhaar Core', 'Design Lab', 'Personal'],
              selected: s.workspace,
              onSelected: (val) => widget.controller.updateState(
                s.copyWith(workspace: val),
                toastText: 'Switched to $val',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          sectionLabel: 'Credentials & Session',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: t.pillBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child:
                            AppIcon(AppGlyph.keyRound, size: 17, color: t.textSecondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Account Password',
                                style: t.bodyStyle(14, weight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('Last changed 34 days ago',
                                style: t.bodyStyle(12,
                                    weight: FontWeight.w400, color: t.textSecondary)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _editingPassword = !_editingPassword;
                          _passwordError = null;
                        }),
                        style: TextButton.styleFrom(
                          backgroundColor: t.pillBackground,
                          foregroundColor: t.textPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          _editingPassword ? 'Cancel' : 'Change',
                          style: TextStyle(
                            fontSize: 12 * t.textScaleFactor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeInOutCubic,
                    child: _editingPassword
                        ? Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _themedInput(
                                  controller: _currentPassCtrl,
                                  label: 'Current Password',
                                  obscure: true,
                                  tokens: t,
                                ),
                                const SizedBox(height: 10),
                                _themedInput(
                                  controller: _newPassCtrl,
                                  label: 'New Password (min 8 chars)',
                                  obscure: true,
                                  tokens: t,
                                ),
                                if (_passwordError != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _passwordError!,
                                    style: TextStyle(
                                      fontSize: 11.5 * t.textScaleFactor,
                                      color: t.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _updatePassword,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: t.accent,
                                      foregroundColor: t.onAccent,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                    ),
                                    child: const Text('Update Password'),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => widget.controller.showToast(
                'Signed out of current preview session',
                feedback: FeedbackKind.medium,
              ),
              child: Padding(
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
                        color: t.dangerSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(AppGlyph.logOut, size: 17, color: t.danger),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Sign Out of Sutradhaar',
                      style: t.bodyStyle(14,
                          weight: FontWeight.w600, color: t.danger),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _themedInput({
    required TextEditingController controller,
    required String label,
    required SutradhaarThemeTokens tokens,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: tokens.bodyStyle(13.5, weight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 12.5 * tokens.textScaleFactor,
          color: tokens.textSecondary,
        ),
        filled: true,
        fillColor: tokens.pillBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: tokens.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: tokens.accent, width: 1.5),
        ),
      ),
    );
  }
}

class _NotificationsSection extends StatelessWidget {
  final SettingsController controller;

  const _NotificationsSection({required this.controller});

  Future<void> _pickQuietTime(BuildContext context, {required bool isStart}) async {
    final s = controller.state;
    final t = controller.tokens;
    final initial = isStart ? s.quietStartTime : s.quietEndTime;

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) {
        final theme = Theme.of(ctx);
        return MediaQuery(
          data: MediaQuery.of(ctx)
              .copyWith(alwaysUse24HourFormat: s.use24HourFormat),
          child: Theme(
            data: theme.copyWith(
              colorScheme: t.isDark
                  ? ColorScheme.dark(
                      primary: t.accent,
                      surface: t.cardBackground,
                      onSurface: t.textPrimary,
                    )
                  : ColorScheme.light(
                      primary: t.accent,
                      surface: t.cardBackground,
                      onSurface: t.textPrimary,
                    ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      final next = isStart
          ? s.copyWith(
              quietStartHour: picked.hour,
              quietStartMinute: picked.minute,
            )
          : s.copyWith(
              quietEndHour: picked.hour,
              quietEndMinute: picked.minute,
            );
      final formatted = next.formatTime(picked.hour, picked.minute);
      controller.updateState(
        next,
        toastText: isStart
            ? 'Quiet hours start set to $formatted'
            : 'Quiet hours end set to $formatted',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Alert Channels',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: AppGlyph.bell,
              title: 'Push Notifications',
              subtitle: 'Real-time alerts on this device',
              value: s.pushNotifications,
              onChanged: (val) => controller.updateState(
                s.copyWith(pushNotifications: val),
                toastText:
                    val ? 'Push notifications enabled' : 'Push notifications paused',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.mail,
              title: 'Weekly Email Digest',
              subtitle: 'Summary of workspace activity every Monday',
              value: s.emailDigest,
              onChanged: (val) => controller.updateState(
                s.copyWith(emailDigest: val),
                toastText: val ? 'Weekly digest enabled' : 'Weekly digest off',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.atSign,
              title: 'Mentions & Direct Replies',
              subtitle: 'Notify when teammates tag you',
              value: s.mentionsReplies,
              onChanged: (val) => controller.updateState(
                s.copyWith(mentionsReplies: val),
                toastText:
                    val ? 'Mention alerts enabled' : 'Mention alerts disabled',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.cpu,
              title: 'AI Task Completion Alerts',
              subtitle: 'Ping when long background workflows finish',
              value: s.aiCompletionAlerts,
              onChanged: (val) => controller.updateState(
                s.copyWith(aiCompletionAlerts: val),
                toastText: val ? 'AI task alerts enabled' : 'AI task alerts muted',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          sectionLabel: 'Focus & Quiet Hours',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: AppGlyph.moonStar,
              title: 'Scheduled Quiet Hours',
              subtitle: 'Mute non-urgent banners overnight',
              value: s.quietHoursEnabled,
              onChanged: (val) => controller.updateState(
                s.copyWith(quietHoursEnabled: val),
                toastText: val ? 'Quiet hours active' : 'Quiet hours disabled',
              ),
              tokens: t,
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: s.quietHoursEnabled ? 1.0 : 0.45,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _TimePillButton(
                        label: 'From',
                        value: s.formatTime(s.quietStartHour, s.quietStartMinute),
                        enabled: s.quietHoursEnabled,
                        tokens: t,
                        onTap: () => _pickQuietTime(context, isStart: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TimePillButton(
                        label: 'To',
                        value: s.formatTime(s.quietEndHour, s.quietEndMinute),
                        enabled: s.quietHoursEnabled,
                        tokens: t,
                        onTap: () => _pickQuietTime(context, isStart: false),
                      ),
                    ),
                  ],
                ),
              ),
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

class _PrivacySection extends StatelessWidget {
  final SettingsController controller;

  const _PrivacySection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Account Protection',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: AppGlyph.lock,
              title: 'Two-Factor Authentication (2FA)',
              subtitle: s.twoFactorEnabled
                  ? 'Authenticator app verified'
                  : 'Recommended for workspace security',
              value: s.twoFactorEnabled,
              onChanged: (val) => controller.updateState(
                s.copyWith(twoFactorEnabled: val),
                toastText: val ? '2FA protection enabled' : '2FA disabled',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.fingerprint,
              title: 'Biometric App Lock',
              subtitle: 'Require Face ID / Fingerprint on launch',
              value: s.biometricLock,
              onChanged: (val) => controller.updateState(
                s.copyWith(biometricLock: val),
                toastText:
                    val ? 'Biometric lock enabled' : 'Biometric lock turned off',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.barChart,
              title: 'Anonymous Diagnostics',
              subtitle: 'Share crash telemetry to improve Sutradhaar',
              value: s.shareDiagnostics,
              onChanged: (val) => controller.updateState(
                s.copyWith(shareDiagnostics: val),
                toastText: val
                    ? 'Diagnostic sharing enabled'
                    : 'Diagnostic sharing disabled',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          sectionLabel: 'Active Sessions (${s.activeSessions.length})',
          tokens: t,
          children: s.activeSessions.map((session) {
            final AppGlyph deviceGlyph = switch (session.deviceType) {
              'laptop' => AppGlyph.laptop,
              'tablet' => AppGlyph.tablet,
              _ => AppGlyph.smartphone,
            };
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: session.isCurrent ? t.accentSoft : t.pillBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      deviceGlyph,
                      size: 17,
                      color: session.isCurrent ? t.accent : t.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.deviceName,
                          style: t.bodyStyle(13.5, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${session.location} • ${session.lastActive}',
                          style: t.bodyStyle(11.5,
                              weight: FontWeight.w400, color: t.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (session.isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.successSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Current',
                        style: TextStyle(
                          fontSize: 11 * t.textScaleFactor,
                          fontWeight: FontWeight.w700,
                          color: t.success,
                        ),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: () => controller.revokeSession(session.id),
                      style: TextButton.styleFrom(
                        backgroundColor: t.dangerSoft,
                        foregroundColor: t.danger,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Revoke',
                        style: TextStyle(
                          fontSize: 11.5 * t.textScaleFactor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _AiSection extends StatelessWidget {
  final SettingsController controller;

  const _AiSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        SettingsSectionCard(
          sectionLabel: 'Intelligence & Routing',
          tokens: t,
          children: [
            SettingSegmentedRow(
              glyph: AppGlyph.brainCircuit,
              title: 'Default AI Engine',
              subtitle: 'Select reasoning depth vs latency',
              options: const ['Auto', 'Pro', 'Flash'],
              selected: s.aiEngine,
              onSelected: (val) => controller.updateState(
                s.copyWith(aiEngine: val),
                toastText: 'AI Engine set to $val',
              ),
              tokens: t,
            ),
            SettingSegmentedRow(
              glyph: AppGlyph.messageSquare,
              title: 'Response Tone & Depth',
              subtitle: 'Default output verbosity',
              options: const ['Concise', 'Balanced', 'Detailed'],
              selected: s.responseStyle,
              onSelected: (val) => controller.updateState(
                s.copyWith(responseStyle: val),
                toastText: 'Response style: $val',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          sectionLabel: 'Grounding & Memory',
          tokens: t,
          children: [
            SettingToggleRow(
              glyph: AppGlyph.search,
              title: 'Live Web Grounding',
              subtitle: 'Verify answers with real-time search',
              value: s.liveWebGrounding,
              onChanged: (val) => controller.updateState(
                s.copyWith(liveWebGrounding: val),
                toastText:
                    val ? 'Live web grounding enabled' : 'Web grounding paused',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.cpu,
              title: 'Cross-Thread Context Memory',
              subtitle: 'Remember project decisions across sessions',
              value: s.contextMemory,
              onChanged: (val) => controller.updateState(
                s.copyWith(contextMemory: val),
                toastText:
                    val ? 'Context memory enabled' : 'Context memory paused',
              ),
              tokens: t,
            ),
            SettingToggleRow(
              glyph: AppGlyph.bookOpen,
              title: 'Auto-Cite Workspace Sources',
              subtitle: 'Attach inline document references automatically',
              value: s.autoCiteSources,
              onChanged: (val) => controller.updateState(
                s.copyWith(autoCiteSources: val),
                toastText:
                    val ? 'Inline citations enabled' : 'Inline citations hidden',
              ),
              tokens: t,
            ),
          ],
        ),
      ],
    );
  }
}

class _StorageSection extends StatelessWidget {
  final SettingsController controller;

  const _StorageSection({required this.controller});

  void _showExportSheet(BuildContext context) {
    final t = controller.tokens;
    final jsonPayload = controller.state.toPrettyExportJson();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sutradhaar Settings JSON', style: t.headingStyle(16)),
                    ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: jsonPayload));
                        Navigator.of(ctx).pop();
                        controller.showToast(
                          'JSON configuration copied to clipboard',
                          feedback: FeedbackKind.success,
                        );
                      },
                      icon: AppIcon(AppGlyph.download, size: 15, color: t.onAccent),
                      label: const Text('Copy JSON'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.accent,
                        foregroundColor: t.onAccent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 220,
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: t.pillBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.borderSubtle),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      jsonPayload,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11 * t.textScaleFactor,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmReset(BuildContext context) {
    final t = controller.tokens;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Reset All Settings?', style: t.headingStyle(17)),
        content: Text(
          'This restores language, theme, notification schedules, AI presets, and sessions back to Sutradhaar factory defaults.',
          style: t.bodyStyle(13, weight: FontWeight.w400, color: t.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: TextStyle(color: t.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.resetAllSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: t.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Reset Defaults'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    final t = controller.tokens;

    return Column(
      children: [
        // Storage Breakdown Card
        SettingsSectionCard(
          sectionLabel: 'Workspace Storage',
          tokens: t,
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cloud & Local Footprint',
                          style: t.bodyStyle(14, weight: FontWeight.w600)),
                      Text(
                        '${s.usedStorageGb.toStringAsFixed(2)} / ${s.totalStorageGb.toStringAsFixed(1)} GB',
                        style: TextStyle(
                          fontSize: 12.5 * t.textScaleFactor,
                          fontWeight: FontWeight.w700,
                          color: t.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: s.storageRatio),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, ratio, _) {
                        return LinearProgressIndicator(
                          value: ratio,
                          minHeight: 9,
                          backgroundColor: t.pillBackground,
                          valueColor: AlwaysStoppedAnimation<Color>(t.accent),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LegendDot(
                        color: t.accent,
                        label: 'Docs ${s.docsStorageGb.toStringAsFixed(2)} GB',
                        tokens: t,
                      ),
                      _LegendDot(
                        color: const Color(0xFFF59E0B),
                        label: 'Cache ${s.aiCacheGb.toStringAsFixed(2)} GB',
                        tokens: t,
                      ),
                      _LegendDot(
                        color: t.success,
                        label: 'Media ${s.mediaStorageGb.toStringAsFixed(2)} GB',
                        tokens: t,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SettingToggleRow(
              glyph: AppGlyph.cloud,
              title: 'Cloud Auto-Backup',
              subtitle: 'Last synced today at 11:30 AM',
              value: s.cloudAutoBackup,
              onChanged: (val) => controller.updateState(
                s.copyWith(cloudAutoBackup: val),
                toastText:
                    val ? 'Cloud auto-backup active' : 'Cloud auto-backup paused',
              ),
              tokens: t,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Data Actions & Reset
        SettingsSectionCard(
          sectionLabel: 'Data & Support',
          tokens: t,
          children: [
            _ActionRow(
              glyph: AppGlyph.download,
              title: 'Export Settings & Data (JSON)',
              subtitle: 'Inspect or copy portable configuration',
              tokens: t,
              onTap: () => _showExportSheet(context),
            ),
            _ActionRow(
              glyph: AppGlyph.trash,
              title: 'Clear AI & Image Cache',
              subtitle: s.aiCacheGb > 0.05
                  ? 'Free up ${(s.aiCacheGb - 0.02).toStringAsFixed(2)} GB of temporary files'
                  : 'Cache is clean (0.02 GB)',
              tokens: t,
              onTap: controller.clearAiCache,
            ),
            _ActionRow(
              glyph: AppGlyph.helpCircle,
              title: 'Help Center & Release Notes',
              subtitle: 'Sutradhaar v2.4.0 • Build 2026.12',
              tokens: t,
              onTap: () => controller.showToast(
                'Sutradhaar v2.4.0 — All systems operational',
              ),
            ),
            _ActionRow(
              glyph: AppGlyph.rotateCcw,
              title: 'Reset All Settings',
              subtitle: 'Restore default preferences & appearance',
              isDanger: true,
              tokens: t,
              onTap: () => _confirmReset(context),
            ),
          ],
        ),
      ],
    );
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
        Text(
          label,
          style: tokens.bodyStyle(11,
              weight: FontWeight.w500, color: tokens.textSecondary),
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
