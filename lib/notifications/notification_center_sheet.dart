import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/remote/sutradhaar_remote_control.dart';
import 'notification_settings_screen.dart';
import 'services/notification_history_store.dart';

class NotificationCenterSheet extends StatelessWidget {
  final bool darkMode;

  const NotificationCenterSheet({
    super.key,
    this.darkMode = true,
  });

  static void show(BuildContext context, {bool darkMode = true}) {
    NotificationHistoryStore.instance.markAllAsRead();
    SutradhaarRemoteControl.instance.markAllDirectNotificationsRead();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationCenterSheet(darkMode: darkMode),
    );
  }

  String _formatClock(DateTime? dt) {
    if (dt == null) return 'Live';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = darkMode;
    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);
    const adminColor = Color(0xFF6366F1);

    final remote = SutradhaarRemoteControl.instance;
    final history = NotificationHistoryStore.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([history, remote]),
      builder: (context, _) {
        final localItems = history.items;
        final directItems = remote.directNotifications;
        final announcements = remote.activeAnnouncementsForUser;
        final totalCount =
            localItems.length + directItems.length + announcements.length;

        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: subColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.bell, color: accentColor, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Notification Center',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (totalCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$totalCount',
                            style: const TextStyle(
                              color: accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (localItems.isNotEmpty)
                    TextButton.icon(
                      onPressed: history.clearAll,
                      icon: const Icon(
                        LucideIcons.trash2,
                        size: 14,
                        color: Colors.redAccent,
                      ),
                      label: const Text(
                        'Clear Local',
                        style: TextStyle(color: Colors.redAccent, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: totalCount == 0
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.bellOff,
                              size: 44,
                              color: subColor.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No recent notifications yet',
                              style: TextStyle(color: subColor, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        children: [
                          for (final dn in directItems)
                            _buildCard(
                              isDark: isDark,
                              badgeText: 'ADMIN MESSAGE',
                              badgeColor: adminColor,
                              timeText: _formatClock(dn.createdAt),
                              title: dn.title,
                              body: dn.message,
                              textColor: textColor,
                              subColor: subColor,
                              highlightUnread: !dn.read,
                            ),
                          for (final ann in announcements)
                            _buildCard(
                              isDark: isDark,
                              badgeText: 'ANNOUNCEMENT',
                              badgeColor: const Color(0xFFF59E0B),
                              timeText: _formatClock(ann.createdAt),
                              title: ann.title,
                              body: ann.message,
                              textColor: textColor,
                              subColor: subColor,
                              onDismiss: () => remote.dismissAnnouncement(ann.id),
                            ),
                          for (final item in localItems)
                            _buildCard(
                              isDark: isDark,
                              badgeText: item.channelName,
                              badgeColor: accentColor,
                              timeText: _formatClock(item.timestamp),
                              title: item.title,
                              body: item.body,
                              textColor: textColor,
                              subColor: subColor,
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            NotificationSettingsScreen(darkMode: isDark),
                      ),
                    );
                  },
                  icon: const Icon(
                    LucideIcons.settings,
                    size: 16,
                    color: accentColor,
                  ),
                  label: const Text(
                    'Notification Controls & Settings',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: accentColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard({
    required bool isDark,
    required String badgeText,
    required Color badgeColor,
    required String timeText,
    required String title,
    required String body,
    required Color textColor,
    required Color subColor,
    bool highlightUnread = false,
    VoidCallback? onDismiss,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlightUnread
              ? badgeColor.withValues(alpha: 0.6)
              : subColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                timeText,
                style: TextStyle(color: subColor, fontSize: 11),
              ),
              if (onDismiss != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onDismiss,
                  child: Icon(LucideIcons.x, size: 14, color: subColor),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              body,
              style: TextStyle(color: subColor, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
