import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../controllers/category_controller.dart';
import '../core/app_colors.dart';
import '../core/task_helpers.dart';
import '../models/task_model.dart';
import '../views/task_info_page.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => TaskInfoPage(taskId: task.id))),
          leading: InkWell(
            onTap: () => TaskController.instance.toggleDone(task.id),
            child: Icon(
              task.done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: AppColors.green600,
            ),
          ),
          title: Text(
            task.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.green900,
              decoration: task.done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(
            task.dueDate != null
                ? '${formatDate(task.dueDate!)} • ${CategoryController.instance.nameFor(task.category)}'
                : CategoryController.instance.nameFor(task.category),
            style: TextStyle(color: AppColors.green700),
          ),
          trailing: Icon(Icons.flag, color: priorityColor(task.priority)),
        ),
      ),
    );
  }
}
