import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/note_models.dart';
import '../services/feedback_service.dart';
import '../state/notes_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/tactile_motion.dart';
import '../widgets/vault_modals.dart';

class AllNotesScreen extends StatefulWidget {
  final NotesController controller;
  final void Function(NoteItem note) onTapCard;

  const AllNotesScreen({
    super.key,
    required this.controller,
    required this.onTapCard,
  });

  @override
  State<AllNotesScreen> createState() => _AllNotesScreenState();
}

class _AllNotesScreenState extends State<AllNotesScreen> {
  bool _paletteMenuOpen = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final notes = c.visibleNotes;

    return Stack(
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: t.headerBg,
                border: Border(bottom: BorderSide(color: t.borderSubtle)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      HeaderIconButton(
                        tooltip: 'Back',
                        onTap: () {
                          setState(() => _paletteMenuOpen = false);
                          c.handleListHeaderBack();
                        },
                        icon: AppIcon(
                          AppGlyph.arrowLeft,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: t.accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: AppIcon(
                          AppGlyph.fileText,
                          size: 16,
                          color: t.accentText,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      HeaderIconButton(
                        tooltip: 'Color Palette (${c.palette.label})',
                        onTap: () {
                          FeedbackService.selection();
                          setState(() => _paletteMenuOpen = !_paletteMenuOpen);
                        },
                        icon: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: t.swatchDot,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: t.textPrimary.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      HeaderIconButton(
                        tooltip: c.isGridLayout ? 'List View' : '2-Column Grid',
                        onTap: c.toggleLayoutMode,
                        icon: AppIcon(
                          c.isGridLayout ? AppGlyph.list : AppGlyph.layoutGrid,
                          size: 16,
                          color: t.textSecondary,
                        ),
                      ),
                      HeaderIconButton(
                        tooltip: 'Vault PIN Settings',
                        onTap: () {
                          FeedbackService.selection();
                          VaultModals.showPinSettingsModal(
                            context: context,
                            tokens: t,
                            currentPin: c.vaultPin,
                            onSavePin: c.updateVaultPin,
                          );
                        },
                        icon: AppIcon(
                          AppGlyph.keyRound,
                          size: 16,
                          color: t.amberText,
                        ),
                      ),
                      HeaderIconButton(
                        tooltip: c.darkMode ? 'Light Mode' : 'Dark Mode',
                        onTap: c.toggleDarkMode,
                        icon: AppIcon(
                          c.darkMode ? AppGlyph.sun : AppGlyph.moon,
                          size: 16,
                          color: c.darkMode ? t.accentText : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.activeFilter == 'All'
                                ? 'All notes'
                                : c.activeFilter,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: t.accentSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${notes.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.accentText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          TactileScaleButton(
                            onTap: () {
                              VaultModals.showQuickTemplatesSheet(
                                context: context,
                                tokens: t,
                                onSelectTemplate: (tpl) {
                                  c.createNote(template: tpl);
                                },
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 32,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: t.surfaceElevated,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: t.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppIcon(
                                    AppGlyph.sparkles,
                                    size: 14,
                                    color: t.accentText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Templates',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.accentText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          HeaderIconButton(
                            tooltip: 'Search notes',
                            backgroundColor:
                                c.searchOpen ? t.accent : Colors.transparent,
                            onTap: () {
                              final next = !c.searchOpen;
                              if (!next) _searchController.clear();
                              c.setSearchOpen(next);
                            },
                            icon: AppIcon(
                              c.searchOpen ? AppGlyph.x : AppGlyph.search,
                              size: 16,
                              color: c.searchOpen ? t.onAccent : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: c.searchOpen
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: c.setSearchQuery,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textPrimary,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 12,
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    right: 6,
                                  ),
                                  child: AppIcon(
                                    AppGlyph.search,
                                    size: 15,
                                    color: t.textMuted,
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                suffixIcon: c.searchQuery.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          _searchController.clear();
                                          c.setSearchQuery('');
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: AppIcon(
                                            AppGlyph.x,
                                            size: 14,
                                            color: t.textMuted,
                                          ),
                                        ),
                                      )
                                    : null,
                                hintText:
                                    'Search titles, tags, or unlocked notes...',
                                hintStyle: TextStyle(
                                  fontSize: 12,
                                  color: t.textMuted.withValues(alpha: 0.7),
                                ),
                                filled: true,
                                fillColor: t.surfaceElevated,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: t.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.accent,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: SeedNotesData.filterChips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, index) {
                  final chip = SeedNotesData.filterChips[index];
                  final active = c.activeFilter == chip;
                  return TactileScaleButton(
                    pressedScale: 0.95,
                    onTap: () => c.setActiveFilter(chip),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? t.accent : t.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active ? t.accent : t.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (chip == 'Locked') ...[
                            AppIcon(
                              AppGlyph.lock,
                              size: 12,
                              color: active ? t.onAccent : t.textSecondary,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            chip,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: active ? t.onAccent : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 6),

            Expanded(
              child: notes.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: t.surfaceSubtle,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: AppIcon(
                                AppGlyph.fileText,
                                size: 24,
                                color: t.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No notes in ${c.activeFilter}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: t.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap the + button below to create a new note.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : c.isGridLayout
                      ? GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: notes.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (_, idx) {
                            return _NoteCardTile(
                              note: notes[idx],
                              tokens: t,
                              onTap: () => widget.onTapCard(notes[idx]),
                              onTogglePin: () => c.togglePin(notes[idx].id),
                              onToggleArchive: () =>
                                  c.toggleArchive(notes[idx].id),
                              onMoveToTrash: () =>
                                  c.moveToTrash(notes[idx].id),
                              onRestoreFromTrash: () =>
                                  c.restoreFromTrash(notes[idx].id),
                              onDeleteForever: () =>
                                  c.deleteForever(notes[idx].id),
                            );
                          },
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: notes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            return _NoteCardTile(
                              note: notes[idx],
                              tokens: t,
                              onTap: () => widget.onTapCard(notes[idx]),
                              onTogglePin: () => c.togglePin(notes[idx].id),
                              onToggleArchive: () =>
                                  c.toggleArchive(notes[idx].id),
                              onMoveToTrash: () =>
                                  c.moveToTrash(notes[idx].id),
                              onRestoreFromTrash: () =>
                                  c.restoreFromTrash(notes[idx].id),
                              onDeleteForever: () =>
                                  c.deleteForever(notes[idx].id),
                            );
                          },
                        ),
            ),
          ],
        ),

        Positioned(
          right: 20,
          bottom: 20,
          child: TactileScaleButton(
            pressedScale: 0.94,
            onTap: () => c.createNote(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: t.accent,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: t.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AppIcon(
                AppGlyph.plus,
                size: 24,
                color: t.onAccent,
              ),
            ),
          ),
        ),

        if (_paletteMenuOpen) ...[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => setState(() => _paletteMenuOpen = false),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            right: 12,
            top: 58,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 210,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: t.headerBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                      child: Text(
                        'COLOR PALETTE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: t.textMuted,
                        ),
                      ),
                    ),
                    ...AppPalette.values.map((pal) {
                      final palTokens = AppThemeTokens.resolve(pal, c.darkMode);
                      final selected = c.palette == pal;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: TactileScaleButton(
                          pressedScale: 0.98,
                          onTap: () {
                            setState(() => _paletteMenuOpen = false);
                            c.setPalette(pal);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? t.accentSoft : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: palTokens.swatchDot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    pal.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color:
                                          selected ? t.accentText : t.textPrimary,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  AppIcon(
                                    AppGlyph.check,
                                    size: 14,
                                    color: t.accentText,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NoteCardTile extends StatelessWidget {
  final NoteItem note;
  final AppThemeTokens tokens;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleArchive;
  final VoidCallback onMoveToTrash;
  final VoidCallback onRestoreFromTrash;
  final VoidCallback onDeleteForever;

  const _NoteCardTile({
    required this.note,
    required this.tokens,
    required this.onTap,
    required this.onTogglePin,
    required this.onToggleArchive,
    required this.onMoveToTrash,
    required this.onRestoreFromTrash,
    required this.onDeleteForever,
  });

  @override
  Widget build(BuildContext context) {
    final tintStyle = tokens.cardTint(note.tint);
    final doneCount = note.checklist.where((c) => c.done).length;
    final totalCount = note.checklist.length;
    final ratio = totalCount == 0 ? 0.0 : doneCount / totalCount;

    return TactileScaleButton(
      pressedScale: 0.985,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tintStyle.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: tintStyle.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          if (note.pinned) ...[
                            AppIcon(
                              AppGlyph.pin,
                              size: 13,
                              color: tokens.accentText,
                            ),
                            const SizedBox(width: 5),
                          ],
                          if (note.locked) ...[
                            AppIcon(
                              AppGlyph.lock,
                              size: 13,
                              color: tokens.amberText,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Expanded(
                            child: Text(
                              note.title.isEmpty
                                  ? 'Untitled Note'
                                  : note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.accentSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        note.tag.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: tokens.accentText,
                        ),
                      ),
                    ),
                  ],
                ),

                if (note.locked) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.scaffoldBg.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.amberBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: 3.5,
                              sigmaY: 3.5,
                            ),
                            child: Text(
                              'HDFC0001482 • 4920 • Vault Key',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.amberSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'PIN Locked — Tap to unlock',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: tokens.amberText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  if (note.body.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      note.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                  if (note.dueLabel.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.skySoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            AppGlyph.calendar,
                            size: 11,
                            color: tokens.skyText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            note.dueLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: tokens.skyText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (totalCount > 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            AppIcon(
                              AppGlyph.checkSquare,
                              size: 11,
                              color: tokens.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$doneCount/$totalCount tasks',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${(ratio * 100).round()}%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: ratio),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      builder: (_, value, __) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 6,
                            color: tokens.surfaceSubtle,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: value.clamp(0.0, 1.0),
                              child: Container(color: tokens.accent),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),

            Column(
              children: [
                const SizedBox(height: 10),
                Divider(height: 1, color: tokens.borderSubtle),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      note.updatedAt,
                      style: TextStyle(
                        fontSize: 11,
                        color: tokens.textMuted,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: !note.trashed
                          ? [
                              _CardActionBtn(
                                tooltip: note.pinned ? 'Unpin' : 'Pin',
                                onTap: onTogglePin,
                                child: AppIcon(
                                  AppGlyph.pin,
                                  size: 18,
                                  color: note.pinned
                                      ? tokens.accentText
                                      : tokens.textMuted,
                                ),
                              ),
                              _CardActionBtn(
                                tooltip:
                                    note.archived ? 'Unarchive' : 'Archive',
                                onTap: onToggleArchive,
                                child: AppIcon(
                                  AppGlyph.archive,
                                  size: 18,
                                  color: tokens.textMuted,
                                ),
                              ),
                              _CardActionBtn(
                                tooltip: 'Move to Trash',
                                onTap: onMoveToTrash,
                                child: AppIcon(
                                  AppGlyph.trash2,
                                  size: 18,
                                  color: tokens.textMuted,
                                ),
                              ),
                            ]
                          : [
                              TactileScaleButton(
                                pressedScale: 0.94,
                                onTap: onRestoreFromTrash,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.accentSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIcon(
                                        AppGlyph.rotateCcw,
                                        size: 12,
                                        color: tokens.accentText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Restore',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: tokens.accentText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              _CardActionBtn(
                                tooltip: 'Delete Forever',
                                onTap: onDeleteForever,
                                child: AppIcon(
                                  AppGlyph.trash2,
                                  size: 13,
                                  color: tokens.danger,
                                ),
                              ),
                            ],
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

class _CardActionBtn extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  const _CardActionBtn({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: TactileScaleButton(
        pressedScale: 0.88,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: child,
        ),
      ),
    );
  }
}
