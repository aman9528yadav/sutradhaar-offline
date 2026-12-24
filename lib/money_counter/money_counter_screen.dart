import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'models/money_counter_models.dart';
import 'state/money_counter_controller.dart';

class MoneyCounterScreen extends StatefulWidget {
  final bool darkMode;

  const MoneyCounterScreen({
    super.key,
    this.darkMode = true,
  });

  @override
  State<MoneyCounterScreen> createState() => _MoneyCounterScreenState();
}

class _MoneyCounterScreenState extends State<MoneyCounterScreen> {
  late final MoneyCounterController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MoneyCounterController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showAddCustomDialog({required bool isCoin}) {
    final valueCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: widget.darkMode ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isCoin ? 'Add Custom Coin Value' : 'Add Custom Note Value',
          style: TextStyle(color: widget.darkMode ? Colors.white : const Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: valueCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: widget.darkMode ? Colors.white : const Color(0xFF0F172A)),
              decoration: InputDecoration(
                labelText: isCoin ? 'Coin Value (₹)' : 'Note Value (₹)',
                hintText: isCoin ? 'e.g. 25' : 'e.g. 1000',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: widget.darkMode ? Colors.white : const Color(0xFF0F172A)),
              decoration: const InputDecoration(
                labelText: 'Quantity / Count',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(valueCtrl.text.trim()) ?? 0;
              final c = int.tryParse(countCtrl.text.trim()) ?? 0;
              if (v > 0 && c > 0) {
                if (isCoin) {
                  _controller.addCustomCoin(v, c);
                } else {
                  _controller.addCustomNote(v, c);
                }
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF84CC16),
              foregroundColor: Colors.black,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showShareSlipSheet(BuildContext context) {
    final slipText = _controller.stateModel.generateBankDepositSlip();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = widget.darkMode;
        final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
        final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
        final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
        const accentColor = Color(0xFF84CC16);

        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: subColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(LucideIcons.receipt, color: accentColor, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Bank Cash Deposit Slip',
                    style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: subColor.withValues(alpha: 0.2)),
                ),
                child: Text(
                  slipText,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: textColor,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: slipText));
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Deposit slip copied to clipboard')),
                        );
                      },
                      icon: const Icon(LucideIcons.copy, size: 16, color: accentColor),
                      label: const Text('Copy Text', style: TextStyle(color: accentColor)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: accentColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Share.share(slipText, subject: 'Cash Deposit Slip');
                        Navigator.of(ctx).pop();
                      },
                      icon: const Icon(LucideIcons.share2, size: 16),
                      label: const Text('Share Slip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.stateModel;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const Icon(LucideIcons.banknote, color: accentColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cash Counter & Slip',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: _controller.toggleLanguage,
                icon: const Icon(LucideIcons.languages, size: 16, color: accentColor),
                label: Text(
                  _controller.isHindi ? 'हिंदी' : 'EN',
                  style: const TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: accentColor.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
              IconButton(
                icon: const Icon(LucideIcons.rotateCcw, size: 18, color: Colors.redAccent),
                tooltip: 'Reset All',
                onPressed: _controller.resetAll,
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Column(
            children: [
              // Overflow-Free Multi-Line Dark Navy Header Banner
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B132B),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF1C2A4A), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: Status Dot & Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF10B981),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'LIVE DRAWER TOTAL',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981),
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(LucideIcons.copy, size: 16, color: Color(0xFF94A3B8)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: '₹${state.totalAmount}'));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Copied total amount to clipboard')),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(LucideIcons.save, size: 16, color: Color(0xFF10B981)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () => _showShareSlipSheet(context),
                              ),
                              IconButton(
                                icon: const Icon(LucideIcons.rotateCcw, size: 16, color: Color(0xFFF43F5E)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: _controller.resetAll,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Row 2: Grand Total Amount
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '₹${state.totalAmount}',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Row 3: Notes & Coins Summary
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.banknote, size: 14, color: Color(0xFF10B981)),
                              const SizedBox(width: 4),
                              Text('Notes: ', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                              Text('₹${state.totalNotesAmount} ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                              Text('(${state.totalNotesCount})', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.coins, size: 14, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 4),
                              Text('Coins: ', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                              Text('₹${state.totalCoinsAmount} ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                              Text('(${state.totalCoinsCount})', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Row 4: Ratio Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: state.notesRatio,
                          backgroundColor: const Color(0xFFF59E0B),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                          minHeight: 5,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Row 5: Total Pieces (Dedicated Line)
                      Text(
                        'Total pieces: ${state.totalPieces} (Notes: ${state.totalNotesCount} + Coins: ${state.totalCoinsCount})',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),

                      // Row 6: Amount in Words (Dedicated Line)
                      Text(
                        _controller.isHindi ? state.amountInWordsHindi : state.amountInWordsEnglish,
                        style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                      ),

                      // Row 7: Target Cash Difference Status Badge (Dedicated Line)
                      if (state.targetAmount > 0) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: state.isExactMatch
                                ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                : (state.difference > 0 ? Colors.amber.withValues(alpha: 0.2) : Colors.redAccent.withValues(alpha: 0.2)),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: state.isExactMatch
                                  ? const Color(0xFF10B981)
                                  : (state.difference > 0 ? Colors.amber : Colors.redAccent),
                            ),
                          ),
                          child: Text(
                            state.targetStatusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: state.isExactMatch
                                  ? const Color(0xFF10B981)
                                  : (state.difference > 0 ? Colors.amber : Colors.redAccent),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Target Estimated Cash Input Box
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Card(
                  color: cardBg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: subColor.withValues(alpha: 0.2)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.target, size: 16, color: accentColor),
                        const SizedBox(width: 8),
                        Text(
                          _controller.isHindi ? 'अनुमानित/लक्ष्य राशि:' : 'Target/Expected Cash:',
                          style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: TextField(
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText: 'Target ₹',
                                hintStyle: TextStyle(color: subColor, fontSize: 11),
                                prefixText: '₹',
                                filled: true,
                                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                              ),
                              onChanged: (val) {
                                final target = int.tryParse(val.trim()) ?? 0;
                                _controller.updateTargetAmount(target);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Divided Note & Coin Lists
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    // ========================================================
                    // SECTION 1: BANKNOTES (7)
                    // ========================================================
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.banknote, color: Color(0xFF10B981), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _controller.isHindi ? 'SECTION 1: करेंसी नोट (Notes)' : 'SECTION 1: CURRENCY NOTES',
                            style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                          ),
                          const Spacer(),
                          Text(
                            '₹${state.totalNotesAmount}',
                            style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    ...kStandardNoteDenominations.map((d) {
                      final count = _controller.noteCounts[d] ?? 0;
                      final subtotal = count * d;

                      return _buildDenomCard(
                        isDark: isDark,
                        cardBg: cardBg,
                        textColor: textColor,
                        subColor: subColor,
                        denom: d,
                        count: count,
                        subtotal: subtotal,
                        onDecrement: () => _controller.decrementNoteCount(d),
                        onIncrement: () => _controller.incrementNoteCount(d),
                        onAddDelta: (delta) => _controller.addNoteDelta(d, delta),
                        onUpdateManual: (val) => _controller.updateNoteCount(d, val),
                      );
                    }),

                    // Custom Notes List
                    ..._controller.customNotes.map((cn) {
                      return Card(
                        color: cardBg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.amber.withValues(alpha: 0.4)),
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Text('Custom ₹${cn.value}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              Text('x ${cn.count}', style: TextStyle(color: textColor)),
                              const Spacer(),
                              Text('₹${cn.subtotal}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(LucideIcons.trash2, color: Colors.redAccent, size: 16),
                                onPressed: () => _controller.removeCustomNote(cn.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    OutlinedButton.icon(
                      onPressed: () => _showAddCustomDialog(isCoin: false),
                      icon: const Icon(LucideIcons.plusCircle, size: 16, color: accentColor),
                      label: Text(
                        _controller.isHindi ? '+ कस्टम नोट जोड़ें' : '+ Add Custom Note Denomination',
                        style: const TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: accentColor.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),

                    // ========================================================
                    // PROMINENT SECTION DIVIDER LINE
                    // ========================================================
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.coins, color: Colors.amber, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                _controller.isHindi ? 'SECTION 2: सिक्के (Coins)' : 'SECTION 2: COINS & LOOSE CASH',
                                style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                              ),
                            ],
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ========================================================
                    // SECTION 2: COINS & LOOSE CASH
                    // ========================================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'COIN DENOMINATIONS:',
                          style: TextStyle(color: subColor, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '₹${state.totalCoinsAmount}',
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    ...kStandardCoinDenominations.map((d) {
                      final count = _controller.coinCounts[d] ?? 0;
                      final subtotal = count * d;

                      return _buildDenomCard(
                        isDark: isDark,
                        cardBg: cardBg,
                        textColor: textColor,
                        subColor: subColor,
                        denom: d,
                        count: count,
                        subtotal: subtotal,
                        isCoin: true,
                        onDecrement: () => _controller.decrementCoinCount(d),
                        onIncrement: () => _controller.incrementCoinCount(d),
                        onAddDelta: (delta) => _controller.addCoinDelta(d, delta),
                        onUpdateManual: (val) => _controller.updateCoinCount(d, val),
                      );
                    }),

                    // Custom Coins List
                    ..._controller.customCoins.map((cc) {
                      return Card(
                        color: cardBg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.amber.withValues(alpha: 0.4)),
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Text('Custom Coin ₹${cc.value}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              Text('x ${cc.count}', style: TextStyle(color: textColor)),
                              const Spacer(),
                              Text('₹${cc.subtotal}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(LucideIcons.trash2, color: Colors.redAccent, size: 16),
                                onPressed: () => _controller.removeCustomCoin(cc.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Loose Extra Coins Row
                    Card(
                      color: cardBg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: subColor.withValues(alpha: 0.15)),
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(LucideIcons.coins, color: Colors.amber, size: 18),
                                ),
                                const SizedBox(width: 10),
                                Text('Loose Coins', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            SizedBox(
                              width: 110,
                              height: 38,
                              child: TextField(
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  hintText: '₹ Amount',
                                  hintStyle: TextStyle(color: subColor, fontSize: 12),
                                  prefixText: '₹',
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                ),
                                onChanged: (val) {
                                  final coins = int.tryParse(val.trim()) ?? 0;
                                  _controller.updateLooseCoins(coins);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: () => _showAddCustomDialog(isCoin: true),
                      icon: const Icon(LucideIcons.plusCircle, size: 16, color: Colors.amber),
                      label: Text(
                        _controller.isHindi ? '+ कस्टम सिक्का जोड़ें' : '+ Add Custom Coin Denomination',
                        style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.amber.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Bottom Export & Action Bar
              Container(
                padding: const EdgeInsets.all(14),
                color: cardBg,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showShareSlipSheet(context),
                        icon: const Icon(LucideIcons.receipt, size: 16, color: accentColor),
                        label: const Text('Bank Slip', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: accentColor),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _controller.postToArthaFlow();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Posted cash total to ArthaFlow Budget')),
                          );
                        },
                        icon: const Icon(LucideIcons.wallet, size: 16),
                        label: const Text('Post Budget', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDenomCard({
    required bool isDark,
    required Color cardBg,
    required Color textColor,
    required Color subColor,
    required int denom,
    required int count,
    required int subtotal,
    bool isCoin = false,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required ValueChanged<int> onAddDelta,
    required ValueChanged<int> onUpdateManual,
  }) {
    final token = kDenomColorTokens[denom] ?? DenomColorToken(
      bg: isCoin ? Colors.amber.withValues(alpha: 0.15) : const Color(0xFF84CC16).withValues(alpha: 0.15),
      text: isCoin ? Colors.amber : const Color(0xFF84CC16),
      border: isCoin ? Colors.amber.withValues(alpha: 0.4) : const Color(0xFF84CC16).withValues(alpha: 0.4),
    );

    return Card(
      color: cardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: count > 0 ? token.text.withValues(alpha: 0.6) : subColor.withValues(alpha: 0.15),
          width: count > 0 ? 1.5 : 1.0,
        ),
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          children: [
            Row(
              children: [
                // Denomination Badge with Authentic Color Token
                Container(
                  width: 64,
                  height: 38,
                  decoration: BoxDecoration(
                    color: token.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: token.border, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      '₹$denom',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: token.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Subtotal & Quick +5 / +10 Chips
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹$subtotal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: subtotal > 0 ? textColor : subColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => onAddDelta(5),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: subColor.withValues(alpha: 0.2)),
                              ),
                              child: Text('+5', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: subColor)),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => onAddDelta(10),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: subColor.withValues(alpha: 0.2)),
                              ),
                              child: Text('+10', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: subColor)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Stepper [-] [ Editable Number Field ] [+]
                Row(
                  children: [
                    InkWell(
                      onTap: onDecrement,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(LucideIcons.minus, size: 16, color: textColor),
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 48,
                      height: 36,
                      child: TextFormField(
                        key: ValueKey('denom_${denom}_$count'),
                        initialValue: '$count',
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: count > 0 ? token.text : textColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: subColor.withValues(alpha: 0.2)),
                          ),
                        ),
                        onFieldSubmitted: (val) {
                          final parsed = int.tryParse(val.trim()) ?? 0;
                          onUpdateManual(parsed);
                        },
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: onIncrement,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: token.text.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(LucideIcons.plus, size: 16, color: token.text),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
