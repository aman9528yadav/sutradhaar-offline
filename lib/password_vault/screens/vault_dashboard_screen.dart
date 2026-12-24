import 'package:flutter/material.dart';
import '../models/credential.dart';
import '../services/security_engine.dart';
import '../state/vault_controller.dart';
import '../theme/vault_tokens.dart';
import '../widgets/credential_card.dart';
import '../widgets/credential_form_sheet.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/vault_icon.dart';

class VaultDashboardScreen extends StatefulWidget {
  final VaultController controller;

  const VaultDashboardScreen({super.key, required this.controller});

  @override
  State<VaultDashboardScreen> createState() => _VaultDashboardScreenState();
}

class _VaultDashboardScreenState extends State<VaultDashboardScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.searchQuery);
    widget.controller.addListener(_syncSearchText);
  }

  void _syncSearchText() {
    if (!mounted) return;
    final String ctrlQuery = widget.controller.searchQuery;
    if (_searchController.text != ctrlQuery) {
      _searchController.value = TextEditingValue(
        text: ctrlQuery,
        selection: TextSelection.collapsed(offset: ctrlQuery.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchText);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final ctrl = widget.controller;
    final health = ctrl.vaultHealth;
    final items = ctrl.filteredCredentials;
    final AuditFilterType? auditFilter = ctrl.auditFilter;

    String auditBannerLabel = '';
    if (auditFilter == AuditFilterType.weak) {
      auditBannerLabel = 'Weak Passwords';
    } else if (auditFilter == AuditFilterType.shortOrPin) {
      auditBannerLabel = 'Short / PIN Items';
    } else if (auditFilter == AuditFilterType.reused) {
      auditBannerLabel = 'Reused Passwords';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: tokens.textPrimary.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VAULT ITEMS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: tokens.accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${ctrl.credentials.length}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressableScale(
                        onTap: () => ctrl.setActiveTab(1),
                        pressedScale: 0.95,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tokens.successBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: tokens.successBorder, width: 1),
                          ),
                          child: Text(
                            'Health ${health.healthScore}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tokens.successText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              PressableScale(
                onTap: () => CredentialFormSheet.show(context, controller: ctrl),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: tokens.accent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.accent.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VaultIcon(name: 'plus', size: 15, color: tokens.onAccent),
                      const SizedBox(width: 6),
                      Text(
                        'Add Login',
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
            ],
          ),
        ),

        if (auditFilter != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: tokens.warningBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.warningBorder, width: 1),
            ),
            child: Row(
              children: [
                VaultIcon(name: 'alertTriangle', size: 15, color: tokens.warningText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Audit Filter: $auditBannerLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PressableScale(
                  onTap: ctrl.clearAuditFilter,
                  pressedScale: 0.94,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tokens.warningBorder, width: 1),
                    ),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tokens.warningText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),

        TextField(
          controller: _searchController,
          onChanged: ctrl.setSearchQuery,
          style: TextStyle(fontSize: 12, color: tokens.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Search service, email, or domain...',
            hintStyle: TextStyle(fontSize: 12, color: tokens.textMuted),
            filled: true,
            fillColor: tokens.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: VaultIcon(name: 'search', size: 15, color: tokens.textMuted),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () => ctrl.setSearchQuery(''),
                    icon: VaultIcon(name: 'x', size: 14, color: tokens.textMuted),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: tokens.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: tokens.accent, width: 1.5),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: kVaultCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final String cat = kVaultCategories[index];
              final bool isActive = auditFilter == null && ctrl.selectedCategory == cat;
              final bool isFav = cat == 'Favorites';

              return PressableScale(
                onTap: () => ctrl.selectCategory(cat),
                pressedScale: 0.95,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? tokens.accent : tokens.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isActive ? tokens.accent : tokens.border,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isFav) ...[
                        VaultIcon(
                          name: 'star',
                          size: 12,
                          color: isActive ? tokens.onAccent : tokens.starFill,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isActive ? tokens.onAccent : tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.border, width: 1),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tokens.surfaceHover,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: VaultIcon(name: 'keyRound', size: 20, color: tokens.textMuted),
                ),
                const SizedBox(height: 12),
                Text(
                  'No matching logins',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Try clearing your search or switching category filters.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: tokens.textMuted),
                ),
                const SizedBox(height: 14),
                PressableScale(
                  onTap: ctrl.resetAllFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: tokens.surfaceHover,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Reset Filters',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.accentDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final String? totpCode = SecurityEngine.computeTotpCode(
                item.totpSecret,
                ctrl.totpTimeStep,
              );

              return CredentialCard(
                key: ValueKey(item.id),
                credential: item,
                isRevealed: ctrl.isRevealed(item.id),
                isReused: ctrl.isPasswordReused(item.password),
                showFixNow: auditFilter != null,
                totpCode: totpCode,
                totpRemaining: ctrl.totpRemaining,
                onToggleFavorite: () => ctrl.toggleFavorite(item.id),
                onEdit: () => CredentialFormSheet.show(
                  context,
                  controller: ctrl,
                  editingEntry: item,
                ),
                onCopyUser: () => ctrl.copyToClipboard(
                  item.username,
                  '${item.title} username',
                ),
                onCopyPassword: () => ctrl.copyToClipboard(
                  item.password,
                  '${item.title} password',
                ),
                onToggleReveal: () => ctrl.toggleRevealPassword(item.id),
                onCopyTotp: totpCode == null
                    ? null
                    : () => ctrl.copyToClipboard(
                          totpCode,
                          '${item.title} 2FA code',
                        ),
              );
            },
          ),
      ],
    );
  }
}
