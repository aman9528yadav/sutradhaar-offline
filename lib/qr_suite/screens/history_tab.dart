import 'package:flutter/material.dart';
import '../core/qr_codec.dart';
import '../state/qr_suite_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_icon.dart';
import '../widgets/qr_code_view.dart';

class HistoryTab extends StatelessWidget {
  final QrSuiteController controller;

  const HistoryTab({super.key, required this.controller});

  static const List<({String id, String label})> _filters =
      <({String id, String label})>[
    (id: 'all', label: 'All'),
    (id: 'pinned', label: 'Pinned'),
    (id: 'upi', label: 'UPI'),
    (id: 'wifi', label: 'Wi-Fi'),
    (id: 'url', label: 'URL'),
    (id: 'vcard', label: 'vCard'),
    (id: 'event', label: 'Event'),
    (id: 'geo', label: 'Geo'),
    (id: 'text', label: 'Text'),
  ];

  @override
  Widget build(BuildContext context) {
    final AppThemeTokens tokens = context.tokens;
    final List<QrHistoryItem> items = controller.filteredHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _filters.map((f) {
              final bool active = controller.historyFilter == f.id;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => controller.setHistoryFilter(f.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: active ? tokens.accent : tokens.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active ? tokens.accent : tokens.border,
                      ),
                    ),
                    child: Text(
                      f.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: active ? tokens.onAccent : tokens.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              children: <Widget>[
                AppIcon(
                  AppGlyph.history,
                  size: 28,
                  color: tokens.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'No saved QR codes yet',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Generate or scan a QR code to add it here.',
                  style: TextStyle(fontSize: 11, color: tokens.textMuted),
                ),
              ],
            ),
          )
        else
          ...items.map((QrHistoryItem item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: tokens.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x060F172A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: tokens.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tokens.border),
                      ),
                      child: QrCodeView(
                        payload: item.payload,
                        fgColor: item.fgColor,
                        bgColor: item.bgColor,
                        ecLevel: item.ecLevel,
                        shape: item.shape,
                        badge: item.badge,
                        customBadgeText: item.customBadgeText,
                        sizePx: 56,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.accentSoftBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.type.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.accentSoftText,
                                  ),
                                ),
                              ),
                              if (item.pinned)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.amberBg,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Pinned',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.amberText,
                                    ),
                                  ),
                                ),
                              Text(
                                item.createdAt,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: tokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                          Text(
                            item.payload,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: tokens.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              _actionChip(
                                context,
                                label: 'Edit',
                                glyph: AppGlyph.refreshCw,
                                bg: tokens.accentSoftBg,
                                fg: tokens.accentSoftText,
                                onTap: () => controller.loadHistoryItem(item),
                              ),
                              _actionChip(
                                context,
                                label: 'Stand',
                                glyph: AppGlyph.printer,
                                bg: tokens.amberBg,
                                fg: tokens.amberText,
                                onTap: () => controller.setPrintableItem(item),
                              ),
                              _actionChip(
                                context,
                                label: 'Copy',
                                glyph: AppGlyph.copy,
                                bg: tokens.surfaceSubtle,
                                fg: tokens.textSecondary,
                                onTap: () => controller.copyToClipboard(
                                  item.payload,
                                  label: 'Payload copied',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      children: <Widget>[
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => controller.togglePin(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: item.pinned
                                  ? tokens.amberBg
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: AppIcon(
                              AppGlyph.star,
                              size: 16,
                              color: item.pinned
                                  ? tokens.amberText
                                  : tokens.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => controller.deleteHistoryItem(item.id),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: AppIcon(
                              AppGlyph.trash2,
                              size: 16,
                              color: tokens.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _actionChip(
    BuildContext context, {
    required String label,
    required AppGlyph glyph,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(glyph, size: 12, color: fg),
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
      ),
    );
  }
}
