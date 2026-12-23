/// Uma tarefa criada pelo usuário.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.hasTime = false,
    this.estimatedPomodoros,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;

  /// Dia da tarefa. A hora só vale quando [hasTime] é verdadeiro.
  final DateTime? dueDate;
  final bool hasTime;
  final int? estimatedPomodoros;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  bool get isDone => completedAt != null;
}
