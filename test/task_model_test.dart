import 'package:flutter_test/flutter_test.dart';
import 'package:event_calendar/models/task_model.dart';

void main() {
  test('maps a Supabase task row and its category relation', () {
    final task = TaskModel.fromJson({
      'id': 'task-id',
      'owner_id': 'user-id',
      'title': 'Prepare event',
      'priority': 2,
      'due_at': '2026-11-12T10:30:00+00:00',
      'has_time': true,
      'notify': false,
      'done': true,
      'created_at': '2026-11-01T08:00:00+00:00',
      'category': {'name': 'Work'},
    });

    expect(task.id, 'task-id');
    expect(task.owner, 'user-id');
    expect(task.category, 'Work');
    expect(task.priority, 2);
    expect(task.dueDate, DateTime.parse('2026-11-12T10:30:00+00:00').toLocal());
    expect(task.done, isTrue);
  });
}
