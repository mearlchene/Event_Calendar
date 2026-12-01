/// MODEL: one task. Plain data only.
class TaskModel {
  final String id;
  final String owner; // username of the account that owns this task
  final String title;
  final String category;
  final int priority; // 0 low, 1 medium, 2 high
  final DateTime? dueDate;
  final bool hasTime; // true if the user picked a time too
  final bool notify;
  final bool done;
  final DateTime createdAt;
  final DateTime? completedAt; // when it was marked done

  const TaskModel({
    required this.id,
    required this.owner,
    required this.title,
    required this.category,
    required this.priority,
    required this.createdAt,
    this.dueDate,
    this.hasTime = false,
    this.notify = false,
    this.done = false,
    this.completedAt,
  });

  TaskModel copyWith({
    bool? notify,
    bool? done,
    String? category,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) =>
      TaskModel(
        id: id,
        owner: owner,
        title: title,
        category: category ?? this.category,
        priority: priority,
        createdAt: createdAt,
        dueDate: dueDate,
        hasTime: hasTime,
        notify: notify ?? this.notify,
        done: done ?? this.done,
        completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner': owner,
        'title': title,
        'category': category,
        'priority': priority,
        'dueDate': dueDate?.toIso8601String(),
        'hasTime': hasTime,
        'notify': notify,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TaskModel.fromJson(Map<String, dynamic> j) => TaskModel(
        id: j['id'] as String,
        owner: (j['owner'] as String?) ?? (j['owner_id'] as String?) ?? '',
        title: (j['title'] as String?) ?? '',
        category: j['category'] is Map
            ? (((j['category'] as Map)['name'] as String?) ?? '')
            : ((j['category'] as String?) ?? (j['category_id'] as String?) ?? ''),
        priority: (j['priority'] as num?)?.toInt() ?? 0,
        dueDate: j['dueDate'] == null && j['due_at'] == null
            ? null
            : DateTime.parse((j['dueDate'] ?? j['due_at']) as String).toLocal(),
        hasTime: (j['hasTime'] as bool?) ?? (j['has_time'] as bool?) ?? false,
        notify: (j['notify'] as bool?) ?? false,
        done: (j['done'] as bool?) ?? false,
        createdAt: DateTime.parse(
          (j['createdAt'] ?? j['created_at']) as String,
        ).toLocal(),
        completedAt: j['completedAt'] == null && j['completed_at'] == null
            ? null
            : DateTime.parse(
                (j['completedAt'] ?? j['completed_at']) as String,
              ).toLocal(),
      );
}
