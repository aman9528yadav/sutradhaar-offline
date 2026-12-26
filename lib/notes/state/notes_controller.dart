import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_controller.dart';
import '../../notifications/app_notification_hub.dart';
import '../models/note_models.dart';
import '../services/feedback_service.dart';
import '../theme/app_theme.dart';

class NotesController extends ChangeNotifier {
  static const String _storageKeyNotes = 'sutradhaar_notes_v1';
  static const String _storageKeyPin = 'sutradhaar_vault_pin_v1';
  static const String _storageKeyPalette = 'sutradhaar_palette_v1';

  bool get darkMode => ThemeController.instance.darkMode;
  set darkMode(bool value) => ThemeController.instance.setDarkMode(value);
  AppPalette _palette = AppPalette.emerald;
  List<NoteItem> _notes = SeedNotesData.initialNotes();
  String _vaultPin = '';

  String? _activeNoteId;
  bool _isGridLayout = false;
  String _activeFilter = 'All';
  bool _searchOpen = false;
  String _searchQuery = '';

  String _toastMessage = '';
  Timer? _toastTimer;

  AppPalette get palette => _palette;
  AppThemeTokens get tokens =>
      AppThemeTokens.resolve(_palette, ThemeController.instance.darkMode);
  List<NoteItem> get allNotes => List.unmodifiable(_notes);
  String get vaultPin => _vaultPin;
  bool get hasVaultPin => _vaultPin.length == 4;
  String? get activeNoteId => _activeNoteId;
  bool get isGridLayout => _isGridLayout;
  String get activeFilter => _activeFilter;
  bool get searchOpen => _searchOpen;
  String get searchQuery => _searchQuery;
  String get toastMessage => _toastMessage;

  NoteItem? get activeNote {
    if (_activeNoteId == null) return null;
    for (final n in _notes) {
      if (n.id == _activeNoteId) return n;
    }
    return null;
  }

  List<NoteItem> get visibleNotes {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _notes.where((note) {
      if (_activeFilter == 'Trash') return note.trashed;
      if (note.trashed) return false;

      if (_activeFilter == 'Archive') return note.archived;
      if (note.archived) return false;

      if (_activeFilter == 'Pinned') return note.pinned;
      if (_activeFilter == 'Locked') return note.locked;
      if (_activeFilter == 'Checklists') return note.checklist.isNotEmpty;
      if (SeedNotesData.tags.contains(_activeFilter)) {
        return note.tag == _activeFilter;
      }
      return true;
    }).where((note) {
      if (q.isEmpty) return true;
      final inTitle = note.title.toLowerCase().contains(q);
      final inTag = note.tag.toLowerCase().contains(q);
      if (note.locked) return inTitle || inTag;
      final inBody = note.body.toLowerCase().contains(q);
      final inChecklist =
          note.checklist.any((c) => c.text.toLowerCase().contains(q));
      return inTitle || inTag || inBody || inChecklist;
    }).toList();

    filtered.sort((a, b) => (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0));
    return filtered;
  }

  Future<void> init() async {
    try {
      final box = Hive.box('notes_box');
      await ThemeController.instance.load();
      ThemeController.instance.addListener(_onThemeChanged);
      _palette = AppPalette.fromName(box.get(_storageKeyPalette));
      final savedPin = box.get(_storageKeyPin) as String?;
      if (savedPin != null && savedPin.length == 4) {
        _vaultPin = savedPin;
      }
      final rawNotes = box.get(_storageKeyNotes) as String?;
      if (rawNotes != null) {
        final decoded = jsonDecode(rawNotes);
        if (decoded is List) {
          _notes = decoded
              .whereType<Map>()
              .map((m) => NoteItem.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      final box = Hive.box('notes_box');
      await box.put(_storageKeyPalette, _palette.name);
      await box.put(_storageKeyPin, _vaultPin);
      final jsonStr = jsonEncode(_notes.map((n) => n.toJson()).toList());
      await box.put(_storageKeyNotes, jsonStr);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKeyNotes, jsonStr);
      unawaited(_rescheduleNoteReminders());
    } catch (_) {}
  }

  Future<void> _rescheduleNoteReminders() async {
    final enabled = await AppNotificationHub.instance.isToggleEnabled(AppNotificationHub.toggleNotes);
    if (!enabled) return;
    final now = DateTime.now();
    for (final n in _notes) {
      final nid = 300000 + (n.id.hashCode.abs() % 80000);
      final dueStr = n.dueLabel;
      if (n.trashed || n.archived || dueStr.isEmpty) {
        await AppNotificationHub.instance.cancel(nid);
        continue;
      }
      final parts = dueStr.split('-');
      if (parts.length != 3) continue;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y == null || m == null || d == null) continue;
      final trigger = DateTime(y, m, d, 9, 0);
      if (trigger.isAfter(now)) {
        await AppNotificationHub.instance.scheduleExact(
          id: nid,
          title: 'Note Due: ${n.title.isEmpty ? "Untitled" : n.title}',
          body: 'Scheduled reminder for today',
          scheduledTime: trigger,
          channelId: AppNotificationHub.channelNotes,
          channelName: 'Notes Due Reminders',
          payload: 'note:${n.id}',
        );
      }
    }
  }

  void showToast(String message) {
    _toastMessage = message;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      _toastMessage = '';
      notifyListeners();
    });
    notifyListeners();
  }

  void toggleDarkMode() {
    FeedbackService.selection();
    ThemeController.instance.setDarkMode(!ThemeController.instance.darkMode);
    _persist();
    notifyListeners();
  }

  void _onThemeChanged() {
    notifyListeners();
  }

  void setPalette(AppPalette next) {
    FeedbackService.selection();
    _palette = next;
    _persist();
    showToast('${next.label} theme applied');
    notifyListeners();
  }

  void toggleLayoutMode() {
    FeedbackService.selection();
    _isGridLayout = !_isGridLayout;
    notifyListeners();
  }

  void setActiveFilter(String filter) {
    FeedbackService.selection();
    _activeFilter = filter;
    notifyListeners();
  }

  void setSearchOpen(bool open) {
    FeedbackService.selection();
    _searchOpen = open;
    if (!open) {
      _searchQuery = '';
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void handleListHeaderBack() {
    FeedbackService.lightImpact();
    if (_searchOpen || _activeFilter != 'All') {
      _searchQuery = '';
      _searchOpen = false;
      _activeFilter = 'All';
      showToast('Returned to All notes');
      notifyListeners();
    } else {
      showToast('Back to Sutradhaar Home');
    }
  }

  void openUnlockedNote(String noteId) {
    FeedbackService.lightImpact();
    _activeNoteId = noteId;
    notifyListeners();
  }

  bool verifyAndUnlockNote(String noteId, String pinAttempt) {
    if (!hasVaultPin) return false;
    if (pinAttempt.trim() == _vaultPin) {
      FeedbackService.success();
      _activeNoteId = noteId;
      showToast('Vault note unlocked');
      notifyListeners();
      return true;
    } else {
      FeedbackService.error();
      return false;
    }
  }

  void updateVaultPin(String newPin) {
    FeedbackService.success();
    _vaultPin = newPin;
    _persist();
    showToast('Vault PIN updated');
    notifyListeners();
  }

  void closeEditor() {
    FeedbackService.lightImpact();
    final current = activeNote;
    if (current != null) {
      final isEmpty = current.title.trim().isEmpty &&
          current.body.trim().isEmpty &&
          current.checklist.isEmpty;
      if (isEmpty) {
        _notes = _notes.where((n) => n.id != current.id).toList();
        _persist();
      } else if (current.locked) {
        showToast('Note re-locked in Vault');
      }
    }
    _activeNoteId = null;
    notifyListeners();
  }

  void updateNote(String id, NoteItem Function(NoteItem current) transform) {
    _notes = _notes.map((n) => n.id == id ? transform(n) : n).toList();
    _persist();
    notifyListeners();
  }

  void createNote({QuickTemplate? template}) {
    FeedbackService.lightImpact();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final created = NoteItem(
      id: 'note-$nowMs',
      title: template?.title ?? '',
      body: template?.body ?? '',
      tag: template?.tag ?? 'Personal',
      tint: template?.tint ?? NoteTint.defaultTint,
      pinned: false,
      locked: false,
      archived: false,
      trashed: false,
      dueLabel: '',
      updatedAt: 'Just now',
      checklist: template == null
          ? const []
          : template.checklist
              .asMap()
              .entries
              .map(
                (entry) => ChecklistItem(
                  id: 'chk-$nowMs-${entry.key}',
                  text: entry.value.text,
                  done: entry.value.done,
                ),
              )
              .toList(),
    );
    _notes = [created, ..._notes];
    _activeNoteId = created.id;
    _persist();
    notifyListeners();
  }

  void togglePin(String id) {
    FeedbackService.mediumImpact();
    bool nextPinned = false;
    updateNote(id, (n) {
      nextPinned = !n.pinned;
      return n.copyWith(pinned: nextPinned, archived: false);
    });
    showToast(nextPinned ? 'Pinned to top' : 'Unpinned');
  }

  void toggleArchive(String id) {
    FeedbackService.mediumImpact();
    bool nextArchived = false;
    updateNote(id, (n) {
      nextArchived = !n.archived;
      return n.copyWith(archived: nextArchived, pinned: false);
    });
    showToast(nextArchived ? 'Archived note' : 'Unarchived note');
  }

  void moveToTrash(String id) {
    FeedbackService.error();
    updateNote(
      id,
      (n) => n.copyWith(trashed: true, pinned: false, archived: false),
    );
    if (_activeNoteId == id) {
      _activeNoteId = null;
    }
    showToast('Moved to Trash');
  }

  void restoreFromTrash(String id) {
    FeedbackService.mediumImpact();
    updateNote(id, (n) => n.copyWith(trashed: false));
    showToast('Restored note');
  }

  void deleteForever(String id) {
    FeedbackService.error();
    _notes = _notes.where((n) => n.id != id).toList();
    _persist();
    showToast('Deleted permanently');
    notifyListeners();
  }

  @override
  void dispose() {
    ThemeController.instance.removeListener(_onThemeChanged);
    _toastTimer?.cancel();
    super.dispose();
  }
}
