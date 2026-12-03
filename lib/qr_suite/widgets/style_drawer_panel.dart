import 'package:flutter/material.dart';
import '../core/feedback_helper.dart';
import '../core/qr_codec.dart';
import '../state/qr_suite_controller.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';
import 'app_pickers.dart';

class StyleDrawerPanel extends StatelessWidget {
  final QrSuiteController controller;

  const StyleDrawerPanel({super.key, required this.controller});

  static const List<({ModuleShape id, String label})> _shapeOptions =
      <({ModuleShape id, String label})>[
    (id: ModuleShape.square, label: 'Square'),
    (id: ModuleShape.rounded, label: 'Rounded'),
    (id: ModuleShape.dots, label: 'Dots'),
  ];

  static const List<({CenterBadge id, String label})> _badgeOptions =
      <({CenterBadge id, String label})>[
    (id: CenterBadge.none, label: 'None'),
    (id: CenterBadge.brand, label: 'QR Brand'),
    (id: CenterBadge.upi, label: 'UPI ₹'),
    (id: CenterBadge.wifi, label: 'Wi-Fi'),
    (id: CenterBadge.event, label: 'Event'),
    (id: CenterBadge.geo, label: 'Pin'),
    (id: CenterBadge.chat, label: 'Chat'),
    (id: CenterBadge.custom, label: 'Initials'),
  ];

  static const List<({String code, String desc})> _ecLevels =
      <({String code, String desc})>[
    (code: 'L', desc: '7%'),
    (code: 'M', desc: '15%'),
    (code: 'Q', desc: '25%'),
    (code: 'H', desc: '30%'),
  ];

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final double ratio = controller.contrastRatio;
    final bool goodContrast = ratio >= 3.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'QR Style, Badge & Contrast',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => controller.toggleStylePanel(false),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AppIcon(
                    AppGlyph.x,
                    size: 16,
                    color: tokens.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kColorSwatches.map((ColorSwatchPreset sw) {
              final bool selected =
                  controller.fgColor.toARGB32() == sw.fg.toARGB32() &&
                      controller.bgColor.toARGB32() == sw.bg.toARGB32();
              return InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  FeedbackHelper.selection();
                  controller.updateField(() {
                    controller.fgColor = sw.fg;
                    controller.bgColor = sw.bg;
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: selected ? tokens.accentSoftBg : tokens.surfaceSubtle,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? tokens.accent : tokens.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: sw.fg,
                          shape: BoxShape.circle,
                          border: Border.all(color: tokens.borderStrong),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        sw.name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? tokens.accentSoftText
                              : tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _ColorTileButton(
                  label: 'Foreground',
                  color: controller.fgColor,
                  onTap: () async {
                    final Color? picked = await AppPickers.pickColor(
                      context,
                      title: 'Foreground Color',
                      initialColor: controller.fgColor,
                    );
                    if (picked != null) {
                      controller.updateField(() => controller.fgColor = picked);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ColorTileButton(
                  label: 'Background',
                  color: controller.bgColor,
                  onTap: () async {
                    final Color? picked = await AppPickers.pickColor(
                      context,
                      title: 'Background Color',
                      initialColor: controller.bgColor,
                    );
                    if (picked != null) {
                      controller.updateField(() => controller.bgColor = picked);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: goodContrast ? tokens.emeraldBg : tokens.amberBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: goodContrast ? tokens.emeraldBorder : tokens.amberBorder,
              ),
            ),
            child: Row(
              children: <Widget>[
                AppIcon(
                  goodContrast ? AppGlyph.shieldCheck : AppGlyph.shieldAlert,
                  size: 15,
                  color: goodContrast ? tokens.emeraldSolid : tokens.amberText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    goodContrast
                        ? 'Good scan contrast'
                        : 'Low contrast — may fail scan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                          goodContrast ? tokens.emeraldText : tokens.amberText,
                    ),
                  ),
                ),
                Text(
                  '${ratio.toStringAsFixed(1)}:1',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: goodContrast ? tokens.emeraldText : tokens.amberText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Module Shape',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: _shapeOptions.map((sh) {
              final bool active = controller.moduleShape == sh.id;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: sh.id == ModuleShape.dots ? 0 : 6,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      FeedbackHelper.selection();
                      controller
                          .updateField(() => controller.moduleShape = sh.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? tokens.accent : tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active ? tokens.accent : tokens.border,
                        ),
                      ),
                      child: Text(
                        sh.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              active ? tokens.onAccent : tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            'Center Badge / Icon',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 2.35,
            children: _badgeOptions.map((b) {
              final bool active = controller.centerBadge == b.id;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  FeedbackHelper.selection();
                  controller.updateField(() => controller.centerBadge = b.id);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? tokens.accent : tokens.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: active ? tokens.accent : tokens.border,
                    ),
                  ),
                  child: Text(
                    b.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: active ? tokens.onAccent : tokens.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (controller.centerBadge == CenterBadge.custom) ...<Widget>[
            const SizedBox(height: 8),
            TextFormField(
              initialValue: controller.customBadgeText,
              maxLength: 3,
              textCapitalization: TextCapitalization.characters,
              onChanged: (String val) =>
                  controller.updateField(() => controller.customBadgeText = val),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
              decoration: InputDecoration(
                counterText: '',
                hintText: 'Initials (e.g. QR)',
                hintStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
                filled: true,
                fillColor: tokens.surfaceSubtle,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: tokens.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: tokens.border),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Error Correction Level',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: _ecLevels.map((lvl) {
              final bool active = controller.ecLevel == lvl.code;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: lvl.code == 'H' ? 0 : 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      FeedbackHelper.selection();
                      controller.updateField(() => controller.ecLevel = lvl.code);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? tokens.accent : tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active ? tokens.accent : tokens.border,
                        ),
                      ),
                      child: Text(
                        '${lvl.code} · ${lvl.desc}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              active ? tokens.onAccent : tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ColorTileButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ColorTileButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tokens.textSecondary,
              ),
            ),
            Container(
              width: 24,
              height: 20,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: tokens.borderStrong),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
