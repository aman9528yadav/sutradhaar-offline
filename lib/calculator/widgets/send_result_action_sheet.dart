import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/events/sutradhaar_event_bus.dart';

/// Universal Bottom Sheet to export a calculator result directly to other tools
class SendResultActionSheet extends StatefulWidget {
  final String resultValue;
  final String expressionOrUnit;
  final bool isDark;

  const SendResultActionSheet({
    super.key,
    required this.resultValue,
    required this.expressionOrUnit,
    this.isDark = true,
  });

  static void show(
    BuildContext context, {
    required String resultValue,
    required String expressionOrUnit,
    bool isDark = true,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SendResultActionSheet(
        resultValue: resultValue,
        expressionOrUnit: expressionOrUnit,
        isDark: isDark,
      ),
    );
  }

  @override
  State<SendResultActionSheet> createState() => _SendResultActionSheetState();
}

class _SendResultActionSheetState extends State<SendResultActionSheet> {
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedCategoryId;
  String? _selectedSubcategory;
  String? _selectedAccountId;
  String _txType = 'expense';
  final TextEditingController _titleCtrl = TextEditingController();
  bool _showArthaDetails = false;

  @override
  void initState() {
    super.initState();
    _loadArthaFlowData();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadArthaFlowData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('arthaflow_fintech_flutter_v1');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final catList = <Map<String, dynamic>>[];
          if (decoded['categories'] is List) {
            for (final c in decoded['categories'] as List) {
              if (c is Map<String, dynamic>) {
                catList.add(c);
              }
            }
          }
          final accList = <Map<String, dynamic>>[];
          if (decoded['accounts'] is List) {
            for (final a in decoded['accounts'] as List) {
              if (a is Map<String, dynamic>) {
                accList.add(a);
              }
            }
          }
          if (mounted) {
            setState(() {
              _categories = catList;
              _accounts = accList;
              final expCat = catList.where((c) => c['type'] == 'expense').firstOrNull ?? catList.firstOrNull;
              _selectedCategoryId = expCat?['id']?.toString();
              final subs = expCat?['subs'] as List? ?? [];
              _selectedSubcategory = subs.isNotEmpty ? subs.first.toString() : 'Calculator Export';
              _selectedAccountId = accList.firstOrNull?['id']?.toString();
            });
          }
        }
      }
    } catch (_) {}
  }

  void _dispatchTo(BuildContext context, String targetTool) {
    SutradhaarEventBus.instance.emit(
      CalculatorResultDispatchedEvent(
        resultValue: widget.resultValue,
        expressionOrUnit: widget.expressionOrUnit,
        targetTool: targetTool,
        title: targetTool == 'arthaflow' ? _titleCtrl.text.trim() : null,
        type: targetTool == 'arthaflow' ? _txType : null,
        categoryId: targetTool == 'arthaflow' ? _selectedCategoryId : null,
        subcategory: targetTool == 'arthaflow' ? _selectedSubcategory : null,
        accountId: targetTool == 'arthaflow' ? _selectedAccountId : null,
      ),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${widget.resultValue} to ${targetTool.toUpperCase()}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final selectedCat = _categories.firstWhere((c) => c['id'] == _selectedCategoryId, orElse: () => {});
    final catSubs = (selectedCat['subs'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: subTextColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(LucideIcons.share2, color: Color(0xFF84CC16), size: 22),
                const SizedBox(width: 10),
                Text(
                  'Send Result To Tool',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.expressionOrUnit.isEmpty ? 'Result' : widget.expressionOrUnit,
                    style: TextStyle(fontSize: 13, color: subTextColor),
                  ),
                  Text(
                    widget.resultValue,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF84CC16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ArthaFlow Export Item
            _buildActionItem(
              context,
              icon: LucideIcons.wallet,
              title: 'ArthaFlow Expense',
              subtitle: 'Log as expense in budget manager',
              color: const Color(0xFF10B981),
              onTap: () {
                if (_categories.isNotEmpty && !_showArthaDetails) {
                  setState(() => _showArthaDetails = true);
                } else {
                  _dispatchTo(context, 'arthaflow');
                }
              },
            ),

            if (_showArthaDetails && _categories.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BUDGET CATEGORY & ACCOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subTextColor)),
                      const SizedBox(height: 8),

                      // Expense / Income Type Toggle
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Expense'),
                            selected: _txType == 'expense',
                            selectedColor: const Color(0xFFEF4444),
                            labelStyle: TextStyle(fontSize: 11, color: _txType == 'expense' ? Colors.white : textColor),
                            onSelected: (_) {
                              final expCats = _categories.where((c) => (c['type'] ?? 'expense') == 'expense').toList();
                              final firstCat = expCats.firstOrNull;
                              setState(() {
                                _txType = 'expense';
                                _selectedCategoryId = firstCat?['id']?.toString();
                                _selectedSubcategory = (firstCat?['subs'] as List?)?.firstOrNull?.toString() ?? 'Calculator Export';
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Income'),
                            selected: _txType == 'income',
                            selectedColor: const Color(0xFF10B981),
                            labelStyle: TextStyle(fontSize: 11, color: _txType == 'income' ? Colors.white : textColor),
                            onSelected: (_) {
                              final incCats = _categories.where((c) => c['type'] == 'income').toList();
                              final firstCat = incCats.firstOrNull;
                              setState(() {
                                _txType = 'income';
                                _selectedCategoryId = firstCat?['id']?.toString();
                                _selectedSubcategory = (firstCat?['subs'] as List?)?.firstOrNull?.toString() ?? 'Calculator Export';
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Title Field
                      TextField(
                        controller: _titleCtrl,
                        style: TextStyle(fontSize: 12, color: textColor),
                        decoration: InputDecoration(
                          labelText: 'Title / Description (Optional)',
                          hintText: 'e.g. Swiggy Lunch, Store Purchase, Salary...',
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedCategoryId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: (_categories.where((c) => (c['type'] ?? 'expense') == _txType).toList()).map((c) {
                                return DropdownMenuItem<String>(
                                  value: c['id']?.toString(),
                                  child: Text(c['name']?.toString() ?? 'Category', style: TextStyle(fontSize: 12, color: textColor)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final newCat = _categories.firstWhere((c) => c['id'] == val, orElse: () => {});
                                  final newSubs = (newCat['subs'] as List?)?.map((e) => e.toString()).toList() ?? [];
                                  setState(() {
                                    _selectedCategoryId = val;
                                    _selectedSubcategory = newSubs.firstOrNull ?? 'Calculator Export';
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedAccountId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Account',
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: _accounts.map((a) {
                                return DropdownMenuItem<String>(
                                  value: a['id']?.toString(),
                                  child: Text(a['name']?.toString() ?? 'Account', style: TextStyle(fontSize: 12, color: textColor)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedAccountId = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      if (catSubs.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: catSubs.map((sub) {
                            final sel = _selectedSubcategory == sub;
                            return ChoiceChip(
                              label: Text(sub, style: TextStyle(fontSize: 11, color: sel ? Colors.white : textColor)),
                              selected: sel,
                              selectedColor: const Color(0xFF10B981),
                              onSelected: (_) => setState(() => _selectedSubcategory = sub),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(LucideIcons.check, size: 16),
                          label: const Text('Confirm & Save to Budget'),
                          onPressed: () => _dispatchTo(context, 'arthaflow'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            _buildActionItem(
              context,
              icon: LucideIcons.bookOpen,
              title: 'Apna Khata Ledger',
              subtitle: 'Record in customer give/take entry',
              color: const Color(0xFF3B82F6),
              onTap: () => _dispatchTo(context, 'khata'),
            ),
            _buildActionItem(
              context,
              icon: LucideIcons.sprout,
              title: 'Mandi Weigh Rate',
              subtitle: 'Send to APMC weigh rate calculator',
              color: const Color(0xFF84CC16),
              onTap: () => _dispatchTo(context, 'mandi'),
            ),
            _buildActionItem(
              context,
              icon: LucideIcons.fileText,
              title: 'Notes & Tasks',
              subtitle: 'Insert value into active note',
              color: const Color(0xFFF59E0B),
              onTap: () => _dispatchTo(context, 'notes'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: widget.isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }
}
