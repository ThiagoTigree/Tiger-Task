import 'task.dart';

/// Onde as tarefas ficam guardadas. As telas só conhecem esta interface.
abstract interface class TaskRepository {
  Stream<List<Task>> watchAll();

  /// Cria a tarefa ou atualiza a que já existe com o mesmo id.
  Future<void> save(Task task);

  Future<void> setDone(String id, bool done);

  Future<void> delete(String id);
}
