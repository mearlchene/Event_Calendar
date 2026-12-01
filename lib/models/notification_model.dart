enum NotificationKind { task, event, attendance }

/// Worked out from tasks and events when needed; never stored.
class AppNotification {
  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime time;

  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
  });
}
