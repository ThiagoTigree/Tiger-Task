import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiger_task/tasks/drift_task_repository.dart';
import 'package:tiger_task/tasks/task.dart';

void main() {
  late Directory dir;
  late DriftTaskRepository repo;

  DriftTaskRepository open() =>
      DriftTaskRepository(NativeDatabase(File('${dir.path}/tarefas.sqlite')));

  Task sample({String id = 'a', String title = 'Estudar redes'}) => Task(
    id: id,
    title: title,
    description: 'Capítulo 3',
    dueDate: DateTime(2026, 12, 24, 14, 30),
    hasTime: true,
    estimatedPomodoros: 4,
    createdAt: DateTime(2026, 12, 23, 10),
    updatedAt: DateTime(2026, 12, 23, 10),
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync('tiger_task_test');
    repo = open();
  });

  tearDown(() async {
    await repo.close();
    dir.deleteSync(recursive: true);
  });

  test('salva e devolve todos os campos', () async {
    await repo.save(sample());
    final task = (await repo.watchAll().first).single;
    expect(task.id, 'a');
    expect(task.title, 'Estudar redes');
    expect(task.description, 'Capítulo 3');
    expect(task.dueDate, DateTime(2026, 12, 24, 14, 30));
    expect(task.hasTime, isTrue);
    expect(task.estimatedPomodoros, 4);
    expect(task.createdAt, DateTime(2026, 12, 23, 10));
    expect(task.isDone, isFalse);
  });

  test('tarefas continuam após reabrir o banco', () async {
    await repo.save(sample());
    await repo.close();
    repo = open();
    expect((await repo.watchAll().first).single.title, 'Estudar redes');
  });

  test('concluir preenche completedAt e reabrir limpa', () async {
    await repo.save(sample());
    await repo.setDone('a', true);
    expect((await repo.watchAll().first).single.completedAt, isNotNull);
    await repo.setDone('a', false);
    expect((await repo.watchAll().first).single.completedAt, isNull);
  });

  test('excluída não aparece em watchAll e salvar de novo restaura', () async {
    await repo.save(sample());
    await repo.delete('a');
    expect(await repo.watchAll().first, isEmpty);
    await repo.save(sample());
    expect(await repo.watchAll().first, hasLength(1));
  });

  test('salvar com id existente atualiza em vez de duplicar', () async {
    await repo.save(sample());
    await repo.save(sample(title: 'Estudar Linux'));
    expect((await repo.watchAll().first).single.title, 'Estudar Linux');
  });
}
