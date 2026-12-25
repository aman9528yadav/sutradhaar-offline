import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/history_item.dart';
import '../state/history_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/history_card_body.dart';
import '../widgets/history_icons.dart';
import '../widgets/press_scale.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryController controller;
  final void Function(HistoryItem item)? onReuseInTool;

  const HistoryScreen({
    super.key,
    required this.controller,
    this.onReuseInTool,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    widget.controller.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.text = widget.controller.searchQuery;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchController.text.length),
      );
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showDetailModal(HistoryItem item) async {
    widget.controller.openDetailSheet(item);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.60),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final currentItem = widget.controller.selectedDetailItem ?? item;
            final tokens = widget.controller.tokens;
            final reduceMotion =
                MediaQuery.maybeOf(context)?.disableAnimations ?? false;
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: reduceMotion ? 0 : 4,
                sigmaY: reduceMotion ? 0 : 4,
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: tokens.modalSurface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: tokens.modalBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: tokens.textMuted.withOpacity(0.35),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Row(
                                  children: [
                                    Text(
                                      '${currentItem.type.label} Details',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: Color(0xFF818CF8),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '• ${currentItem.dateGroup}, ${currentItem.timestamp}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: tokens.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => Navigator.of(sheetContext).pop(),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: tokens.surfaceSubtle,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 16,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          HistoryCardBody(
                            item: currentItem,
                            tokens: tokens,
                            isExpandedLaps:
                                widget.controller.isLapsExpanded(currentItem.id),
                            onToggleLaps: () =>
                                widget.controller.toggleLaps(currentItem.id),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: PressScale(
                                  pressedScale: 0.96,
                                  onTap: () async {
                                    await widget.controller.copyItem(currentItem);
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: tokens.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                          color: tokens.borderSubtle),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          LucideIcons.copy,
                                          size: 15,
                                          color: tokens.textPrimary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Copy Result',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: tokens.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: PressScale(
                                  pressedScale: 0.96,
                                  onTap: () {
                                    widget.controller
                                        .triggerReuseToast(currentItem);
                                    widget.onReuseInTool?.call(currentItem);
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4F46E5),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF6366F1)
                                              .withOpacity(0.32),
                                          blurRadius: 14,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          LucideIcons.externalLink,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Reuse in Tool',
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    widget.controller.closeDetailSheet();
  }

  Future<void> _showClearConfirmationModal() async {
    final tokens = widget.controller.tokens;
    final selectedCat = widget.controller.selectedCategory;
    final titleText = selectedCat == HistoryToolType.all
        ? 'Clear All History?'
        : 'Clear ${selectedCat.label} History?';

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Clear History Confirmation',
      barrierColor: Colors.black.withOpacity(0.65),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, _, __) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 320),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tokens.modalSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.modalBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF43F5E).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        LucideIcons.alertCircle,
                        size: 24,
                        color: Color(0xFFF43F5E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      titleText,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'This will permanently remove these logs from your utility history.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: PressScale(
                            pressedScale: 0.96,
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: tokens.surfaceSubtle,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PressScale(
                            pressedScale: 0.96,
                            onTap: () {
                              widget.controller.clearHistoryForActiveScope();
                              Navigator.of(dialogContext).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE11D48),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF43F5E)
                                        .withOpacity(0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Yes, Clear',
                                style: TextStyle(
                                  fontSize: 12,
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
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final reduceMotion =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        if (reduceMotion) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final tokens = ctrl.tokens;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final themeAnimDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 300);

    final filtered = ctrl.filteredItems;
    final grouped = ctrl.groupedItems;
    final counts = ctrl.categoryCounts;

    return Scaffold(
      backgroundColor: ctrl.isDark ? const Color(0xFF090B10) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Stack(
          children: [
        Column(
          children: [
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: reduceMotion ? 0 : 14,
                  sigmaY: reduceMotion ? 0 : 14,
                ),
                child: AnimatedContainer(
                  duration: themeAnimDuration,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  decoration: BoxDecoration(
                    color: tokens.headerBg,
                    border: Border(
                      bottom: BorderSide(color: tokens.headerBorder),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                              Row(
                                children: [
                                  Text(
                                    ctrl.onlyFavorites
                                        ? 'Saved Items'
                                        : 'History',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: tokens.countBadgeBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${filtered.length}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.countBadgeText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'All-in-One Utility Activity Log',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.textMuted,
                                ),
                              ),
                            ],
                          ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            children: [
                              PressScale(
                                pressedScale: 0.95,
                                onTap: ctrl.toggleOnlyFavorites,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: ctrl.onlyFavorites
                                        ? const Color(0xFFF59E0B)
                                            .withOpacity(0.20)
                                        : tokens.surfaceCard,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: ctrl.onlyFavorites
                                          ? const Color(0xFFF59E0B)
                                              .withOpacity(0.42)
                                          : tokens.borderSubtle,
                                    ),
                                  ),
                                  child: Icon(
                                    ctrl.onlyFavorites
                                        ? Icons.star_rounded
                                        : LucideIcons.star,
                                    size: 16,
                                    color: ctrl.onlyFavorites
                                        ? const Color(0xFFFBBF24)
                                        : tokens.textMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (false)
                                PressScale(
                                  pressedScale: 0.95,
                                  onTap: ctrl.toggleTheme,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: tokens.surfaceCard,
                                    borderRadius: BorderRadius.circular(16),
                                    border:
                                        Border.all(color: tokens.borderSubtle),
                                  ),
                                  child: Icon(
                                    ctrl.isDark
                                        ? LucideIcons.sun
                                        : LucideIcons.moon,
                                    size: 16,
                                    color: ctrl.isDark
                                        ? const Color(0xFFFBBF24)
                                        : tokens.textPrimary,
                                  ),
                                ),
                              ),
                              if (ctrl.allItems.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                PressScale(
                                  pressedScale: 0.95,
                                  onTap: _showClearConfirmationModal,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: tokens.isDark
                                          ? const Color(0xFFF43F5E)
                                              .withOpacity(0.10)
                                          : const Color(0xFFFFF1F2),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: tokens.isDark
                                            ? const Color(0xFFF43F5E)
                                                .withOpacity(0.22)
                                            : const Color(0xFFFECDD3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.trash2,
                                          size: 14,
                                          color: tokens.isDark
                                              ? const Color(0xFFFB7185)
                                              : const Color(0xFFE11D48),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Clear',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: tokens.isDark
                                                ? const Color(0xFFFB7185)
                                                : const Color(0xFFE11D48),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: tokens.inputBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: tokens.inputBorder),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: ctrl.setSearchQuery,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: tokens.textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 12),
                            hintText:
                                'Search calculations, units, QR codes, laps...',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: tokens.inputPlaceholder,
                            ),
                            prefixIcon: Icon(
                              LucideIcons.search,
                              size: 16,
                              color: tokens.textMuted,
                            ),
                            suffixIcon: ctrl.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: ctrl.clearSearch,
                                    icon: Icon(
                                      LucideIcons.x,
                                      size: 14,
                                      color: tokens.textMuted,
                                    ),
                                    tooltip: 'Clear search',
                                  )
                                : null,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: HistoryToolType.values.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = HistoryToolType.values[index];
                            final isActive = ctrl.selectedCategory == cat;
                            final toolTheme =
                                ToolColorTokens.forType(cat, ctrl.isDark);
                            final count = counts[cat] ?? 0;

                            return PressScale(
                              pressedScale: 0.95,
                              onTap: () => ctrl.selectCategory(cat),
                              child: AnimatedContainer(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? toolTheme.pillActiveBg
                                      : tokens.pillInactiveBg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isActive
                                        ? Colors.transparent
                                        : tokens.borderSubtle,
                                  ),
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: toolTheme.pillShadow,
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    buildToolCategoryIcon(
                                      cat,
                                      size: 14,
                                      color: isActive
                                          ? toolTheme.pillActiveText
                                          : tokens.pillInactiveText,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isActive
                                            ? toolTheme.pillActiveText
                                            : tokens.pillInactiveText,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? Colors.white.withOpacity(0.25)
                                            : tokens.pillCountInactiveBg,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isActive
                                              ? Colors.white
                                              : tokens.pillCountInactiveText,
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
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: grouped.isEmpty
                  ? _EmptyHistoryState(
                      tokens: tokens,
                      searchQuery: ctrl.searchQuery,
                      onlyFavorites: ctrl.onlyFavorites,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      physics: const BouncingScrollPhysics(),
                      itemCount: grouped.length,
                      itemBuilder: (context, groupIndex) {
                        final group = grouped[groupIndex];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      group.title.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        color: tokens.textMuted,
                                      ),
                                    ),
                                    Text(
                                      '${group.items.length} ${group.items.length == 1 ? 'item' : 'items'}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: tokens.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...group.items.map((item) {
                                final toolTheme = ToolColorTokens.forType(
                                    item.type, ctrl.isDark);
                                final isCopied = ctrl.copiedItemId == item.id;
                                final isExpanded =
                                    ctrl.isLapsExpanded(item.id);

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: PressScale(
                                    pressedScale: 0.99,
                                    onTap: () => _showDetailModal(item),
                                    child: AnimatedContainer(
                                      duration: themeAnimDuration,
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: tokens.surfaceCard,
                                        borderRadius:
                                            BorderRadius.circular(24),
                                        border: Border.all(
                                            color: tokens.borderSubtle),
                                        boxShadow: [
                                          BoxShadow(
                                            color: ctrl.isDark
                                                ? Colors.black.withOpacity(0.20)
                                                : const Color(0xFF94A3B8)
                                                    .withOpacity(0.08),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: toolTheme.badgeBg,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                        color:
                                                            toolTheme.badgeBorder,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        buildToolCategoryIcon(
                                                          item.type,
                                                          size: 12,
                                                          color:
                                                              toolTheme.badgeText,
                                                        ),
                                                        const SizedBox(
                                                            width: 6),
                                                        Text(
                                                          item.type.label,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: toolTheme
                                                                .badgeText,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    item.timestamp,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: tokens.textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  InkWell(
                                                    onTap: () =>
                                                        ctrl.copyItem(item),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      decoration: BoxDecoration(
                                                        color: isCopied
                                                            ? const Color(
                                                                    0xFF10B981)
                                                                .withOpacity(
                                                                    0.20)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: AnimatedSwitcher(
                                                        duration: reduceMotion
                                                            ? Duration.zero
                                                            : const Duration(
                                                                milliseconds:
                                                                    200),
                                                        child: Icon(
                                                          isCopied
                                                              ? LucideIcons.check
                                                              : LucideIcons.copy,
                                                          key: ValueKey(
                                                              isCopied),
                                                          size: 14,
                                                          color: isCopied
                                                              ? const Color(
                                                                  0xFF34D399)
                                                              : tokens.textMuted,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  InkWell(
                                                    onTap: () =>
                                                        ctrl.toggleStar(item.id),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      decoration: BoxDecoration(
                                                        color: item.starred
                                                            ? const Color(
                                                                    0xFFF59E0B)
                                                                .withOpacity(
                                                                    0.15)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: Icon(
                                                        item.starred
                                                            ? Icons.star_rounded
                                                            : LucideIcons.star,
                                                        size: 14,
                                                        color: item.starred
                                                            ? const Color(
                                                                0xFFFBBF24)
                                                            : tokens.textMuted,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  InkWell(
                                                    onTap: () =>
                                                        ctrl.deleteItem(item.id),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: Icon(
                                                        LucideIcons.trash2,
                                                        size: 14,
                                                        color: tokens.textMuted,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          HistoryCardBody(
                                            item: item,
                                            tokens: tokens,
                                            isExpandedLaps: isExpanded,
                                            onToggleLaps: () =>
                                                ctrl.toggleLaps(item.id),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                final curved = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                );
                return FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                );
              },
              child: ctrl.toast != null
                  ? Center(
                      key: ValueKey(ctrl.toast!.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: tokens.toastBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: tokens.toastBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.32),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.checkCircle2,
                              size: 16,
                              color: Color(0xFF34D399),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                ctrl.toast!.message,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  final AppThemeTokens tokens;
  final String searchQuery;
  final bool onlyFavorites;

  const _EmptyHistoryState({
    required this.tokens,
    required this.searchQuery,
    required this.onlyFavorites,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = searchQuery.isNotEmpty
        ? 'No results match "$searchQuery". Try clearing your search filter.'
        : onlyFavorites
            ? 'No starred items yet. Tap the star icon on any card to save it here.'
            : 'Your calculations, conversions, timers, and QR scans will appear here.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                LucideIcons.clock,
                size: 32,
                color: tokens.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No history records found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: tokens.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

