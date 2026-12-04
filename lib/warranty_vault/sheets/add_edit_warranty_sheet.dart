import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';

class AddEditWarrantySheet extends StatefulWidget {
  const AddEditWarrantySheet({
    super.key,
    required this.initialItem,
    required this.tokens,
    required this.onEvent,
  });

  final WarrantyItem? initialItem;
  final VaultThemeTokens tokens;
  final void Function(VaultEvent) onEvent;

  @override
  State<AddEditWarrantySheet> createState() => _AddEditWarrantySheetState();
}

class _AddEditWarrantySheetState extends State<AddEditWarrantySheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _retailerCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _returnDaysCtrl;
  late final TextEditingController _serialCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _notesCtrl;

  late String _category;
  late String _purchaseDate;
  late int _durationMonths;
  late String _coverageType;
  late bool _hasReceiptPhoto;
  late String _receiptLabel;
  String? _receiptDataUrl;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    final WarrantyItem? init = widget.initialItem;
    _nameCtrl = TextEditingController(text: init?.name ?? '');
    _brandCtrl = TextEditingController(text: init?.brand ?? '');
    _retailerCtrl = TextEditingController(text: init?.retailer ?? '');
    _priceCtrl = TextEditingController(
      text: (init != null && init.price > 0) ? init.price.round().toString() : '',
    );
    _returnDaysCtrl = TextEditingController(
      text: init != null ? init.returnWindowDays.toString() : '7',
    );
    _serialCtrl = TextEditingController(text: init?.serialNumber ?? '');
    _modelCtrl = TextEditingController(text: init?.modelNumber ?? '');
    _phoneCtrl =
        TextEditingController(text: init?.supportPhone ?? '1800-100-2000');
    _emailCtrl = TextEditingController(
      text: init?.supportEmail ?? 'support@brand.example.com',
    );
    _urlCtrl = TextEditingController(
      text: init?.supportUrl ?? 'https://support.example.com',
    );
    _notesCtrl = TextEditingController(text: init?.notes ?? '');

    _category = init?.category ?? 'Electronics';
    _purchaseDate = init?.purchaseDate ?? kReferenceDateStr;
    _durationMonths = init?.durationMonths ?? 12;
    _coverageType = init?.coverageType ?? 'Standard Manufacturer';
    _hasReceiptPhoto =
        init?.hasReceiptPhoto == true || init?.receiptDataUrl != null;
    _receiptLabel = init?.receiptLabel ?? '';
    _receiptDataUrl = init?.receiptDataUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _retailerCtrl.dispose();
    _priceCtrl.dispose();
    _returnDaysCtrl.dispose();
    _serialCtrl.dispose();
    _modelCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _urlCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPurchaseDate() async {
    final DateTime initial =
        DateTime.tryParse(_purchaseDate) ?? DateTime(2026, 11, 26);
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
        _purchaseDate = '$y-$m-$d';
        if (_errorMsg.isNotEmpty) _errorMsg = '';
      });
    }
  }

  Future<void> _pickReceiptImage() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image picker is not available in this build')),
    );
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

  void _handleSave() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Please enter an item or product name.');
      return;
    }
    if (_purchaseDate.trim().isEmpty) {
      setState(() => _errorMsg = 'Please select a purchase date.');
      return;
    }

    final int dur = _durationMonths;
    final String exp = calculateExpirationDate(_purchaseDate, dur);
    final String cleanName = _nameCtrl.text.trim();
    final int randInv = 100000 + (DateTime.now().millisecondsSinceEpoch % 900000);

    final WarrantyItem payload = WarrantyItem(
      id: widget.initialItem?.id ?? '',
      name: cleanName,
      brand: _brandCtrl.text.trim().isNotEmpty ? _brandCtrl.text.trim() : 'Generic',
      retailer: _retailerCtrl.text.trim().isNotEmpty
          ? _retailerCtrl.text.trim()
          : 'Direct Store',
      category: _category,
      purchaseDate: _purchaseDate,
      durationMonths: dur,
      expirationDate: exp,
      serialNumber: _serialCtrl.text.trim().toUpperCase(),
      modelNumber: _modelCtrl.text.trim().toUpperCase(),
      price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      coverageType: _coverageType,
      returnWindowDays: int.tryParse(_returnDaysCtrl.text.trim()) ?? 0,
      isClaimed: widget.initialItem?.isClaimed ?? false,
      supportPhone: _phoneCtrl.text.trim(),
      supportEmail: _emailCtrl.text.trim(),
      supportUrl: _urlCtrl.text.trim(),
      invoiceNumber: widget.initialItem?.invoiceNumber.isNotEmpty == true
          ? widget.initialItem!.invoiceNumber
          : 'INV-$randInv',
      hasReceiptPhoto: _hasReceiptPhoto || _receiptDataUrl != null,
      receiptLabel: _receiptLabel.isNotEmpty
          ? _receiptLabel
          : (_receiptDataUrl != null
              ? '${cleanName.replaceAll(RegExp(r'\s+'), '_')}_Receipt.jpg'
              : ''),
      receiptDataUrl: _receiptDataUrl,
      notes: _notesCtrl.text.trim(),
      claims: widget.initialItem?.claims ?? const <ClaimEntry>[],
    );

    widget.onEvent(SaveWarrantyEvent(payload));
  }

  @override
  Widget build(BuildContext context) {
    final VaultThemeTokens t = widget.tokens;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final String previewExp =
        calculateExpirationDate(_purchaseDate, _durationMonths);
    final Uint8List? previewBytes = _decodeReceiptBytes(_receiptDataUrl);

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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.initialItem != null
                                  ? 'Edit Warranty'
                                  : 'Add New Warranty',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: t.textPrimary,
                              ),
                            ),
                            Text(
                              'Auto-calculates expiration date & supports receipt upload',
                              style: TextStyle(fontSize: 11, color: t.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => widget.onEvent(const CloseFormEvent()),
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
                  if (_errorMsg.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: t.roseSoftBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.roseBorder),
                      ),
                      child: Text(
                        _errorMsg,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: t.roseSoftText,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _fieldLabel('Item Name *', t),
                  const SizedBox(height: 4),
                  _textInput(
                    controller: _nameCtrl,
                    hint: 'e.g., MacBook Air M4 13-inch',
                    t: t,
                    onChanged: (_) {
                      if (_errorMsg.isNotEmpty) setState(() => _errorMsg = '');
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Brand', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _brandCtrl,
                              hint: 'e.g., Apple',
                              t: t,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Retailer', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _retailerCtrl,
                              hint: 'e.g., Croma',
                              t: t,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Category', t),
                            const SizedBox(height: 4),
                            Container(
                              height: 42,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: t.surfaceInput,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: _category,
                                  dropdownColor: t.surface,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: t.textPrimary,
                                  ),
                                  items: kFormCategories
                                      .map(
                                        (String cat) => DropdownMenuItem<String>(
                                          value: cat,
                                          child: Text(cat),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (String? val) {
                                    if (val != null) {
                                      setState(() => _category = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Price (₹ INR)', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _priceCtrl,
                              hint: 'e.g., 99900',
                              t: t,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Coverage Type', t),
                            const SizedBox(height: 4),
                            Container(
                              height: 42,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: t.surfaceInput,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: _coverageType,
                                  dropdownColor: t.surface,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: t.textPrimary,
                                  ),
                                  items: const <String>[
                                    'Standard Manufacturer',
                                    'Extended / AMC',
                                  ]
                                      .map(
                                        (String c) => DropdownMenuItem<String>(
                                          value: c,
                                          child: Text(
                                            c,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (String? val) {
                                    if (val != null) {
                                      setState(() => _coverageType = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Return Window (Days)', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _returnDaysCtrl,
                              hint: '7',
                              t: t,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Purchase Date *', t),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: _pickPurchaseDate,
                              child: Container(
                                height: 42,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: t.surfaceInput,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.border),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      _purchaseDate,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: t.textPrimary,
                                      ),
                                    ),
                                    AppIcon(
                                      AppIconName.calendar,
                                      size: 14,
                                      color: t.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Duration', t),
                            const SizedBox(height: 4),
                            Container(
                              height: 42,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: t.surfaceInput,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: t.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  isExpanded: true,
                                  value: _durationMonths,
                                  dropdownColor: t.surface,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: t.textPrimary,
                                  ),
                                  items: kDurationsMonths.map((int m) {
                                    final double yrs = m / 12.0;
                                    final String yrLabel = m % 12 == 0
                                        ? yrs.toStringAsFixed(0)
                                        : yrs.toStringAsFixed(1);
                                    return DropdownMenuItem<int>(
                                      value: m,
                                      child: Text('$m months ($yrLabel yr)'),
                                    );
                                  }).toList(),
                                  onChanged: (int? val) {
                                    if (val != null) {
                                      setState(() => _durationMonths = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: t.accentSoftBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderAccent),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            AppIcon(
                              AppIconName.calendar,
                              size: 14,
                              color: t.accentSoftText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Calculated Expiration:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: t.accentSoftText,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          formatDisplayDate(previewExp),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accentSoftText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Serial / IMEI', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _serialCtrl,
                              hint: 'e.g., C02XYZ12345',
                              t: t,
                              monospace: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Model Number', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _modelCtrl,
                              hint: 'e.g., M4-13-256',
                              t: t,
                              monospace: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.border),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: t.accentSoftBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: AppIcon(
                            AppIconName.camera,
                            size: 16,
                            color: t.accentSoftText,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _receiptLabel.isNotEmpty
                                    ? _receiptLabel
                                    : 'Receipt Image / Scan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: t.textPrimary,
                                ),
                              ),
                              Text(
                                _receiptDataUrl != null
                                    ? 'Image data stored in vault'
                                    : 'Attach photo from device',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _pickReceiptImage,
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
                              'Upload',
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
                  if (previewBytes != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Stack(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            previewBytes,
                            width: double.infinity,
                            height: 140,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _receiptDataUrl = null;
                              _hasReceiptPhoto = false;
                              _receiptLabel = '';
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Remove Image',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Support Phone', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _phoneCtrl,
                              hint: '1800-100-2000',
                              t: t,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _fieldLabel('Support Email', t),
                            const SizedBox(height: 4),
                            _textInput(
                              controller: _emailCtrl,
                              hint: 'support@brand.example.com',
                              t: t,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _fieldLabel('Support Portal URL', t),
                  const SizedBox(height: 4),
                  _textInput(
                    controller: _urlCtrl,
                    hint: 'https://support.example.com',
                    t: t,
                  ),
                  const SizedBox(height: 12),
                  _fieldLabel('Notes (Optional)', t),
                  const SizedBox(height: 4),
                  _textInput(
                    controller: _notesCtrl,
                    hint: 'Service center info, AMC terms...',
                    t: t,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _handleSave,
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 48),
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.initialItem != null
                            ? 'Save Changes'
                            : 'Save to WarrantyVault',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.onAccent,
                        ),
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

  Widget _fieldLabel(String label, VaultThemeTokens t) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: t.textPrimary,
      ),
    );
  }

  Widget _textInput({
    required TextEditingController controller,
    required String hint,
    required VaultThemeTokens t,
    TextInputType keyboardType = TextInputType.text,
    bool monospace = false,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: 12,
        fontFamily: monospace ? 'monospace' : null,
        color: t.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
        filled: true,
        fillColor: t.surfaceInput,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
    );
  }
}
