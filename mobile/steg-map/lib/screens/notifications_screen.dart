import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/mobile_notification.dart';
import '../state/auth_controller.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<MobileNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<MobileNotification>> _load() {
    return context.read<AuthController>().apiClient.fetchNotifications();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<MobileNotification>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error: ${snapshot.error}'),
                ),
              ],
            );
          }

          final notifications = snapshot.data ?? <MobileNotification>[];

          if (notifications.isEmpty) {
            return ListView(
              children: const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No notifications yet.'),
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final item = notifications[index];
              final when = item.assignedAt != null
                  ? DateFormat('yyyy-MM-dd HH:mm').format(item.assignedAt!)
                  : '-';

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(item.title ?? 'Notification'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.message ?? '-'),
                      const SizedBox(height: 4),
                      Text('Mission: ${item.missionId ?? '-'} | Ref: ${item.reference ?? '-'}'),
                      Text('At: $when'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
