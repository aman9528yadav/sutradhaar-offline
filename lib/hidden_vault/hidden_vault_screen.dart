import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../dashboard/models/dashboard_models.dart';
import '../settings/services/backup_service.dart';

class HiddenVaultScreen extends StatefulWidget {
  static const String routeName = '/hidden_vault';
  final bool darkMode;
  const HiddenVaultScreen({super.key, required this.darkMode});

  @override
  State<HiddenVaultScreen> createState() => _HiddenVaultScreenState();
}

class _HiddenVaultScreenState extends State<HiddenVaultScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const MethodChannel _vaultChannel = MethodChannel('sutradhaar/hidden_vault');
  late final TabController _tabController;
  bool _isLoading = true;
  bool _suppressAutoLock = false;
  bool _hasExitedVault = false;
  Route<dynamic>? _vaultRoute;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  DateTime _lastSensorExit = DateTime.fromMillisecondsSinceEpoch(0);

  // Data lists
  List<Map<String, dynamic>> _secrets = [];
  List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _mediaFiles = []; // items with 'category': 'photos' | 'videos' | 'audio' | 'documents'
  List<Map<String, dynamic>> _trashItems = [];

  // Active subfolder view in Media & Docs tab (null = show 2x2 grid)
  String? _activeMediaCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 4, vsync: this);
    _accelSub = accelerometerEventStream().listen(_onAccel);
    _loadVaultData();
  }

  void _onAccel(AccelerometerEvent e) {
    if (_suppressAutoLock || _hasExitedVault) return;
    final now = DateTime.now();
    if (now.difference(_lastSensorExit).inMilliseconds < 1200) return;
    final magnitude = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    if ((magnitude - 9.8).abs() > 6.5 || e.z < -8.0) {
      _lastSensorExit = now;
      _exitVaultToCalculator();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vaultRoute ??= ModalRoute.of(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) &&
        !_suppressAutoLock) {
      _exitVaultToCalculator();
    }
  }

  void _exitVaultToCalculator() {
    if (!mounted || _hasExitedVault) return;
    _hasExitedVault = true;
    final targetRoute = _vaultRoute;
    bool poppedVault = false;
    Navigator.of(context).popUntil((route) {
      if (poppedVault) return true;
      if (targetRoute != null ? route == targetRoute : route.settings.name == HiddenVaultScreen.routeName) {
        poppedVault = true;
        return false; // Pop HiddenVaultScreen itself to return to CalculatorScreen
      }
      return route.isFirst;
    });
  }

  static const _secureStorage = FlutterSecureStorage();
  static const _vaultAesKey = 'sutradhaar_vault_aes_key_v1';

  Future<String> _getOrCreateVaultKey() async {
    final existing = await _secureStorage.read(key: _vaultAesKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final rng = math.Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final generated = base64UrlEncode(bytes);
    await _secureStorage.write(key: _vaultAesKey, value: generated);
    return generated;
  }

  List<Map<String, dynamic>> _decodeVaultList(
    String raw,
    String vaultKey,
    void Function() onMigrated,
  ) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('[')) {
      onMigrated();
      return List<Map<String, dynamic>>.from(jsonDecode(trimmed) as List);
    }
    final bundle = Map<String, dynamic>.from(jsonDecode(trimmed) as Map);
    final plain = BackupService.decryptPayload(bundle, vaultKey);
    return List<Map<String, dynamic>>.from(jsonDecode(plain) as List);
  }

  Future<void> _loadVaultData() async {
    var needsMigration = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final vaultKey = await _getOrCreateVaultKey();

      final appDir = await getApplicationSupportDirectory();
      final vaultDir = Directory('${appDir.path}/hidden_vault_media');
      if (!await vaultDir.exists()) {
        await vaultDir.create(recursive: true);
      }
      final nomediaFile = File('${vaultDir.path}/.nomedia');
      if (!await nomediaFile.exists()) {
        await nomediaFile.writeAsString('');
      }

      final rawSecrets = prefs.getString('sutradhaar_hidden_secrets_v1');
      if (rawSecrets != null) {
        _secrets = _decodeVaultList(rawSecrets, vaultKey, () => needsMigration = true);
      }

      final rawNotes = prefs.getString('sutradhaar_hidden_notes_v1');
      if (rawNotes != null) {
        _notes = _decodeVaultList(rawNotes, vaultKey, () => needsMigration = true);
      }

      final rawMedia = prefs.getString('sutradhaar_hidden_media_v1');
      if (rawMedia != null) {
        _mediaFiles = _decodeVaultList(rawMedia, vaultKey, () => needsMigration = true);
      }

      final rawTrash = prefs.getString('sutradhaar_hidden_trash_v1');
      if (rawTrash != null) {
        _trashItems = _decodeVaultList(rawTrash, vaultKey, () => needsMigration = true);
      }
    } catch (_) {}
    if (needsMigration) {
      await _persistData();
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _persistData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final vaultKey = await _getOrCreateVaultKey();
      await prefs.setString(
        'sutradhaar_hidden_secrets_v1',
        BackupService.encryptPayload(jsonEncode(_secrets), vaultKey),
      );
      await prefs.setString(
        'sutradhaar_hidden_notes_v1',
        BackupService.encryptPayload(jsonEncode(_notes), vaultKey),
      );
      await prefs.setString(
        'sutradhaar_hidden_media_v1',
        BackupService.encryptPayload(jsonEncode(_mediaFiles), vaultKey),
      );
      await prefs.setString(
        'sutradhaar_hidden_trash_v1',
        BackupService.encryptPayload(jsonEncode(_trashItems), vaultKey),
      );
    } catch (_) {}
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 12)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = SutradhaarTokens(widget.darkMode);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: t.chassisBg,
        body: Center(child: CircularProgressIndicator(color: t.accentLime)),
      );
    }

    return Scaffold(
      backgroundColor: t.chassisBg,
      appBar: AppBar(
        backgroundColor: t.sheetBg,
        elevation: 0,
        leading: _activeMediaCategory != null
            ? IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => setState(() => _activeMediaCategory = null),
              )
            : null,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(LucideIcons.lock, size: 18, color: Color(0xFFDC2626)),
            ),
            const SizedBox(width: 10),
            Text(
              _activeMediaCategory != null
                  ? _activeMediaCategory!.toUpperCase()
                  : 'Hidden & Secret Vault',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: t.textPrimary,
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: t.textPrimary),
        bottom: _activeMediaCategory == null
            ? TabBar(
                controller: _tabController,
                labelColor: t.accentLime,
                unselectedLabelColor: t.textMuted,
                indicatorColor: t.accentLime,
                indicatorSize: TabBarIndicatorSize.label,
                tabs: const [
                  Tab(icon: Icon(LucideIcons.keyRound, size: 16), text: 'Secrets'),
                  Tab(icon: Icon(LucideIcons.fileText, size: 16), text: 'Notes'),
                  Tab(icon: Icon(LucideIcons.folder, size: 16), text: 'Files'),
                  Tab(icon: Icon(LucideIcons.trash2, size: 16), text: 'Trash'),
                ],
              )
            : null,
      ),
      body: _activeMediaCategory != null
          ? _buildCategoryFilesView(t, _activeMediaCategory!)
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSecretsTab(t),
                _buildNotesTab(t),
                _buildMediaFoldersTab(t),
                _buildTrashTab(t),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddItem,
        backgroundColor: t.accentLime,
        child: const Icon(LucideIcons.plus, color: Color(0xFF090B10)),
      ),
    );
  }

  void _onAddItem() {
    final idx = _tabController.index;
    if (_activeMediaCategory != null) {
      _importFileForCategory(_activeMediaCategory!);
      return;
    }
    if (idx == 0) {
      _showEditSecretDialog(context);
    } else if (idx == 1) {
      _showEditNoteDialog(context);
    } else if (idx == 2) {
      _toast('Tap one of the 4 folders (Photos, Videos, Audio, Documents) to import files.');
    } else {
      _toast('Trash items can be restored or deleted permanently.');
    }
  }

  // ==================== SECRETS TAB ====================
  Widget _buildSecretsTab(SutradhaarTokens t) {
    if (_secrets.isEmpty) {
      return Center(
        child: Text('No hidden secrets stored yet.', style: TextStyle(color: t.textMuted)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _secrets.length,
      itemBuilder: (_, i) {
        final item = _secrets[i];
        return GestureDetector(
          onTap: () => _showEditSecretDialog(context, existingIndex: i),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.sheetBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.shieldAlert, size: 20, color: Color(0xFFDC2626)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'] ?? '', style: TextStyle(fontWeight: FontWeight.w700, color: t.textPrimary)),
                      const SizedBox(height: 2),
                      Text(item['username'] ?? '', style: TextStyle(fontSize: 12, color: t.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(LucideIcons.copy, size: 16, color: t.textSecondary),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: item['password'] ?? ''));
                    _toast('Password copied to clipboard');
                  },
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      final removed = _secrets.removeAt(i);
                      _trashItems.add({...removed, 'type': 'secret', 'deletedAt': DateTime.now().toIso8601String()});
                      _persistData();
                    });
                    _toast('Moved to vault trash');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditSecretDialog(BuildContext context, {int? existingIndex}) {
    final palette = widget.darkMode ? _VaultAppPalette.dark : _VaultAppPalette.light;
    final existing = existingIndex != null ? _secrets[existingIndex] : null;
    _showVaultAppModal<void>(
      context: context,
      palette: palette,
      child: _VaultSecretModal(
        palette: palette,
        initialTitle: existing?['title'] as String? ?? '',
        initialUsername: existing?['username'] as String? ?? '',
        initialPassword: existing?['password'] as String? ?? '',
        isEditing: existing != null,
        onSave: (title, username, password) {
          setState(() {
            if (existingIndex != null) {
              _secrets[existingIndex] = {
                ..._secrets[existingIndex],
                'title': title,
                'username': username,
                'password': password,
              };
            } else {
              _secrets.add({
                'id': 'sec_${DateTime.now().millisecondsSinceEpoch}',
                'title': title,
                'username': username,
                'password': password,
              });
            }
            _persistData();
          });
          _toast(existingIndex != null ? 'Secret updated' : 'Secret saved securely');
        },
      ),
    );
  }

  // ==================== NOTES TAB ====================
  Widget _buildNotesTab(SutradhaarTokens t) {
    if (_notes.isEmpty) {
      return Center(
        child: Text('No secure notes stored yet.', style: TextStyle(color: t.textMuted)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notes.length,
      itemBuilder: (_, i) {
        final item = _notes[i];
        return GestureDetector(
          onTap: () => _showEditNoteDialog(context, existingIndex: i),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.sheetBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item['title'] ?? '', style: TextStyle(fontWeight: FontWeight.w700, color: t.textPrimary)),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          final removed = _notes.removeAt(i);
                          _trashItems.add({...removed, 'type': 'note', 'deletedAt': DateTime.now().toIso8601String()});
                          _persistData();
                        });
                        _toast('Moved to vault trash');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(item['content'] ?? '', style: TextStyle(fontSize: 12, color: t.textSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditNoteDialog(BuildContext context, {int? existingIndex}) {
    final palette = widget.darkMode ? _VaultAppPalette.dark : _VaultAppPalette.light;
    final existing = existingIndex != null ? _notes[existingIndex] : null;
    _showVaultAppModal<void>(
      context: context,
      palette: palette,
      child: _VaultNoteModal(
        palette: palette,
        initialTitle: existing?['title'] as String? ?? '',
        initialContent: existing?['content'] as String? ?? '',
        isEditing: existing != null,
        onSave: (title, content) {
          setState(() {
            if (existingIndex != null) {
              _notes[existingIndex] = {
                ..._notes[existingIndex],
                'title': title,
                'content': content,
              };
            } else {
              _notes.add({
                'id': 'note_${DateTime.now().millisecondsSinceEpoch}',
                'title': title,
                'content': content,
              });
            }
            _persistData();
          });
          _toast(existingIndex != null ? 'Secure note updated' : 'Secure note saved');
        },
      ),
    );
  }

  // ==================== MEDIA & DOCUMENTS FOLDERS TAB (2x2 Grid) ====================
  Widget _buildMediaFoldersTab(SutradhaarTokens t) {
    final folders = [
      {'key': 'photos', 'title': 'Photos & Images', 'icon': LucideIcons.image, 'color': const Color(0xFF3B82F6)},
      {'key': 'videos', 'title': 'Videos', 'icon': LucideIcons.video, 'color': const Color(0xFFEF4444)},
      {'key': 'audio', 'title': 'Audio & Voice', 'icon': LucideIcons.headphones, 'color': const Color(0xFF10B981)},
      {'key': 'documents', 'title': 'Documents & PDFs', 'icon': LucideIcons.fileText, 'color': const Color(0xFFF59E0B)},
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.1,
      ),
      itemCount: folders.length,
      itemBuilder: (_, i) {
        final f = folders[i];
        final key = f['key'] as String;
        final title = f['title'] as String;
        final icon = f['icon'] as IconData;
        final color = f['color'] as Color;
        final count = _mediaFiles.where((m) => m['category'] == key).length;

        return InkWell(
          onTap: () => setState(() => _activeMediaCategory = key),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.sheetBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.cardBorder, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 24, color: color),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.textSecondary),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap to view & import',
                      style: TextStyle(fontSize: 11, color: t.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilesView(SutradhaarTokens t, String category) {
    final items = _mediaFiles.where((m) => m['category'] == category).toList();

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.folderOpen, size: 48, color: Color(0xFF64748B)),
            const SizedBox(height: 12),
            Text('No files in $category', style: TextStyle(fontWeight: FontWeight.w700, color: t.textPrimary)),
            const SizedBox(height: 4),
            Text('Tap + button below to import files securely.', style: TextStyle(fontSize: 12, color: t.textMuted)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        final path = (item['path'] ?? '') as String;
        final name = (item['name'] ?? 'File') as String;
        final isImage = category == 'photos';
        return GestureDetector(
          onTap: () => _openMediaItem(t, items, i, category),
          child: Container(
            decoration: BoxDecoration(
              color: t.sheetBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.cardBorder),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: isImage && File(path).existsSync()
                        ? Image.file(File(path), fit: BoxFit.cover)
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  category == 'videos'
                                      ? LucideIcons.video
                                      : category == 'audio'
                                          ? LucideIcons.headphones
                                          : LucideIcons.fileText,
                                  size: 34,
                                  color: t.accentLime,
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
                if (isImage)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
                      ),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Tooltip(
                        message: 'Restore to Device',
                        child: InkWell(
                          onTap: () => _confirmRestoreToDevice(item, category),
                          borderRadius: BorderRadius.circular(999),
                          child: const CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black54,
                            child: Icon(LucideIcons.rotateCcw, size: 13, color: Colors.greenAccent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Tooltip(
                        message: 'Delete',
                        child: InkWell(
                          onTap: () => _showDeleteFileDialog(item),
                          borderRadius: BorderRadius.circular(999),
                          child: const CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black54,
                            child: Icon(LucideIcons.trash2, size: 13, color: Colors.redAccent),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openMediaItem(
    SutradhaarTokens t,
    List<Map<String, dynamic>> items,
    int index,
    String category,
  ) async {
    final item = items[index];
    final path = (item['path'] ?? '') as String;
    final name = (item['name'] ?? 'File') as String;

    if (path.isEmpty || !File(path).existsSync()) {
      _toast('File not found in vault');
      return;
    }

    if (category == 'photos') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _VaultImageViewerScreen(
            mediaFiles: items,
            initialIndex: index,
            tokens: t,
          ),
        ),
      );
    } else if (category == 'videos') {
      if (Platform.isAndroid) {
        _suppressAutoLock = true;
        bool backgrounded = false;
        try {
          backgrounded = await _vaultChannel.invokeMethod<bool>(
                'openNativeVideo',
                {
                  'path': path,
                  'title': name,
                },
              ) ??
              false;
        } catch (e) {
          _toast('Unable to play video: $e');
        } finally {
          _suppressAutoLock = false;
        }
        if (backgrounded && mounted) {
          _exitVaultToCalculator();
        }
      } else {
        _toast('Native video playback is supported on Android');
      }
    } else if (category == 'audio') {
      showModalBottomSheet(
        context: context,
        backgroundColor: t.sheetBg,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (_) => _VaultAudioPlayerSheet(
          path: path,
          title: name,
          tokens: t,
        ),
      );
    } else {
      final lower = name.toLowerCase();
      if (lower.endsWith('.pdf') && Platform.isAndroid) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _VaultPdfViewerScreen(
              path: path,
              title: name,
              channel: _vaultChannel,
              tokens: t,
            ),
          ),
        );
      } else if (lower.endsWith('.txt')) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => _VaultTextViewerScreen(
              path: path,
              title: name,
              tokens: t,
            ),
          ),
        );
      } else {
        _toast('In-vault preview supports PDF and TXT. Use Restore to open other document formats.');
      }
    }
  }

  Future<void> _confirmRestoreToDevice(Map<String, dynamic> item, String category) async {
    final t = SutradhaarTokens(widget.darkMode);
    final name = (item['name'] ?? 'File') as String;
    final path = (item['path'] ?? '') as String;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.sheetBg,
        title: Text('Restore to Device?', style: TextStyle(color: t.textPrimary)),
        content: Text(
          'This will move "$name" back to your device storage/Gallery and remove it from Hidden Vault.',
          style: TextStyle(color: t.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    bool restored = false;
    if (Platform.isAndroid && path.isNotEmpty && File(path).existsSync()) {
      try {
        restored = await _vaultChannel.invokeMethod<bool>(
              'restoreToDevice',
              {
                'path': path,
                'name': name,
                'category': category,
              },
            ) ??
            false;
      } catch (_) {
        restored = false;
      }
    }

    if (!mounted) return;
    if (restored) {
      try {
        if (File(path).existsSync()) {
          await File(path).delete();
        }
      } catch (_) {}
      setState(() {
        _mediaFiles.removeWhere((m) => m['id'] == item['id']);
        _persistData();
      });
      _toast('Restored "$name" to device storage!');
    } else {
      _toast('Could not restore file to device storage.');
    }
  }

  void _showDeleteFileDialog(Map<String, dynamic> item) {
    final t = SutradhaarTokens(widget.darkMode);
    final name = (item['name'] ?? 'File') as String;
    final path = (item['path'] ?? '') as String;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.sheetBg,
        title: Text('Delete File', style: TextStyle(color: t.textPrimary)),
        content: Text(
          'What would you like to do with "$name"?',
          style: TextStyle(color: t.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _mediaFiles.removeWhere((m) => m['id'] == item['id']);
                _trashItems.add({...item, 'deletedAt': DateTime.now().toIso8601String()});
                _persistData();
              });
              _toast('Moved to vault trash');
            },
            child: const Text('Move to Trash'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _mediaFiles.removeWhere((m) => m['id'] == item['id']);
                if (path.isNotEmpty && File(path).existsSync()) {
                  try {
                    File(path).delete();
                  } catch (_) {}
                }
                _persistData();
              });
              _toast('Deleted permanently');
            },
            child: const Text('Delete Permanently', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _importFileForCategory(String category) async {
    try {
      final appDir = await getApplicationSupportDirectory();
      final vaultDir = Directory('${appDir.path}/hidden_vault_media');
      if (!await vaultDir.exists()) await vaultDir.create(recursive: true);

      String fileName;
      String savedPath;
      String? sourceUri;
      String? fallbackSourcePath;

      if (Platform.isAndroid) {
        _suppressAutoLock = true;
        Map<String, dynamic>? pickedMap;
        try {
          pickedMap = await _vaultChannel.invokeMapMethod<String, dynamic>(
            'pickAndImportFile',
            {
              'category': category,
              'destDir': vaultDir.path,
            },
          );
        } finally {
          _suppressAutoLock = false;
        }
        if (pickedMap == null) return;
        fileName = pickedMap['name'] as String? ?? 'vault_file';
        savedPath = pickedMap['savedPath'] as String? ?? '';
        sourceUri = pickedMap['sourceUri'] as String?;
        if (savedPath.isEmpty || !await File(savedPath).exists()) return;
      } else {
        FilePickerResult? result;
        if (category == 'photos') {
          result = await FilePicker.platform.pickFiles(type: FileType.image);
        } else if (category == 'videos') {
          result = await FilePicker.platform.pickFiles(type: FileType.video);
        } else if (category == 'audio') {
          result = await FilePicker.platform.pickFiles(type: FileType.audio);
        } else {
          result = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
          );
        }

        if (result == null || result.files.isEmpty) return;
        final picked = result.files.single;
        fileName = picked.name;
        fallbackSourcePath = picked.path;

        final outName = 'vault_${DateTime.now().millisecondsSinceEpoch}_$fileName';
        final savedFile = File('${vaultDir.path}/$outName');
        if (picked.path != null) {
          await File(picked.path!).copy(savedFile.path);
        } else if (picked.bytes != null) {
          await savedFile.writeAsBytes(picked.bytes!);
        } else {
          return;
        }
        savedPath = savedFile.path;
      }

      setState(() {
        _mediaFiles.add({
          'id': 'file_${DateTime.now().millisecondsSinceEpoch}',
          'name': fileName,
          'path': savedPath,
          'category': category,
          'type': category == 'photos' ? 'image' : 'file',
        });
        _persistData();
      });

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) {
          final t = SutradhaarTokens(widget.darkMode);
          return AlertDialog(
            backgroundColor: t.sheetBg,
            title: Text('Delete Original from Device?', style: TextStyle(color: t.textPrimary)),
            content: Text(
              'File is securely stored in Hidden Vault. Do you want to delete the original source copy from your device storage/gallery?',
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _toast('Imported to Vault. Original kept on device.');
                },
                child: const Text('Keep Original'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(ctx);
                  bool deleted = false;
                  if (Platform.isAndroid && sourceUri != null) {
                    _suppressAutoLock = true;
                    try {
                      deleted = await _vaultChannel.invokeMethod<bool>(
                            'deleteOriginalFile',
                            {
                              'sourceUri': sourceUri,
                              'category': category,
                            },
                          ) ??
                          false;
                    } catch (_) {
                      deleted = false;
                    } finally {
                      _suppressAutoLock = false;
                    }
                  } else if (fallbackSourcePath != null) {
                    try {
                      await File(fallbackSourcePath).delete();
                      deleted = true;
                    } catch (_) {
                      deleted = false;
                    }
                  }

                  if (!mounted) return;
                  if (deleted) {
                    _toast('Imported to Vault & removed from device!');
                  } else {
                    _toast('Imported to Vault. Original could not be deleted automatically.');
                  }
                },
                child: const Text('Delete from Device', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      );
    } catch (e) {
      _toast('Import failed: $e');
    }
  }

  // ==================== TRASH TAB ====================
  Widget _buildTrashTab(SutradhaarTokens t) {
    if (_trashItems.isEmpty) {
      return Center(
        child: Text('Vault trash is empty.', style: TextStyle(color: t.textMuted)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _trashItems.length,
      itemBuilder: (_, i) {
        final item = _trashItems[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.sheetBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.cardBorder),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.trash, size: 18, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['title'] ?? item['name'] ?? 'Deleted Item', style: TextStyle(fontWeight: FontWeight.w700, color: t.textPrimary)),
                    const SizedBox(height: 2),
                    Text('Deleted from ${item['type'] ?? item['category'] ?? 'Vault'}', style: TextStyle(fontSize: 11, color: t.textMuted)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(LucideIcons.rotateCcw, size: 16, color: Colors.green),
                onPressed: () {
                  setState(() {
                    final restored = _trashItems.removeAt(i);
                    restored.remove('deletedAt');
                    final type = restored['type'];
                    final cat = restored['category'];
                    if (type == 'secret') {
                      _secrets.add(restored);
                    } else if (type == 'note') {
                      _notes.add(restored);
                    } else if (cat != null || restored['path'] != null) {
                      _mediaFiles.add(restored);
                    } else {
                      _mediaFiles.add(restored);
                    }
                    _persistData();
                  });
                  _toast('Restored successfully without corruption');
                },
              ),
              IconButton(
                icon: const Icon(LucideIcons.x, size: 16, color: Colors.red),
                onPressed: () {
                  setState(() {
                    final removed = _trashItems.removeAt(i);
                    final path = removed['path'];
                    if (path != null && File(path).existsSync()) {
                      try { File(path).delete(); } catch (_) {}
                    }
                    _persistData();
                  });
                  _toast('Deleted permanently');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VaultImageViewerScreen extends StatefulWidget {
  final List<Map<String, dynamic>> mediaFiles;
  final int initialIndex;
  final SutradhaarTokens tokens;

  const _VaultImageViewerScreen({
    required this.mediaFiles,
    required this.initialIndex,
    required this.tokens,
  });

  @override
  State<_VaultImageViewerScreen> createState() => _VaultImageViewerScreenState();
}

class _VaultImageViewerScreenState extends State<_VaultImageViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imagesOnly = widget.mediaFiles.where((m) => m['category'] == 'photos' || m['type'] == 'image').toList();
    if (imagesOnly.isEmpty) return const SizedBox.shrink();

    final currentItem = imagesOnly[_currentIndex.clamp(0, imagesOnly.length - 1)];
    final name = currentItem['name'] ?? 'Shielded Image';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.8),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            Text(
              '${_currentIndex + 1} of ${imagesOnly.length} • Gallery Shield',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: imagesOnly.length,
        onPageChanged: (idx) => setState(() => _currentIndex = idx),
        itemBuilder: (_, idx) {
          final item = imagesOnly[idx];
          final p = item['path'] ?? '';
          return Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: File(p).existsSync()
                  ? Image.file(File(p), fit: BoxFit.contain)
                  : const Text('Image file not found', style: TextStyle(color: Colors.white)),
            ),
          );
        },
      ),
    );
  }
}

class _VaultPdfViewerScreen extends StatefulWidget {
  final String path;
  final String title;
  final MethodChannel channel;
  final SutradhaarTokens tokens;

  const _VaultPdfViewerScreen({
    required this.path,
    required this.title,
    required this.channel,
    required this.tokens,
  });

  @override
  State<_VaultPdfViewerScreen> createState() => _VaultPdfViewerScreenState();
}

class _VaultPdfViewerScreenState extends State<_VaultPdfViewerScreen> {
  late final PageController _pageController;
  int _pageCount = 0;
  int _currentPage = 0;
  bool _loadingCount = true;
  String? _error;
  final Map<int, Uint8List> _pageCache = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadPageCount();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageCache.clear();
    super.dispose();
  }

  Future<void> _loadPageCount() async {
    try {
      final count = await widget.channel.invokeMethod<int>(
        'getPdfPageCount',
        {'path': widget.path},
      );
      if (!mounted) return;
      setState(() {
        _pageCount = count ?? 0;
        _loadingCount = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to open PDF: $e';
        _loadingCount = false;
      });
    }
  }

  Future<Uint8List?> _loadPageBytes(int pageIndex) async {
    final cached = _pageCache[pageIndex];
    if (cached != null) return cached;
    final bytes = await widget.channel.invokeMethod<Uint8List>(
      'renderPdfPage',
      {
        'path': widget.path,
        'pageIndex': pageIndex,
        'width': 1240,
      },
    );
    if (bytes != null && mounted) {
      _pageCache[pageIndex] = bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    return Scaffold(
      backgroundColor: t.chassisBg,
      appBar: AppBar(
        backgroundColor: t.sheetBg,
        iconTheme: IconThemeData(color: t.textPrimary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.textPrimary),
            ),
            if (_pageCount > 0)
              Text(
                'Page ${_currentPage + 1} of $_pageCount',
                style: TextStyle(fontSize: 11, color: t.textSecondary),
              ),
          ],
        ),
      ),
      body: _loadingCount
          ? Center(child: CircularProgressIndicator(color: t.accentLime))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: t.textSecondary)),
                  ),
                )
              : _pageCount == 0
                  ? Center(child: Text('Empty PDF document', style: TextStyle(color: t.textMuted)))
                  : Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _pageCount,
                            onPageChanged: (idx) => setState(() => _currentPage = idx),
                            itemBuilder: (_, idx) {
                              return FutureBuilder<Uint8List?>(
                                future: _loadPageBytes(idx),
                                builder: (context, snap) {
                                  if (snap.connectionState == ConnectionState.waiting &&
                                      !_pageCache.containsKey(idx)) {
                                    return Center(child: CircularProgressIndicator(color: t.accentLime));
                                  }
                                  final data = _pageCache[idx] ?? snap.data;
                                  if (data == null) {
                                    return Center(
                                      child: Text('Failed to render page ${idx + 1}', style: TextStyle(color: t.textMuted)),
                                    );
                                  }
                                  return InteractiveViewer(
                                    minScale: 0.8,
                                    maxScale: 4.5,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Image.memory(data, fit: BoxFit.contain),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        if (_pageCount > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            color: t.sheetBg,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: Icon(LucideIcons.chevronLeft, color: _currentPage > 0 ? t.textPrimary : t.textMuted),
                                  onPressed: _currentPage > 0
                                      ? () => _pageController.previousPage(
                                            duration: const Duration(milliseconds: 220),
                                            curve: Curves.easeOut,
                                          )
                                      : null,
                                ),
                                Text(
                                  '${_currentPage + 1} / $_pageCount',
                                  style: TextStyle(fontWeight: FontWeight.w700, color: t.textPrimary),
                                ),
                                IconButton(
                                  icon: Icon(LucideIcons.chevronRight, color: _currentPage < _pageCount - 1 ? t.textPrimary : t.textMuted),
                                  onPressed: _currentPage < _pageCount - 1
                                      ? () => _pageController.nextPage(
                                            duration: const Duration(milliseconds: 220),
                                            curve: Curves.easeOut,
                                          )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
    );
  }
}

class _VaultTextViewerScreen extends StatelessWidget {
  final String path;
  final String title;
  final SutradhaarTokens tokens;

  const _VaultTextViewerScreen({
    required this.path,
    required this.title,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return Scaffold(
      backgroundColor: t.chassisBg,
      appBar: AppBar(
        backgroundColor: t.sheetBg,
        iconTheme: IconThemeData(color: t.textPrimary),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.textPrimary),
        ),
      ),
      body: FutureBuilder<String>(
        future: File(path).readAsString(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: t.accentLime));
          }
          if (snap.hasError) {
            return Center(child: Text('Unable to read file', style: TextStyle(color: t.textMuted)));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              snap.data ?? '',
              style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, color: t.textPrimary, height: 1.5),
            ),
          );
        },
      ),
    );
  }
}

class _VaultAudioPlayerSheet extends StatefulWidget {
  final String path;
  final String title;
  final SutradhaarTokens tokens;

  const _VaultAudioPlayerSheet({
    required this.path,
    required this.title,
    required this.tokens,
  });

  @override
  State<_VaultAudioPlayerSheet> createState() => _VaultAudioPlayerSheetState();
}

class _VaultAudioPlayerSheetState extends State<_VaultAudioPlayerSheet> {
  final AudioPlayer _player = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;

  @override
  void initState() {
    super.initState();
    _stateSub = _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playerState = s);
    });
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _durSub = _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    try {
      await _player.play(DeviceFileSource(widget.path));
    } catch (_) {}
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$mins:$secs';
    }
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final maxMs = _duration.inMilliseconds > 0 ? _duration.inMilliseconds.toDouble() : 1.0;
    final curMs = _position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
    final isPlaying = _playerState == PlayerState.playing;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: t.textMuted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(LucideIcons.headphones, color: Color(0xFF10B981), size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: t.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text('Hidden Vault Audio', style: TextStyle(fontSize: 12, color: t.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Slider(
            value: curMs,
            max: maxMs,
            activeColor: t.accentLime,
            onChanged: (v) async {
              await _player.seek(Duration(milliseconds: v.round()));
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(_position), style: TextStyle(fontSize: 11, color: t.textSecondary)),
                Text(_fmt(_duration), style: TextStyle(fontSize: 11, color: t.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(LucideIcons.square, color: t.textSecondary),
                onPressed: () async {
                  await _player.stop();
                  if (mounted) setState(() => _position = Duration.zero);
                },
              ),
              const SizedBox(width: 16),
              CircleAvatar(
                radius: 28,
                backgroundColor: t.accentLime,
                child: IconButton(
                  icon: Icon(
                    isPlaying ? LucideIcons.pause : LucideIcons.play,
                    color: const Color(0xFF090B10),
                  ),
                  onPressed: () async {
                    if (isPlaying) {
                      await _player.pause();
                    } else if (_playerState == PlayerState.paused) {
                      await _player.resume();
                    } else {
                      await _startPlayback();
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: Icon(LucideIcons.x, color: t.textSecondary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== DESIGN SYSTEM MODAL PRIMITIVES (React + Tailwind / shadcn/ui) ====================

class _VaultAppPalette {
  final Color background;
  final Color surfaceSubtle;
  final Color surfaceCard;
  final Color surfaceHover;
  final Color surfaceActive;
  final Color border;
  final Color borderSubtle;
  final Color borderFocus;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textInverse;
  final Color primary;
  final Color primaryHover;
  final Color accent;
  final Color onAccent;
  final Color errorBg;
  final Color errorText;
  final Color errorBorder;
  final Color backdrop;

  const _VaultAppPalette({
    required this.background,
    required this.surfaceSubtle,
    required this.surfaceCard,
    required this.surfaceHover,
    required this.surfaceActive,
    required this.border,
    required this.borderSubtle,
    required this.borderFocus,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.primary,
    required this.primaryHover,
    required this.accent,
    required this.onAccent,
    required this.errorBg,
    required this.errorText,
    required this.errorBorder,
    required this.backdrop,
  });

  static const _VaultAppPalette light = _VaultAppPalette(
    background: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF8FAFC),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFF1F5F9),
    surfaceActive: Color(0xFFE2E8F0),
    border: Color(0xFFE2E8F0),
    borderSubtle: Color(0xFFF1F5F9),
    borderFocus: Color(0xFF0F172A),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF0F172A),
    primaryHover: Color(0xFF1E293B),
    accent: Color(0xFF2563EB),
    onAccent: Color(0xFFFFFFFF),
    errorBg: Color(0xFFFEF2F2),
    errorText: Color(0xFFB91C1C),
    errorBorder: Color(0xFFFECACA),
    backdrop: Color(0x660F172A),
  );

  static const _VaultAppPalette dark = _VaultAppPalette(
    background: Color(0xFF09090B),
    surfaceSubtle: Color(0xFF18181B),
    surfaceCard: Color(0xFF09090B),
    surfaceHover: Color(0xFF27272A),
    surfaceActive: Color(0xFF3F3F46),
    border: Color(0xFF27272A),
    borderSubtle: Color(0xFF18181B),
    borderFocus: Color(0xFFFAFAFA),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    textInverse: Color(0xFF09090B),
    primary: Color(0xFFFAFAFA),
    primaryHover: Color(0xFFE4E4E7),
    accent: Color(0xFF3B82F6),
    onAccent: Color(0xFFFFFFFF),
    errorBg: Color(0xFF450A0A),
    errorText: Color(0xFFF87171),
    errorBorder: Color(0xFF7F1D1D),
    backdrop: Color(0x99000000),
  );
}

abstract class _VaultAppText {
  static const String _fontFamily = 'Inter';

  static TextStyle h3(_VaultAppPalette p) => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.35,
        color: p.textPrimary,
        decoration: TextDecoration.none,
      );

  static TextStyle body(_VaultAppPalette p) => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.1,
        height: 1.5,
        color: p.textPrimary,
        decoration: TextDecoration.none,
      );

  static TextStyle bodyMuted(_VaultAppPalette p) => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.1,
        height: 1.45,
        color: p.textSecondary,
        decoration: TextDecoration.none,
      );

  static TextStyle label(_VaultAppPalette p) => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: p.textPrimary,
        decoration: TextDecoration.none,
      );

  static TextStyle caption(_VaultAppPalette p) => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        height: 1.4,
        color: p.textMuted,
        decoration: TextDecoration.none,
      );
}

void _safeHapticClick() {
  try {
    HapticFeedback.selectionClick();
  } catch (_) {}
}

Future<T?> _showVaultAppModal<T>({
  required BuildContext context,
  required _VaultAppPalette palette,
  required Widget child,
  double maxWidth = 440,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: palette.backdrop,
    transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, __) => SafeArea(
      child: AnimatedPadding(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        padding: MediaQuery.viewInsetsOf(dialogContext) + const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.86,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.border, width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 24,
                    spreadRadius: -4,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: DefaultTextStyle(
                    style: _VaultAppText.body(palette),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, anim, _, modalChild) {
      if (reduceMotion) return modalChild;
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: modalChild,
        ),
      );
    },
  );
}

enum _VaultButtonVariant { primary, secondary }

class _VaultAppButton extends StatefulWidget {
  final String label;
  final _VaultAppPalette palette;
  final VoidCallback onPressed;
  final _VaultButtonVariant variant;
  final IconData? icon;

  const _VaultAppButton({
    required this.label,
    required this.palette,
    required this.onPressed,
    this.variant = _VaultButtonVariant.primary,
    this.icon,
  });

  @override
  State<_VaultAppButton> createState() => _VaultAppButtonState();
}

class _VaultAppButtonState extends State<_VaultAppButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final isPrimary = widget.variant == _VaultButtonVariant.primary;
    final bg = isPrimary
        ? (_hovered ? p.primaryHover : p.primary)
        : (_hovered ? p.surfaceHover : p.surfaceCard);
    final fg = isPrimary ? p.textInverse : p.textPrimary;
    final borderColor = isPrimary ? p.primary : p.border;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          _safeHapticClick();
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: const [
                BoxShadow(color: Color(0x080F172A), blurRadius: 2, offset: Offset(0, 1)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 15, color: fg),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: fg,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VaultAppInput extends StatefulWidget {
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final _VaultAppPalette palette;
  final bool obscureText;
  final int maxLines;
  final bool hasError;
  final TextInputAction textInputAction;
  final Widget? trailing;

  const _VaultAppInput({
    required this.label,
    required this.placeholder,
    required this.controller,
    required this.palette,
    this.obscureText = false,
    this.maxLines = 1,
    this.hasError = false,
    this.textInputAction = TextInputAction.next,
    this.trailing,
  });

  @override
  State<_VaultAppInput> createState() => _VaultAppInputState();
}

class _VaultAppInputState extends State<_VaultAppInput> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final borderColor = widget.hasError
        ? p.errorBorder
        : (_focused ? p.borderFocus : p.border);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: _VaultAppText.label(p)),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: widget.maxLines > 1 ? 10 : 9,
          ),
          decoration: BoxDecoration(
            color: _focused ? p.background : p.surfaceSubtle,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            crossAxisAlignment:
                widget.maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Material(
                  type: MaterialType.transparency,
                  child: TextField(
                    focusNode: _focusNode,
                    controller: widget.controller,
                    obscureText: widget.obscureText,
                    maxLines: widget.obscureText ? 1 : widget.maxLines,
                    minLines: widget.maxLines > 1 ? widget.maxLines : 1,
                    textInputAction: widget.textInputAction,
                    cursorColor: p.textPrimary,
                    style: _VaultAppText.body(p),
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: _VaultAppText.bodyMuted(p).copyWith(color: p.textMuted),
                    ),
                  ),
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: 8),
                widget.trailing!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VaultSecretModal extends StatefulWidget {
  final _VaultAppPalette palette;
  final String initialTitle;
  final String initialUsername;
  final String initialPassword;
  final bool isEditing;
  final void Function(String title, String username, String password) onSave;

  const _VaultSecretModal({
    required this.palette,
    required this.initialTitle,
    required this.initialUsername,
    required this.initialPassword,
    required this.isEditing,
    required this.onSave,
  });

  @override
  State<_VaultSecretModal> createState() => _VaultSecretModalState();
}

class _VaultSecretModalState extends State<_VaultSecretModal> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _userCtrl = TextEditingController(text: widget.initialUsername);
    _passCtrl = TextEditingController(text: widget.initialPassword);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _safeHapticClick();
      setState(() => _errorText = 'Please enter a title or service name.');
      return;
    }
    widget.onSave(title, _userCtrl.text.trim(), _passCtrl.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: p.border, width: 1),
              ),
              child: Icon(LucideIcons.keyRound, size: 18, color: p.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isEditing ? 'Edit Secret' : 'Add Secret',
                    style: _VaultAppText.h3(p),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Stored privately inside your Hidden Vault.',
                    style: _VaultAppText.caption(p),
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _safeHapticClick();
                Navigator.of(context).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.borderSubtle, width: 1),
                ),
                child: Icon(LucideIcons.x, size: 15, color: p.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_errorText != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.errorBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.errorBorder, width: 1),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.circleAlert, size: 15, color: p.errorText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorText!,
                    style: _VaultAppText.caption(p).copyWith(color: p.errorText, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _VaultAppInput(
          label: 'Title / Service',
          placeholder: 'e.g. GitHub, Banking, Wi-Fi',
          controller: _titleCtrl,
          palette: p,
          hasError: _errorText != null && _titleCtrl.text.trim().isEmpty,
        ),
        const SizedBox(height: 16),
        _VaultAppInput(
          label: 'Username / Email',
          placeholder: 'name@example.com',
          controller: _userCtrl,
          palette: p,
        ),
        const SizedBox(height: 16),
        _VaultAppInput(
          label: 'Password / Secret Key',
          placeholder: 'Enter password or secret value',
          controller: _passCtrl,
          palette: p,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          trailing: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _safeHapticClick();
              setState(() => _obscurePassword = !_obscurePassword);
            },
            child: Icon(
              _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
              size: 16,
              color: p.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _VaultAppButton(
              label: 'Cancel',
              palette: p,
              variant: _VaultButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 8),
            _VaultAppButton(
              label: widget.isEditing ? 'Update Secret' : 'Save Secret',
              palette: p,
              variant: _VaultButtonVariant.primary,
              icon: LucideIcons.check,
              onPressed: _submit,
            ),
          ],
        ),
      ],
    );
  }
}

class _VaultNoteModal extends StatefulWidget {
  final _VaultAppPalette palette;
  final String initialTitle;
  final String initialContent;
  final bool isEditing;
  final void Function(String title, String content) onSave;

  const _VaultNoteModal({
    required this.palette,
    required this.initialTitle,
    required this.initialContent,
    required this.isEditing,
    required this.onSave,
  });

  @override
  State<_VaultNoteModal> createState() => _VaultNoteModalState();
}

class _VaultNoteModalState extends State<_VaultNoteModal> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _contentCtrl = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _safeHapticClick();
      setState(() => _errorText = 'Please enter a note title.');
      return;
    }
    widget.onSave(title, _contentCtrl.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: p.border, width: 1),
              ),
              child: Icon(LucideIcons.fileText, size: 18, color: p.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isEditing ? 'Edit Secure Note' : 'Add Secure Note',
                    style: _VaultAppText.h3(p),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Only accessible inside your unlocked vault.',
                    style: _VaultAppText.caption(p),
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _safeHapticClick();
                Navigator.of(context).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.borderSubtle, width: 1),
                ),
                child: Icon(LucideIcons.x, size: 15, color: p.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_errorText != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.errorBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.errorBorder, width: 1),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.circleAlert, size: 15, color: p.errorText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorText!,
                    style: _VaultAppText.caption(p).copyWith(color: p.errorText, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _VaultAppInput(
          label: 'Title',
          placeholder: 'e.g. Recovery Codes, Private Memo',
          controller: _titleCtrl,
          palette: p,
          hasError: _errorText != null && _titleCtrl.text.trim().isEmpty,
        ),
        const SizedBox(height: 16),
        _VaultAppInput(
          label: 'Content',
          placeholder: 'Write your secure note...',
          controller: _contentCtrl,
          palette: p,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _VaultAppButton(
              label: 'Cancel',
              palette: p,
              variant: _VaultButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 8),
            _VaultAppButton(
              label: widget.isEditing ? 'Update Note' : 'Save Note',
              palette: p,
              variant: _VaultButtonVariant.primary,
              icon: LucideIcons.check,
              onPressed: _submit,
            ),
          ],
        ),
      ],
    );
  }
}
