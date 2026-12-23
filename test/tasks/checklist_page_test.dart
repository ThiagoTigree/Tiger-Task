import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiger_task/app.dart';
import 'package:tiger_task/tasks/checklist_page.dart';
import 'package:tiger_task/tasks/task.dart';
import 'package:tiger_task/tasks/task_form.dart';
import 'package:tiger_task/tasks/task_repository.dart';

class MemoryRepository implements TaskRepository {
  final tasks = <String, Task>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Task>> watchAll() async* {
    yield tasks.values.toList();
    yield* _changes.stream.map((_) => tasks.values.toList());
  }

  @override
  Future<void> save(Task task) async {
    tasks[task.id] = task;
    _changes.add(null);
  }

  @override
  Future<void> setDone(String id, bool done) async {
    final t = tasks[id]!;
    await save(
      Task(
        id: t.id,
        title: t.title,
        description: t.description,
        dueDate: t.dueDate,
        hasTime: t.hasTime,
        estimatedPomodoros: t.estimatedPomodoros,
        createdAt: t.createdAt,
        updatedAt: t.updatedAt,
        completedAt: done ? DateTime(2026) : null,
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    tasks.remove(id);
    _changes.add(null);
  }
}

void main() {
  late MemoryRepository repo;

  setUp(() => repo = MemoryRepository());

  Task task(String title) => Task(
    id: title,
    title: title,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(TigerTaskApp(repository: repo));
    await tester.pumpAndSettle();
  }

  final titleField = find.byKey(const Key('campo-titulo'));

  testWidgets('cria tarefa só com título', (tester) async {
    await open(tester);
    expect(find.text('Nenhuma tarefa ainda'), findsOneWidget);
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    await tester.enterText(titleField, '  Estudar redes ');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(repo.tasks.values.single.title, 'Estudar redes');
    expect(find.text('Estudar redes'), findsOneWidget);
  });

  testWidgets('título só com espaços avisa e não salva', (tester) async {
    await open(tester);
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    await tester.enterText(titleField, '   ');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Digite um título'), findsOneWidget);
    expect(repo.tasks, isEmpty);
  });

  test('horário sem data usa a data de hoje', () {
    expect(
      combineDue(
        date: null,
        time: const TimeOfDay(hour: 14, minute: 30),
        now: DateTime(2026, 12, 23, 9),
      ),
      DateTime(2026, 12, 23, 14, 30),
    );
  });

  testWidgets('marcar move para Concluídas e desmarcar volta', (tester) async {
    repo.tasks['Ler'] = task('Ler');
    await open(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(repo.tasks['Ler']!.isDone, isTrue);
    expect(find.text('Concluídas'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(repo.tasks['Ler']!.isDone, isFalse);
    expect(find.text('Concluídas'), findsNothing);
  });

  testWidgets('editar altera a tarefa existente', (tester) async {
    repo.tasks['Ler'] = task('Ler');
    await open(tester);
    await tester.tap(find.text('Ler'));
    await tester.pumpAndSettle();
    await tester.enterText(titleField, 'Ler livro');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(repo.tasks.keys, ['Ler']);
    expect(repo.tasks['Ler']!.title, 'Ler livro');
  });

  testWidgets('excluir e desfazer restaura a tarefa', (tester) async {
    repo.tasks['Ler'] = task('Ler');
    await open(tester);
    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    expect(repo.tasks, isEmpty);
    expect(find.text('Tarefa excluída'), findsOneWidget);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('Ler'), findsOneWidget);
  });

  testWidgets('título de 300 caracteres não estoura em 320x640', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo.tasks['x'] = task('a' * 300);
    await open(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('pendentes por data, sem data no fim', () {
    Task due(String id, DateTime? d) => Task(
      id: id,
      title: id,
      dueDate: d,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final list = [
      due('sem', null),
      due('depois', DateTime(2026, 2)),
      due('antes', DateTime(2026, 1)),
    ]..sort(comparePending);
    expect(list.map((t) => t.id), ['antes', 'depois', 'sem']);
  });
}
