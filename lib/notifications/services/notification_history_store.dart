import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kNotifHistoryPrefsKey = 'sutradhaar_notif_history_v1';

class NotificationHistoryItem {
  final String id;
  final String title;
  final String body;
  final String channelName;
  final DateTime timestamp;
  final bool isRead;

  const NotificationHistoryItem({
    required this.id,
    required this.title,
    required this.body,
    required this.channelName,
    required this.timestamp,
    this.isRead = false,
  });

  NotificationHistoryItem copyWith({
    String? id,
    String? title,
    String? body,
    String? channelName,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationHistoryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      channelName: channelName ?? this.channelName,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'channelName': channelName,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory NotificationHistoryItem.fromJson(Map<String, dynamic> json) => NotificationHistoryItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Notification',
        body: json['body'] as String? ?? '',
        channelName: json['channelName'] as String? ?? 'Sutradhaar Alert',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        isRead: json['isRead'] == true,
      );
}

class NotificationHistoryStore extends ChangeNotifier {
  static final NotificationHistoryStore instance = NotificationHistoryStore._internal();

  List<NotificationHistoryItem> _items = [];

  List<NotificationHistoryItem> get items => List.unmodifiable(_items);
  int get unreadCount => _items.where((i) => !i.isRead).length;

  NotificationHistoryStore._internal() {
    loadFromPrefs();
  }

  Future<void> loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kNotifHistoryPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List?;
        if (decoded != null) {
          _items = decoded.whereType<Map<String, dynamic>>().map(NotificationHistoryItem.fromJson).toList();
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kNotifHistoryPrefsKey, jsonEncode(_items.map((i) => i.toJson()).toList()));
    } catch (_) {}
  }

  void addNotification({required String title, required String body, required String channelName}) {
    final newItem = NotificationHistoryItem(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      channelName: channelName,
      timestamp: DateTime.now(),
    );
    _items = [newItem, ..._items];
    _persist();
    notifyListeners();
  }

  void markAllAsRead() {
    _items = _items.map((i) => i.copyWith(isRead: true)).toList();
    _persist();
    notifyListeners();
  }

  void clearAll() {
    _items = [];
    _persist();
    notifyListeners();
  }
}
