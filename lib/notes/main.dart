import 'package:flutter/material.dart';
import 'models/note_models.dart';
import 'screens/all_notes_screen.dart';
import 'screens/note_editor_screen.dart';
import 'state/notes_controller.dart';
import 'widgets/app_icon.dart';
import 'widgets/vault_modals.dart';

class NotesScreen extends StatefulWidget {
  final bool darkMode;
  const NotesScreen({super.key, this.darkMode = false});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final NotesController _controller = NotesController();

  @override
  void initState() {
    super.initState();
    _controller.init().then((_) {
      if (mounted && _controller.darkMode != widget.darkMode) {
        _controller.toggleDarkMode();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.tokens;
        final colorScheme = t.isDark
            ? ColorScheme.dark(
                primary: t.accent,
                onPrimary: t.onAccent,
                secondary: t.accentHover,
                surface: t.scaffoldBg,
                onSurface: t.textPrimary,
                error: t.danger,
              )
            : ColorScheme.light(
                primary: t.accent,
                onPrimary: t.onAccent,
                secondary: t.accentHover,
                surface: t.scaffoldBg,
                onSurface: t.textPrimary,
                error: t.danger,
              );

        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: t.isDark ? Brightness.dark : Brightness.light,
            colorScheme: colorScheme,
            scaffoldBackgroundColor: t.outerBackdrop,
          ),
          child: _MobileViewportShell(controller: _controller),
        );
      },
    );
  }
}

class _MobileViewportShell extends StatelessWidget {
  final NotesController controller;

  const _MobileViewportShell({required this.controller});

  void _handleCardTap(BuildContext context, NoteItem note) {
    if (note.locked) {
      if (!controller.hasVaultPin) {
        VaultModals.showPinSettingsModal(
          context: context,
          tokens: controller.tokens,
          currentPin: controller.vaultPin,
          onSavePin: controller.updateVaultPin,
        );
        return;
      }
      VaultModals.showPinUnlockModal(
        context: context,
        tokens: controller.tokens,
        note: note,
        expectedPin: controller.vaultPin,
        onVerify: controller.verifyAndUnlockNote,
      );
      return;
    }
    controller.openUnlockedNote(note.id);
  }

  void _handleOpenLinkedNote(BuildContext context, String title) {
    final target = controller.allNotes.cast<NoteItem?>().firstWhere(
          (n) =>
              n != null &&
              n.title.toLowerCase() == title.toLowerCase() &&
              !n.trashed,
          orElse: () => null,
        );
    if (target != null) {
      if (target.locked) {
        controller.closeEditor();
        if (!controller.hasVaultPin) {
          VaultModals.showPinSettingsModal(
            context: context,
            tokens: controller.tokens,
            currentPin: controller.vaultPin,
            onSavePin: controller.updateVaultPin,
          );
          return;
        }
        VaultModals.showPinUnlockModal(
          context: context,
          tokens: controller.tokens,
          note: target,
          expectedPin: controller.vaultPin,
          onVerify: controller.verifyAndUnlockNote,
        );
      } else {
        controller.openUnlockedNote(target.id);
      }
    } else {
      final parentTitle = controller.activeNote?.title.isNotEmpty == true
          ? controller.activeNote!.title
          : 'Previous Note';
      controller.createNote(
        template: QuickTemplate(
          id: 'tpl-link',
          name: title,
          desc: '',
          tag: controller.activeNote?.tag ?? 'Study',
          tint: NoteTint.defaultTint,
          title: title,
          body: 'Linked from [[$parentTitle]]\n',
          checklist: const [],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final activeNote = c.activeNote;

    return Scaffold(
      backgroundColor: t.outerBackdrop,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          final frameWidth = isWide ? 395.0 : constraints.maxWidth;
          final frameHeight = isWide
              ? (constraints.maxHeight - 48).clamp(620.0, 820.0)
              : constraints.maxHeight;

          return Center(
            child: SafeArea(
              top: !isWide,
              bottom: !isWide,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: frameWidth,
                height: frameHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: t.scaffoldBg,
                  borderRadius:
                      isWide ? BorderRadius.circular(36) : BorderRadius.zero,
                  border: Border.all(color: t.border),
                  boxShadow: isWide
                      ? const [
                          BoxShadow(
                            color: Color(0x38000000),
                            blurRadius: 36,
                            offset: Offset(0, 18),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0.06, 0.0),
                          end: Offset.zero,
                        ).animate(anim);
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: slide,
                            child: child,
                          ),
                        );
                      },
                      child: activeNote == null
                          ? KeyedSubtree(
                              key: const ValueKey('all_notes_screen'),
                              child: AllNotesScreen(
                                controller: c,
                                onTapCard: (note) =>
                                    _handleCardTap(context, note),
                              ),
                            )
                          : KeyedSubtree(
                              key: ValueKey('editor_${activeNote.id}'),
                              child: NoteEditorScreen(
                                controller: c,
                                note: activeNote,
                                onOpenLinkedNote: (linkedTitle) =>
                                    _handleOpenLinkedNote(context, linkedTitle),
                              ),
                            ),
                    ),

                    Positioned(
                      bottom: 76,
                      left: 16,
                      right: 16,
                      child: IgnorePointer(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: c.toastMessage.isNotEmpty
                              ? Center(
                                  key: ValueKey(c.toastMessage),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.headerBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: t.border),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 14,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppIcon(
                                          AppGlyph.check,
                                          size: 14,
                                          color: t.accentText,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          c.toastMessage,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: t.textPrimary,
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
            ),
          );
        },
      ),
    );
  }
}
