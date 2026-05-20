// Modelos de datos del dominio.
// Task: representa una tarea de la BD con sus campos y getters de fecha (isOverdue, isDueToday).
// TaskFormData: estado mutable del formulario de creación/edición, con toJson() para la API.
class Task {
  final int id;
  final String title;
  final String? description;
  final String status;    // 'todo' | 'in-progress' | 'done'
  final String priority;  // 'low' | 'medium' | 'high'
  final String? dueDate;  // 'YYYY-MM-DD'
  final String createdAt;
  final String updatedAt;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as int,
        title: j['title'] as String,
        description: j['description'] as String?,
        status: j['status'] as String,
        priority: j['priority'] as String,
        dueDate: j['due_date'] as String?,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'due_date': dueDate,
      };

  Task copyWith({
    String? title,
    String? description,
    String? status,
    String? priority,
    String? dueDate,
  }) =>
      Task(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  DateTime? get dueDateParsed =>
      dueDate != null ? DateTime.tryParse(dueDate!) : null;

  bool get isOverdue {
    if (status == 'done' || dueDate == null) return false;
    final d = dueDateParsed;
    if (d == null) return false;
    final now = DateTime.now();
    return d.isBefore(DateTime(now.year, now.month, now.day));
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final d = dueDateParsed;
    if (d == null) return false;
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }
}

class TaskFormData {
  final String title;
  final String description;
  final String status;
  final String priority;
  final String dueDate;

  const TaskFormData({
    this.title = '',
    this.description = '',
    this.status = 'todo',
    this.priority = 'medium',
    this.dueDate = '',
  });

  TaskFormData copyWith({
    String? title,
    String? description,
    String? status,
    String? priority,
    String? dueDate,
  }) =>
      TaskFormData(
        title: title ?? this.title,
        description: description ?? this.description,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description.isEmpty ? null : description,
        'status': status,
        'priority': priority,
        'due_date': dueDate.isEmpty ? null : dueDate,
      };

  factory TaskFormData.fromTask(Task t) => TaskFormData(
        title: t.title,
        description: t.description ?? '',
        status: t.status,
        priority: t.priority,
        dueDate: t.dueDate ?? '',
      );
}
