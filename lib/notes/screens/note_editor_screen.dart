import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../notifications/app_notification_hub.dart';
import '../models/note_models.dart';
import '../services/feedback_service.dart';
import '../state/notes_controller.dart';
import '../theme/app_theme.dart';
import '../utils/note_evaluators.dart';
import '../widgets/app_icon.dart';
import '../widgets/due_date_picker.dart';
import '../widgets/tactile_motion.dart';
import '../widgets/vault_modals.dart';

class NoteEditorScreen extends StatefulWidget {
  final NotesController controller;
  final NoteItem note;
  final void Function(String linkedTitle) onOpenLinkedNote;

  const NoteEditorScreen({
    super.key,
    required this.controller,
    required this.note,
    required this.onOpenLinkedNote,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final _MarkdownTextEditingController _bodyController;
  late quill.QuillController _quillController;
  late final FocusNode _bodyFocus;

  final List<NoteHistorySnapshot> _undoStack = [];
  final List<NoteHistorySnapshot> _redoStack = [];

  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;
  bool _isStrike = false;
  double _fontSize = 14;

  bool _menuOpen = false;
  bool _focusMode = false;
  bool _slashBarOpen = false;
  String _pulseAccount = 'Bank';
  List<Map<String, String>> _attachments = [];
  List<List<List<String>>> _tables = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _bodyController = _MarkdownTextEditingController(text: widget.note.body);
    _bodyFocus = FocusNode();
    _quillController = _buildQuillController(widget.note);
    _loadAttachments();
    _loadTables();
  }

  Future<void> _loadTables() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('note_tables_${widget.note.id}');
      if (raw == null || raw.isEmpty || !mounted) return;
      final decoded = jsonDecode(raw) as List;
      final parsed = decoded
          .map((t) => (t as List)
              .map((r) => (r as List).map((c) => c.toString()).toList())
              .toList())
          .toList();
      if (mounted) setState(() => _tables = parsed);
    } catch (_) {}
  }

  Future<void> _saveTables() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('note_tables_${widget.note.id}', jsonEncode(_tables));
    } catch (_) {}
  }

  void _insertTable(int rows, int cols) {
    final table = List.generate(rows, (_) => List.generate(cols, (_) => ''));
    setState(() => _tables = [..._tables, table]);
    _saveTables();
  }

  Future<void> _showTablePickerDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Insert Table'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in const [(2, 2), (3, 2), (3, 3), (4, 3)])
              ActionChip(
                label: Text('${preset.$1} × ${preset.$2}'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _insertTable(preset.$1, preset.$2);
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _showTemplatesSheet() async {
    const templates = <String, String>{
      'Daily To-Do': 'TODAY\'S TASKS\n• Morning priority\n• Follow up\n• Evening review\n',
      'Expense Sheet': 'EXPENSE SHEET\nItem | Qty | Amount\nTotal = \n',
      'Shopping List': 'SHOPPING LIST\n• Milk\n• Vegetables\n• Fruits\n',
      'Meeting Notes': 'MEETING NOTES\nDate: \nAttendees: \nKey Points:\n• \nAction Items:\n• \n',
    };
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in templates.entries)
              ListTile(
                leading: const Icon(Icons.note_add_outlined),
                title: Text(entry.key),
                onTap: () {
                  Navigator.of(ctx).pop();
                  final pos = _quillController.selection.baseOffset
                      .clamp(0, _quillController.document.length - 1);
                  _quillController.document.insert(pos, '\n${entry.value}');
                  _quillController.updateSelection(
                    TextSelection.collapsed(offset: pos + entry.value.length + 1),
                    quill.ChangeSource.local,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFindReplaceDialog() async {
    final findCtrl = TextEditingController();
    final replaceCtrl = TextEditingController();
    int matchCount = 0;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Find & Replace'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: findCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Find',
                  helperText: findCtrl.text.isEmpty ? null : '$matchCount match(es)',
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (q) {
                  final text = _quillController.document.toPlainText();
                  final count = q.isEmpty
                      ? 0
                      : RegExp(RegExp.escape(q), caseSensitive: false)
                          .allMatches(text)
                          .length;
                  setState(() => matchCount = count);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: replaceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Replace with',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                final q = findCtrl.text;
                if (q.isEmpty) return;
                final plain = _quillController.document.toPlainText();
                final updated = plain.replaceAll(q, replaceCtrl.text);
                _quillController.document.replace(0, plain.length - 1, updated.trimRight());
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Replaced $matchCount occurrence(s).')),
                );
              },
              child: const Text('Replace All'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _scheduleNoteReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    final scheduled = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!scheduled.isAfter(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a future date and time.')),
      );
      return;
    }
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Note Reminder';
    await AppNotificationHub.instance.scheduleExact(
      id: widget.note.id.hashCode.abs() % 800000 + 50000,
      title: title,
      body: _quillController.document.toPlainText().trim(),
      scheduledTime: scheduled,
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Sutradhaar Notes',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder scheduled!')),
      );
    }
  }

  void _shareCleanNote() {
    final buf = StringBuffer();
    if (_titleController.text.trim().isNotEmpty) {
      buf.writeln(_titleController.text.trim());
      buf.writeln();
    }
    buf.writeln(_quillController.document.toPlainText().trim());
    for (final tbl in _tables) {
      buf.writeln();
      for (final row in tbl) {
        buf.writeln(row.join(' | '));
      }
    }
    Share.share(buf.toString().trim());
  }

  Future<void> _loadAttachments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('note_attachments_${widget.note.id}');
      if (raw == null || raw.isEmpty || !mounted) return;
      final list = (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((m) => m.map((k, v) => MapEntry(k.toString(), v.toString())))
          .toList();
      if (mounted) setState(() => _attachments = list);
    } catch (_) {}
  }

  Future<void> _saveAttachments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'note_attachments_${widget.note.id}',
        jsonEncode(_attachments),
      );
    } catch (_) {}
  }

  Future<void> _pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final picked = await ImagePicker().pickImage(source: source);
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final ext = picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
      final dest = File('${dir.path}/note_img_${DateTime.now().millisecondsSinceEpoch}.$ext');
      await File(picked.path).copy(dest.path);
      if (!mounted) return;
      setState(() {
        _attachments = [
          ..._attachments,
          {'type': 'image', 'name': picked.name, 'path': dest.path},
        ];
      });
      await _saveAttachments();
    } catch (_) {}
  }

  void _removeAttachmentAt(int index) {
    final path = _attachments[index]['path'] ?? '';
    if (path.isNotEmpty) {
      try {
        final f = File(path);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
    setState(() => _attachments.removeAt(index));
    _saveAttachments();
  }

  String? _checklistProgressLabel() {
    final ops = _quillController.document.toDelta().toJson();
    int total = 0;
    int done = 0;
    for (final op in ops) {
      final attrs = op['attributes'];
      if (attrs is Map && attrs.containsKey('list')) {
        final v = attrs['list'];
        if (v == 'checked') {
          total++;
          done++;
        } else if (v == 'unchecked') {
          total++;
        }
      }
    }
    if (total == 0) return null;
    return '$done/$total done';
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      final file = result?.files.single;
      if (file == null || file.path == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = File('${dir.path}/note_doc_${DateTime.now().millisecondsSinceEpoch}_${file.name}');
      await File(file.path!).copy(dest.path);
      if (!mounted) return;
      setState(() {
        _attachments = [
          ..._attachments,
          {'type': 'doc', 'name': file.name, 'path': dest.path},
        ];
      });
      await _saveAttachments();
    } catch (_) {}
  }

  quill.QuillController _buildQuillController(NoteItem note) {
    quill.Document doc;
    final rawDelta = note.bodyDeltaJson;
    if (rawDelta != null && rawDelta.isNotEmpty) {
      try {
        doc = quill.Document.fromJson(jsonDecode(rawDelta) as List<dynamic>);
      } catch (_) {
        doc = note.body.isEmpty
            ? quill.Document()
            : (quill.Document()..insert(0, note.body));
      }
    } else {
      doc = note.body.isEmpty
          ? quill.Document()
          : (quill.Document()..insert(0, note.body));
    }
    final qc = quill.QuillController(
      document: doc,
      selection: const TextSelection.collapsed(offset: 0),
    );
    qc.addListener(_onQuillChanged);
    return qc;
  }

  void _onQuillChanged() {
    final plain = _quillController.document.toPlainText().trimRight();
    final deltaJson = jsonEncode(_quillController.document.toDelta().toJson());
    if (_bodyController.text != plain) {
      _bodyController.text = plain;
    }
    widget.controller.updateNote(
      widget.note.id,
      (n) => n.copyWith(body: plain, bodyDeltaJson: deltaJson),
    );
  }

  @override
  void didUpdateWidget(covariant NoteEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.note.id != widget.note.id) {
      _titleController.text = widget.note.title;
      _bodyController.text = widget.note.body;
      _focusMode = false;
      _undoStack.clear();
      _redoStack.clear();
    } else {
      if (_titleController.text != widget.note.title &&
          !_titleController.value.composing.isValid) {
        _titleController.text = widget.note.title;
      }
      if (_bodyController.text != widget.note.body &&
          !_bodyController.value.composing.isValid) {
        _bodyController.text = widget.note.body;
      }
    }
  }

  Future<void> _showQuickCalcDialog(BuildContext context) async {
    final exprCtrl = TextEditingController();
    String? resultText;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Quick Note Calc'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: exprCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'e.g. 250 + 180 or 1200 * 18%',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (raw) {
                  final cleaned = raw.trim().replaceAll(',', '');
                  if (cleaned.isEmpty) {
                    setState(() => resultText = null);
                    return;
                  }
                  final out =
                      NoteEvaluators.evaluateLinesWithEquals('$cleaned=');
                  final idx = out.text.lastIndexOf('=');
                  final val = idx >= 0
                      ? out.text.substring(idx + 1).trim()
                      : '';
                  setState(() => resultText = val.isNotEmpty ? val : null);
                },
              ),
              if (resultText != null) ...[
                const SizedBox(height: 12),
                Text(
                  '= $resultText',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: resultText == null
                  ? null
                  : () {
                      final insertText = '${exprCtrl.text.trim()} = $resultText ';
                      final pos = _quillController.selection.baseOffset
                          .clamp(0, _quillController.document.length - 1);
                      _quillController.document.insert(pos, insertText);
                      _quillController.updateSelection(
                        TextSelection.collapsed(offset: pos + insertText.length),
                        quill.ChangeSource.local,
                      );
                      Navigator.of(ctx).pop();
                    },
              child: const Text('Insert'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _quillController.removeListener(_onQuillChanged);
    _quillController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _pushHistory() {
    if (_undoStack.length >= 20) {
      _undoStack.removeAt(0);
    }
    _undoStack.add(
      NoteHistorySnapshot(
        title: _titleController.text,
        body: _bodyController.text,
        checklist: List<ChecklistItem>.from(widget.note.checklist),
      ),
    );
    _redoStack.clear();
  }

  void _handleUndo() {
    if (_undoStack.isEmpty) return;
    FeedbackService.lightImpact();
    final prev = _undoStack.removeLast();
    _redoStack.add(
      NoteHistorySnapshot(
        title: _titleController.text,
        body: _bodyController.text,
        checklist: List<ChecklistItem>.from(widget.note.checklist),
      ),
    );
    _titleController.text = prev.title;
    _bodyController.text = prev.body;
    widget.controller.updateNote(
      widget.note.id,
      (n) => n.copyWith(
        title: prev.title,
        body: prev.body,
        checklist: prev.checklist,
      ),
    );
    setState(() {});
  }

  void _handleRedo() {
    if (_redoStack.isEmpty) return;
    FeedbackService.lightImpact();
    final next = _redoStack.removeLast();
    _undoStack.add(
      NoteHistorySnapshot(
        title: _titleController.text,
        body: _bodyController.text,
        checklist: List<ChecklistItem>.from(widget.note.checklist),
      ),
    );
    _titleController.text = next.title;
    _bodyController.text = next.body;
    widget.controller.updateNote(
      widget.note.id,
      (n) => n.copyWith(
        title: next.title,
        body: next.body,
        checklist: next.checklist,
      ),
    );
    setState(() {});
  }

  void _handleEvaluateEquals() {
    final result =
        NoteEvaluators.evaluateLinesWithEquals(_bodyController.text);
    if (result.evaluatedCount > 0) {
      FeedbackService.mediumImpact();
      _pushHistory();
      _bodyController.text = result.text;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(body: result.text),
      );
      widget.controller.showToast(
        'Evaluated ${result.evaluatedCount} expression${result.evaluatedCount > 1 ? 's' : ''}',
      );
      setState(() {});
    } else {
      FeedbackService.selection();
      widget.controller.showToast(
        'End a line with "=" (e.g. 180 + 260 = or 12 km in miles =)',
      );
    }
  }

  void _insertOrWrapText(
    String prefix, {
    String suffix = '',
    String placeholder = '',
  }) {
    FeedbackService.selection();
    _pushHistory();
    final current = _bodyController.text;
    final sel = _bodyController.selection;
    final start =
        (sel.isValid && sel.start >= 0) ? sel.start : current.length;
    final end = (sel.isValid && sel.end >= start) ? sel.end : start;
    final selected =
        start < end ? current.substring(start, end) : placeholder;
    final updated =
        current.substring(0, start) + prefix + selected + suffix + current.substring(end);
    _bodyController.text = updated;
    final cursor = start + prefix.length + selected.length + suffix.length;
    _bodyController.selection = TextSelection.collapsed(offset: cursor);
    _bodyFocus.requestFocus();
    widget.controller.updateNote(
      widget.note.id,
      (n) => n.copyWith(body: updated),
    );
    setState(() {});
  }

  void _handleSlashAction(String cmd) {
    FeedbackService.lightImpact();
    setState(() => _slashBarOpen = false);
    final raw = _bodyController.text;
    final cleaned = raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;

    if (cmd == '/todo') {
      _pushHistory();
      final nextItem = ChecklistItem(
        id: 'chk-${DateTime.now().millisecondsSinceEpoch}',
        text: 'New task item',
        done: false,
      );
      _bodyController.text = cleaned;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(
          body: cleaned,
          checklist: [...n.checklist, nextItem],
        ),
      );
      widget.controller.showToast('Added checklist item');
    } else if (cmd == '/h1') {
      _pushHistory();
      final nextBody = '$cleaned\n# Section Heading\n';
      _bodyController.text = nextBody;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(body: nextBody),
      );
    } else if (cmd == '/divider') {
      _pushHistory();
      final nextBody = '$cleaned\n────────────────────\n';
      _bodyController.text = nextBody;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(body: nextBody),
      );
    } else if (cmd == '/calc') {
      _pushHistory();
      final nextBody = '$cleaned\n250 * 1.18 =';
      _bodyController.text = nextBody;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(body: nextBody),
      );
    } else if (cmd == '/link') {
      final other = widget.controller.allNotes.firstWhere(
        (n) => n.id != widget.note.id && !n.trashed,
        orElse: () => widget.note,
      );
      final targetName = other.id != widget.note.id && other.title.isNotEmpty
          ? other.title
          : 'JEE Physics Quick Formulas';
      _pushHistory();
      final nextBody = '$cleaned [[$targetName]] ';
      _bodyController.text = nextBody;
      widget.controller.updateNote(
        widget.note.id,
        (n) => n.copyWith(body: nextBody),
      );
    }
    setState(() {});
  }

  Future<void> _copyMarkdown() async {
    FeedbackService.mediumImpact();
    final md = [
      '# ${widget.note.title.isEmpty ? 'Untitled Note' : widget.note.title}',
      'Tag: #${widget.note.tag}${widget.note.dueLabel.isNotEmpty ? ' | ${widget.note.dueLabel}' : ''}',
      '',
      widget.note.body,
      widget.note.checklist.isNotEmpty
          ? '\n## Checklist\n${widget.note.checklist.map((c) => '- [${c.done ? 'x' : ' '}] ${c.text}').join('\n')}'
          : '',
    ].join('\n');
    try {
      await Clipboard.setData(ClipboardData(text: md));
    } catch (_) {}
    setState(() => _menuOpen = false);
    widget.controller.showToast('Copied note as Markdown');
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = c.tokens;
    final note = widget.note;

    final backlinks = NoteEvaluators.extractBacklinks(note.body);
    final currencyInfo =
        NoteEvaluators.extractCurrencyAmounts(note.title, note.body);
    final stats = NoteEvaluators.computeStats(
      title: note.title,
      body: note.body,
      checklistTexts: note.checklist.map((item) => item.text).toList(),
    );

    return Stack(
      children: [
        Column(
          children: [
            // Old duplicate bottom bar replaced by top QuillSimpleToolbar + Quick Insert strip
            if (false)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: t.headerBg,
                  border: Border(bottom: BorderSide(color: t.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        TactileScaleButton(
                          pressedScale: 0.94,
                          onTap: () {
                            setState(() => _menuOpen = false);
                            c.closeEditor();
                          },
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIcon(
                                  AppGlyph.chevronLeft,
                                  size: 16,
                                  color: t.accentText,
                                ),
                                Text(
                                  'Notes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: t.accentText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        HeaderIconButton(
                          tooltip: 'Undo',
                          onTap: _undoStack.isEmpty ? () {} : _handleUndo,
                          icon: Opacity(
                            opacity: _undoStack.isEmpty ? 0.3 : 1.0,
                            child: AppIcon(
                              AppGlyph.undo2,
                              size: 15,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                        HeaderIconButton(
                          tooltip: 'Redo',
                          onTap: _redoStack.isEmpty ? () {} : _handleRedo,
                          icon: Opacity(
                            opacity: _redoStack.isEmpty ? 0.3 : 1.0,
                            child: AppIcon(
                              AppGlyph.redo2,
                              size: 15,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        TactileScaleButton(
                          pressedScale: 0.92,
                          onTap: _handleEvaluateEquals,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: t.accentSoft,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '=',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: t.accentText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TactileScaleButton(
                          pressedScale: 0.95,
                          onTap: () {
                            setState(() => _menuOpen = false);
                            c.closeEditor();
                          },
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Done',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.onAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        HeaderIconButton(
                          tooltip: 'More options',
                          onTap: () {
                            FeedbackService.selection();
                            setState(() => _menuOpen = !_menuOpen);
                          },
                          icon: AppIcon(
                            AppGlyph.moreHorizontal,
                            size: 16,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: t.headerBg,
                  border: Border(bottom: BorderSide(color: t.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Focus Reading Mode',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.accentText,
                      ),
                    ),
                    TactileScaleButton(
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _focusMode = false);
                      },
                      child: Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: t.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              AppGlyph.eyeOff,
                              size: 13,
                              color: t.onAccent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Exit Focus',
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
              ),

            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                color: t.surfaceElevated,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    TextField(
                      controller: _titleController,
                      onChanged: (val) {
                        c.updateNote(note.id, (n) => n.copyWith(title: val));
                      },
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: t.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'Note title',
                        hintStyle: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: t.textMuted.withValues(alpha: 0.45),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: t.borderSubtle),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      note.updatedAt,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: t.textMuted,
                                      ),
                                    ),
                                    if (note.locked)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: t.amberSoft,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AppIcon(
                                              AppGlyph.lock,
                                              size: 10,
                                              color: t.amberText,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              'Vault Locked',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: t.amberText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (note.dueLabel.isNotEmpty)
                                      TactileScaleButton(
                                        onTap: () async {
                                          final picked =
                                              await DueDatePickerSheet
                                                  .pickDueLabel(
                                            context: context,
                                            tokens: t,
                                            currentLabel: note.dueLabel,
                                          );
                                          if (picked != null) {
                                            c.updateNote(
                                              note.id,
                                              (n) =>
                                                  n.copyWith(dueLabel: picked),
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.skySoft,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AppIcon(
                                                AppGlyph.calendar,
                                                size: 10,
                                                color: t.skyText,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                note.dueLabel,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: t.skyText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              TactileScaleButton(
                                onTap: () {
                                  FeedbackService.selection();
                                  final idx =
                                      SeedNotesData.tags.indexOf(note.tag);
                                  final nextTag = SeedNotesData.tags[
                                      (idx + 1) % SeedNotesData.tags.length];
                                  c.updateNote(
                                    note.id,
                                    (n) => n.copyWith(tag: nextTag),
                                  );
                                },
                                child: Container(
                                  height: 24,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: t.accentSoft,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: t.accentBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIcon(
                                        AppGlyph.tag,
                                        size: 11,
                                        color: t.accentText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        note.tag,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: t.accentText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'CARD TINT',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: t.textMuted,
                                ),
                              ),
                              Row(
                                children: NoteTint.values.map((tintVal) {
                                  final style = t.cardTint(tintVal);
                                  final selected = note.tint == tintVal;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: TactileScaleButton(
                                      pressedScale: 0.88,
                                      onTap: () {
                                        FeedbackService.selection();
                                        c.updateNote(
                                          note.id,
                                          (n) => n.copyWith(tint: tintVal),
                                        );
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: style.dot,
                                          shape: BoxShape.circle,
                                          border: selected
                                              ? Border.all(
                                                  color: t.textPrimary,
                                                  width: 2,
                                                )
                                              : null,
                                        ),
                                        alignment: Alignment.center,
                                        child: selected
                                            ? AppIcon(
                                                AppGlyph.check,
                                                size: 11,
                                                color: t.onAccent,
                                              )
                                            : null,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (currencyInfo.total > 0 && !_focusMode) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.accentSoft,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: t.accentBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: t.accent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: AppIcon(
                                      AppGlyph.wallet,
                                      size: 16,
                                      color: t.onAccent,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '₹${NoteEvaluators.formatIndianNumber(currencyInfo.total)} detected (${currencyInfo.count} item${currencyInfo.count > 1 ? 's' : ''})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: t.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: ['Bank', 'Cash'].map((acc) {
                                            final active = _pulseAccount == acc;
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              child: TactileScaleButton(
                                                pressedScale: 0.95,
                                                onTap: () {
                                                  FeedbackService.selection();
                                                  setState(
                                                    () => _pulseAccount = acc,
                                                  );
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: active
                                                        ? t.accent
                                                        : t.surfaceElevated,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    acc,
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                      color: active
                                                          ? t.onAccent
                                                          : t.textSecondary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TactileScaleButton(
                              pressedScale: 0.94,
                              onTap: () {
                                FeedbackService.mediumImpact();
                                c.showToast(
                                  'Logged ₹${NoteEvaluators.formatIndianNumber(currencyInfo.total)} to Spending Pulse ($_pulseAccount)',
                                );
                              },
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Log',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: t.onAccent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    if (!_focusMode) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: t.border),
                        ),
                        child: quill.QuillSimpleToolbar(
                          controller: _quillController,
                          config: const quill.QuillSimpleToolbarConfig(
                            showFontFamily: false,
                            showFontSize: false,
                            showSearchButton: false,
                            showSubscript: false,
                            showSuperscript: false,
                            showInlineCode: true,
                            showCodeBlock: true,
                            showQuote: true,
                            showLink: true,
                            showUndo: true,
                            showRedo: true,
                            showBoldButton: true,
                            showItalicButton: true,
                            showUnderLineButton: true,
                            showStrikeThrough: true,
                            showColorButton: true,
                            showBackgroundColorButton: true,
                            showClearFormat: true,
                            showHeaderStyle: true,
                            showListNumbers: true,
                            showListBullets: true,
                            showListCheck: true,
                            showIndent: false,
                            multiRowsDisplay: false,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.check_box_outlined, size: 15),
                            label: const Text('Checklist', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              _quillController.formatSelection(
                                quill.Attribute.unchecked,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.schedule_rounded, size: 15),
                            label: const Text('Date & Time', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              final now = DateTime.now();
                              final stamp =
                                  '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ';
                              final pos = _quillController.selection.baseOffset.clamp(0, _quillController.document.length - 1);
                              _quillController.document.insert(pos, stamp);
                              _quillController.updateSelection(
                                TextSelection.collapsed(offset: pos + stamp.length),
                                quill.ChangeSource.local,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.horizontal_rule_rounded, size: 15),
                            label: const Text('Divider', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              const divider = '\n────────────\n';
                              final pos = _quillController.selection.baseOffset.clamp(0, _quillController.document.length - 1);
                              _quillController.document.insert(pos, divider);
                              _quillController.updateSelection(
                                TextSelection.collapsed(offset: pos + divider.length),
                                quill.ChangeSource.local,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.calculate_outlined, size: 15),
                            label: const Text('Mini Calc', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _showQuickCalcDialog(context),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.image_outlined, size: 15),
                            label: const Text('Image', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _pickImage(source: ImageSource.gallery),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.photo_camera_outlined, size: 15),
                            label: const Text('Camera', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _pickImage(source: ImageSource.camera),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.attach_file_rounded, size: 15),
                            label: const Text('Doc', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _pickDocument,
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.table_chart_outlined, size: 15),
                            label: const Text('Table', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _showTablePickerDialog,
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.dashboard_customize_outlined, size: 15),
                            label: const Text('Templates', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _showTemplatesSheet,
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.search_rounded, size: 15),
                            label: const Text('Find', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _showFindReplaceDialog,
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.notifications_active_outlined, size: 15),
                            label: const Text('Remind', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _scheduleNoteReminder,
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.share_outlined, size: 15),
                            label: const Text('Share', style: TextStyle(fontSize: 11.5)),
                            visualDensity: VisualDensity.compact,
                            onPressed: _shareCleanNote,
                          ),
                          const SizedBox(width: 6),
                          for (final swatch in const [
                            ('#FEF08A', Color(0xFFFEF08A)),
                            ('#BBF7D0', Color(0xFFBBF7D0)),
                            ('#FBCFE8', Color(0xFFFBCFE8)),
                            ('#BFDBFE', Color(0xFFBFDBFE)),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: GestureDetector(
                                onTap: () {
                                  _quillController.formatSelection(
                                    quill.Attribute.fromKeyValue('background', swatch.$1),
                                  );
                                },
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: swatch.$2,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.black26),
                                  ),
                                ),
                              ),
                            ),
                          if (_checklistProgressLabel() != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _checklistProgressLabel()!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF059669),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_attachments.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (int i = 0; i < _attachments.length; i++)
                            if (_attachments[i]['type'] == 'image')
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      final path = _attachments[i]['path'] ?? '';
                                      showDialog<void>(
                                        context: context,
                                        builder: (ctx) => Dialog(
                                          backgroundColor: Colors.black,
                                          child: InteractiveViewer(
                                            child: Image.file(File(path)),
                                          ),
                                        ),
                                      );
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        File(_attachments[i]['path'] ?? ''),
                                        width: 84,
                                        height: 84,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeAttachmentAt(i),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Chip(
                                avatar: const Icon(Icons.description_outlined, size: 16),
                                label: Text(
                                  _attachments[i]['name'] ?? 'Document',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                                onDeleted: () => _removeAttachmentAt(i),
                              ),
                        ],
                      ),
                    ],
                    if (_tables.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      for (int ti = 0; ti < _tables.length; ti++) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.border),
                          ),
                          child: Column(
                            children: [
                              for (int ri = 0; ri < _tables[ti].length; ri++)
                                Row(
                                  children: [
                                    for (int ci = 0; ci < _tables[ti][ri].length; ci++)
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              right: BorderSide(color: t.border, width: 0.6),
                                              bottom: BorderSide(color: t.border, width: 0.6),
                                            ),
                                          ),
                                          child: TextFormField(
                                            initialValue: _tables[ti][ri][ci],
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              hintText: '...',
                                            ),
                                            style: TextStyle(fontSize: 12, color: t.textPrimary),
                                            onChanged: (v) {
                                              _tables[ti][ri][ci] = v;
                                              _saveTables();
                                            },
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        final cols = _tables[ti].first.length;
                                        _tables[ti].add(List.generate(cols, (_) => ''));
                                      });
                                      _saveTables();
                                    },
                                    child: const Text('+ Row', style: TextStyle(fontSize: 11)),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        for (final row in _tables[ti]) {
                                          row.add('');
                                        }
                                      });
                                      _saveTables();
                                    },
                                    child: const Text('+ Col', style: TextStyle(fontSize: 11)),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() => _tables.removeAt(ti));
                                      _saveTables();
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(fontSize: 11, color: Colors.redAccent),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 220),
                      child: quill.QuillEditor.basic(
                        controller: _quillController,
                        focusNode: _bodyFocus,
                        config: const quill.QuillEditorConfig(
                          placeholder:
                              'Write rich notes — select any word to bold, color, highlight, or add a checklist...',
                          autoFocus: false,
                          expands: false,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    if (note.checklist.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: t.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'CHECKLIST (${note.checklist.where((item) => item.done).length}/${note.checklist.length})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                    color: t.accentText,
                                  ),
                                ),
                                if (!_focusMode)
                                  TactileScaleButton(
                                    onTap: () {
                                      FeedbackService.lightImpact();
                                      _pushHistory();
                                      final item = ChecklistItem(
                                        id: 'chk-${DateTime.now().millisecondsSinceEpoch}',
                                        text: '',
                                        done: false,
                                      );
                                      c.updateNote(
                                        note.id,
                                        (n) => n.copyWith(
                                          checklist: [...n.checklist, item],
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppIcon(
                                          AppGlyph.plus,
                                          size: 12,
                                          color: t.accentText,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          'Add',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: t.accentText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...note.checklist.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    TactileScaleButton(
                                      pressedScale: 0.88,
                                      onTap: () {
                                        FeedbackService.lightImpact();
                                        _pushHistory();
                                        c.updateNote(
                                          note.id,
                                          (n) => n.copyWith(
                                            checklist: n.checklist
                                                .map((el) => el.id == item.id
                                                    ? el.copyWith(done: !el.done)
                                                    : el)
                                                .toList(),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: AppIcon(
                                          item.done
                                              ? AppGlyph.checkSquare
                                              : AppGlyph.square,
                                          size: 16,
                                          color: item.done
                                              ? t.accent
                                              : t.textMuted,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: TextFormField(
                                        initialValue: item.text,
                                        onChanged: (txt) {
                                          c.updateNote(
                                            note.id,
                                            (n) => n.copyWith(
                                              checklist: n.checklist
                                                  .map((el) => el.id == item.id
                                                      ? el.copyWith(text: txt)
                                                      : el)
                                                  .toList(),
                                            ),
                                          );
                                        },
                                        style: TextStyle(
                                          fontSize: 12,
                                          decoration: item.done
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: item.done
                                              ? t.textMuted
                                              : t.textPrimary,
                                        ),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          hintText: 'Task item...',
                                        ),
                                      ),
                                    ),
                                    if (!_focusMode)
                                      TactileScaleButton(
                                        pressedScale: 0.88,
                                        onTap: () {
                                          FeedbackService.selection();
                                          _pushHistory();
                                          c.updateNote(
                                            note.id,
                                            (n) => n.copyWith(
                                              checklist: n.checklist
                                                  .where((el) => el.id != item.id)
                                                  .toList(),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: AppIcon(
                                            AppGlyph.x,
                                            size: 14,
                                            color: t.textMuted,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],

                    if (backlinks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: t.borderSubtle)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AppIcon(
                                  AppGlyph.link2,
                                  size: 12,
                                  color: t.accent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'LINKED NOTES',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: t.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: backlinks.map((linkedTitle) {
                                return TactileScaleButton(
                                  pressedScale: 0.95,
                                  onTap: () =>
                                      widget.onOpenLinkedNote(linkedTitle),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.accentSoft,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: t.accentBorder),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppIcon(
                                          AppGlyph.fileText,
                                          size: 12,
                                          color: t.accentText,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          linkedTitle,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: t.accentText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (_slashBarOpen && !_focusMode)
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: t.surfaceSubtle,
                  border: Border(top: BorderSide(color: t.border)),
                ),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: ['/todo', '/h1', '/divider', '/calc', '/link']
                      .map((cmd) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Center(
                        child: TactileScaleButton(
                          pressedScale: 0.94,
                          onTap: () => _handleSlashAction(cmd),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              cmd,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.onAccent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

            // Old duplicate bottom bar replaced by top QuillSimpleToolbar + Quick Insert strip
            if (false)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 48,
                decoration: BoxDecoration(
                  color: t.headerBg,
                  border: Border(top: BorderSide(color: t.border)),
                ),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _ToolbarBtn(
                      tooltip: 'Bold',
                      active: _isBold,
                      tokens: t,
                      onTap: () {
                        setState(() => _isBold = !_isBold);
                        _quillController.formatSelection(
                          _isBold
                              ? quill.Attribute.bold
                              : quill.Attribute.clone(quill.Attribute.bold, null),
                        );
                        _insertOrWrapText('**', suffix: '**', placeholder: 'bold');
                      },
                      child: AppIcon(
                        AppGlyph.bold,
                        size: 16,
                        color: _isBold ? t.onAccent : t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Italic',
                      active: _isItalic,
                      tokens: t,
                      onTap: () {
                        setState(() => _isItalic = !_isItalic);
                        _quillController.formatSelection(
                          _isItalic
                              ? quill.Attribute.italic
                              : quill.Attribute.clone(quill.Attribute.italic, null),
                        );
                        _insertOrWrapText('_', suffix: '_', placeholder: 'italic');
                      },
                      child: AppIcon(
                        AppGlyph.italic,
                        size: 16,
                        color: _isItalic ? t.onAccent : t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Underline',
                      active: _isUnderline,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _isUnderline = !_isUnderline);
                        _quillController.formatSelection(
                          _isUnderline
                              ? quill.Attribute.underline
                              : quill.Attribute.clone(quill.Attribute.underline, null),
                        );
                      },
                      child: AppIcon(
                        AppGlyph.underline,
                        size: 16,
                        color: _isUnderline ? t.onAccent : t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Strikethrough',
                      active: _isStrike,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _isStrike = !_isStrike);
                        _quillController.formatSelection(
                          _isStrike
                              ? quill.Attribute.strikeThrough
                              : quill.Attribute.clone(quill.Attribute.strikeThrough, null),
                        );
                      },
                      child: AppIcon(
                        AppGlyph.strikethrough,
                        size: 16,
                        color: _isStrike ? t.onAccent : t.textSecondary,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: t.border,
                    ),
                    Center(
                      child: TactileScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          FeedbackService.selection();
                          setState(() => _fontSize = (_fontSize - 1).clamp(12, 22));
                          _quillController.formatSelection(
                            quill.Attribute.fromKeyValue('size', '${_fontSize.round()}'),
                          );
                        },
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'A-',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Center(
                        child: Text(
                          '${_fontSize.round()}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: t.textMuted,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: TactileScaleButton(
                        pressedScale: 0.92,
                        onTap: () {
                          FeedbackService.selection();
                          setState(() => _fontSize = (_fontSize + 1).clamp(12, 22));
                          _quillController.formatSelection(
                            quill.Attribute.fromKeyValue('size', '${_fontSize.round()}'),
                          );
                        },
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: t.surfaceSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'A+',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: t.border,
                    ),
                    _ToolbarBtn(
                      tooltip: 'Heading 1',
                      active: false,
                      tokens: t,
                      onTap: () {
                        final isH1 = _quillController
                                .getSelectionStyle()
                                .attributes[quill.Attribute.header.key]
                                ?.value ==
                            1;
                        _quillController.formatSelection(
                          isH1
                              ? quill.Attribute.clone(quill.Attribute.header, null)
                              : quill.Attribute.h1,
                        );
                      },
                      child: AppIcon(
                        AppGlyph.heading1,
                        size: 16,
                        color: t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Checklist',
                      active: note.checklist.isNotEmpty,
                      tokens: t,
                      onTap: () {
                        FeedbackService.lightImpact();
                        _pushHistory();
                        final item = ChecklistItem(
                          id: 'chk-${DateTime.now().millisecondsSinceEpoch}',
                          text: '',
                          done: false,
                        );
                        c.updateNote(
                          note.id,
                          (n) => n.copyWith(checklist: [...n.checklist, item]),
                        );
                      },
                      child: AppIcon(
                        AppGlyph.checkSquare,
                        size: 16,
                        color: note.checklist.isNotEmpty
                            ? t.onAccent
                            : t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Slash Commands',
                      active: _slashBarOpen,
                      tokens: t,
                      onTap: () {
                        FeedbackService.selection();
                        setState(() => _slashBarOpen = !_slashBarOpen);
                      },
                      child: AppIcon(
                        AppGlyph.slash,
                        size: 16,
                        color: _slashBarOpen ? t.onAccent : t.textSecondary,
                      ),
                    ),
                    _ToolbarBtn(
                      tooltip: 'Lock Toggle',
                      active: note.locked,
                      tokens: t,
                      onTap: () {
                        FeedbackService.success();
                        final next = !note.locked;
                        c.updateNote(note.id, (n) => n.copyWith(locked: next));
                        c.showToast(
                          next
                              ? 'Vault PIN lock enabled'
                              : 'Vault PIN lock removed',
                        );
                      },
                      child: AppIcon(
                        note.locked ? AppGlyph.lock : AppGlyph.unlock,
                        size: 16,
                        color: note.locked ? t.amberText : t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),

        if (_menuOpen && !_focusMode) ...[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => setState(() => _menuOpen = false),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            right: 12,
            top: 58,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 224,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: t.headerBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x38000000),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.pin,
                      iconColor: t.accent,
                      label: note.pinned ? 'Unpin Note' : 'Pin Note',
                      onTap: () {
                        setState(() => _menuOpen = false);
                        c.togglePin(note.id);
                      },
                    ),
                    _MenuItemRow(
                      tokens: t,
                      icon: note.locked ? AppGlyph.unlock : AppGlyph.lock,
                      iconColor: t.amberText,
                      label: note.locked ? 'Unlock Note' : 'Lock with Vault PIN',
                      onTap: () {
                        FeedbackService.success();
                        final nextLocked = !note.locked;
                        c.updateNote(
                          note.id,
                          (n) => n.copyWith(locked: nextLocked),
                        );
                        setState(() => _menuOpen = false);
                        c.showToast(
                          nextLocked
                              ? 'Locked with Vault PIN (re-locks on Done)'
                              : 'Removed Vault PIN lock',
                        );
                      },
                    ),
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.calendar,
                      iconColor: t.skyText,
                      label: 'Set / Change Due Date',
                      onTap: () async {
                        setState(() => _menuOpen = false);
                        final picked = await DueDatePickerSheet.pickDueLabel(
                          context: context,
                          tokens: t,
                          currentLabel: note.dueLabel,
                        );
                        if (picked != null) {
                          c.updateNote(
                            note.id,
                            (n) => n.copyWith(dueLabel: picked),
                          );
                          c.showToast(
                            picked.isEmpty
                                ? 'Cleared due badge'
                                : 'Due date set: $picked',
                          );
                        }
                      },
                    ),
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.eye,
                      iconColor: t.accent,
                      label: 'Focus Reading Mode',
                      onTap: () {
                        FeedbackService.selection();
                        setState(() {
                          _focusMode = true;
                          _menuOpen = false;
                        });
                      },
                    ),
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.barChart2,
                      iconColor: t.textMuted,
                      label: 'Word Count & Stats',
                      onTap: () {
                        setState(() => _menuOpen = false);
                        VaultModals.showStatsModal(
                          context: context,
                          tokens: t,
                          stats: stats,
                        );
                      },
                    ),
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.copy,
                      iconColor: t.textMuted,
                      label: 'Copy Markdown',
                      onTap: _copyMarkdown,
                    ),
                    Divider(height: 8, color: t.borderSubtle),
                    _MenuItemRow(
                      tokens: t,
                      icon: AppGlyph.trash2,
                      iconColor: t.danger,
                      textColor: t.danger,
                      label: 'Move to Trash',
                      onTap: () {
                        setState(() => _menuOpen = false);
                        c.moveToTrash(note.id);
                      },
                    ),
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

class _ToolbarBtn extends StatelessWidget {
  final String tooltip;
  final bool active;
  final AppThemeTokens tokens;
  final VoidCallback onTap;
  final Widget child;

  const _ToolbarBtn({
    required this.tooltip,
    required this.active,
    required this.tokens,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Center(
          child: TactileScaleButton(
            pressedScale: 0.9,
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: active ? tokens.accent : tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: active ? tokens.accent : tokens.borderSubtle,
                ),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final AppThemeTokens tokens;
  final AppGlyph icon;
  final Color iconColor;
  final Color? textColor;
  final String label;
  final VoidCallback onTap;

  const _MenuItemRow({
    required this.tokens,
    required this.icon,
    required this.iconColor,
    this.textColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            AppIcon(icon, size: 14, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textColor ?? tokens.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarkdownTextEditingController extends TextEditingController {
  _MarkdownTextEditingController({super.text});

  static final RegExp _tokenRegex = RegExp(
    r'(\*\*[^*\n]+?\*\*|\*[^*\n]+?\*|~~[^~\n]+?~~|<u>[^<\n]+?<\/u>)',
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final content = text;
    if (content.isEmpty) {
      return TextSpan(style: base, text: content);
    }

    final markerStyle = base.copyWith(
      color: base.color?.withValues(alpha: 0.35),
      fontSize: (base.fontSize ?? 15) * 0.78,
    );

    final children = <InlineSpan>[];
    var lastIndex = 0;

    for (final match in _tokenRegex.allMatches(content)) {
      if (match.start > lastIndex) {
        children.add(TextSpan(text: content.substring(lastIndex, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**') && token.length > 4) {
        children.add(TextSpan(text: '**', style: markerStyle));
        children.add(TextSpan(
          text: token.substring(2, token.length - 2),
          style: base.copyWith(fontWeight: FontWeight.w700),
        ));
        children.add(TextSpan(text: '**', style: markerStyle));
      } else if (token.startsWith('*') && token.endsWith('*') && token.length > 2) {
        children.add(TextSpan(text: '*', style: markerStyle));
        children.add(TextSpan(
          text: token.substring(1, token.length - 1),
          style: base.copyWith(fontStyle: FontStyle.italic),
        ));
        children.add(TextSpan(text: '*', style: markerStyle));
      } else if (token.startsWith('~~') && token.endsWith('~~') && token.length > 4) {
        children.add(TextSpan(text: '~~', style: markerStyle));
        children.add(TextSpan(
          text: token.substring(2, token.length - 2),
          style: base.copyWith(decoration: TextDecoration.lineThrough),
        ));
        children.add(TextSpan(text: '~~', style: markerStyle));
      } else if (token.startsWith('<u>') && token.endsWith('</u>') && token.length > 7) {
        children.add(TextSpan(text: '<u>', style: markerStyle));
        children.add(TextSpan(
          text: token.substring(3, token.length - 4),
          style: base.copyWith(decoration: TextDecoration.underline),
        ));
        children.add(TextSpan(text: '</u>', style: markerStyle));
      } else {
        children.add(TextSpan(text: token));
      }
      lastIndex = match.end;
    }

    if (lastIndex < content.length) {
      children.add(TextSpan(text: content.substring(lastIndex)));
    }

    return TextSpan(style: base, children: children);
  }
}
