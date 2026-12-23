import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../theme/app_theme.dart';
import 'task.dart';

/// Junta dia e hora. Hora sem dia vale para hoje.
DateTime? combineDue({
  required DateTime? date,
  required TimeOfDay? time,
  required DateTime now,
}) {
  if (date == null && time == null) return null;
  final day = date ?? now;
  return DateTime(
    day.year,
    day.month,
    day.day,
    time?.hour ?? 0,
    time?.minute ?? 0,
  );
}

/// Abre o formulário e devolve a tarefa preenchida, ou nulo se cancelar.
Future<Task?> showTaskForm(BuildContext context, {Task? initial}) =>
    showDialog<Task>(
      context: context,
      builder: (_) => _TaskForm(initial: initial),
    );

class _TaskForm extends StatefulWidget {
  const _TaskForm({this.initial});

  final Task? initial;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late final _pomodoros = TextEditingController(
    text: widget.initial?.estimatedPomodoros?.toString(),
  );
  late DateTime? _date = widget.initial?.dueDate;
  late TimeOfDay? _time = (widget.initial?.hasTime ?? false)
      ? TimeOfDay.fromDateTime(widget.initial!.dueDate!)
      : null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _pomodoros.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final initial = widget.initial;
    Navigator.pop(
      context,
      Task(
        id: initial?.id ?? const Uuid().v4(),
        title: _title.text.trim(),
        description: _description.text.trim(),
        dueDate: combineDue(date: _date, time: _time, now: now),
        hasTime: _time != null,
        estimatedPomodoros: int.tryParse(_pomodoros.text),
        createdAt: initial?.createdAt ?? now,
        updatedAt: now,
        completedAt: initial?.completedAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.initial == null ? 'Nova tarefa' : 'Editar tarefa'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppTheme.spaceMedium,
            children: [
              TextFormField(
                key: const Key('campo-titulo'),
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Título'),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Digite um título' : null,
              ),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(
                  labelText: 'Descrição (opcional)',
                ),
                minLines: 1,
                maxLines: 4,
              ),
              Wrap(
                spacing: AppTheme.spaceSmall,
                runSpacing: AppTheme.spaceSmall,
                children: [
                  InputChip(
                    avatar: const Icon(Icons.event),
                    label: Text(
                      _date == null ? 'Data' : l10n.formatCompactDate(_date!),
                    ),
                    onPressed: _pickDate,
                    onDeleted: _date == null
                        ? null
                        : () => setState(() => _date = null),
                  ),
                  InputChip(
                    avatar: const Icon(Icons.schedule),
                    label: Text(
                      _time == null
                          ? 'Horário'
                          : l10n.formatTimeOfDay(
                              _time!,
                              alwaysUse24HourFormat: true,
                            ),
                    ),
                    onPressed: _pickTime,
                    onDeleted: _time == null
                        ? null
                        : () => setState(() => _time = null),
                  ),
                ],
              ),
              TextFormField(
                controller: _pomodoros,
                decoration: const InputDecoration(
                  labelText: 'Pomodoros estimados (opcional)',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                validator: (value) =>
                    int.tryParse(value ?? '') == 0 ? 'Use 1 ou mais' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Salvar')),
      ],
    );
  }
}
