enum TaskStatus { todo, inProgress, done }

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final String? blockedById;
  final bool isRecurring;
  final String recurrenceType;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.status = TaskStatus.todo,
    this.blockedById,
    this.isRecurring = false,
    this.recurrenceType = 'None',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.index,
      'blockedById': blockedById,
      'isRecurring': isRecurring,
      'recurrenceType': recurrenceType,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      dueDate: DateTime.parse(map['dueDate']),
      status: TaskStatus.values[map['status'] ?? 0],
      blockedById: map['blockedById'],
      isRecurring: map['isRecurring'] ?? false,
      recurrenceType: map['recurrenceType'] ?? 'None',
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedById,
    bool? isRecurring,
    String? recurrenceType,
    bool clearBlockedById = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedById ? null : (blockedById ?? this.blockedById),
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceType: recurrenceType ?? this.recurrenceType,
    );
  }
}
