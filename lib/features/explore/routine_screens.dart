
import 'dart:async';
import 'package:flutter/material.dart';
import 'routine_model.dart';

// ============================================================
// ROUTINE DETAIL SCREEN
// ============================================================

class RoutineDetailScreen extends StatefulWidget {
  final Routine routine;
  final VoidCallback onChanged;
  final VoidCallback onDelete;
  final Future<void> Function() onEdit;

  const RoutineDetailScreen({
    super.key,
    required this.routine,
    required this.onChanged,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<RoutineDetailScreen> createState() =>
      _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends State<RoutineDetailScreen> {
  Timer? _timer;
  int _remaining = 0;
  bool _running = false;
  String _journal = '';
  String _mood = '😊';

  Routine get routine => widget.routine;

  Color get primary => Theme.of(context).colorScheme.primary;
  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get surface => Theme.of(context).colorScheme.surface;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  void _startTimer() {
    if (routine.tasks.isEmpty) return;

    if (_remaining == 0) {
      _remaining = routine.totalDuration;
    }

    if (_remaining == 0) return;

    setState(() => _running = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
        return;
      }

      setState(() => _remaining--);
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = routine.totalDuration;
    });
  }

  void _toggleTask(RoutineTask task) {
    setState(() => task.completed = !task.completed);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final progress = routine.progress;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 205,
            backgroundColor: surface,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_rounded, color: text),
            ),
            actions: [
              IconButton(
                onPressed: widget.onEdit,
                icon: Icon(Icons.edit_outlined, color: text),
              ),
              IconButton(
                onPressed: _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.fromLTRB(22, 85, 22, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      routine.color.withValues(alpha: .23),
                      surface,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        color: routine.color.withValues(alpha: .17),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Icon(routine.icon,
                          color: routine.color, size: 32),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            routine.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: text,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            routine.category,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 35),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _progressCard(progress),
                const SizedBox(height: 15),
                _encouragement(),
                const SizedBox(height: 22),
                _stats(),
                const SizedBox(height: 25),
                _sectionTitle('Execution Block', 'Your routine timer'),
                const SizedBox(height: 12),
                _timerCard(),
                const SizedBox(height: 25),
                _sectionTitle('Routine Tasks',
                    '${routine.completedCount}/${routine.tasks.length} done'),
                const SizedBox(height: 12),
                ...routine.tasks.map(_taskTile),
                const SizedBox(height: 25),
                _sectionTitle('Weekly Consistency', 'Last 7 days'),
                const SizedBox(height: 12),
                _weeklyConsistency(),
                const SizedBox(height: 25),
                _sectionTitle('Activity Intensity', 'Monthly overview'),
                const SizedBox(height: 12),
                _monthlyActivity(),
                const SizedBox(height: 25),
                _sectionTitle('Performance Trend', 'Recent progress'),
                const SizedBox(height: 12),
                _performanceChart(),
                const SizedBox(height: 25),
                _sectionTitle('About', 'Routine details'),
                const SizedBox(height: 10),
                _aboutCard(),
                const SizedBox(height: 25),
                _sectionTitle('Log Journal', 'Reflect on your day'),
                const SizedBox(height: 12),
                _journalCard(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressCard(double progress) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("Today's execution",
                  style: TextStyle(
                      color: text, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${(progress * 100).round()}%',
                  style: TextStyle(
                      color: routine.color,
                      fontWeight: FontWeight.w900,
                      fontSize: 20)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: routine.color,
              backgroundColor: routine.color.withValues(alpha: .13),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${routine.completedCount} of ${routine.tasks.length} tasks completed',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _encouragement() {
    final complete = routine.progress == 1 && routine.tasks.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: routine.color.withValues(alpha: .11),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Icon(
            complete
                ? Icons.emoji_events_rounded
                : Icons.auto_awesome_rounded,
            color: routine.color,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              complete
                  ? 'Amazing! You completed this routine. Keep it going!'
                  : 'Small steps every day lead to big results. Keep going!',
              style: TextStyle(
                color: text,
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stats() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            Icons.local_fire_department_rounded,
            '${routine.streak}',
            'Streak',
            Colors.orange,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            Icons.check_circle_outline_rounded,
            '${routine.perfectDays}',
            'Perfect days',
            Colors.green,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            Icons.timer_outlined,
            '${routine.tasks.length}',
            'Tasks',
            primary,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
      IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: _decoration(),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: text,
                  fontWeight: FontWeight.w900,
                  fontSize: 18)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _timerCard() {
    final total = routine.totalDuration;
    final current = _remaining == 0 && !_running ? total : _remaining;

    return _card(
      child: Column(
        children: [
          Text('FOCUS TIMER',
              style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text(
            _formatTime(current),
            style: TextStyle(
              color: text,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 7),
          Text('Total routine time: ${routine.formattedDuration}',
              style: TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? _pauseTimer : _startTimer,
                  icon: Icon(_running
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(_running ? 'Pause' : 'Start'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _taskTile(RoutineTask task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: _decoration(),
      child: Row(
        children: [
          Checkbox(
            value: task.completed,
            activeColor: routine.color,
            onChanged: (_) => _toggleTask(task),
          ),
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: task.color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              task.isHabit
                  ? Icons.favorite_outline_rounded
                  : Icons.checklist_rounded,
              color: task.color,
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.name,
                  style: TextStyle(
                    color: task.completed ? muted : text,
                    decoration:
                        task.completed ? TextDecoration.lineThrough : null,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.formattedDuration,
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          if (task.completed)
            Icon(Icons.check_circle_rounded,
                color: routine.color, size: 19),
        ],
      ),
    );
  }

  Widget _weeklyConsistency() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return _card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final active = index < routine.completedCount;
          return Column(
            children: [
              Text(days[index],
                  style: TextStyle(color: muted, fontSize: 10)),
              const SizedBox(height: 10),
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: active
                      ? routine.color
                      : routine.color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: active
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 17)
                    : null,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _monthlyActivity() {
    return _card(
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: List.generate(35, (index) {
          final level = (index * 3 + routine.completedCount) % 5;
          final opacity = [.07, .15, .27, .48, .85][level];

          return Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: routine.color.withValues(alpha: opacity),
              borderRadius: BorderRadius.circular(5),
            ),
          );
        }),
      ),
    );
  }

  Widget _performanceChart() {
    final values = [
      .25,
      .40,
      .32,
      .55,
      .48,
      .72,
      routine.progress,
    ];

    return _card(
      child: SizedBox(
        height: 125,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: values.map((value) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FractionallySizedBox(
                  heightFactor: value.clamp(.08, 1),
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    decoration: BoxDecoration(
                      color: routine.color.withValues(
                        alpha: .35 + value * .6,
                      ),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _aboutCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (routine.description.isNotEmpty)
            Text(routine.description,
                style: TextStyle(color: muted, height: 1.5)),
          const SizedBox(height: 12),
          _infoRow('Category', routine.category),
          _infoRow('Frequency', routine.frequency),
          _infoRow('Priority', routine.priority),
          _infoRow('Start time', routine.startTime.format(context)),
          _infoRow('End time', routine.endTime.format(context)),
          _infoRow('Reminders', routine.reminders ? 'Enabled' : 'Disabled'),
          _infoRow('Total duration', routine.formattedDuration),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: muted, fontSize: 11)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  color: text,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _journalCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How are you feeling today?',
              style: TextStyle(
                  color: text, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: ['😊', '😌', '🔥', '😴', '😔'].map((mood) {
              return InkWell(
                onTap: () => setState(() => _mood = mood),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _mood == mood
                        ? primary.withValues(alpha: .15)
                        : surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _mood == mood
                          ? primary
                          : Theme.of(context).dividerColor,
                    ),
                  ),
                  child: Text(mood, style: const TextStyle(fontSize: 20)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          TextField(
            onChanged: (value) => _journal = value,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Write something about your day...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Journal UI is ready. Saving will be connected later.',
                    ),
                  ),
                );
              },
              child: const Text('Save Journal Entry'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style: TextStyle(
                  color: text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800)),
        ),
        Text(subtitle, style: TextStyle(color: muted, fontSize: 10)),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _decoration(),
      child: child,
    );
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Theme.of(context).dividerColor.withValues(alpha: .25),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete routine?'),
        content: const Text(
          'This routine will be removed from your current Explore list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      widget.onDelete();
      Navigator.pop(context);
    }
  }
}

// ============================================================
// EDIT / CREATE ROUTINE SCREEN
// ============================================================

class EditRoutineScreen extends StatefulWidget {
  final Routine? routine;

  const EditRoutineScreen({super.key, this.routine});

  @override
  State<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends State<EditRoutineScreen> {
  late TextEditingController _name;
  late TextEditingController _description;

  late Color _color;
  late IconData _icon;
  late String _category;
  late String _priority;
  late String _frequency;
  late bool _reminders;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late List<int> _days;
  late List<RoutineTask> _tasks;

  bool _advanced = false;

  final List<Color> _colors = const [
    Color(0xFF72749A),
    Color(0xFF5D9C91),
    Color(0xFFE19A78),
    Color(0xFF6E9EC8),
    Color(0xFFBA83A4),
    Color(0xFFD0A34E),
    Color(0xFF7D8D75),
    Color(0xFF8A91B8),
  ];

  final List<IconData> _icons = const [
    Icons.wb_sunny_rounded,
    Icons.nightlight_round,
    Icons.fitness_center_rounded,
    Icons.menu_book_rounded,
    Icons.self_improvement_rounded,
    Icons.work_outline_rounded,
    Icons.favorite_rounded,
    Icons.spa_rounded,
    Icons.school_rounded,
    Icons.directions_walk_rounded,
    Icons.water_drop_rounded,
    Icons.music_note_rounded,
  ];

  Color get primary => Theme.of(context).colorScheme.primary;
  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get surface => Theme.of(context).colorScheme.surface;

  @override
  void initState() {
    super.initState();

    final routine = widget.routine;

    _name = TextEditingController(text: routine?.name ?? '');
    _description =
        TextEditingController(text: routine?.description ?? '');

    _color = routine?.color ?? const Color(0xFF72749A);
    _icon = routine?.icon ?? Icons.wb_sunny_rounded;
    _category = routine?.category ?? 'Morning';
    _priority = routine?.priority ?? 'None';
    _frequency = routine?.frequency ?? 'Daily';
    _reminders = routine?.reminders ?? true;
    _startTime =
        routine?.startTime ?? const TimeOfDay(hour: 7, minute: 0);
    _endTime =
        routine?.endTime ?? const TimeOfDay(hour: 8, minute: 0);
    _days = List<int>.from(routine?.days ?? [1, 2, 3, 4, 5, 6, 7]);
    _tasks = routine?.tasks.map((t) => t.copyWith()).toList() ?? [];
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.fold<int>(0, (sum, task) => sum + task.duration);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'Create Routine' : 'Edit Routine'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          _heading('Routine Basics'),
          const SizedBox(height: 13),
          _field(
            controller: _name,
            label: 'Routine Name',
            hint: 'e.g. Morning Kickstart',
          ),
          const SizedBox(height: 13),
          _field(
            controller: _description,
            label: 'Description',
            hint: 'What do you want to achieve?',
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          _heading('Schedule'),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Frequency',
                    style: TextStyle(
                        color: text, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                _chips(
                  ['Daily', 'Weekly', 'Monthly'],
                  _frequency,
                  (value) => setState(() => _frequency = value),
                ),
                if (_frequency == 'Weekly') ...[
                  const SizedBox(height: 15),
                  Text('Repeat on',
                      style: TextStyle(
                          color: text, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  _weekdayPicker(),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _timeButton('Start time', _startTime, (v) {
                        setState(() => _startTime = v);
                      }),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _timeButton('End time', _endTime, (v) {
                        setState(() => _endTime = v);
                      }),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _reminders,
                  onChanged: (value) =>
                      setState(() => _reminders = value),
                  title: Text('Routine reminders',
                      style: TextStyle(
                          color: text,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text('Remind me when it is time',
                      style: TextStyle(color: muted, fontSize: 10)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _heading('Routine Steps')),
              Text('${_tasks.length} tasks',
                  style: TextStyle(color: muted, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          if (_tasks.isEmpty)
            _emptyTasks()
          else
            ...List.generate(_tasks.length, (index) {
              return _taskEditorTile(index);
            }),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openTask(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Task'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _selectHabits,
                  icon: const Icon(Icons.favorite_border_rounded),
                  label: const Text('Add Habit'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          InkWell(
            onTap: () => setState(() => _advanced = !_advanced),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Advanced Settings',
                    style: TextStyle(
                        color: text, fontWeight: FontWeight.w800),
                  ),
                ),
                Icon(
                  _advanced
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: muted,
                ),
              ],
            ),
          ),
          if (_advanced) ...[
            const SizedBox(height: 15),
            _heading('Identity'),
            const SizedBox(height: 12),
            _identityPreview(),
            const SizedBox(height: 15),
            Text('Choose color',
                style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 11,
              runSpacing: 11,
              children: _colors.map((color) {
                return InkWell(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: color,
                    child: _color == color
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 17)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 17),
            Text('Choose icon',
                style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: _icons.map((icon) {
                final selected = icon == _icon;
                return InkWell(
                  onTap: () => setState(() => _icon = icon),
                  child: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: selected
                          ? _color.withValues(alpha: .18)
                          : surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? _color
                            : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Icon(icon,
                        color: selected ? _color : muted, size: 20),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _heading('Priority'),
            const SizedBox(height: 10),
            _chips(
              ['None', 'Low', 'Medium', 'High'],
              _priority,
              (value) => setState(() => _priority = value),
            ),
            const SizedBox(height: 18),
            _heading('Advanced Reminders'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Dynamic reminder settings will be connected later.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Schedule Dynamic Reminder'),
            ),
          ],
          const SizedBox(height: 22),
          _heading('Routine Summary'),
          const SizedBox(height: 10),
          _card(
            child: Text(
              'This routine contains ${_tasks.length} steps, '
              'including ${_tasks.where((t) => t.isHabit).length} habits. '
              'It is scheduled ${_frequency.toLowerCase()} '
              'with a total duration of ${total ~/ 60}m ${total % 60}s. '
              '${_reminders ? 'Reminders are enabled.' : 'Reminders are disabled.'}',
              style: TextStyle(color: muted, height: 1.6, fontSize: 12),
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _save,
              child: Text(
                widget.routine == null ? 'Create Routine' : 'Update Routine',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(String value) {
    return Text(
      value,
      style: TextStyle(
        color: text,
        fontWeight: FontWeight.w800,
        fontSize: 15,
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: child,
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: text, fontWeight: FontWeight.w700, fontSize: 12)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _chips(
    List<String> values,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: values.map((value) {
        return ChoiceChip(
          label: Text(value),
          selected: selected == value,
          onSelected: (_) => onChanged(value),
        );
      }).toList(),
    );
  }

  Widget _weekdayPicker() {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Wrap(
      spacing: 7,
      children: List.generate(7, (index) {
        final day = index + 1;
        final selected = _days.contains(day);

        return FilterChip(
          label: Text(labels[index]),
          selected: selected,
          onSelected: (value) {
            setState(() {
              if (value) {
                _days.add(day);
              } else {
                _days.remove(day);
              }
            });
          },
        );
      }),
    );
  }

  Widget _timeButton(
    String label,
    TimeOfDay time,
    ValueChanged<TimeOfDay> onChanged,
  ) {
    return OutlinedButton(
      onPressed: () async {
        final selected = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (selected != null) onChanged(selected);
      },
      child: Column(
        children: [
          Text(label, style: TextStyle(color: muted, fontSize: 10)),
          const SizedBox(height: 4),
          Text(time.format(context),
              style: TextStyle(
                  color: text, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _identityPreview() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _color,
            foregroundColor: Colors.white,
            child: Icon(_icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _name.text.isEmpty ? 'Your Routine' : _name.text,
              style: TextStyle(
                  color: text, fontWeight: FontWeight.w800),
            ),
          ),
          const Icon(Icons.visibility_outlined),
        ],
      ),
    );
  }

  Widget _emptyTasks() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.playlist_add_rounded, color: muted, size: 30),
          const SizedBox(height: 8),
          Text('No steps added yet',
              style: TextStyle(
                  color: text, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Add tasks or select habits for this routine.',
              style: TextStyle(color: muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _taskEditorTile(int index) {
    final task = _tasks[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: task.color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              task.isHabit
                  ? Icons.favorite_outline_rounded
                  : Icons.task_alt_rounded,
              color: task.color,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.name,
                    style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(task.formattedDuration,
                    style: TextStyle(color: muted, fontSize: 10)),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Move up',
            onPressed: index == 0
                ? null
                : () => setState(() {
                      final item = _tasks.removeAt(index);
                      _tasks.insert(index - 1, item);
                    }),
            icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 19),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Move down',
            onPressed: index == _tasks.length - 1
                ? null
                : () => setState(() {
                      final item = _tasks.removeAt(index);
                      _tasks.insert(index + 1, item);
                    }),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => _openTask(task: task, index: index),
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _tasks.removeAt(index)),
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent, size: 18),
          ),
        ],
      ),
    );
  }

  Future<void> _openTask({RoutineTask? task, int? index}) async {
    final result = await Navigator.push<RoutineTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(task: task),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (index == null) {
        _tasks.add(result);
      } else {
        _tasks[index] = result;
      }
    });
  }

  Future<void> _selectHabits() async {
    final selected = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SelectHabitsSheet(),
    );

    if (selected == null || !mounted) return;

    setState(() {
      for (final name in selected) {
        final exists = _tasks.any((task) =>
            task.name == name && task.isHabit);

        if (!exists) {
          _tasks.add(
            RoutineTask(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: name,
              isHabit: true,
              duration: 300,
              color: _color,
            ),
          );
        }
      }
    });
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a routine name.')),
      );
      return;
    }

    if (_frequency == 'Weekly' && _days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one weekday.')),
      );
      return;
    }

    final old = widget.routine;

    final result = Routine(
      id: old?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      category: _category,
      color: _color,
      icon: _icon,
      priority: _priority,
      frequency: _frequency,
      startTime: _startTime,
      endTime: _endTime,
      reminders: _reminders,
      days: _days,
      tasks: _tasks,
      streak: old?.streak ?? 0,
      perfectDays: old?.perfectDays ?? 0,
    );

    Navigator.pop(context, result);
  }
}

// ============================================================
// ADD TASK SCREEN
// ============================================================

class AddTaskScreen extends StatefulWidget {
  final RoutineTask? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late TextEditingController _name;
  late TextEditingController _description;

  int _hours = 0;
  int _minutes = 5;
  int _seconds = 0;

  Color _color = const Color(0xFF72749A);

  final List<Color> _colors = const [
    Color(0xFF72749A),
    Color(0xFF5D9C91),
    Color(0xFFE19A78),
    Color(0xFF6E9EC8),
    Color(0xFFBA83A4),
    Color(0xFFD0A34E),
  ];

  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get primary => Theme.of(context).colorScheme.primary;

  @override
  void initState() {
    super.initState();

    final task = widget.task;
    _name = TextEditingController(text: task?.name ?? '');
    _description =
        TextEditingController(text: task?.description ?? '');

    if (task != null) {
      _hours = task.duration ~/ 3600;
      _minutes = (task.duration % 3600) ~/ 60;
      _seconds = task.duration % 60;
      _color = task.color;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _hours * 3600 + _minutes * 60 + _seconds;

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        leadingWidth: 82,
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _label('Task Name'),
          const SizedBox(height: 9),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter task name',
            ),
          ),
          const SizedBox(height: 25),
          _label('Task Color'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 13,
            children: _colors.map((color) {
              return InkWell(
                onTap: () => setState(() => _color = color),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: color,
                  child: _color == color
                      ? const Icon(Icons.check,
                          color: Colors.white, size: 18)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 27),
          _label('Duration'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _numberPicker(
                    'Hr', _hours, 23, (v) => _hours = v),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numberPicker(
                    'Min', _minutes, 59, (v) => _minutes = v),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _numberPicker(
                    'Sec', _seconds, 59, (v) => _seconds = v),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text('Total Time',
                    style: TextStyle(
                        color: text, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  '${total ~/ 3600}h ${(total % 3600) ~/ 60}m ${total % 60}s',
                  style: TextStyle(
                      color: primary, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(height: 27),
          _label('Description (Optional)'),
          const SizedBox(height: 9),
          TextField(
            controller: _description,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Add a short description...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _save,
              child: Text(
                  widget.task == null ? 'Add Task' : 'Update Task'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String value) {
    return Text(
      value,
      style: TextStyle(
          color: text, fontWeight: FontWeight.w800, fontSize: 14),
    );
  }

  Widget _numberPicker(
    String label,
    int value,
    int max,
    ValueChanged<int> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(
                    () => onChanged(value > 0 ? value - 1 : 0)),
                icon: const Icon(Icons.remove_circle_outline, size: 19),
              ),
              Text('$value',
                  style: TextStyle(
                      color: text,
                      fontSize: 17,
                      fontWeight: FontWeight.w800)),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(
                    () => onChanged(value < max ? value + 1 : max)),
                icon: const Icon(Icons.add_circle_outline, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a task name first.')),
      );
      return;
    }

    final result = RoutineTask(
      id: widget.task?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      duration: _hours * 3600 + _minutes * 60 + _seconds,
      color: _color,
      completed: widget.task?.completed ?? false,
      isHabit: widget.task?.isHabit ?? false,
    );

    Navigator.pop(context, result);
  }
}

// ============================================================
// SELECT HABITS SHEET
// ============================================================

class SelectHabitsSheet extends StatefulWidget {
  const SelectHabitsSheet({super.key});

  @override
  State<SelectHabitsSheet> createState() => _SelectHabitsSheetState();
}

class _SelectHabitsSheetState extends State<SelectHabitsSheet> {
  final Map<String, List<String>> _habits = {
    'Morning': ['Study', 'Chia seed with water'],
    'Afternoon': ['Chia seed with water'],
    'Evening': ['Chia seed with water'],
    'Other': ['Drink Water'],
  };

  final Set<String> _selected = {};

  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get primary => Theme.of(context).colorScheme.primary;
  Color get surface => Theme.of(context).colorScheme.surface;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 15),
              child: Row(
                children: [
                  Text(
                    'Select Habits',
                    style: TextStyle(
                        color: text,
                        fontSize: 19,
                        fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  Text(
                    '${_selected.length} selected',
                    style: TextStyle(
                        color: primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: _habits.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 15, bottom: 8),
                        child: Row(
                          children: [
                            Text(entry.key,
                                style: TextStyle(
                                    color: text,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14)),
                            const SizedBox(width: 7),
                            Text('(${entry.value.length})',
                                style: TextStyle(
                                    color: muted, fontSize: 11)),
                          ],
                        ),
                      ),
                      ...entry.value.map((habit) {
                        final key = '$entry.key::$habit';
                        final selected = _selected.contains(key);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? primary.withValues(alpha: .6)
                                  : Theme.of(context)
                                      .dividerColor
                                      .withValues(alpha: .3),
                            ),
                          ),
                          child: CheckboxListTile(
                            value: selected,
                            activeColor: primary,
                            controlAffinity:
                                ListTileControlAffinity.trailing,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            secondary: Icon(
                              Icons.favorite_outline_rounded,
                              color: primary,
                            ),
                            title: Text(
                              habit,
                              style: TextStyle(
                                  color: text,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  _selected.add(key);
                                } else {
                                  _selected.remove(key);
                                }
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final names = _selected.map((key) {
                          return key.split('::').last;
                        }).toList();

                        Navigator.pop(context, names);
                      },
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
