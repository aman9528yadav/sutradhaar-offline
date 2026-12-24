import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import 'dashboard_header.dart';

void showMagicSearchSheet(
  BuildContext context,
  SutradhaarController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        top: 14,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
      ),
      child: _FloatingMagicSearchPanel(controller: controller),
    ),
  );
}

class _FloatingMagicSearchPanel extends StatefulWidget {
  final SutradhaarController controller;
  const _FloatingMagicSearchPanel({required this.controller});

  @override
  State<_FloatingMagicSearchPanel> createState() =>
      _FloatingMagicSearchPanelState();
}

class _FloatingMagicSearchPanelState
    extends State<_FloatingMagicSearchPanel> {
  late final TextEditingController _inputCtrl;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _inputCtrl = TextEditingController(text: widget.controller.commandInput);
    _focusNode = FocusNode();
    widget.controller.addListener(_syncFromController);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _syncFromController() {
    if (_inputCtrl.text != widget.controller.commandInput) {
      _inputCtrl.text = widget.controller.commandInput;
      _inputCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _inputCtrl.text.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromController);
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final smartAction = c.parseSmartCommand();
        final matches = c.commandMatches;
        final contentMatches = c.savedContentMatches;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.sheetBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: t.cardBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: t.isDark ? 0.6 : 0.15),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SutradhaarGlyph(
                    lucideIcon: LucideIcons.sparkles,
                    fallbackIcon: Icons.auto_awesome_rounded,
                    size: 16,
                    color: t.accentLime,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Magic Search & Command',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: SutradhaarGlyph(
                        lucideIcon: LucideIcons.x,
                        fallbackIcon: Icons.close_rounded,
                        size: 16,
                        color: t.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (smartAction != null) ...[
                InkWell(
                  onTap: () {
                    smartAction.onExecute();
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: smartAction.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: smartAction.accentColor.withValues(alpha: 0.4),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: smartAction.accentColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: SutradhaarGlyph(
                            lucideIcon: smartAction.lucideIcon,
                            fallbackIcon: Icons.auto_awesome_rounded,
                            size: 15,
                            color: smartAction.accentColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                smartAction.title,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                smartAction.subtitle,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: smartAction.accentColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 5, 5),
                decoration: BoxDecoration(
                  color: t.surfaceInput,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.cardBorder),
                ),
                child: Row(
                  children: [
                    SutradhaarGlyph(
                      lucideIcon: LucideIcons.search,
                      fallbackIcon: Icons.search_rounded,
                      size: 15,
                      color: t.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        focusNode: _focusNode,
                        onChanged: c.setCommandInput,
                        onSubmitted: (_) {
                          c.handleCommandRun();
                          Navigator.of(context).pop();
                        },
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: t.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Type: "Spent ₹450", "Meeting Rohan", "Buy milk"...',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: t.textMuted,
                          ),
                        ),
                      ),
                    ),
                    if (c.commandInput.isNotEmpty)
                      IconButton(
                        onPressed: c.clearCommandInput,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        icon: SutradhaarGlyph(
                          lucideIcon: LucideIcons.x,
                          fallbackIcon: Icons.close_rounded,
                          size: 14,
                          color: t.textSecondary,
                        ),
                      ),
                    KineticLimeButton(
                      onTap: () {
                        c.handleCommandRun();
                        Navigator.of(context).pop();
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      child: c.commandInput.trim().isNotEmpty
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.keyboard_return_rounded,
                                  size: 12,
                                  color: Color(0xFF090B10),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  smartAction != null
                                      ? 'Add'
                                      : (matches.isNotEmpty
                                          ? 'Launch'
                                          : 'Send'),
                                  style: const TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF090B10),
                                  ),
                                ),
                              ],
                            )
                          : const Icon(
                              Icons.arrow_outward_rounded,
                              size: 16,
                              color: Color(0xFF090B10),
                            ),
                    ),
                  ],
                ),
              ),

              if (matches.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (int i = 0; i < matches.length; i++)
                      i == 0
                          ? KineticLimeButton(
                              onTap: () {
                                final toolId = matches[i].id;
                                c.clearCommandInput();
                                Navigator.of(context).pop();
                                c.launchToolById(toolId);
                              },
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SutradhaarGlyph(
                                    lucideIcon: matches[i].lucideIcon,
                                    fallbackIcon: matches[i].fallbackIcon,
                                    size: 12,
                                    color: const Color(0xFF090B10),
                                    glyphKey: matches[i].glyphKey,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${matches[i].name} ↵',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF090B10),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : InkWell(
                              onTap: () {
                                final toolId = matches[i].id;
                                c.clearCommandInput();
                                Navigator.of(context).pop();
                                c.launchToolById(toolId);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: t.accentLime.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: t.accentLime.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SutradhaarGlyph(
                                      lucideIcon: matches[i].lucideIcon,
                                      fallbackIcon: matches[i].fallbackIcon,
                                      size: 12,
                                      color: t.accentLime,
                                      glyphKey: matches[i].glyphKey,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      matches[i].name,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: t.accentLime,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                  ],
                ),
              ],

              if (contentMatches.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'SAVED NOTES & EVENTS',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: t.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                for (final item in contentMatches)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      onTap: () {
                        item.onTap();
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: t.surfaceInput,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.cardBorder),
                        ),
                        child: Row(
                          children: [
                            SutradhaarGlyph(
                              lucideIcon: item.lucideIcon,
                              fallbackIcon: Icons.description_rounded,
                              size: 14,
                              color: item.accentColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                size: 16, color: t.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

void showComingSoonSheet(
  BuildContext context,
  dynamic t, {
  required String title,
  required String subtitle,
  required IconData icon,
  required IconData fallbackIcon,
  required Color accent,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: ComingSoonBanner(
        tokens: t,
        title: title,
        subtitle: subtitle,
        icon: icon,
        fallbackIcon: fallbackIcon,
        accent: accent,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class ComingSoonBanner extends StatelessWidget {
  final dynamic tokens;
  final String title;
  final String subtitle;
  final IconData icon;
  final IconData fallbackIcon;
  final Color accent;
  final VoidCallback? onClose;

  const ComingSoonBanner({
    super.key,
    required this.tokens,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.fallbackIcon,
    required this.accent,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: t.isDark ? 0.16 : 0.12),
            t.isDark ? const Color(0xFF121620) : Colors.white,
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: SutradhaarGlyph(
                  lucideIcon: icon,
                  fallbackIcon: fallbackIcon,
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'COMING SOON',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  icon: Icon(Icons.close_rounded, size: 18, color: t.textSecondary),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
