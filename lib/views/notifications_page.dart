import 'package:flutter/material.dart';
import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/notification_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../models/notification_model.dart';

/// Task reminders and event alerts, with unread marks.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  IconData _icon(NotificationKind k) {
    switch (k) {
      case NotificationKind.task:
        return Icons.checklist;
      case NotificationKind.event:
        return Icons.event;
      case NotificationKind.attendance:
        return Icons.how_to_reg;
    }
  }

  Widget _tile(AppNotification n, bool unread) {
    final nc = NotificationController.instance;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.green50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: unread ? BorderSide.none : BorderSide(color: AppColors.green100),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => nc.markRead(n.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: unread ? AppColors.green600 : AppColors.green100,
                  foregroundColor: unread ? AppColors.white : AppColors.green800,
                  child: Icon(_icon(n.kind), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unread ? '${n.title} •' : n.title,
                          style: TextStyle(
                              fontWeight: unread ? FontWeight.bold : FontWeight.w600,
                              color: AppColors.green900)),
                      const SizedBox(height: 2),
                      Text(n.body, style: TextStyle(color: AppColors.green700)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(relativeLabel(n.time),
                    style: TextStyle(fontSize: 12, color: AppColors.green700)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String t) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(t.toUpperCase(),
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppColors.green700)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.white),
            onPressed: NotificationController.instance.markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          NotificationController.instance,
          TaskController.instance,
          EventController.instance,
          AttendanceController.instance,
          SettingsController.instance,
        ]),
        builder: (context, _) {
          final nc = NotificationController.instance;
          final all = nc.items;
          final fresh = all.where((n) => !nc.isRead(n.id)).toList();
          final older = all.where((n) => nc.isRead(n.id)).toList();
          if (all.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none, size: 64, color: AppColors.green300),
                    SizedBox(height: 8),
                    Text("You're all caught up.",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green800)),
                    SizedBox(height: 6),
                    Text(
                        'Turn on "Notify me" for a task, or create an event, and reminders show up here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.green700)),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (fresh.isNotEmpty) _heading('New'),
              for (final n in fresh) _tile(n, true),
              if (older.isNotEmpty) _heading('Earlier'),
              for (final n in older) _tile(n, false),
            ],
          );
        },
      ),
    );
  }
}
