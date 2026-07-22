enum Priority { low, medium, high }

/// Stored in the `tasks` table in Supabase.
class TaskItem {
  final String id;
  String title;
  String subject;
  DateTime dueDate;
  bool completed;
  Priority priority;

  TaskItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    this.completed = false,
    this.priority = Priority.medium,
  });

  bool get isOverdue => !completed && dueDate.isBefore(DateTime.now());

  bool get isDueSoon =>
      !completed &&
      dueDate.isAfter(DateTime.now()) &&
      dueDate.difference(DateTime.now()).inHours <= 48;

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'title': title,
        'subject': subject,
        'due_date': dueDate.toIso8601String(),
        'completed': completed,
        'priority': priority.name,
      };

  factory TaskItem.fromMap(Map<String, dynamic> map) => TaskItem(
        id: map['id'].toString(),
        title: map['title'] ?? '',
        subject: map['subject'] ?? '',
        dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']).toLocal() : DateTime.now(),
        completed: map['completed'] ?? false,
        priority: Priority.values.firstWhere(
          (p) => p.name == map['priority'],
          orElse: () => Priority.medium,
        ),
      );
}
