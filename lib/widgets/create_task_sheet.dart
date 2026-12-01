import 'package:flutter/material.dart';

import '../controllers/category_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/task_helpers.dart';

/// Opens the "Create Task" bottom sheet.
Future<void> showCreateTaskSheet(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => CreateTaskSheet(initialDate: initialDate),
  );
}

class CreateTaskSheet extends StatefulWidget {
  final DateTime? initialDate;
  const CreateTaskSheet({super.key, this.initialDate});

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _title = TextEditingController();
  late String _category = CategoryController.instance.categories.first.id;
  int _priority = 0;
  DateTime? _date;
  TimeOfDay? _time;
  bool _notify = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _add() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a task');
      return;
    }
    DateTime? due;
    if (_date != null || _time != null) {
      final base = _date ?? DateTime.now();
      due = DateTime(
        base.year,
        base.month,
        base.day,
        _time?.hour ?? 0,
        _time?.minute ?? 0,
      );
    }
    await TaskController.instance.add(
      title: _title.text,
      category: _category,
      priority: _priority,
      dueDate: due,
      hasTime: _time != null,
      notify: _notify,
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final small = OutlinedButton.styleFrom(minimumSize: const Size(0, 44));
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Task',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.green800,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: true,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Input new task here...',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<String>(
                  value: _category,
                  underline: const SizedBox.shrink(),
                  items: CategoryController.instance.categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                IconButton(
                  tooltip: 'Priority: ${priorityLabel(_priority)}',
                  icon: Icon(Icons.flag, color: priorityColor(_priority)),
                  onPressed: () =>
                      setState(() => _priority = (_priority + 1) % 3),
                ),
                OutlinedButton.icon(
                  style: small,
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(_date == null ? 'Date' : formatDate(_date!)),
                ),
                OutlinedButton.icon(
                  style: small,
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_time == null ? 'Time' : _time!.format(context)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Notify me'),
              subtitle: const Text('Show a reminder before this task is due'),
              value: _notify,
              onChanged: (value) => setState(() => _notify = value),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _add, child: const Text('Add New task')),
          ],
        ),
      ),
    );
  }
}
