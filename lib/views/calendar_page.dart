import 'package:flutter/material.dart';

import '../controllers/event_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/philippine_holidays.dart';
import '../core/task_helpers.dart';
import '../widgets/create_task_sheet.dart';
import '../widgets/event_card.dart';
import '../widgets/task_tile.dart';

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// Monthly calendar. Days with tasks or events have a dot; tap a day to see
/// its events and tasks.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = _dateOnly(DateTime.now());

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _shiftMonth(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  void _goToday() => setState(() {
    final t = DateTime.now();
    _month = DateTime(t.year, t.month);
    _selected = _dateOnly(t);
  });

  Widget _cell(
    int day,
    int daysInMonth,
    Set<int> marked,
    Map<DateTime, String> holidays,
    DateTime today,
  ) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 48);
    final date = DateTime(_month.year, _month.month, day);
    final selected = sameDay(date, _selected);
    final isToday = sameDay(date, today);
    final has = marked.contains(_key(date));
    final holiday = holidays[date];
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${weekdayShort(date)} $day ${_monthNames[date.month - 1]}${holiday == null ? '' : ', $holiday'}${has ? ', has items' : ''}',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => setState(() => _selected = date),
        child: SizedBox(
          height: 48,
          child: Center(
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.green600 : null,
                border: isToday && !selected
                    ? Border.all(color: AppColors.green600, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      color: selected ? AppColors.white : AppColors.green900,
                    ),
                  ),
                  if (has || holiday != null)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: holiday != null
                            ? (selected
                                  ? Colors.amberAccent
                                  : Colors.deepOrange)
                            : (selected ? AppColors.white : AppColors.green600),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(Set<int> marked, Map<DateTime, String> holidays) {
    final first = DateTime(_month.year, _month.month, 1);
    final offset = first.weekday % 7; // Sunday = 0
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((offset + days) / 7).ceil();
    final today = DateTime.now();
    return Column(
      children: [
        Row(
          children: [
            for (final l in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.green700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _cell(
                    r * 7 + c - offset + 1,
                    days,
                    marked,
                    holidays,
                    today,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickMonthYear() async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthYearPicker(initialMonth: _month),
    );
    if (selected == null || !mounted) return;
    final maxDay = DateTime(selected.year, selected.month + 1, 0).day;
    setState(() {
      _month = selected;
      _selected = DateTime(
        selected.year,
        selected.month,
        _selected.day.clamp(1, maxDay).toInt(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          TaskController.instance,
          EventController.instance,
        ]),
        builder: (context, _) {
          final tasks = TaskController.instance.tasks;
          final events = EventController.instance.events;
          final holidays = philippineHolidays(_month.year);
          final marked = <int>{
            for (final t in tasks)
              if (t.dueDate != null) _key(t.dueDate!),
            for (final e in events) _key(e.startsAt),
            for (final date in holidays.keys) _key(date),
          };
          final selectedHoliday =
              holidays[DateTime(
                _selected.year,
                _selected.month,
                _selected.day,
              )];
          final dayEvents = events
              .where((e) => sameDay(e.startsAt, _selected))
              .toList();
          final dayTasks = tasks
              .where((t) => t.dueDate != null && sameDay(t.dueDate!, _selected))
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Calendar',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.green800,
                      ),
                    ),
                  ),
                  TextButton(onPressed: _goToday, child: const Text('Today')),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Previous month',
                    onPressed: () => _shiftMonth(-1),
                  ),
                  TextButton(
                    onPressed: _pickMonthYear,
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_monthNames[_month.month - 1]} ${_month.year}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Next month',
                    onPressed: () => _shiftMonth(1),
                  ),
                ],
              ),
              _grid(marked, holidays),
              const SizedBox(height: 16),
              Text(
                '${weekdayShort(_selected)}, ${formatDate(_selected)}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green800,
                ),
              ),
              if (selectedHoliday != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.celebration_outlined,
                    color: Colors.deepOrange,
                  ),
                  title: Text(selectedHoliday),
                  subtitle: const Text('Philippine holiday'),
                ),
              const SizedBox(height: 8),
              if (dayEvents.isEmpty &&
                  dayTasks.isEmpty &&
                  selectedHoliday == null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Nothing planned for this day.',
                    style: TextStyle(color: AppColors.green700),
                  ),
                ),
              for (final e in dayEvents) EventCard(event: e),
              for (final t in dayTasks) TaskTile(task: t),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () =>
                    showCreateTaskSheet(context, initialDate: _selected),
                icon: const Icon(Icons.add),
                label: const Text('Add task for this day'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthYearPicker extends StatefulWidget {
  final DateTime initialMonth;
  const _MonthYearPicker({required this.initialMonth});

  @override
  State<_MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<_MonthYearPicker> {
  late int _year = widget.initialMonth.year;
  late int _month = widget.initialMonth.month;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose month and year'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _year,
              decoration: const InputDecoration(labelText: 'Year'),
              isExpanded: true,
              items: [
                for (var year = 1900; year <= 2100; year++)
                  DropdownMenuItem(value: year, child: Text('$year')),
              ],
              onChanged: (year) {
                if (year != null) setState(() => _year = year);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _month,
              decoration: const InputDecoration(labelText: 'Month'),
              isExpanded: true,
              items: [
                for (var month = 1; month <= _monthNames.length; month++)
                  DropdownMenuItem(
                    value: month,
                    child: Text(_monthNames[month - 1]),
                  ),
              ],
              onChanged: (month) {
                if (month != null) setState(() => _month = month);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
          child: const Text('Go'),
        ),
      ],
    );
  }
}
