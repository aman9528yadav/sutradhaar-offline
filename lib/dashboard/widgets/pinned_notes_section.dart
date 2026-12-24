import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/dashboard_models.dart';
import '../state/sutradhaar_controller.dart';
import 'dashboard_header.dart';
import 'tool_grid_section.dart';

class PinnedNotesSection extends StatelessWidget {
  final SutradhaarController controller;

  const PinnedNotesSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = c.tokens;
    final compact = c.isCompactDensity;
    final notes = c.quickNotes;
    final bool hasPinned = notes.any((n) => n.pinned);

    return BentoCard(
      tokens: t,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SutradhaarGlyph(
                lucideIcon: hasPinned ? LucideIcons.pin : LucideIcons.fileText,
                fallbackIcon: hasPinned ? Icons.push_pin_rounded : Icons.description_rounded,
                size: 15,
                color: t.accentAmber,
              ),
              const SizedBox(width: 6),
              Text(
                hasPinned ? 'Pinned Notes' : 'Quick Notes',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: t.accentAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${notes.length}',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: t.accentAmber,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => c.launchToolById(
                  'notes',
                  customActionLabel: 'Opened Notes Editor',
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+ New Note',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.accentAmber,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                      color: t.accentAmber,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (notes.isEmpty)
            InkWell(
              onTap: () => c.launchToolById(
                'notes',
                customActionLabel: 'Created new note from Dashboard',
              ),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: t.surfaceSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: t.accentAmber.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: SutradhaarGlyph(
                        lucideIcon: LucideIcons.plus,
                        fallbackIcon: Icons.add_rounded,
                        size: 16,
                        color: t.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No notes yet',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: t.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to create your first note',
                            style: TextStyle(
                              fontSize: 10,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: t.textMuted,
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              children: [
                for (int i = 0; i < notes.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () => c.launchToolById(
                        'notes',
                        customActionLabel: 'Opened note "${notes[i].title}"',
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: t.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.accentCyan.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    notes[i].tag,
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: t.accentCyan,
                                    ),
                                  ),
                                ),
                                SutradhaarGlyph(
                                  lucideIcon: notes[i].locked
                                      ? LucideIcons.lock
                                      : (notes[i].pinned
                                          ? LucideIcons.pin
                                          : LucideIcons.fileText),
                                  fallbackIcon: notes[i].locked
                                      ? Icons.lock_rounded
                                      : (notes[i].pinned
                                          ? Icons.push_pin_rounded
                                          : Icons.description_rounded),
                                  size: 12,
                                  color: notes[i].locked
                                      ? t.accentAmber
                                      : (notes[i].pinned
                                          ? t.accentRose
                                          : t.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notes[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: t.textPrimary,
                              ),
                            ),
                            if (!compact) ...[
                              const SizedBox(height: 3),
                              Text(
                                notes[i].snippet,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Divider(height: 1, color: t.cardBorder),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${notes[i].words}w',
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 8.5,
                                    color: t.textSecondary,
                                  ),
                                ),
                                Text(
                                  notes[i].updated,
                                  style: TextStyle(
                                    fontFamily: 'JetBrainsMono',
                                    fontSize: 8.5,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
