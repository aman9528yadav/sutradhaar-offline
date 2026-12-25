// Combined Apna Khata Pro Flutter App (Parts 1 + 2 + 3)
// Place this file at `lib/main.dart` and pair with `pubspec.yaml`.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/apna_khata_models.dart';
import 'utils/apna_khata_utils.dart';
import 'state/apna_khata_controller.dart';
import 'widgets/apna_khata_widgets.dart';
import 'widgets/apna_khata_modals.dart';

// ============================================================================
// CONSTANTS & KEYS
// ============================================================================


// ============================================================================
// ENUMS & DATA MODELS
// ============================================================================

class ApnaKhataScreen extends StatefulWidget {
  final bool darkMode;
  const ApnaKhataScreen({super.key, this.darkMode = false});

  @override
  State<ApnaKhataScreen> createState() => _ApnaKhataScreenState();
}

class _ApnaKhataScreenState extends State<ApnaKhataScreen> {
  late final KhataController _controller;

  @override
  void initState() {
    super.initState();
    _controller = KhataController();
    _controller.addListener(_handleControllerChanged);
    _controller.loadFromStorage();
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final tokens = KhataThemeTokens.fromMode(ctrl.themeMode);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final transitionDur = reduceMotion ? Duration.zero : kThemeTransitionDuration;

    return Theme(
      data: tokens.toMaterialTheme(),
      child: AnimatedContainer(
        duration: transitionDur,
        curve: Curves.easeInOut,
        color: tokens.outerBackground,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: AnimatedOpacity(
                duration: transitionDur,
                curve: Curves.easeInOut,
                opacity: ctrl.themeFading ? 0.95 : 1.0,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: tokens.shellBackground,
                    border: Border.symmetric(
                      vertical: BorderSide(color: tokens.borderSubtle),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ctrl.selectedParty != null
                      ? _PartyDetailLedgerView(
                          tokens: tokens,
                          controller: ctrl,
                          party: ctrl.selectedParty!,
                        )
                      : _MainKhataShell(
                          tokens: tokens,
                          controller: ctrl,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartyDetailLedgerView extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;
  final Party party;

  const _PartyDetailLedgerView({
    required this.tokens,
    required this.controller,
    required this.party,
  });

  Future<void> _callParty(BuildContext context) async {
    if (party.phone.trim().isEmpty) return;
    KhataFeedback.tapLight();
    final digits = party.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: digits);
    try {
      await Clipboard.setData(ClipboardData(text: digits));
      controller.pushToast('Copied phone: $digits');
    } catch (_) {
      controller.pushToast('Call action unavailable', tone: ToastTone.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balInfo = controller.partyBalances[party.id];
    final net = balInfo?.net ?? 0;
    final nextDueDate = balInfo?.nextDueDate;
    final isCustomer = party.type == PartyType.customer;

    String balanceLabel() {
      if (net == 0) return 'Settled';
      if (isCustomer) {
        return net > 0 ? 'You will get' : 'Advance / You owe';
      } else {
        return net > 0 ? 'You will give' : 'Advance / Supplier owes';
      }
    }

    final balancePositiveTone = isCustomer ? net > 0 : net < 0;
    final amountColor = net == 0
        ? tokens.positiveText
        : (balancePositiveTone ? tokens.positiveText : tokens.negativeText);

    final entries = controller.selectedPartyEntries;
    final daysDiff = KhataFormatters.daysDiffFromToday(nextDueDate);
    final isOverdue = daysDiff != null && daysDiff < 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.headerBackground.withOpacity(0.96),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => controller.selectParty(null),
                      icon: KhataIcon(
                        name: 'ChevronRight',
                        size: 20,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Back to parties',
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  party.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isCustomer
                                      ? tokens.accentSoftBg
                                      : tokens.amberBadgeBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  party.type.name.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: isCustomer
                                        ? tokens.accentSoftText
                                        : tokens.amberBadgeText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${party.phone}${party.address != null && party.address!.isNotEmpty ? ' • ${party.address}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: tokens.textSecondary.withOpacity(0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (false)
                      IconButton(
                        onPressed: controller.toggleTheme,
                      icon: KhataIcon(
                        name: tokens.isDark ? 'Sun' : 'Moon',
                        size: 16,
                        color: tokens.isDark
                            ? tokens.warningText
                            : tokens.textSecondary,
                      ),
                      tooltip: 'Switch Emerald Light / Dark',
                    ),
                    IconButton(
                      onPressed: () => _callParty(context),
                      icon: KhataIcon(
                        name: 'Phone',
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Call Party',
                    ),
                    IconButton(
                      onPressed: () {
                        showKhataSheet(
                          context: context,
                          tokens: tokens,
                          builder: (_) => ReminderModalSheet(
                            tokens: tokens,
                            controller: controller,
                            party: party,
                            balance: net,
                          ),
                        );
                      },
                      icon: KhataIcon(
                        name: 'Bell',
                        size: 16,
                        color: tokens.warningText,
                      ),
                      tooltip: 'Send Reminder',
                    ),
                    IconButton(
                      onPressed: () {
                        showKhataSheet(
                          context: context,
                          tokens: tokens,
                          builder: (_) => PartyFormModalSheet(
                            tokens: tokens,
                            controller: controller,
                            initialParty: party,
                            defaultType: party.type,
                          ),
                        );
                      },
                      icon: KhataIcon(
                        name: 'Edit3',
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                      tooltip: 'Edit Party',
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: tokens.surfaceElevated,
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              balanceLabel(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: tokens.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(net.abs()),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: amountColor,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (net != 0)
                              GestureDetector(
                                onTap: () {
                                  showKhataSheet(
                                    context: context,
                                    tokens: tokens,
                                    builder: (_) => UpiQrModalSheet(
                                      tokens: tokens,
                                      controller: controller,
                                      amount: net.abs(),
                                      partyName: party.name,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.surfaceCard,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: tokens.borderStrong),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      KhataIcon(
                                        name: 'QrCode',
                                        size: 14,
                                        color: tokens.positiveText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Collect UPI',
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
                            if (nextDueDate != null && net != 0) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isOverdue
                                      ? tokens.negativeSoftBg
                                      : tokens.warningSoftBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Due ${KhataFormatters.formatShortDate(nextDueDate)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: isOverdue
                                        ? tokens.negativeSoftText
                                        : tokens.warningSoftText,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    if (party.creditLimit != null && party.creditLimit! > 0) ...[
                      const SizedBox(height: 10),
                      KhataCreditProgressBar(
                        tokens: tokens,
                        usedAmount: net,
                        creditLimit: party.creditLimit!,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: tokens.surfaceMuted.withOpacity(tokens.isDark ? 0.55 : 0.45),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Text(
                        'ENTRY & DATE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.textSecondary.withOpacity(0.75),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        isCustomer ? 'YOU GAVE' : 'YOU PAID',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.negativeText,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        isCustomer ? 'YOU GOT' : 'GOODS/CREDIT',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: tokens.positiveText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              KhataIcon(
                                name: 'FileText',
                                size: 40,
                                color: tokens.borderStrong,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No entries yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap the buttons below to record udhaar or payment.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.textMuted.withOpacity(0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 84),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: tokens.borderSubtle.withOpacity(0.55),
                        ),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final isGave = entry.type == EntryType.gave;
                          return InkWell(
                            onTap: () {
                              showKhataSheet(
                                context: context,
                                tokens: tokens,
                                builder: (_) => LedgerEntryModalSheet(
                                  tokens: tokens,
                                  controller: controller,
                                  initialPartyId: party.id,
                                  initialType: entry.type,
                                  editingEntry: entry,
                                  defaultReminderDays:
                                      controller.business.defaultReminderDays,
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.note.isNotEmpty
                                                ? entry.note
                                                : (isGave ? 'Given' : 'Received'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: tokens.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                KhataFormatters.formatShortDate(entry.date),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.75),
                                                ),
                                              ),
                                              Text(
                                                '•',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.5),
                                                ),
                                              ),
                                              Text(
                                                entry.time,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: tokens.textSecondary.withOpacity(0.75),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: tokens.accentSoftBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  entry.mode.label,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w500,
                                                    color: tokens.accentSoftText,
                                                  ),
                                                ),
                                              ),
                                              if (entry.billNo != null)
                                                Text(
                                                  '#${entry.billNo}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: tokens.textSecondary.withOpacity(0.75),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      isGave ? KhataFormatters.formatInr(entry.amount) : '—',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.negativeText,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      !isGave ? KhataFormatters.formatInr(entry.amount) : '—',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.positiveText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.headerBackground,
                  border: Border(top: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: KhataPressScale(
                        pressedScale: 0.99,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => LedgerEntryModalSheet(
                              tokens: tokens,
                              controller: controller,
                              initialPartyId: party.id,
                              initialType: EntryType.gave,
                              defaultReminderDays:
                                  controller.business.defaultReminderDays,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          decoration: BoxDecoration(
                            color: tokens.negativeText,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const KhataIcon(
                                name: 'ArrowUpRight',
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isCustomer ? 'You Gave ₹' : 'You Paid ₹',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KhataPressScale(
                        pressedScale: 0.99,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => LedgerEntryModalSheet(
                              tokens: tokens,
                              controller: controller,
                              initialPartyId: party.id,
                              initialType: EntryType.got,
                              defaultReminderDays:
                                  controller.business.defaultReminderDays,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          decoration: BoxDecoration(
                            color: tokens.accentPrimary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              KhataIcon(
                                name: 'ArrowDownLeft',
                                size: 16,
                                color: tokens.onAccent,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  isCustomer ? 'You Got ₹' : 'You Got Goods ₹',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: tokens.onAccent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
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
            ],
          ),
          Positioned(
            bottom: 76,
            left: 16,
            right: 16,
            child: KhataToastOverlay(
              tokens: tokens,
              toasts: controller.toasts,
              hasUndo: controller.deletedSnapshot != null,
              undoLabel: controller.deletedSnapshot?.label,
              onUndo: controller.undoDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _MainKhataShell extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _MainKhataShell({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bizName = controller.business.businessName.trim().isNotEmpty
        ? controller.business.businessName.trim()
        : 'Apna Khata Pro';
    final ownerName = controller.business.ownerName.trim();
    final initialChar = bizName.substring(0, 1).toUpperCase();

    Widget currentBody;
    switch (controller.activeTab) {
      case MainTab.parties:
        currentBody = _PartiesTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.cashbook:
        currentBody = _CashbookTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.reports:
        currentBody = _ReportsTabBody(tokens: tokens, controller: controller);
        break;
      case MainTab.more:
        currentBody = _MoreTabBody(tokens: tokens, controller: controller);
        break;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: kSurfaceTransitionDuration,
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.headerBackground.withOpacity(0.96),
                  border: Border(bottom: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          showKhataSheet(
                            context: context,
                            tokens: tokens,
                            builder: (_) => BusinessProfileModalSheet(
                              tokens: tokens,
                              controller: controller,
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: tokens.accentPrimary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initialChar,
                                style: TextStyle(
                                  color: tokens.onAccent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          bizName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: tokens.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      KhataIcon(
                                        name: 'ChevronDown',
                                        size: 14,
                                        color: tokens.textSecondary.withOpacity(0.7),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${ownerName.isNotEmpty ? '$ownerName • ' : ''}Ledger',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary.withOpacity(0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (false)
                          KhataPressScale(
                            pressedScale: 0.95,
                            onTap: controller.toggleTheme,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tokens.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: tokens.borderSubtle),
                            ),
                            child: KhataIcon(
                              name: tokens.isDark ? 'Sun' : 'Moon',
                              size: 16,
                              color: tokens.isDark
                                  ? tokens.warningText
                                  : tokens.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            showKhataSheet(
                              context: context,
                              tokens: tokens,
                              builder: (_) => UpiQrModalSheet(
                                tokens: tokens,
                                controller: controller,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: tokens.borderSubtle),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                KhataIcon(
                                  name: 'QrCode',
                                  size: 14,
                                  color: tokens.positiveText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'QR',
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
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: KeyedSubtree(
                    key: ValueKey(controller.activeTab),
                    child: currentBody,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: tokens.headerBackground,
                  border: Border(top: BorderSide(color: tokens.borderSubtle)),
                ),
                child: Row(
                  children: [
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.parties,
                      iconName: 'Users',
                      label: 'Parties',
                      onTap: () => controller.setActiveTab(MainTab.parties),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.cashbook,
                      iconName: 'Wallet',
                      label: 'Cashbook',
                      onTap: () => controller.setActiveTab(MainTab.cashbook),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.reports,
                      iconName: 'BarChart3',
                      label: 'Reports',
                      onTap: () => controller.setActiveTab(MainTab.reports),
                    ),
                    _NavItem(
                      tokens: tokens,
                      active: controller.activeTab == MainTab.more,
                      iconName: 'MoreHorizontal',
                      label: 'More',
                      onTap: () => controller.setActiveTab(MainTab.more),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 72,
            left: 16,
            right: 16,
            child: KhataToastOverlay(
              tokens: tokens,
              toasts: controller.toasts,
              hasUndo: controller.deletedSnapshot != null,
              undoLabel: controller.deletedSnapshot?.label,
              onUndo: controller.undoDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final KhataThemeTokens tokens;
  final bool active;
  final String iconName;
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.tokens,
    required this.active,
    required this.iconName,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active
        ? tokens.positiveText
        : tokens.textSecondary.withOpacity(0.65);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KhataIcon(name: iconName, size: 16, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartiesTabBody extends StatefulWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _PartiesTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  State<_PartiesTabBody> createState() => _PartiesTabBodyState();
}

class _PartiesTabBodyState extends State<_PartiesTabBody> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final ctrl = widget.controller;
    final stats = ctrl.summaryStats;
    final list = ctrl.filteredParties;
    final customerCount = ctrl.parties.where((p) => p.type == PartyType.customer).length;
    final supplierCount = ctrl.parties.where((p) => p.type == PartyType.supplier).length;

    return Stack(
      children: [
        Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: t.headerBackground.withOpacity(0.75),
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => ctrl.toggleSummaryFilter(
                        targetSegment: PartyType.customer,
                        filter: PartyFilter.receivable,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ctrl.partyFilter == PartyFilter.receivable
                              ? t.accentSoftBg.withOpacity(0.75)
                              : Colors.transparent,
                          border: Border(right: BorderSide(color: t.borderSubtle)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You will get (Lena Hai)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: t.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(stats.toReceive),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.positiveText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => ctrl.toggleSummaryFilter(
                        targetSegment: PartyType.supplier,
                        filter: PartyFilter.payable,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        color: ctrl.partyFilter == PartyFilter.payable
                            ? t.negativeSoftBg.withOpacity(0.55)
                            : Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You will give (Dena Hai)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: t.textSecondary.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              KhataFormatters.formatInr(stats.toPay),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.negativeText,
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.surfaceElevated.withOpacity(0.75),
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: t.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.setPartySegment(PartyType.customer),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: ctrl.partySegment == PartyType.customer
                                    ? t.surfaceCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  KhataIcon(
                                    name: 'Users',
                                    size: 14,
                                    color: ctrl.partySegment == PartyType.customer
                                        ? t.textPrimary
                                        : t.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Customers ($customerCount)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: ctrl.partySegment == PartyType.customer
                                          ? t.textPrimary
                                          : t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => ctrl.setPartySegment(PartyType.supplier),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: ctrl.partySegment == PartyType.supplier
                                    ? t.surfaceCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  KhataIcon(
                                    name: 'Building2',
                                    size: 14,
                                    color: ctrl.partySegment == PartyType.supplier
                                        ? t.textPrimary
                                        : t.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Suppliers ($supplierCount)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: ctrl.partySegment == PartyType.supplier
                                          ? t.textPrimary
                                          : t.textSecondary,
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
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: ctrl.setSearchQuery,
                    style: TextStyle(fontSize: 12, color: t.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search ${ctrl.partySegment.name} by name or phone...',
                      hintStyle: TextStyle(
                        color: t.textMuted.withOpacity(0.6),
                        fontSize: 12,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: t.inputBackground,
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: KhataIcon(
                          name: 'Search',
                          size: 15,
                          color: t.textSecondary.withOpacity(0.7),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 34),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                ctrl.setSearchQuery('');
                              },
                              icon: KhataIcon(
                                name: 'X',
                                size: 14,
                                color: t.textSecondary,
                              ),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 9),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: t.accentPrimary, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _FilterPill(
                          tokens: t,
                          label: 'All',
                          selected: ctrl.partyFilter == PartyFilter.all,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.all),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'To Collect',
                          selected: ctrl.partyFilter == PartyFilter.receivable,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.receivable),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'To Pay',
                          selected: ctrl.partyFilter == PartyFilter.payable,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.payable),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'Overdue (${stats.overdueCount})',
                          selected: ctrl.partyFilter == PartyFilter.overdue,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.overdue),
                        ),
                        _FilterPill(
                          tokens: t,
                          label: 'Settled',
                          selected: ctrl.partyFilter == PartyFilter.settled,
                          onTap: () => ctrl.setPartyFilter(PartyFilter.settled),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KhataIcon(
                              name: 'UserPlus',
                              size: 40,
                              color: t.borderStrong,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No ${ctrl.partySegment.name}s match',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try clearing filters or add a new ${ctrl.partySegment.name}.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textSecondary.withOpacity(0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 84),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: t.borderSubtle.withOpacity(0.55),
                      ),
                      itemBuilder: (context, index) {
                        final party = list[index];
                        final info = ctrl.partyBalances[party.id];
                        final net = info?.net ?? 0;
                        final lastDate = info?.lastEntryDate ?? party.createdAt;
                        final overdue = info?.overdueAmount ?? 0;
                        final isCust = party.type == PartyType.customer;

                        final subLabel = net == 0
                            ? 'Settled'
                            : (isCust
                                ? (net > 0 ? 'Lena Hai' : 'Advance')
                                : (net > 0 ? 'Dena Hai' : 'Advance'));

                        final amtColor = net == 0
                            ? t.textSecondary.withOpacity(0.7)
                            : (isCust
                                ? (net > 0 ? t.positiveText : t.negativeText)
                                : (net > 0 ? t.negativeText : t.positiveText));

                        return InkWell(
                          onTap: () => ctrl.selectParty(party.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isCust
                                        ? t.accentSoftBg
                                        : t.amberBadgeBg,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    party.name.isNotEmpty
                                        ? party.name.substring(0, 1).toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isCust
                                          ? t.accentSoftText
                                          : t.amberBadgeText,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              party.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: t.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (overdue > 0 && net != 0) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: t.negativeSoftBg,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                'Due',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: t.negativeSoftText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${KhataFormatters.formatShortDate(lastDate)}${party.phone.isNotEmpty ? ' • ${party.phone}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: t.textSecondary.withOpacity(0.75),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      KhataFormatters.formatInr(net.abs()),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: amtColor,
                                      ),
                                    ),
                                    Text(
                                      subLabel,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: t.textMuted.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: KhataPressScale(
            pressedScale: 0.95,
            onTap: () {
              showKhataSheet(
                context: context,
                tokens: t,
                builder: (_) => PartyFormModalSheet(
                  tokens: t,
                  controller: ctrl,
                  defaultType: ctrl.partySegment,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: t.accentPrimary,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KhataIcon(name: 'Plus', size: 16, color: t.onAccent),
                  const SizedBox(width: 6),
                  Text(
                    'Add ${ctrl.partySegment == PartyType.customer ? 'Customer' : 'Supplier'}',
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
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? tokens.accentPrimary : tokens.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.accentPrimary : tokens.borderStrong,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? tokens.onAccent : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CashbookTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _CashbookTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final stats = ctrl.summaryStats;
    final items = ctrl.filteredCashbook;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [t.surfaceElevated, t.shellBackground],
            ),
            border: Border(bottom: BorderSide(color: t.borderSubtle)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Net Cash / Balance in Hand',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: t.textSecondary.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        KhataFormatters.formatInr(stats.netCashInHand),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.textSecondary.withOpacity(0.8),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            TextSpan(
                              text: '+${KhataFormatters.formatInr(stats.todayIn)} ',
                              style: TextStyle(color: t.positiveText),
                            ),
                            TextSpan(
                              text: '-${KhataFormatters.formatInr(stats.todayOut)}',
                              style: TextStyle(color: t.negativeText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.surfaceCard.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Cash In',
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary.withOpacity(0.8),
                            ),
                          ),
                          Text(
                            '+${KhataFormatters.formatInr(stats.cashInTotal)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: t.positiveText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.surfaceCard.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Cash Out',
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary.withOpacity(0.8),
                            ),
                          ),
                          Text(
                            '-${KhataFormatters.formatInr(stats.cashOutTotal)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: t.negativeText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: t.surfaceElevated.withOpacity(0.6),
            border: Border(bottom: BorderSide(color: t.borderSubtle)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _FilterPill(
                  tokens: t,
                  label: 'All Modes',
                  selected: ctrl.cashFilterMode == null,
                  onTap: () => ctrl.setCashFilterMode(null),
                ),
                ...PaymentMode.values.map(
                  (m) => _FilterPill(
                    tokens: t,
                    label: m.label,
                    selected: ctrl.cashFilterMode == m,
                    onTap: () => ctrl.setCashFilterMode(m),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: t.borderSubtle.withOpacity(0.55),
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final isIn = item.type == 'in';
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isIn ? t.accentSoftBg : t.negativeSoftBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: KhataIcon(
                        name: isIn ? 'ArrowDownLeft' : 'ArrowUpRight',
                        size: 15,
                        color: isIn ? t.accentSoftText : t.negativeSoftText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                item.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.75),
                                ),
                              ),
                              Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.5),
                                ),
                              ),
                              Text(
                                KhataFormatters.formatShortDate(item.date),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.textSecondary.withOpacity(0.75),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: t.accentSoftBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.mode.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: t.accentSoftText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${isIn ? '+' : '-'}${KhataFormatters.formatInr(item.amount)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isIn ? t.positiveText : t.negativeText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => ctrl.deleteCashEntry(item.id),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: KhataIcon(
                          name: 'Trash2',
                          size: 14,
                          color: t.textMuted.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.headerBackground,
            border: Border(top: BorderSide(color: t.borderSubtle)),
          ),
          child: Row(
            children: [
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    showKhataSheet(
                      context: context,
                      tokens: t,
                      builder: (_) => CashbookModalSheet(
                        tokens: t,
                        controller: ctrl,
                        type: 'in',
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                    decoration: BoxDecoration(
                      color: t.accentPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Plus', size: 15, color: t.onAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Cash In',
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
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KhataPressScale(
                  onTap: () {
                    showKhataSheet(
                      context: context,
                      tokens: t,
                      builder: (_) => CashbookModalSheet(
                        tokens: t,
                        controller: ctrl,
                        type: 'out',
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                    decoration: BoxDecoration(
                      color: t.negativeText,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KhataIcon(name: 'Plus', size: 15, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          'Cash Out',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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
      ],
    );
  }
}

class _ReportsTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _ReportsTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final stats = ctrl.summaryStats;
    final balances = ctrl.partyBalances;

    final customerReceivableCount = ctrl.parties
        .where((p) => p.type == PartyType.customer && (balances[p.id]?.net ?? 0) > 0)
        .length;
    final supplierPayableCount = ctrl.parties
        .where((p) => p.type == PartyType.supplier && (balances[p.id]?.net ?? 0) > 0)
        .length;

    double bucket0To7 = 0;
    double bucket8To30 = 0;
    double bucket30Plus = 0;
    final todayMidnight = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    for (final p in ctrl.parties) {
      if (p.type != PartyType.customer) continue;
      final info = balances[p.id];
      final net = info?.net ?? 0;
      if (net <= 0) continue;
      final lastDt = KhataFormatters.parseIsoDate(info?.lastEntryDate ?? p.createdAt);
      final ageDays = lastDt != null
          ? (todayMidnight.difference(DateTime(lastDt.year, lastDt.month, lastDt.day)).inDays)
              .clamp(0, 99999)
          : 0;
      if (ageDays <= 7) {
        bucket0To7 += net;
      } else if (ageDays <= 30) {
        bucket8To30 += net;
      } else {
        bucket30Plus += net;
      }
    }

    final totalAge = (bucket0To7 + bucket8To30 + bucket30Plus).clamp(1.0, double.infinity);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Business Statement',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  Text(
                    'Receivables, payables & payment modes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: t.textSecondary.withOpacity(0.75),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: t.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: t.borderSubtle),
              ),
              child: Row(
                children: [
                  (ReportPeriod.d7, '7D'),
                  (ReportPeriod.d30, '30D'),
                  (ReportPeriod.all, 'All'),
                ].map((pair) {
                  final active = ctrl.reportPeriod == pair.$1;
                  return GestureDetector(
                    onTap: () => ctrl.setReportPeriod(pair.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: active ? t.surfaceCard : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        pair.$2,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? t.textPrimary : t.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.accentSoftBg.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Receivable',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.accentSoftText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KhataFormatters.formatInr(stats.toReceive),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.positiveText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'From $customerReceivableCount customers',
                      style: TextStyle(
                        fontSize: 10,
                        color: t.textSecondary.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.negativeSoftBg.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.negativeText.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Payable',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.negativeSoftText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KhataFormatters.formatInr(stats.toPay),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.negativeText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'To $supplierPayableCount suppliers',
                      style: TextStyle(
                        fontSize: 10,
                        color: t.negativeSoftText.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RECEIVABLE AGEING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: t.textPrimary,
                    ),
                  ),
                  KhataIcon(name: 'Clock', size: 15, color: t.warningText),
                ],
              ),
              const SizedBox(height: 12),
              _AgeingRow(
                tokens: t,
                label: '0 – 7 Days (Fresh)',
                amount: bucket0To7,
                fraction: bucket0To7 / totalAge,
                barColor: t.positiveText,
              ),
              const SizedBox(height: 10),
              _AgeingRow(
                tokens: t,
                label: '8 – 30 Days',
                amount: bucket8To30,
                fraction: bucket8To30 / totalAge,
                barColor: t.warningText,
              ),
              const SizedBox(height: 10),
              _AgeingRow(
                tokens: t,
                label: '30+ Days (Delayed)',
                amount: bucket30Plus,
                fraction: bucket30Plus / totalAge,
                barColor: t.negativeText,
                highlightNegative: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'LEDGER VOLUME BY MODE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.8,
                children: PaymentMode.values.map((mode) {
                  double modeTotal = 0;
                  for (final e in ctrl.entries) {
                    if (e.mode == mode) modeTotal += e.amount;
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: t.surfaceElevated.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.textSecondary.withOpacity(0.85),
                          ),
                        ),
                        Text(
                          KhataFormatters.formatInr(modeTotal),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        KhataPressScale(
          onTap: ctrl.exportLedgerCsv,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
            decoration: BoxDecoration(
              color: t.accentPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KhataIcon(name: 'Download', size: 15, color: t.onAccent),
                const SizedBox(width: 8),
                Text(
                  'Download Ledger Statement (CSV)',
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
    );
  }
}

class _AgeingRow extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String label;
  final double amount;
  final double fraction;
  final Color barColor;
  final bool highlightNegative;

  const _AgeingRow({
    required this.tokens,
    required this.label,
    required this.amount,
    required this.fraction,
    required this.barColor,
    this.highlightNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    final safeFrac = fraction.clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: tokens.textSecondary.withOpacity(0.85),
              ),
            ),
            Text(
              KhataFormatters.formatInr(amount),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: highlightNegative ? tokens.negativeText : tokens.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: tokens.isDark ? const Color(0xFF03140E) : tokens.accentSoftBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: kSurfaceTransitionDuration,
                  curve: Curves.easeInOut,
                  width: constraints.maxWidth * safeFrac,
                  height: 8,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MoreTabBody extends StatelessWidget {
  final KhataThemeTokens tokens;
  final KhataController controller;

  const _MoreTabBody({
    required this.tokens,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final ctrl = controller;
    final biz = ctrl.business;
    final activeStaffCount = ctrl.staff.where((s) => s.active).length;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVE BUSINESS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: t.positiveText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      biz.businessName.trim().isNotEmpty
                          ? biz.businessName.trim()
                          : 'Set Business Name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      biz.address.trim().isNotEmpty
                          ? biz.address.trim()
                          : 'Add shop address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: t.textSecondary.withOpacity(0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => BusinessProfileModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: t.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.borderSubtle),
                  ),
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.accentSoftText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: t.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Column(
            children: [
              _MoreRow(
                tokens: t,
                iconName: t.isDark ? 'Moon' : 'Sun',
                iconBg: t.accentSoftBg,
                iconColor: t.isDark ? t.warningText : t.accentSoftText,
                title: 'Emerald Theme Mode',
                subtitle: t.isDark ? 'Emerald Dark active' : 'Emerald Light active',
                trailing: Text(
                  t.isDark ? 'Dark' : 'Light',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: t.positiveText,
                  ),
                ),
                onTap: ctrl.toggleTheme,
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'QrCode',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'My QR Code & UPI',
                subtitle: biz.upiId.isNotEmpty
                    ? biz.upiId
                    : 'Set UPI ID to collect payments',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => UpiQrModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'UserCheck',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'Staff & Access',
                subtitle: '$activeStaffCount active team members',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: () {
                  showKhataSheet(
                    context: context,
                    tokens: t,
                    builder: (_) => StaffModalSheet(
                      tokens: t,
                      controller: ctrl,
                    ),
                  );
                },
              ),
              Divider(height: 1, color: t.borderSubtle.withOpacity(0.55)),
              _MoreRow(
                tokens: t,
                iconName: 'Download',
                iconBg: t.accentSoftBg,
                iconColor: t.accentSoftText,
                title: 'Backup & Export CSV',
                subtitle: 'Auto-saved locally on device',
                trailing: KhataIcon(
                  name: 'ChevronRight',
                  size: 16,
                  color: t.textSecondary.withOpacity(0.7),
                ),
                onTap: ctrl.exportLedgerCsv,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.surfaceElevated.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: KhataIcon(
                  name: 'ShieldCheck',
                  size: 16,
                  color: t.positiveText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'All customer and supplier entries are stored automatically on your device with instant Undo protection.',
                  style: TextStyle(
                    fontSize: 12,
                    color: t.textSecondary.withOpacity(0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoreRow extends StatelessWidget {
  final KhataThemeTokens tokens;
  final String iconName;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const _MoreRow({
    required this.tokens,
    required this.iconName,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: KhataIcon(name: iconName, size: 16, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: tokens.textSecondary.withOpacity(0.75),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
