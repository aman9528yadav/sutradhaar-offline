import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'app_notification_hub.dart';
import 'services/panchang_notifier.dart';

class NotificationSettingsScreen extends StatefulWidget {
  final bool darkMode;

  const NotificationSettingsScreen({
    super.key,
    this.darkMode = true,
  });

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final Map<String, bool> _toggles = {};
  bool _isLoaded = false;

  final List<_NotifConfigItem> _channels = [
    const _NotifConfigItem(
      key: AppNotificationHub.toggleCalendar,
      title: 'Daily Panchang & Festivals',
      subtitle: '8:00 AM daily morning Tithi, Sunrise & Rahu Kaal alerts',
      icon: LucideIcons.sun,
      color: Color(0xFFF59E0B),
    ),
    const _NotifConfigItem(
      key: AppNotificationHub.toggleKhata,
      title: 'Apna Khata Payment Reminders',
      subtitle: 'Alerts 1 day before & on customer due dates',
      icon: LucideIcons.bookOpen,
      color: Color(0xFF3B82F6),
    ),
    const _NotifConfigItem(
      key: AppNotificationHub.toggleWarranty,
      title: 'Warranty Expiration Alerts',
      subtitle: 'Reminders 30, 7, and 1 day prior to warranty expiry',
      icon: LucideIcons.shieldAlert,
      color: Color(0xFFEF4444),
    ),
    const _NotifConfigItem(
      key: AppNotificationHub.toggleFinance,
      title: 'ArthaFlow Budget & Bill Alerts',
      subtitle: 'Warnings when monthly spending crosses 80% limit',
      icon: LucideIcons.wallet,
      color: Color(0xFF10B981),
    ),
    const _NotifConfigItem(
      key: AppNotificationHub.toggleHabit,
      title: 'Habit Streak Alarms',
      subtitle: 'Daily exact-time reminders for active habits',
      icon: LucideIcons.circleCheck,
      color: Color(0xFF8B5CF6),
    ),
    const _NotifConfigItem(
      key: AppNotificationHub.toggleNotes,
      title: 'Notes Due Reminders',
      subtitle: 'Alerts for pinned notes with target due dates',
      icon: LucideIcons.fileText,
      color: Color(0xFFEC4899),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadToggles();
  }

  Future<void> _loadToggles() async {
    for (final item in _channels) {
      final val = await AppNotificationHub.instance.isToggleEnabled(item.key);
      _toggles[item.key] = val;
    }
    if (mounted) {
      setState(() => _isLoaded = true);
    }
  }

  Future<void> _updateToggle(String key, bool val) async {
    await AppNotificationHub.instance.setToggleEnabled(key, val);
    setState(() => _toggles[key] = val);
    if (key == AppNotificationHub.toggleCalendar && val) {
      await PanchangNotifier.scheduleDailyPanchangNotification();
    }
  }

  Future<void> _fireTestNotification() async {
    await AppNotificationHub.instance.scheduleExact(
      id: 999001,
      title: 'Sutradhaar Notification Test',
      body: 'Your notification system is fully active and working perfectly!',
      scheduledTime: DateTime.now().add(const Duration(seconds: 2)),
      channelId: AppNotificationHub.channelCalendar,
      channelName: 'Calendar & Panchang',
      payload: 'test_notification',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test notification scheduled (arriving in 2s)...')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const Icon(LucideIcons.bell, color: accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'Notification Control Hub',
              style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: !_isLoaded
          ? const Center(child: CircularProgressIndicator(color: accentColor))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header Intro
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(LucideIcons.bellRing, color: accentColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Automated Local Notifiers',
                              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Text(
                              'Manage channels & exact alarms across all tools',
                              style: TextStyle(color: subColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Channels Toggle Cards
                ..._channels.map((item) {
                  final isEnabled = _toggles[item.key] ?? true;

                  return Card(
                    color: cardBg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: subColor.withValues(alpha: 0.15)),
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: item.color, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle,
                                  style: TextStyle(color: subColor, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: isEnabled,
                            activeColor: accentColor,
                            onChanged: (val) => _updateToggle(item.key, val),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _fireTestNotification,
                  icon: const Icon(LucideIcons.bellPlus, size: 18, color: accentColor),
                  label: const Text('Send Test Notification Now', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: accentColor),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
    );
  }
}

class _NotifConfigItem {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _NotifConfigItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
