import 'package:flutter/material.dart';

import '../controllers/category_controller.dart';
import '../controllers/settings_controller.dart';
import '../core/app_colors.dart';
import '../widgets/create_task_sheet.dart';
import 'attendance_page.dart';
import 'calendar_page.dart';
import 'home_page.dart';
import 'tasks_page.dart';

/// Bottom navigation: Home, Tasks, (+), Calendar, Attendance.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _goTo(int i) => setState(() => _index = i);

  List<Widget> get _pages => [
    HomePage(onGoTo: _goTo),
    const TasksPage(),
    const CalendarPage(),
    const AttendancePage(),
  ];

  @override
  void initState() {
    super.initState();
    // New accounts get the default categories the first time they get here.
    CategoryController.instance.ensureDefaults();
  }

  Widget _item(int i, IconData icon, String label) {
    final selected = _index == i;
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
    return InkWell(
      onTap: () => _goTo(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsController.instance,
      builder: (context, _) => Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.green600,
          foregroundColor: AppColors.white,
          shape: const CircleBorder(),
          tooltip: 'New task',
          onPressed: () => showCreateTaskSheet(context),
          child: const Icon(Icons.add),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          color: Theme.of(context).colorScheme.surface,
          shape: const CircularNotchedRectangle(),
          notchMargin: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _item(0, Icons.home_outlined, 'Home'),
              _item(1, Icons.checklist, 'Tasks'),
              const SizedBox(width: 48),
              _item(2, Icons.calendar_month_outlined, 'Calendar'),
              _item(3, Icons.how_to_reg_outlined, 'Attendance'),
            ],
          ),
        ),
      ),
    );
  }
}
