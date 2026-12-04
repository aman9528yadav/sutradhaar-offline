import 'package:flutter/material.dart';
import '../core/feedback_helper.dart';
import '../core/qr_codec.dart';
import '../state/qr_suite_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_pickers.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/qr_code_view.dart';
import '../widgets/style_drawer_panel.dart';

class GenerateTab extends StatelessWidget {
  final QrSuiteController controller;

  const GenerateTab({super.key, required this.controller});

  static const List<({QrMode id, String label, AppGlyph glyph})> _modes =
      <({QrMode id, String label, AppGlyph glyph})>[
    (id: QrMode.upi, label: 'UPI', glyph: AppGlyph.indianRupee),
    (id: QrMode.wifi, label: 'Wi-Fi', glyph: AppGlyph.wifi),
    (id: QrMode.url, label: 'URL', glyph: AppGlyph.link2),
    (id: QrMode.vcard, label: 'vCard', glyph: AppGlyph.userSquare2),
    (id: QrMode.event, label: 'Event', glyph: AppGlyph.calendar),
    (id: QrMode.geo, label: 'Geo Pin', glyph: AppGlyph.mapPin),
    (id: QrMode.chat, label: 'WA / SMS', glyph: AppGlyph.messageSquare),
    (id: QrMode.text, label: 'Text', glyph: AppGlyph.fileText),
  ];

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final info = controller.activePayloadInfo;
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: tokens.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _modes.map((m) {
                final bool active = controller.qrMode == m.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => controller.setQrMode(m.id),
                    child: AnimatedContainer(
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? (tokens.isDark ? tokens.accent : tokens.surface)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: active && !tokens.isDark
                            ? const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x120F172A),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          AppIcon(
                            m.glyph,
                            size: 14,
                            color: active
                                ? (tokens.isDark
                                    ? tokens.onAccent
                                    : tokens.accent)
                                : tokens.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            m.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? (tokens.isDark
                                      ? tokens.onAccent
                                      : tokens.accentSoftText)
                                  : tokens.textSecondary,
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
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.accentSoftBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.accentSoftBorder),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ACTIVE PREVIEW • ${info.autoTitle.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: tokens.accentSoftText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.hasContent
                          ? info.payload
                          : 'Fill in details below to encode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Opacity(
                opacity: info.hasContent ? 1.0 : 0.4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: info.hasContent
                      ? () => controller.copyToClipboard(
                            info.payload,
                            label: 'Payload copied',
                          )
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.accentSoftBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppIcon(
                          AppGlyph.copy,
                          size: 12,
                          color: tokens.accentSoftText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          child: controller.showStylePanel
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: StyleDrawerPanel(controller: controller),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x080F172A),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: KeyedSubtree(
              key: ValueKey<QrMode>(controller.qrMode),
              child: _buildModeForm(context),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x080F172A),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      info.autoTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: controller.saveCurrentToHistory,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.accentSoftBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          AppIcon(
                            AppGlyph.star,
                            size: 12,
                            color: tokens.accentSoftText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tokens.accentSoftText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.border),
                ),
                child: QrCodeView(
                  payload: info.payload,
                  fgColor: controller.fgColor,
                  bgColor: controller.bgColor,
                  ecLevel: controller.ecLevel,
                  shape: controller.moduleShape,
                  badge: controller.centerBadge,
                  customBadgeText: controller.customBadgeText,
                  sizePx: 184,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PressableScale(
                      onTap: () async {
                        final bool ok = await QrExportService.exportPng(
                          modeName: controller.qrMode.name,
                          payload: info.payload,
                          fgColor: controller.fgColor,
                          bgColor: controller.bgColor,
                          ecLevel: controller.ecLevel,
                          shape: controller.moduleShape,
                          badge: controller.centerBadge,
                          customBadgeText: controller.customBadgeText,
                        );
                        controller.notify(
                          ok ? 'PNG exported' : 'PNG export failed',
                          isError: !ok,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tokens.accent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AppIcon(
                              AppGlyph.download,
                              size: 14,
                              color: tokens.onAccent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'PNG',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.onAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PressableScale(
                      onTap: () async {
                        final bool ok = await QrExportService.exportSvg(
                          modeName: controller.qrMode.name,
                          payload: info.payload,
                          fgColor: controller.fgColor,
                          bgColor: controller.bgColor,
                          ecLevel: controller.ecLevel,
                          shape: controller.moduleShape,
                          badge: controller.centerBadge,
                          customBadgeText: controller.customBadgeText,
                        );
                        controller.notify(
                          ok ? 'SVG vector exported' : 'SVG export failed',
                          isError: !ok,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tokens.isDark
                              ? tokens.surfaceSubtle
                              : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: tokens.isDark
                              ? Border.all(color: tokens.borderStrong)
                              : null,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AppIcon(
                              AppGlyph.download,
                              size: 14,
                              color: Colors.white,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'SVG',
                              style: TextStyle(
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: PressableScale(
                      onTap: () async {
                        await QrExportService.shareText(
                          title: info.autoTitle,
                          payload: info.payload,
                        );
                        controller.notify('Shared QR details');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tokens.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AppIcon(
                              AppGlyph.share2,
                              size: 14,
                              color: tokens.textPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Share',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tokens.textPrimary,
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
      ],
    );
  }

  Widget _sectionHeading(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        color: context.tokens.accent,
      ),
    );
  }

  Widget _fieldLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.tokens.textSecondary,
        ),
      ),
    );
  }

  Widget _textInput(
    BuildContext context, {
    required String initialValue,
    required String hint,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool monospace = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final AppThemeTokens tokens = context.tokens;
    return TextFormField(
      key: ValueKey<String>('${controller.qrMode.name}-$hint-$obscureText'),
      initialValue: initialValue,
      maxLines: obscureText ? 1 : maxLines,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: maxLines > 1 ? 12 : 14,
        fontFamily: monospace ? 'monospace' : null,
        color: tokens.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: maxLines > 1 ? 12 : 13,
          color: tokens.textMuted,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: tokens.surfaceSubtle,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.accent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildModeForm(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;

    switch (controller.qrMode) {
      case QrMode.upi:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(child: _sectionHeading(context, 'UPI Payment Details')),
                const SizedBox(width: 6),
                Row(
                  children: <Widget>[
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => controller.setCounterModeOpen(true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.accentSoftBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AppIcon(
                              AppGlyph.maximize2,
                              size: 12,
                              color: tokens.accentSoftText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Counter Mode',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: tokens.accentSoftText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.emeraldBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${controller.upiCurrency} (₹)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: tokens.emeraldText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _fieldLabel(context, 'Payee VPA / UPI ID *'),
            _textInput(
              context,
              initialValue: controller.upiVpa,
              hint: 'Enter UPI ID (e.g. name@bank)',
              onChanged: (v) =>
                  controller.updateField(() => controller.upiVpa = v),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Payee / Shop Name'),
                      _textInput(
                        context,
                        initialValue: controller.upiName,
                        hint: 'Payee name',
                        onChanged: (v) =>
                            controller.updateField(() => controller.upiName = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Amount (Optional)'),
                      _textInput(
                        context,
                        initialValue: controller.upiAmount,
                        hint: '0.00',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        prefixIcon: Center(
                          widthFactor: 1,
                          child: Text(
                            '₹',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.textMuted,
                            ),
                          ),
                        ),
                        onChanged: (v) => controller
                            .updateField(() => controller.upiAmount = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Quick Amounts',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tokens.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                ...kUpiAmountChips.map((int amt) {
                  final bool selected = controller.upiAmount == amt.toString();
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      FeedbackHelper.selection();
                      controller.updateField(
                        () => controller.upiAmount = amt.toString(),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? tokens.emeraldSolid
                            : tokens.emeraldBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '₹$amt',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : tokens.emeraldText,
                        ),
                      ),
                    ),
                  );
                }),
                if (controller.upiAmount.isNotEmpty)
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () {
                      FeedbackHelper.selection();
                      controller.updateField(() => controller.upiAmount = '');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Note / Remark'),
                      _textInput(
                        context,
                        initialValue: controller.upiNote,
                        hint: 'Payment note',
                        onChanged: (v) =>
                            controller.updateField(() => controller.upiNote = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Invoice / Ref ID'),
                      _textInput(
                        context,
                        initialValue: controller.upiTrId,
                        hint: 'Reference ID',
                        onChanged: (v) =>
                            controller.updateField(() => controller.upiTrId = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );

      case QrMode.wifi:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Wi-Fi Network Credentials'),
            const SizedBox(height: 12),
            _fieldLabel(context, 'Network Name (SSID) *'),
            _textInput(
              context,
              initialValue: controller.wifiSsid,
              hint: 'Enter Wi-Fi SSID',
              onChanged: (v) =>
                  controller.updateField(() => controller.wifiSsid = v),
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Security Type'),
            Row(
              children: <({String value, String label})>[
                (value: 'WPA', label: 'WPA/2/3'),
                (value: 'WEP', label: 'WEP'),
                (value: 'nopass', label: 'None'),
              ].map((opt) {
                final bool active = controller.wifiSecurity == opt.value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: opt.value == 'nopass' ? 0 : 6,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        FeedbackHelper.selection();
                        controller.updateField(
                          () => controller.wifiSecurity = opt.value,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? tokens.accent : tokens.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active ? tokens.accent : tokens.border,
                          ),
                        ),
                        child: Text(
                          opt.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? tokens.onAccent
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (controller.wifiSecurity != 'nopass') ...<Widget>[
              const SizedBox(height: 10),
              _fieldLabel(context, 'Password'),
              _textInput(
                context,
                initialValue: controller.wifiPassword,
                hint: 'Enter Wi-Fi password',
                obscureText: !controller.showWifiPass,
                suffixIcon: IconButton(
                  icon: AppIcon(
                    controller.showWifiPass ? AppGlyph.eyeOff : AppGlyph.eye,
                    size: 16,
                    color: tokens.textMuted,
                  ),
                  onPressed: () {
                    FeedbackHelper.selection();
                    controller.updateField(
                      () => controller.showWifiPass = !controller.showWifiPass,
                    );
                  },
                ),
                onChanged: (v) =>
                    controller.updateField(() => controller.wifiPassword = v),
              ),
            ],
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                FeedbackHelper.selection();
                controller.updateField(
                  () => controller.wifiHidden = !controller.wifiHidden,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Hidden Network (SSID not broadcast)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                    Checkbox(
                      value: controller.wifiHidden,
                      activeColor: tokens.accent,
                      onChanged: (bool? val) {
                        FeedbackHelper.selection();
                        controller.updateField(
                          () => controller.wifiHidden = val ?? false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case QrMode.url:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Website or Deep Link'),
            const SizedBox(height: 12),
            _fieldLabel(context, 'Destination URL *'),
            _textInput(
              context,
              initialValue: controller.urlInput,
              hint: 'https://',
              keyboardType: TextInputType.url,
              onChanged: (v) =>
                  controller.updateField(() => controller.urlInput = v),
            ),
          ],
        );

      case QrMode.vcard:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Contact vCard (v3.0)'),
            const SizedBox(height: 12),
            _fieldLabel(context, 'Full Name *'),
            _textInput(
              context,
              initialValue: controller.vcardName,
              hint: 'Enter full name',
              onChanged: (v) =>
                  controller.updateField(() => controller.vcardName = v),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Phone'),
                      _textInput(
                        context,
                        initialValue: controller.vcardPhone,
                        hint: '+91',
                        keyboardType: TextInputType.phone,
                        onChanged: (v) => controller
                            .updateField(() => controller.vcardPhone = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Email'),
                      _textInput(
                        context,
                        initialValue: controller.vcardEmail,
                        hint: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (v) => controller
                            .updateField(() => controller.vcardEmail = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Company / Title'),
            _textInput(
              context,
              initialValue: controller.vcardOrg,
              hint: 'Organization or role',
              onChanged: (v) =>
                  controller.updateField(() => controller.vcardOrg = v),
            ),
          ],
        );

      case QrMode.event:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Event / Calendar Invite (VEVENT)'),
            const SizedBox(height: 12),
            _fieldLabel(context, 'Event Title *'),
            _textInput(
              context,
              initialValue: controller.eventTitle,
              hint: 'Enter event title',
              onChanged: (v) =>
                  controller.updateField(() => controller.eventTitle = v),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: DateTimeFieldTile(
                    label: 'Start Date & Time',
                    value: controller.eventStart,
                    onChanged: (DateTime? dt) =>
                        controller.updateField(() => controller.eventStart = dt),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DateTimeFieldTile(
                    label: 'End Date & Time',
                    value: controller.eventEnd,
                    onChanged: (DateTime? dt) =>
                        controller.updateField(() => controller.eventEnd = dt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Location / Venue'),
            _textInput(
              context,
              initialValue: controller.eventLocation,
              hint: 'Venue or link',
              onChanged: (v) =>
                  controller.updateField(() => controller.eventLocation = v),
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Description'),
            _textInput(
              context,
              initialValue: controller.eventDescription,
              hint: 'Agenda or notes',
              maxLines: 2,
              onChanged: (v) =>
                  controller.updateField(() => controller.eventDescription = v),
            ),
          ],
        );

      case QrMode.geo:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Geo Location Pin (geo:)'),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Latitude *'),
                      _textInput(
                        context,
                        initialValue: controller.geoLat,
                        hint: 'Latitude',
                        monospace: true,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        onChanged: (v) =>
                            controller.updateField(() => controller.geoLat = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _fieldLabel(context, 'Longitude *'),
                      _textInput(
                        context,
                        initialValue: controller.geoLng,
                        hint: 'Longitude',
                        monospace: true,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        onChanged: (v) =>
                            controller.updateField(() => controller.geoLng = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Place Label'),
            _textInput(
              context,
              initialValue: controller.geoLabel,
              hint: 'Landmark or address',
              onChanged: (v) =>
                  controller.updateField(() => controller.geoLabel = v),
            ),
          ],
        );

      case QrMode.chat:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Direct Chat QR'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <({String id, String label})>[
                  (id: 'whatsapp', label: 'WhatsApp'),
                  (id: 'sms', label: 'SMS Text'),
                ].map((ch) {
                  final bool active = controller.chatChannel == ch.id;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        FeedbackHelper.selection();
                        controller.updateField(
                          () => controller.chatChannel = ch.id,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? (tokens.isDark
                                  ? tokens.accent
                                  : tokens.surface)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ch.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? (tokens.isDark
                                    ? tokens.onAccent
                                    : tokens.accentSoftText)
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Phone Number *'),
            _textInput(
              context,
              initialValue: controller.chatPhone,
              hint: 'Phone number with country code',
              keyboardType: TextInputType.phone,
              onChanged: (v) =>
                  controller.updateField(() => controller.chatPhone = v),
            ),
            const SizedBox(height: 10),
            _fieldLabel(context, 'Pre-filled Message'),
            _textInput(
              context,
              initialValue: controller.chatMessage,
              hint: 'Enter message',
              maxLines: 2,
              onChanged: (v) =>
                  controller.updateField(() => controller.chatMessage = v),
            ),
          ],
        );

      case QrMode.text:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _sectionHeading(context, 'Plain Text or Note'),
            const SizedBox(height: 12),
            _textInput(
              context,
              initialValue: controller.textInput,
              hint: 'Type any note, code, or message...',
              maxLines: 3,
              onChanged: (v) =>
                  controller.updateField(() => controller.textInput = v),
            ),
          ],
        );
    }
  }
}
