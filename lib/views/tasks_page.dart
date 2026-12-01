import 'package:flutter/material.dart';
import '../controllers/category_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';
import 'category_page.dart';
import 'search_page.dart';

/// The Tasks tab: search, category filter, and the grouped task list.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String _filter = 'All Task';

  List<TaskModel> _apply(List<TaskModel> l, String filter) =>
      filter == 'All Task'
          ? l
          : l
              .where((t) =>
                  CategoryController.instance.nameFor(t.category) == filter)
              .toList();

  List<Widget> _section(String title, List<TaskModel> list) {
    if (list.isEmpty) return [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Text(title,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.green800)),
      ),
      ...list.map((t) => TaskTile(task: t)),
    ];
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment_outlined, size: 72, color: AppColors.green300),
            SizedBox(height: 12),
            Text('Your task box is empty.',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green800)),
            SizedBox(height: 6),
            Text("Once you create a new task you'll see it listed here.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.green700)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([TaskController.instance, CategoryController.instance]),
        builder: (context, _) {
          final cats = ['All Task', ...CategoryController.instance.names];
          // A renamed or deleted category falls back to "All Task".
          final filter = cats.contains(_filter) ? _filter : 'All Task';
          final c = TaskController.instance;
          final today = _apply(c.today, filter);
          final upcoming = _apply(c.upcoming, filter);
          final others = _apply(c.others, filter);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text('Tasks',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.green800)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.category_outlined, color: AppColors.green600),
                      tooltip: 'Manage categories',
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const CategoryPage())),
                    ),
                  ],
                ),
                TextField(
                  readOnly: true,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchPage())),
                  decoration: const InputDecoration(
                      hintText: 'Try to find task...', prefixIcon: Icon(Icons.search)),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: cats
                        .map((name) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(name),
                                selected: filter == name,
                                showCheckmark: false,
                                selectedColor: AppColors.green600,
                                backgroundColor: AppColors.green50,
                                labelStyle: TextStyle(
                                    color: filter == name
                                        ? AppColors.white
                                        : AppColors.green800),
                                onSelected: (_) => setState(() => _filter = name),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: today.isEmpty && upcoming.isEmpty && others.isEmpty
                      ? _empty()
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 24),
                          children: [
                            ..._section('Today task', today),
                            ..._section('Future', upcoming),
                            ..._section('Earlier / No date', others),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
