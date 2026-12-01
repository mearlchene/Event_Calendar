import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/task_helpers.dart';
import '../widgets/delete_dialog.dart';

class TaskInfoPage extends StatelessWidget {
  final String taskId;
  const TaskInfoPage({super.key, required this.taskId});

  Future<void> _delete(BuildContext context) async {
    final ok = await showDeleteDialog(context);
    if (!ok) return;
    await TaskController.instance.delete(taskId);
    if (!context.mounted) return;
    Navigator.pop(context);
  }

  Widget _row(IconData icon, String label, Widget trailing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.green600),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: AppColors.green900))),
          trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TaskController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final t = c.byId(taskId);
        if (t == null) return const Scaffold(); // just deleted
        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Info'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: () => _delete(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(t.title,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green900)),
              const SizedBox(height: 24),
              _row(Icons.category_outlined, 'Category', Text(t.category)),
              _row(Icons.calendar_today, 'Due Date',
                  Text(t.dueDate == null ? 'No date' : formatDate(t.dueDate!))),
              _row(Icons.access_time, 'Time',
                  Text(t.hasTime && t.dueDate != null ? formatTime(t.dueDate!) : '--')),
              _row(
                Icons.flag,
                'Priority',
                Text(priorityLabel(t.priority),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: priorityColor(t.priority))),
              ),
              _row(
                Icons.notifications_none,
                'Notify me',
                Switch(
                    value: t.notify, onChanged: (v) => c.setNotify(t.id, v)),
              ),
              _row(
                Icons.check_circle_outline,
                'Completed',
                Switch(value: t.done, onChanged: (_) => c.toggleDone(t.id)),
              ),
            ],
          ),
        );
      },
    );
  }
}
