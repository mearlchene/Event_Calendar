import 'package:flutter/material.dart';
import '../controllers/attendance_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/notification_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/task_helpers.dart';
import '../widgets/countdown_card.dart';
import '../widgets/event_card.dart';
import '../widgets/user_avatar.dart';
import 'category_page.dart';
import 'event_details_page.dart';
import 'event_form_page.dart';
import 'events_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';
import 'progress_page.dart';

/// The Home tab: next event, shortcuts, and progress cards.
/// [onGoTo] switches the bottom-bar tab (1 = Tasks, 3 = Attendance).
class HomePage extends StatefulWidget {
  final void Function(int index) onGoTo;
  const HomePage({super.key, required this.onGoTo});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: AppColors.green50,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.green600),
                  const SizedBox(height: 6),
                  Text(label,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.green900)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(String title, String trailing, double value, String footer,
      {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green900)),
              Text(trailing,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.green900)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: AppColors.green100,
            color: AppColors.green600,
          ),
          const SizedBox(height: 8),
          Text(footer, style: TextStyle(color: AppColors.green700)),
        ],
      ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthController.instance.currentUser;
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          EventController.instance,
          TaskController.instance,
          AttendanceController.instance,
          AuthController.instance,
          NotificationController.instance,
        ]),
        builder: (context, _) {
          final tasks = TaskController.instance.tasks;
          final done = tasks.where((t) => t.done).length;
          final pending = tasks.length - done;
          final pct = tasks.isEmpty ? 0.0 : done / tasks.length;
          final ec = EventController.instance;
          final held = ec.myHeld;
          final last = held.isEmpty ? null : held.first;
          final lastCount =
              last == null ? 0 : AttendanceController.instance.countFor(last.id);
          final unread = NotificationController.instance.unreadCount;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good day,',
                            style: TextStyle(color: AppColors.green700)),
                        Text(user?.fullName ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.green800)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifications',
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_outlined,
                          color: AppColors.green600),
                    ),
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const NotificationsPage())),
                  ),
                  IconButton(
                    tooltip: 'Profile',
                    icon: UserAvatar(avatar: user?.avatar ?? 'avatar1', radius: 16),
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ProfilePage())),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              NextEventCard(
                event: ec.next,
                onCreate: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const EventFormPage())),
                onOpen: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => EventDetailsPage(eventId: ec.next!.id))),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _tile(Icons.checklist, 'Tasks', () => widget.onGoTo(1)),
                  _tile(Icons.event, 'Events', () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EventsPage()))),
                  _tile(Icons.how_to_reg, 'Attendance', () => widget.onGoTo(3)),
                  _tile(Icons.category_outlined, 'Categories', () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CategoryPage()))),
                ],
              ),
              if (ec.upcoming.length > 1) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text('Upcoming events',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.green800)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const EventsPage())),
                      child: const Text('See all'),
                    ),
                  ],
                ),
                for (final e in ec.upcoming.skip(1).take(3)) EventCard(event: e),
              ],
              _card('Tasks', '${(pct * 100).round()}%', pct,
                  'Total: ${tasks.length}   Done: $done   Pending: $pending',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ProgressPage()))),
              _card(
                'Last attendance',
                last == null ? '' : '$lastCount attended',
                last == null || lastCount == 0 ? 0 : 1,
                last == null
                    ? 'No event held yet'
                    : '${last.name} · ${formatDate(last.startsAt)}',
              ),
            ],
          );
        },
      ),
    );
  }
}
