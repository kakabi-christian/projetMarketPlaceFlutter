import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  final int currentUserId;

  const NotificationsScreen({Key? key, required this.currentUserId})
    : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    final notifs = await NotificationService.getNotifications(
      widget.currentUserId,
    );
    setState(() {
      _notifications = notifs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF6366F1),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? Center(
              child: Text(
                'Aucune notification pour le moment',
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _notifications.length,
                itemBuilder: (context, i) {
                  final n = _notifications[i];
                  return ListTile(
                    leading: Icon(
                      n.isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: n.isRead ? Colors.grey : const Color(0xFF6366F1),
                    ),
                    title: Text(n.title),
                    subtitle: Text(n.body),
                    trailing: Text(
                      '${n.createdAt.toLocal()}'.split(' ')[0],
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    onTap: () async {
                      if (!n.isRead) {
                        final ok = await NotificationService.markAsRead(n.id);
                        if (ok) _loadNotifications();
                      }
                    },
                  );
                },
              ),
            ),
    );
  }
}
