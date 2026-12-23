import 'package:drift/drift.dart';

import 'task.dart';
import 'task_repository.dart';

part 'drift_task_repository.g.dart';

@DataClassName('TaskRow')
class TaskRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get hasTime => boolean().withDefault(const Constant(false))();
  IntColumn get estimatedPomodoros => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Marca a exclusão em vez de apagar, para ela poder ser sincronizada.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [TaskRows])
class TaskDatabase extends _$TaskDatabase {
  TaskDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}

class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(QueryExecutor executor) : _db = TaskDatabase(executor);

  final TaskDatabase _db;

  @override
  Stream<List<Task>> watchAll() {
    final query = _db.select(_db.taskRows)
      ..where((row) => row.deletedAt.isNull());
    return query.watch().map((rows) => rows.map(_toTask).toList());
  }

  @override
  Future<void> save(Task task) => _db
      .into(_db.taskRows)
      .insertOnConflictUpdate(
        TaskRowsCompanion(
          id: Value(task.id),
          title: Value(task.title),
          description: Value(task.description),
          dueDate: Value(task.dueDate),
          hasTime: Value(task.hasTime),
          estimatedPomodoros: Value(task.estimatedPomodoros),
          createdAt: Value(task.createdAt),
          updatedAt: Value(task.updatedAt),
          completedAt: Value(task.completedAt),
          deletedAt: const Value(null),
        ),
      );

  @override
  Future<void> setDone(String id, bool done) {
    final now = DateTime.now();
    return _update(
      id,
      TaskRowsCompanion(
        completedAt: Value(done ? now : null),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> delete(String id) {
    final now = DateTime.now();
    return _update(
      id,
      TaskRowsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> close() => _db.close();

  Future<void> _update(String id, TaskRowsCompanion changes) async {
    final query = _db.update(_db.taskRows)..where((row) => row.id.equals(id));
    await query.write(changes);
  }

  Task _toTask(TaskRow row) => Task(
    id: row.id,
    title: row.title,
    description: row.description,
    dueDate: row.dueDate,
    hasTime: row.hasTime,
    estimatedPomodoros: row.estimatedPomodoros,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    completedAt: row.completedAt,
  );
}
