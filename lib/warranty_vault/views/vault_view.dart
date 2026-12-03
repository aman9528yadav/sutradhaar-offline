import 'package:flutter/material.dart';
import '../models/warranty_models.dart';
import '../state/vault_controller.dart';
import '../theme/vault_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/swipeable_warranty_card.dart';

class VaultView extends StatefulWidget {
  const VaultView({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<VaultView> createState() => _VaultViewState();
}

class _VaultViewState extends State<VaultView> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void didUpdateWidget(covariant VaultView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchCtrl.text != widget.controller.searchQuery) {
      _searchCtrl.text = widget.controller.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VaultController c = widget.controller;
    final VaultThemeTokens t = c.tokens;
    final List<EnrichedWarrantyItem> items = c.filteredWarranties;
    final int totalCount = c.enrichedWarranties.length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
                      'Warranty Vault',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      'Showing ${items.length} of $totalCount • Swipe card for quick actions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => c.dispatch(const OpenAddFormEvent()),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 42),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppIcon(AppIconName.plus, size: 14, color: t.onAccent),
                      const SizedBox(width: 4),
                      Text(
                        'Add New',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchCtrl,
            onChanged: (String val) => c.dispatch(SetSearchEvent(val)),
            style: TextStyle(fontSize: 12, color: t.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search item, brand, serial, model...',
              hintStyle: TextStyle(fontSize: 12, color: t.textMuted),
              filled: true,
              fillColor: t.surfaceInput,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 12, right: 8),
                child: AppIcon(
                  AppIconName.search,
                  size: 16,
                  color: t.textMuted,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 36),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        c.dispatch(const SetSearchEvent(''));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: AppIcon(
                          AppIconName.x,
                          size: 14,
                          color: t.textMuted,
                        ),
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: t.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: t.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: t.accent, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: kCategories.map((String cat) {
                final bool active = c.selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => c.dispatch(SetCategoryEvent(cat)),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active ? t.accent : t.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active ? t.accent : t.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: kStatusFilters.map((String st) {
                final bool active = c.selectedStatus == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => c.dispatch(SetStatusEvent(st)),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: active ? t.accentDark : t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        st,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? t.onAccent : t.textSecondary,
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
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: t.border),
              ),
              child: Column(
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
                      AppIconName.shieldCheck,
                      size: 24,
                      color: t.accentSoftText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No matching warranties',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalCount == 0
                        ? 'Your vault is empty. Add a warranty or load sample items.'
                        : 'Try clearing your search or switching category/status filters.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: t.textMuted),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      if (totalCount > 0)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            c.dispatch(const ResetFiltersEvent());
                          },
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentSoftBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Reset Filters',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.accentSoftText,
                              ),
                            ),
                          ),
                        ),
                      if (totalCount == 0)
                        GestureDetector(
                          onTap: () => c.dispatch(const ResetDemoDataEvent()),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AppIcon(
                                  AppIconName.rotateCcw,
                                  size: 14,
                                  color: t.onAccent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Load Sample Items',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: t.onAccent,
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
            )
          else
            for (final EnrichedWarrantyItem ew in items) ...<Widget>[
              SwipeableWarrantyCard(
                enriched: ew,
                tokens: t,
                onEvent: c.dispatch,
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
