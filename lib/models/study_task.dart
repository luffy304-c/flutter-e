import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum TaskType { homework, lab, project, exam, other }

enum TaskPriority { low, medium, high }

/// Учебная задача — основная сущность приложения.
class StudyTask extends Equatable {
  const StudyTask({
    this.id = '',
    required this.title,
    required this.subject,
    this.description = '',
    this.type = TaskType.homework,
    this.priority = TaskPriority.medium,
    required this.deadline,
    this.isDone = false,
  });

  /// Пустой id означает, что задачи ещё нет в базе.
  final String id;
  final String title;
  final String subject;
  final String description;
  final TaskType type;
  final TaskPriority priority;
  final DateTime deadline;
  final bool isDone;

  factory StudyTask.fromFirestore(String id, Map<String, dynamic> data) {
    final deadline = data['deadline'];
    return StudyTask(
      id: id,
      title: data['title'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      description: data['description'] as String? ?? '',
      // Неизвестное значение не роняет приложение, а заменяется запасным.
      type: TaskType.values.asNameMap()[data['type']] ?? TaskType.other,
      priority:
          TaskPriority.values.asNameMap()[data['priority']] ??
          TaskPriority.medium,
      deadline: deadline is Timestamp ? deadline.toDate() : DateTime.now(),
      isDone: data['isDone'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'subject': subject,
      'description': description,
      'type': type.name,
      'priority': priority.name,
      'deadline': Timestamp.fromDate(deadline),
      'isDone': isDone,
    };
  }

  StudyTask copyWith({
    String? id,
    String? title,
    String? subject,
    String? description,
    TaskType? type,
    TaskPriority? priority,
    DateTime? deadline,
    bool? isDone,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    subject,
    description,
    type,
    priority,
    deadline,
    isDone,
  ];
}
