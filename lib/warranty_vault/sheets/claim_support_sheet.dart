import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';

class ClaimSupportSheet extends StatefulWidget {
  const ClaimSupportSheet({
    super.key,
    required this.enriched,
    required this.tokens,
    required this.onEvent,
  });

  final EnrichedWarrantyItem enriched;
  final VaultThemeTokens tokens;
  final void Function(VaultEvent) onEvent;

  @override
  State<ClaimSupportSheet> createState() => _ClaimSupportSheetState();
}

class _ClaimSupportSheetState extends State<ClaimSupportSheet> {
  final TextEditingController _ticketCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _ticketCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUri(String uriStr) async {
    if (uriStr.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: uriStr));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied: $uriStr')),
    );
  }

  void _handleCreateClaim() {
    final WarrantyItem item = widget.enriched.item;
    final int randCode = 1000 + (DateTime.now().millisecondsSinceEpoch % 9000);
    widget.onEvent(
      AddClaimEntryEvent(
        warrantyId: item.id,
        date: kReferenceDateStr,
        ticketId: _ticketCtrl.text.trim().isNotEmpty
            ? _ticketCtrl.text.trim()
            : 'CLM-$randCode',
        status: 'Open',
        note: _noteCtrl.text.trim().isNotEmpty
            ? _noteCtrl.text.trim()
            : 'Initiated warranty claim with ${item.brand} support',
      ),
    );
    widget.onEvent(const CloseClaimSheetEvent());
  }

  @override
  Widget build(BuildContext context) {
    final WarrantyItem item = widget.enriched.item;
    final VaultThemeTokens t = widget.tokens;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final String cleanPhone =
        item.supportPhone.replaceAll(RegExp(r'[^+\d]'), '');

    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'SUPPORT & CLAIM ASSISTANT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: t.accent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.brand} Support',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                            Text(
                              '${item.name} • ${item.coverageType}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: t.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => widget.onEvent(const CloseClaimSheetEvent()),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(
                            AppIconName.x,
                            size: 16,
                            color: t.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _launchUri(
                            cleanPhone.isNotEmpty ? 'tel:$cleanPhone' : '',
                          ),
                          child: _contactActionTile(
                            icon: AppIconName.phoneCall,
                            label: item.supportPhone.isNotEmpty
                                ? item.supportPhone
                                : 'Call',
                            tokens: t,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _launchUri(
                            item.supportEmail.isNotEmpty
                                ? 'mailto:${item.supportEmail}'
                                : '',
                          ),
                          child: _contactActionTile(
                            icon: AppIconName.mail,
                            label: 'Email',
                            tokens: t,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _launchUri(
                            item.supportUrl.isNotEmpty
                                ? item.supportUrl
                                : 'https://support.example.com',
                          ),
                          child: _contactActionTile(
                            icon: AppIconName.externalLink,
                            label: 'Portal',
                            tokens: t,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _ticketCtrl,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText:
                          'Ticket / RMA number (optional, auto-generated if blank)',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      filled: true,
                      fillColor: t.surfaceInput,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.accent, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteCtrl,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Describe issue or service center visit...',
                      hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
                      filled: true,
                      fillColor: t.surfaceInput,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.accent, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: _handleCreateClaim,
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 48),
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          AppIcon(
                            AppIconName.history,
                            size: 16,
                            color: t.onAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Add Claim Entry & Mark Claimed',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.onAccent,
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

  Widget _contactActionTile({
    required AppIconName icon,
    required String label,
    required VaultThemeTokens tokens,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.accentSoftBg.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.borderAccent),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(icon, size: 16, color: tokens.accentSoftText),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: tokens.accentSoftText,
            ),
          ),
        ],
      ),
    );
  }
}
