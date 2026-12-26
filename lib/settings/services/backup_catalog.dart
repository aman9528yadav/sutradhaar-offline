import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackupCatalogEntry {
  final String fileId;
  final int messageId;
  final String date;
  final String fileName;
  final int size;
  final String channelId;
  final String userId;
  final String deviceId;
  final bool hasCustomPassword;
  final List<String> partFileIds;

  const BackupCatalogEntry({
    required this.fileId,
    required this.messageId,
    required this.date,
    required this.fileName,
    required this.size,
    required this.channelId,
    required this.userId,
    required this.deviceId,
    this.hasCustomPassword = false,
    this.partFileIds = const [],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'file_id': fileId,
        'message_id': messageId,
        'date': date,
        'fileName': fileName,
        'size': size,
        'channelId': channelId,
        'userId': userId,
        'deviceId': deviceId,
        'hasCustomPassword': hasCustomPassword,
        if (partFileIds.isNotEmpty) 'partFileIds': partFileIds,
      };

  factory BackupCatalogEntry.fromJson(Map<String, dynamic> json) {
    final rawParts = json['partFileIds'];
    return BackupCatalogEntry(
      fileId: json['file_id']?.toString() ?? '',
      messageId: (json['message_id'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      channelId: json['channelId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      deviceId: json['deviceId']?.toString() ?? '',
      hasCustomPassword: json['hasCustomPassword'] == true,
      partFileIds: rawParts is List
          ? rawParts.map((e) => e.toString()).toList()
          : const [],
    );
  }
}

class BackupCatalog {
  BackupCatalog._();

  static const int kMaxBackupsPerUser = 4;

  static String _prefsKey(String userId) => 'backup_catalog_v1_$userId';

  static Future<List<BackupCatalogEntry>> loadForUser(String userId) async {
    final Map<int, BackupCatalogEntry> merged = <int, BackupCatalogEntry>{};

    // 1. Local per-user catalog
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey(userId));
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final entry = BackupCatalogEntry.fromJson(item);
              if (entry.fileId.isNotEmpty) {
                merged[entry.messageId] = entry;
              }
            }
          }
        }
      } catch (_) {}
    }

    // 2. Optional Firestore pointer index so same user sees backups on a new phone
    if (userId.isNotEmpty && Firebase.apps.isNotEmpty) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('backups')
            .orderBy('date', descending: true)
            .limit(25)
            .get();
        for (final doc in snap.docs) {
          final entry = BackupCatalogEntry.fromJson(doc.data());
          if (entry.fileId.isNotEmpty) {
            merged[entry.messageId] = entry;
          }
        }
      } catch (_) {}
    }

    final list = merged.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static Future<void> addEntry(BackupCatalogEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await loadForUser(entry.userId);
    final next = <BackupCatalogEntry>[
      entry,
      ...existing.where((e) => e.messageId != entry.messageId),
    ].take(kMaxBackupsPerUser).toList();
    await prefs.setString(
      _prefsKey(entry.userId),
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );

    if (entry.userId.isNotEmpty && Firebase.apps.isNotEmpty) {
      try {
        final col = FirebaseFirestore.instance
            .collection('users')
            .doc(entry.userId)
            .collection('backups');
        await col.doc(entry.messageId.toString()).set(entry.toJson());
        final snap = await col.orderBy('date', descending: true).get();
        if (snap.docs.length > kMaxBackupsPerUser) {
          for (final oldDoc in snap.docs.skip(kMaxBackupsPerUser)) {
            await oldDoc.reference.delete();
          }
        }
      } catch (_) {}
    }
  }
}
