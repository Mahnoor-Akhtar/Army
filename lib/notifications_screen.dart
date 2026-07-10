import 'package:flutter/material.dart';
import 'mock_data.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late MockDataManager _manager;

  @override
  void initState() {
    super.initState();
    _manager = MockDataManager();
    _manager.addListener(_updateState);
  }

  @override
  void dispose() {
    _manager.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    final list = _manager.notifications;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: const Text('System Notifications', style: TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          if (list.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.mark_chat_read_outlined, color: Colors.white),
              onPressed: () {
                _manager.markAllNotificationsRead();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All notifications marked as read.'), backgroundColor: Color(0xFF0C5A32)),
                );
              },
              tooltip: 'Mark all as read',
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              onPressed: () {
                _manager.clearNotifications();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications cleared.'), backgroundColor: Colors.redAccent),
                );
              },
              tooltip: 'Clear notifications',
            ),
          ]
        ],
      ),
      body: list.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 64, color: accentColor.withOpacity(0.4)),
                  const SizedBox(height: 16),
                  Text('No active notifications', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('Everything is up to date.', style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 12)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: list.length,
              itemBuilder: (context, idx) {
                final notif = list[idx];
                final isRead = notif['read'] == true;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isRead ? cardBorder : accentColor.withOpacity(0.4),
                        width: isRead ? 1.0 : 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Unread Dot indicator
                        if (!isRead)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, right: 10.0),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                            ),
                          )
                        else
                          const SizedBox(width: 8),
                        
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notif['message'] ?? '',
                                style: TextStyle(
                                  color: textThemeColor,
                                  fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                notif['time'] ?? '',
                                style: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
