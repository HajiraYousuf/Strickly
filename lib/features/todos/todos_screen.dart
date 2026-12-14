
import 'package:flutter/material.dart';
import 'todo_create_screen.dart';

enum TodoSort {
  manual,
  nameAZ,
  nameZA,
  newest,
  oldest,
  doneFirst,
  incompleteFirst,
  priorityHigh,
  priorityLow,
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final List<TodoItem> _todos = [
    TodoItem(
      id: '1',
      title: 'Explore HabitGrind',
      category: 'Productivity',
      priority: 'High',
      subtasks: [
        'Complete your first habit',
        'Start a routine',
        'Set a focus timer',
      ],
    ),
    TodoItem(
      id: '2',
      title: 'Complete daily tasks',
      category: 'General',
      priority: 'Medium',
      current: 0,
      goal: 30,
      unit: 'min',
      oneTime: true,
      subtasks: [
        'Review my schedule',
        'Finish pending work',
      ],
    ),
  ];

  final List<String> _categories = [
    'Productivity',
    'General',
  ];

  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  TodoSort _sort = TodoSort.manual;

  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _text => Theme.of(context).colorScheme.onSurface;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _background =>
      Theme.of(context).scaffoldBackgroundColor;

  List<TodoItem> get _visibleTodos {
    final result = _todos.where((todo) {
      final categoryMatch = _selectedCategory == 'All' ||
          todo.category == _selectedCategory;

      final statusMatch = _selectedStatus == 'All' ||
          (_selectedStatus == 'Completed' && todo.completed) ||
          (_selectedStatus == 'Incomplete' && !todo.completed);

      return categoryMatch && statusMatch;
    }).toList();

    switch (_sort) {
      case TodoSort.manual:
        break;
      case TodoSort.nameAZ:
        result.sort(
          (a, b) => a.title.toLowerCase().compareTo(
                b.title.toLowerCase(),
              ),
        );
        break;
      case TodoSort.nameZA:
        result.sort(
          (a, b) => b.title.toLowerCase().compareTo(
                a.title.toLowerCase(),
              ),
        );
        break;
      case TodoSort.newest:
        result.sort(
          (a, b) => b.createdAt.compareTo(a.createdAt),
        );
        break;
      case TodoSort.oldest:
        result.sort(
          (a, b) => a.createdAt.compareTo(b.createdAt),
        );
        break;
      case TodoSort.doneFirst:
        result.sort(
          (a, b) => (b.completed ? 1 : 0).compareTo(
            a.completed ? 1 : 0,
          ),
        );
        break;
      case TodoSort.incompleteFirst:
        result.sort(
          (a, b) => (a.completed ? 1 : 0).compareTo(
            b.completed ? 1 : 0,
          ),
        );
        break;
      case TodoSort.priorityHigh:
        result.sort(
          (a, b) => _priorityValue(b.priority).compareTo(
            _priorityValue(a.priority),
          ),
        );
        break;
      case TodoSort.priorityLow:
        result.sort(
          (a, b) => _priorityValue(a.priority).compareTo(
            _priorityValue(b.priority),
          ),
        );
        break;
    }

    return result;
  }

  int _priorityValue(String priority) {
    switch (priority) {
      case 'High':
        return 3;
      case 'Medium':
        return 2;
      case 'Low':
        return 1;
      default:
        return 0;
    }
  }

  Future<void> _openTodo({TodoItem? todo}) async {
    final result = await Navigator.push<TodoItem>(
      context,
      MaterialPageRoute(
        builder: (_) => TodoCreateScreen(
          todo: todo,
          categories: List<String>.from(_categories),
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      final index = _todos.indexWhere(
        (item) => item.id == result.id,
      );

      if (index == -1) {
        _todos.insert(0, result);
      } else {
        _todos[index] = result;
      }

      if (!_categories.contains(result.category)) {
        _categories.add(result.category);
      }
    });
  }

  void _toggleTodo(TodoItem todo) {
    setState(() {
      todo.completed = !todo.completed;
    });
  }

  void _toggleSubtask(TodoItem todo, int index) {
    setState(() {
      while (todo.subtaskDone.length < todo.subtasks.length) {
        todo.subtaskDone.add(false);
      }

      if (index < 0 || index >= todo.subtaskDone.length) {
        return;
      }

      todo.subtaskDone[index] = !todo.subtaskDone[index];

      if (todo.subtaskDone.isNotEmpty &&
          todo.subtaskDone.every((done) => done)) {
        todo.completed = true;
      } else {
        todo.completed = false;
      }
    });
  }

  void _increment(TodoItem todo) {
    if (todo.goal <= 0) return;

    setState(() {
      todo.current =
          (todo.current + 1).clamp(0, todo.goal).toInt();
      todo.completed = todo.current >= todo.goal;
    });
  }

  Future<void> _showSortDialog() async {
    final selected = await showModalBottomSheet<TodoSort>(
      context: context,
      backgroundColor: _surface,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return _SortSheet(
          selected: _sort,
          onSelected: (value) => Navigator.pop(context, value),
        );
      },
    );

    if (selected != null) {
      setState(() => _sort = selected);
    }
  }

  void _showCategoryDialog() {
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
                final name = controller.text.trim();

                if (name.isNotEmpty &&
                    !_categories.contains(name)) {
                  setState(() {
                    _categories.add(name);
                    _selectedCategory = name;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      12,
                      18,
                      24,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildCategoryTabs(),
                        const SizedBox(height: 22),
                        _buildSortRow(),
                        const SizedBox(height: 14),
                        ..._visibleTodos.map(
                          (todo) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: 13,
                            ),
                            child: _buildTodoCard(todo),
                          ),
                        ),
                        if (_visibleTodos.isEmpty)
                          _buildEmptyState(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTodo(),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        child: const Icon(
          Icons.add_rounded,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Text(
            'Todos',
            style: TextStyle(
              color: _text,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _showSortDialog,
            icon: Icon(Icons.sort_rounded, color: _text),
            tooltip: 'Sort',
          ),
          IconButton(
            onPressed: () => _openTodo(),
            icon: Icon(Icons.add_rounded, color: _text),
            tooltip: 'New todo',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final tabs = ['All', ..._categories];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...tabs.map((category) {
            final selected = _selectedCategory == category;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: selected,
                showCheckmark: false,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (category == 'All')
                      const Icon(
                        Icons.grid_view_rounded,
                        size: 14,
                      ),
                    if (category == 'Productivity')
                      const Icon(
                        Icons.description_rounded,
                        size: 14,
                      ),
                    if (category == 'General')
                      const Icon(
                        Icons.category_rounded,
                        size: 14,
                      ),
                    if (category != 'All')
                      const SizedBox(width: 5),
                    Text(category),
                  ],
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),
            );
          }),
          IconButton(
            onPressed: _showCategoryDialog,
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: _muted,
            ),
            tooltip: 'Add category',
          ),
        ],
      ),
    );
  }

  Widget _buildSortRow() {
    return Row(
      children: [
        Icon(
          Icons.sort_rounded,
          size: 18,
          color: _muted,
        ),
        const SizedBox(width: 8),
        Text(
          'No Date',
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 7),
        _countBadge(_visibleTodos.length),
        const Spacer(),
        TextButton.icon(
          onPressed: _showSortDialog,
          icon: Icon(
            Icons.swap_vert_rounded,
            size: 17,
            color: _muted,
          ),
          label: Text(
            _sortLabel(_sort),
            style: TextStyle(
              color: _muted,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget _countBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: _muted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTodoCard(TodoItem todo) {
    final color = _categoryColor(todo.category);
    final done = todo.completed;
    final hasGoal = todo.goal > 0;

    while (todo.subtaskDone.length < todo.subtasks.length) {
      todo.subtaskDone.add(false);
    }

    final completedSubtasks =
        todo.subtaskDone.where((value) => value).length;

    return InkWell(
      onTap: () => _openTodo(todo: todo),
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: color.withValues(alpha: .30),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => _toggleTodo(todo),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 33,
                    height: 33,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color,
                        width: 2,
                      ),
                      color: done ? color : Colors.transparent,
                    ),
                    child: done
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 19,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: TextStyle(
                          color: _text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        todo.category,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openTodo(todo: todo),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: color,
                    size: 19,
                  ),
                  tooltip: 'Edit todo',
                ),
                if (todo.goal > 0)
                  InkWell(
                    onTap: () => _increment(todo),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .17),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: color,
                      ),
                    ),
                  ),
              ],
            ),

            if (todo.oneTime) ...[
              const SizedBox(height: 13),
              _smallTag(
                Icons.timer_outlined,
                'One-time Todo',
                color,
              ),
            ],

            if (todo.subtasks.isNotEmpty) ...[
              const SizedBox(height: 14),
              ...List.generate(todo.subtasks.length, (index) {
                return InkWell(
                  onTap: () => _toggleSubtask(todo, index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          todo.subtaskDone[index]
                              ? Icons.check_box_rounded
                              : Icons.check_box_outline_blank_rounded,
                          color: color,
                          size: 21,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            todo.subtasks[index],
                            style: TextStyle(
                              color: _text,
                              fontSize: 12,
                              decoration: todo.subtaskDone[index]
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],

            if (hasGoal) ...[
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: todo.progress,
                  minHeight: 4,
                  backgroundColor: color.withValues(alpha: .15),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Text(
                    '${todo.current} / ${todo.goal} ${todo.unit}',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(todo.progress * 100).round()}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],

            if (todo.priority != 'None' ||
                todo.subtasks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (todo.priority != 'None')
                    _smallTag(
                      Icons.flag_outlined,
                      todo.priority,
                      _priorityColor(todo.priority),
                    ),
                  const Spacer(),
                  if (todo.subtasks.isNotEmpty)
                    Text(
                      '$completedSubtasks/${todo.subtasks.length} subtasks',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _smallTag(
    IconData icon,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Color _categoryColor(String category) {
    if (category == 'Productivity') {
      return const Color(0xFF4EAB69);
    }

    if (category == 'General') {
      return const Color(0xFFD99A39);
    }

    return _primary;
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFE46A70);
      case 'Medium':
        return const Color(0xFFDDA344);
      case 'Low':
        return const Color(0xFF59A77A);
      default:
        return _muted;
    }
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 70),
      child: Column(
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 48,
            color: _muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Nothing here yet',
            style: TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Create a todo and start making progress.',
            style: TextStyle(
              color: _muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(TodoSort sort) {
    switch (sort) {
      case TodoSort.manual:
        return 'Manual';
      case TodoSort.nameAZ:
        return 'Name A-Z';
      case TodoSort.nameZA:
        return 'Name Z-A';
      case TodoSort.newest:
        return 'Newest';
      case TodoSort.oldest:
        return 'Oldest';
      case TodoSort.doneFirst:
        return 'Done first';
      case TodoSort.incompleteFirst:
        return 'Incomplete first';
      case TodoSort.priorityHigh:
        return 'Priority high-low';
      case TodoSort.priorityLow:
        return 'Priority low-high';
    }
  }
}

class _SortSheet extends StatelessWidget {
  final TodoSort selected;
  final ValueChanged<TodoSort> onSelected;

  const _SortSheet({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = color.onSurface;

    Widget heading(String title) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 7),
        child: Text(
          title,
          style: TextStyle(
            color: text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    Widget option(TodoSort value, String title) {
      return ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: selected == value ? color.primary : text,
            fontSize: 13,
            fontWeight: selected == value
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        trailing: Radio<TodoSort>(
          value: value,
          groupValue: selected,
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
        onTap: () => onSelected(value),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading('Sort by'),
            option(TodoSort.manual, 'Manual (Default)'),
            option(TodoSort.nameAZ, 'Name (A-Z)'),
            option(TodoSort.nameZA, 'Name (Z-A)'),
            option(TodoSort.newest, 'Date Created (Newest)'),
            option(TodoSort.oldest, 'Date Created (Oldest)'),
            option(
              TodoSort.doneFirst,
              'Completed Status (Done first)',
            ),
            option(
              TodoSort.incompleteFirst,
              'Completed Status (Incomplete first)',
            ),
            Divider(color: color.outlineVariant),
            heading('Priority Sorting'),
            option(
              TodoSort.priorityHigh,
              'Priority (High to Low)',
            ),
            option(
              TodoSort.priorityLow,
              'Priority (Low to High)',
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
