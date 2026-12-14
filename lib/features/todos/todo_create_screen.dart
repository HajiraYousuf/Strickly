
import 'package:flutter/material.dart';

class TodoItem {
  String id;
  String title;
  String notes;
  String category;
  String priority;
  String frequency;
  String unit;
  int current;
  int goal;
  bool oneTime;
  bool smartReminders;
  bool completed;
  DateTime createdAt;
  List<String> subtasks;
  List<bool> subtaskDone;

  TodoItem({
    required this.id,
    required this.title,
    this.notes = '',
    this.category = 'General',
    this.priority = 'None',
    this.frequency = 'Daily',
    this.unit = '',
    this.current = 0,
    this.goal = 0,
    this.oneTime = false,
    this.smartReminders = true,
    this.completed = false,
    DateTime? createdAt,
    List<String>? subtasks,
    List<bool>? subtaskDone,
  })  : createdAt = createdAt ?? DateTime.now(),
        subtasks = subtasks ?? [],
        subtaskDone = subtaskDone ??
            List<bool>.filled(subtasks?.length ?? 0, false);

  double get progress {
    if (goal <= 0) return completed ? 1 : 0;
    return (current / goal).clamp(0.0, 1.0).toDouble();
  }
}

class TodoCreateScreen extends StatefulWidget {
  final TodoItem? todo;
  final List<String> categories;

  const TodoCreateScreen({
    super.key,
    this.todo,
    required this.categories,
  });

  @override
  State<TodoCreateScreen> createState() => _TodoCreateScreenState();
}

class _TodoCreateScreenState extends State<TodoCreateScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _goalController;
  late final TextEditingController _unitController;

  final TextEditingController _subtaskController =
      TextEditingController();

  late List<String> _categories;
  late List<String> _subtasks;
  late List<bool> _subtaskDone;

  String _category = 'General';
  String _priority = 'None';
  String _frequency = 'Daily';

  bool _oneTime = false;
  bool _smartReminders = true;

  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _text => Theme.of(context).colorScheme.onSurface;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _border =>
      Theme.of(context).dividerColor.withValues(alpha: .5);

  bool get _editing => widget.todo != null;

  @override
  void initState() {
    super.initState();

    final todo = widget.todo;

    _titleController =
        TextEditingController(text: todo?.title ?? '');

    _notesController =
        TextEditingController(text: todo?.notes ?? '');

    _goalController = TextEditingController(
      text: todo != null && todo.goal > 0
          ? todo.goal.toString()
          : '',
    );

    _unitController =
        TextEditingController(text: todo?.unit ?? '');

    _categories = List<String>.from(widget.categories);

    _subtasks = List<String>.from(todo?.subtasks ?? []);

    _subtaskDone = List<bool>.generate(
      _subtasks.length,
      (index) =>
          todo != null &&
          index < todo.subtaskDone.length
              ? todo.subtaskDone[index]
              : false,
    );

    _category = todo?.category ?? 'General';
    _priority = todo?.priority ?? 'None';
    _frequency = todo?.frequency ?? 'Daily';
    _oneTime = todo?.oneTime ?? false;
    _smartReminders = todo?.smartReminders ?? true;

    if (!_categories.contains(_category)) {
      _categories.add(_category);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _goalController.dispose();
    _unitController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final value = _subtaskController.text.trim();

    if (value.isEmpty) return;

    setState(() {
      _subtasks.add(value);
      _subtaskDone.add(false);
      _subtaskController.clear();
    });
  }

  void _save() {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a todo title.'),
        ),
      );
      return;
    }

    final old = widget.todo;
    final goal = int.tryParse(_goalController.text.trim()) ?? 0;

    final result = TodoItem(
      id: old?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      notes: _notesController.text.trim(),
      category: _category,
      priority: _priority,
      frequency: _frequency,
      unit: _unitController.text.trim(),
      current: old?.current ?? 0,
      goal: goal,
      oneTime: _oneTime,
      smartReminders: _smartReminders,
      completed: old?.completed ?? false,
      createdAt: old?.createdAt,
      subtasks: List<String>.from(_subtasks),
      subtaskDone: List<bool>.from(_subtaskDone),
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_editing ? 'Edit Todo' : 'New Todo'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: _text,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  _sectionTitle(
                    Icons.edit_rounded,
                    'Task Details',
                  ),
                  const SizedBox(height: 13),
                  _textField(
                    controller: _titleController,
                    hint: 'What needs to be done?',
                  ),
                  const SizedBox(height: 12),
                  _textField(
                    controller: _notesController,
                    hint: 'Notes (Optional)',
                    maxLines: 3,
                  ),

                  const SizedBox(height: 25),

                  _sectionTitle(
                    Icons.checklist_rounded,
                    'Checklist',
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _textField(
                          controller: _subtaskController,
                          hint: 'Add sub-task...',
                          onSubmitted: (_) => _addSubtask(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: _addSubtask,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  ...List.generate(_subtasks.length, (index) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Checkbox(
                        value: _subtaskDone[index],
                        onChanged: (value) {
                          setState(() {
                            _subtaskDone[index] = value ?? false;
                          });
                        },
                      ),
                      title: Text(
                        _subtasks[index],
                        style: TextStyle(
                          color: _text,
                          decoration: _subtaskDone[index]
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            _subtasks.removeAt(index);
                            _subtaskDone.removeAt(index);
                          });
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: _muted,
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 22),

                  _sectionTitle(
                    Icons.palette_outlined,
                    'Appearance',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Todo color follows its category and app theme.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _sectionTitle(
                    Icons.flag_outlined,
                    'Priority',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Set the priority level for this task.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _choiceRow(
                    ['None', 'Low', 'Medium', 'High'],
                    _priority,
                    (value) {
                      setState(() => _priority = value);
                    },
                  ),

                  const SizedBox(height: 25),

                  _sectionTitle(
                    Icons.category_outlined,
                    'Organization',
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((category) {
                      return ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) {
                          setState(() {
                            _category = category;
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: _addCategory,
                    icon: const Icon(
                      Icons.add_rounded,
                      size: 17,
                    ),
                    label: const Text('New Category'),
                  ),

                  const SizedBox(height: 25),

                  _sectionTitle(
                    Icons.event_repeat_rounded,
                    'Schedule & Goal',
                  ),
                  const SizedBox(height: 12),

                  _switchTile(
                    title: 'One-time Todo',
                    subtitle: 'This task will not repeat.',
                    value: _oneTime,
                    onChanged: (value) {
                      setState(() => _oneTime = value);
                    },
                  ),

                  const SizedBox(height: 12),

                  if (!_oneTime)
                    _choiceRow(
                      ['Daily', 'Weekly', 'Monthly'],
                      _frequency,
                      (value) {
                        setState(() => _frequency = value);
                      },
                    ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _textField(
                          controller: _goalController,
                          hint: 'Quantifiable Goal (Optional)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _textField(
                          controller: _unitController,
                          hint: 'Unit',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  _sectionTitle(
                    Icons.notifications_outlined,
                    'Reminders',
                  ),
                  const SizedBox(height: 12),

                  _switchTile(
                    title: 'Smart Reminders',
                    subtitle:
                        'Do not notify if todo is already completed.',
                    value: _smartReminders,
                    onChanged: (value) {
                      setState(() => _smartReminders = value);
                    },
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Reminder scheduling will be connected later.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.alarm_add_rounded),
                    label: const Text('Add Reminder'),
                  ),

                  const SizedBox(height: 20),
                  _summaryCard(),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 15),
              decoration: BoxDecoration(
                color: _surface,
                border: Border(
                  top: BorderSide(color: _border),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 51,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                  ),
                  label: Text(
                    _editing ? 'Save Changes' : 'Create Todo',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _primary),
        const SizedBox(width: 9),
        Text(
          title,
          style: TextStyle(
            color: _text,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: _text,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: _muted,
          fontSize: 12,
        ),
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: _primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _choiceRow(
    List<String> choices,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: choices.map((value) {
        return ChoiceChip(
          label: Text(value),
          selected: selected == value,
          onSelected: (_) => onChanged(value),
        );
      }).toList(),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _text,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _primary.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: _primary,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Todo Summary',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'You are setting a task for this todo on a '
                  '${_oneTime ? 'one-time' : _frequency.toLowerCase()} basis.',
                  style: TextStyle(
                    color: _text,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addCategory() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surface,
          title: const Text('New Category'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Category name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();

                if (value.isNotEmpty &&
                    !_categories.contains(value)) {
                  setState(() {
                    _categories.add(value);
                    _category = value;
                  });
                }

                Navigator.pop(dialogContext);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
