import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'task.dart';
import 'task_form.dart';
import 'task_repository.dart';

/// Por data e horário, com as tarefas sem data no fim.
int comparePending(Task a, Task b) {
  final dueA = a.dueDate, dueB = b.dueDate;
  if (dueA == null && dueB == null) return a.createdAt.compareTo(b.createdAt);
  if (dueA == null) return 1;
  if (dueB == null) return -1;
  final byDue = dueA.compareTo(dueB);
  return byDue != 0 ? byDue : a.createdAt.compareTo(b.createdAt);
}

class ChecklistPage extends StatefulWidget {
  const ChecklistPage({super.key, required this.repository});

  final TaskRepository repository;

  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}

class _ChecklistPageState extends State<ChecklistPage> {
  late final Stream<List<Task>> _tasks = widget.repository.watchAll();

  Future<void> _edit([Task? initial]) async {
    final task = await showTaskForm(context, initial: initial);
    if (task != null) await widget.repository.save(task);
  }

  Future<void> _delete(Task task) async {
    await widget.repository.delete(task.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Tarefa excluída'),
          persist: false,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => unawaited(widget.repository.save(task)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tiger Task')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _edit,
      icon: const Icon(Icons.add),
      label: const Text('Nova tarefa'),
    ),
    body: StreamBuilder<List<Task>>(
      stream: _tasks,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Não foi possível abrir suas tarefas.'),
          );
        }
        final tasks = snapshot.data;
        if (tasks == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (tasks.isEmpty) {
          return const Center(child: Text('Nenhuma tarefa ainda'));
        }
        final pending = tasks.where((t) => !t.isDone).toList()
          ..sort(comparePending);
        final done = tasks.where((t) => t.isDone).toList()
          ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.maxContentWidth,
            ),
            child: ListView(
              // Espaço no fim para o botão não cobrir a última tarefa.
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final task in pending) _tile(task),
                if (done.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMedium),
                    child: Text(
                      'Concluídas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                for (final task in done) _tile(task),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _tile(Task task) {
    final details = [
      if (task.dueDate case final due?) _formatDue(due, task.hasTime),
      if (task.estimatedPomodoros case final count?)
        count == 1 ? '1 pomodoro' : '$count pomodoros',
      if (task.description.isNotEmpty) task.description,
    ].join(' · ');
    return ListTile(
      key: ValueKey(task.id),
      leading: Checkbox(
        value: task.isDone,
        onChanged: (done) =>
            unawaited(widget.repository.setDone(task.id, done ?? false)),
      ),
      title: Text(
        task.title,
        style: task.isDone
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: details.isEmpty ? null : Text(details),
      onTap: () => _edit(task),
      trailing: IconButton(
        tooltip: 'Excluir',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _delete(task),
      ),
    );
  }

  String _formatDue(DateTime due, bool hasTime) {
    final l10n = MaterialLocalizations.of(context);
    final date = l10n.formatCompactDate(due);
    if (!hasTime) return date;
    final time = l10n.formatTimeOfDay(
      TimeOfDay.fromDateTime(due),
      alwaysUse24HourFormat: true,
    );
    return '$date às $time';
  }
}
