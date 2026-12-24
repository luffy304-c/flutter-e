import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/tasks/tasks_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/study_task.dart';
import '../utils/messages.dart';
import '../utils/task_labels.dart';
import '../utils/validators.dart';
import '../widgets/busy_button.dart';

/// Создание и редактирование задачи. Одна форма на оба случая.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialDay});

  /// null — создаём новую.
  final StudyTask? task;
  final DateTime? initialDay;

  static void open(BuildContext context, {StudyTask? task, DateTime? day}) {
    final cubit = context.read<TasksCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: TaskFormScreen(task: task, initialDay: day),
        ),
      ),
    );
  }

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _subject = TextEditingController(text: widget.task?.subject);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late TaskType _type = widget.task?.type ?? TaskType.homework;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  late DateTime _deadline = widget.task?.deadline ?? _defaultDeadline();

  bool _isSaving = false;
  bool _showDeadlineError = false;

  /// По умолчанию конец выбранного дня, а без него — конец завтрашнего.
  DateTime _defaultDeadline() {
    final now = DateTime.now();
    final day = widget.initialDay ?? DateTime(now.year, now.month, now.day + 1);
    return DateTime(day.year, day.month, day.day, 23, 59);
  }

  bool get _isDeadlineInvalid {
    // Старую просроченную задачу можно править, не меняя срок.
    final isUnchanged = widget.task?.deadline == _deadline;
    return !isUnchanged && _deadline.isBefore(DateTime.now());
  }

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = _deadline.isBefore(now) ? _deadline : now;
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: first,
      lastDate: DateTime(now.year + 3, 12, 31),
    );
    if (date == null) return;
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        _deadline.hour,
        _deadline.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null) return;
    setState(() {
      _deadline = DateTime(
        _deadline.year,
        _deadline.month,
        _deadline.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final isFormValid = _formKey.currentState!.validate();
    setState(() => _showDeadlineError = true);
    if (!isFormValid || _isDeadlineInvalid) return;

    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TasksCubit>();
    final task = StudyTask(
      id: widget.task?.id ?? '',
      title: _title.text.trim(),
      subject: _subject.text.trim(),
      description: _description.text.trim(),
      type: _type,
      priority: _priority,
      deadline: _deadline,
      isDone: widget.task?.isDone ?? false,
    );

    setState(() => _isSaving = true);
    final isSaved = await cubit.save(task);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (isSaved) {
      Navigator.of(context).pop();
      showMessage(context, l10n.taskSaved);
    } else {
      // Введённое остаётся на экране, можно нажать «Сохранить» ещё раз.
      showMessage(context, cubit.state.failure?.message(l10n) ?? l10n.retry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? l10n.newTask : l10n.editTask),
      ),
      body: Form(
        key: _formKey,
        // Не ListView: он убирает из памяти поля, уехавшие за экран,
        // и проверка формы их пропускает.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _title,
                autofocus: widget.task == null,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.taskTitle,
                  counterText: '',
                ),
                validator: (value) => Validators.required(value, l10n),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subject,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.subject,
                  counterText: '',
                ),
                validator: (value) => Validators.required(value, l10n),
              ),
              const SizedBox(height: 24),
              _Label(l10n.deadline),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(
                        DateFormat.yMMMd(languageCode).format(_deadline),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Text(DateFormat.Hm().format(_deadline)),
                      onPressed: _pickTime,
                    ),
                  ),
                ],
              ),
              if (_showDeadlineError && _isDeadlineInvalid)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    l10n.validationDeadlinePast,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              _Label(l10n.taskType),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final type in TaskType.values)
                    ChoiceChip(
                      label: Text(type.label(l10n)),
                      selected: _type == type,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _Label(l10n.priority),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TaskPriority>(
                  showSelectedIcon: false,
                  segments: [
                    for (final priority in TaskPriority.values)
                      ButtonSegment(
                        value: priority,
                        label: Text(priority.label(l10n)),
                      ),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (selection) =>
                      setState(() => _priority = selection.first),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _description,
                minLines: 3,
                maxLines: 8,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.description,
                  alignLabelWithHint: true,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 24),
              BusyButton(label: l10n.save, isBusy: _isSaving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
