import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/status_badge.dart';

class WarrantyDetailSheet extends StatefulWidget {
  const WarrantyDetailSheet({
    super.key,
    required this.enriched,
    required this.tokens,
    required this.copiedSerialId,
    required this.onEvent,
  });

  final EnrichedWarrantyItem enriched;
  final VaultThemeTokens tokens;
  final String? copiedSerialId;
  final void Function(VaultEvent) onEvent;

  @override
  State<WarrantyDetailSheet> createState() => _WarrantyDetailSheetState();
}

class _WarrantyDetailSheetState extends State<WarrantyDetailSheet> {
  bool _confirmDelete = false;
  bool _showReceiptPreview = false;
  String _newClaimDate = kReferenceDateStr;
  String _newClaimStatus = 'Open';
  final TextEditingController _ticketController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _ticketController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickClaimDate() async {
    final DateTime initial = DateTime.tryParse(_newClaimDate) ?? DateTime(2026, 11, 26);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      final String y = picked.year.toString().padLeft(4, '0');
      final String m = picked.month.toString().padLeft(2, '0');
      final String d = picked.day.toString().padLeft(2, '0');
      setState(() {
        _newClaimDate = '$y-$m-$d';
      });
    }
  }

  Uint8List? _decodeReceiptBytes(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    try {
      final int commaIndex = dataUrl.indexOf(',');
      final String base64Part =
          commaIndex >= 0 ? dataUrl.substring(commaIndex + 1) : dataUrl;
      return base64Decode(base64Part);
    } catch (_) {
      return null;
    }
  }

  void _handleAddClaim() {
    widget.onEvent(
      AddClaimEntryEvent(
        warrantyId: widget.enriched.item.id,
        date: _newClaimDate,
        ticketId: _ticketController.text,
        status: _newClaimStatus,
        note: _noteController.text,
      ),
    );
    _ticketController.clear();
    _noteController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final WarrantyItem item = widget.enriched.item;
    final WarrantyMetrics metrics = widget.enriched.metrics;
    final VaultThemeTokens t = widget.tokens;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final Uint8List? receiptBytes = _decodeReceiptBytes(item.receiptDataUrl);

    final String daysText = metrics.remainingDays < 0
        ? 'Expired ${metrics.remainingDays.abs()} days ago'
        : '${metrics.remainingDays} days remaining';

    final Color barColor = switch (metrics.status) {
      WarrantyStatus.expired => t.roseAccent,
      WarrantyStatus.expiringSoon => t.amberAccent,
      WarrantyStatus.active => t.accent,
    };

    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: 0.92,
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
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: t.accentSoftBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          resolveItemIconName(item),
                          size: 24,
                          color: t.accentSoftText,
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
                                StatusBadge(status: metrics.status, tokens: t),
                                if (item.isClaimed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.accentSoftBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Claimed',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: t.accentSoftText,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => widget.onEvent(ShareWarrantyEvent(item)),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.accentSoftBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(
                            AppIconName.share2,
                            size: 16,
                            color: t.accentSoftText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => widget.onEvent(const CloseDetailEvent()),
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: t.accentSoftBg.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.borderAccent),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'COVERAGE PLAN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: t.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.coverageType,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () =>
                              widget.onEvent(ToggleCoverageTypeEvent(item.id)),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Switch Plan',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: t.onAccent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              daysText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                            Text(
                              '${item.durationMonths} mo plan',
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            color: t.border,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor:
                                    (metrics.progressPercent / 100.0).clamp(0.0, 1.0),
                                child: Container(
                                  height: 8,
                                  color: barColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Purchased: ${formatDisplayDate(item.purchaseDate)}',
                              style: TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                            Text(
                              'Expires: ${formatDisplayDate(item.expirationDate)}',
                              style: TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                          ],
                        ),
                        if (item.returnWindowDays > 0) ...<Widget>[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: t.border)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Return Window (${item.returnWindowDays}d):',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textMuted,
                                  ),
                                ),
                                Text(
                                  metrics.hasActiveReturnWindow
                                      ? '${metrics.returnDaysLeft} days left'
                                      : 'Return window closed',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: metrics.hasActiveReturnWindow
                                        ? t.accent
                                        : t.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surfaceInput,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'SERIAL / IMEI NUMBER',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: t.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.serialNumber.isNotEmpty
                                        ? item.serialNumber
                                        : 'Not recorded',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.w700,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (item.serialNumber.isNotEmpty)
                              GestureDetector(
                                onTap: () => widget.onEvent(
                                  CopySerialEvent(
                                    serial: item.serialNumber,
                                    id: item.id,
                                  ),
                                ),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.accentSoftBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      AppIcon(
                                        widget.copiedSerialId == item.id
                                            ? AppIconName.check
                                            : AppIconName.copy,
                                        size: 14,
                                        color: t.accentSoftText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        widget.copiedSerialId == item.id
                                            ? 'Copied'
                                            : 'Copy',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: t.accentSoftText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (item.modelNumber.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: t.border)),
                            ),
                            child: Text(
                              'Model: ${item.modelNumber}',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                                color: t.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _specTile(
                            'Brand', item.brand.isNotEmpty ? item.brand : '—', t),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _specTile('Category', item.category, t)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _specTile(
                          'Retailer',
                          item.retailer.isNotEmpty ? item.retailer : '—',
                          t,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _specTile('Price', formatINR(item.price), t)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.accentSoftBg.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.border),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.border),
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(
                            AppIconName.fileText,
                            size: 20,
                            color: t.accentSoftText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.receiptLabel.isNotEmpty
                                    ? item.receiptLabel
                                    : '${item.brand}_Invoice.pdf',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                'Invoice #${item.invoiceNumber.isNotEmpty ? item.invoiceNumber : 'TAX-INV-01'} • ${receiptBytes != null ? 'Uploaded Image' : item.hasReceiptPhoto ? 'Receipt Attached' : 'Digital Record'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _showReceiptPreview = !_showReceiptPreview,
                          ),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: t.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _showReceiptPreview ? 'Hide' : 'Receipt',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: _showReceiptPreview
                        ? Container(
                            margin: const EdgeInsets.only(top: 10),
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: t.accentSoftBg.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: t.borderAccent),
                            ),
                            child: receiptBytes != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      receiptBytes,
                                      height: 200,
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            'TAX INVOICE RECORD',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: t.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            item.invoiceNumber.isNotEmpty
                                                ? item.invoiceNumber
                                                : 'INV-2026-001',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontFamily: 'monospace',
                                              color: t.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            'Retailer:',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: t.textMuted,
                                            ),
                                          ),
                                          Text(
                                            item.retailer.isNotEmpty
                                                ? item.retailer
                                                : item.brand,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: t.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            'Purchased & Paid:',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: t.textMuted,
                                            ),
                                          ),
                                          Text(
                                            '${formatDisplayDate(item.purchaseDate)} • ${formatINR(item.price)}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: t.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            AppIcon(
                              AppIconName.history,
                              size: 14,
                              color: t.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Service & Claim History (${item.claims.length})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        if (item.claims.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          for (final ClaimEntry clm in item.claims)
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: t.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: <Widget>[
                                            Text(
                                              clm.ticketId,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontFamily: 'monospace',
                                                fontWeight: FontWeight.w700,
                                                color: t.accentSoftText,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: t.surfaceSubtle,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                clm.status,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: t.textSecondary,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              formatDisplayDate(clm.date),
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: t.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          clm.note,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: t.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => widget.onEvent(
                                      DeleteClaimEntryEvent(
                                        warrantyId: item.id,
                                        claimId: clm.id,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: AppIcon(
                                        AppIconName.trash2,
                                        size: 14,
                                        color: t.roseAccent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: SizedBox(
                                height: 38,
                                child: TextField(
                                  controller: _ticketController,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textPrimary,
                                  ),
                                  decoration: _compactInputDeco(
                                    'Ticket / RMA ID',
                                    t,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: t.surfaceInput,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _newClaimStatus,
                                  dropdownColor: t.surface,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textPrimary,
                                  ),
                                  items: const <String>[
                                    'Open',
                                    'In Repair',
                                    'Resolved',
                                    'Rejected',
                                  ]
                                      .map(
                                        (String s) => DropdownMenuItem<String>(
                                          value: s,
                                          child: Text(s),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (String? val) {
                                    if (val != null) {
                                      setState(() => _newClaimStatus = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            GestureDetector(
                              onTap: _pickClaimDate,
                              child: Container(
                                height: 38,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  color: t.surfaceInput,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.border),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _newClaimDate,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SizedBox(
                                height: 38,
                                child: TextField(
                                  controller: _noteController,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textPrimary,
                                  ),
                                  decoration: _compactInputDeco(
                                    'Repair or claim note...',
                                    t,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _handleAddClaim,
                              child: Container(
                                height: 38,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Log',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: t.onAccent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (item.notes.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'NOTES',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: t.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.notes,
                            style: TextStyle(
                              fontSize: 12,
                              color: t.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () => widget.onEvent(OpenClaimSheetEvent(item.id)),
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
                            AppIconName.phoneCall,
                            size: 16,
                            color: t.onAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Support Contacts & Quick Claim',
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
                  const SizedBox(height: 10),
                  if (!_confirmDelete)
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                widget.onEvent(OpenEditFormEvent(item)),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 44),
                              decoration: BoxDecoration(
                                color: t.surfaceSubtle,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  AppIcon(
                                    AppIconName.edit3,
                                    size: 14,
                                    color: t.textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Edit Warranty',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _confirmDelete = true),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 44),
                              decoration: BoxDecoration(
                                color: t.roseSoftBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  AppIcon(
                                    AppIconName.trash2,
                                    size: 14,
                                    color: t.roseSoftText,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.roseSoftText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.roseSoftBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: t.roseBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Delete this warranty?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: t.roseSoftText,
                            ),
                          ),
                          Row(
                            children: <Widget>[
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _confirmDelete = false),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 36),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: t.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => widget.onEvent(
                                  DeleteWarrantyEvent(item.id),
                                ),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 36),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.roseAccent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Confirm',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.onAccent,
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _specTile(String label, String value, VaultThemeTokens t) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surfaceSubtle.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(fontSize: 10, color: t.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: t.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _compactInputDeco(String hint, VaultThemeTokens t) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 11, color: t.textMuted),
      filled: true,
      fillColor: t.surfaceInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
    );
  }
}
