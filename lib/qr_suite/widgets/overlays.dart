import 'package:flutter/material.dart';
import '../core/qr_codec.dart';
import '../state/qr_suite_controller.dart';
import '../theme/app_tokens.dart';
import 'app_icon.dart';
import 'pressable_scale.dart';
import 'qr_code_view.dart';

class CounterModeOverlay extends StatelessWidget {
  final QrSuiteController controller;

  const CounterModeOverlay({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final info = controller.activePayloadInfo;
    final double? parsedAmt = double.tryParse(controller.upiAmount.trim());

    return Container(
      color: const Color(0xFF020617),
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x3310B981),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0x4D34D399)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppIcon(
                        AppGlyph.indianRupee,
                        size: 14,
                        color: Color(0xFF6EE7B7),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Payment Counter Mode',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6EE7B7),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => controller.setCounterModeOpen(false),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const AppIcon(
                      AppGlyph.x,
                      size: 16,
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                ),
              ],
            ),
            Column(
              children: <Widget>[
                Text(
                  controller.upiName.trim().isNotEmpty
                      ? controller.upiName.trim()
                      : 'UPI Payment',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Text(
                    controller.upiVpa.trim().isNotEmpty
                        ? controller.upiVpa.trim()
                        : 'Enter UPI ID',
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      color: Color(0xFFA5B4FC),
                    ),
                  ),
                ),
                if (parsedAmt != null && parsedAmt > 0) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    '₹${parsedAmt.toStringAsFixed(parsedAmt.truncateToDouble() == parsedAmt ? 0 : 2)}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF34D399),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: QrCodeView(
                    payload: info.payload,
                    fgColor: const Color(0xFF0F172A),
                    bgColor: const Color(0xFFFFFFFF),
                    ecLevel: 'Q',
                    shape: controller.moduleShape,
                    badge: controller.centerBadge == CenterBadge.none
                        ? CenterBadge.upi
                        : controller.centerBadge,
                    customBadgeText: controller.customBadgeText,
                    sizePx: 196,
                  ),
                ),
                if (controller.upiNote.trim().isNotEmpty ||
                    controller.upiTrId.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  if (controller.upiNote.trim().isNotEmpty)
                    Text(
                      'Note: ${controller.upiNote.trim()}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  if (controller.upiTrId.trim().isNotEmpty)
                    Text(
                      'Ref: ${controller.upiTrId.trim()}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ],
            ),
            PressableScale(
              onTap: () => controller.copyToClipboard(
                info.payload,
                label: 'UPI payment URI copied',
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Copy UPI Payment Link',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF020617),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrintableStandModal extends StatelessWidget {
  final QrSuiteController controller;
  final QrHistoryItem item;

  const PrintableStandModal({
    super.key,
    required this.controller,
    required this.item,
  });

  String _standCaption(String type) {
    switch (type) {
      case 'upi':
        return 'SCAN TO PAY VIA UPI';
      case 'wifi':
        return 'SCAN TO CONNECT WI-FI';
      case 'event':
        return 'SCAN TO VIEW EVENT';
      case 'geo':
        return 'SCAN FOR LOCATION PIN';
      case 'vcard':
        return 'SCAN TO SAVE CONTACT';
      default:
        return 'SCAN QR CODE';
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;

    return Container(
      color: const Color(0xBF020617),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      AppIcon(
                        AppGlyph.printer,
                        size: 14,
                        color: tokens.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'PRINTABLE STAND CARD',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: tokens.accent,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => controller.setPrintableItem(null),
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
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: tokens.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      _standCaption(item.type),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: tokens.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: QrCodeView(
                        payload: item.payload,
                        fgColor: item.fgColor,
                        bgColor: item.bgColor,
                        ecLevel: item.ecLevel,
                        shape: item.shape,
                        badge: item.badge,
                        customBadgeText: item.customBadgeText,
                        sizePx: 156,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.payload,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PressableScale(
                      onTap: () async {
                        final bool ok = await QrExportService.exportPng(
                          modeName: '${item.type}-stand',
                          payload: item.payload,
                          fgColor: item.fgColor,
                          bgColor: item.bgColor,
                          ecLevel: item.ecLevel,
                          shape: item.shape,
                          badge: item.badge,
                          customBadgeText: item.customBadgeText,
                        );
                        controller.notify(
                          ok
                              ? 'Stand card PNG ready to print/share'
                              : 'Export failed',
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
                              AppGlyph.printer,
                              size: 14,
                              color: tokens.onAccent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Print Card',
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
                      onTap: () => controller.setPrintableItem(null),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tokens.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
